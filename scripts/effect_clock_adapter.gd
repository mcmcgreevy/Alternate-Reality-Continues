extends RefCounted
## Explicit S30 integration boundary. Callers route elapsed time through this
## adapter once; it does not also subscribe to the world's clock signal.
const Inn = preload("res://scripts/inn_lodging.gd")
const Clock = preload("res://scripts/game_clock.gd")
const RandomStream = preload("res://scripts/journey_random.gd")
var _world: RefCounted
var _runtime: RefCounted
var _busy := false

func _init(world: RefCounted, runtime: RefCounted) -> void:
	_world = world
	_runtime = runtime

func _validate_binding() -> Dictionary:
	if _busy or _world._advancing_clock or _runtime._busy:
		return {"ok": false, "error": "clock_adapter_busy"}
	if _runtime._now_game_microseconds != _world.game_time_boundary() or not is_same(_runtime._character, _world.character):
		return {"ok": false, "error": "clock_adapter_requires_rebinding"}
	return {"ok": true}

func advance_game_microseconds(elapsed: Variant) -> Dictionary:
	var binding := _validate_binding()
	if not binding.ok:
		return binding
	if not elapsed is int:
		return {"ok": false, "error": "invalid_elapsed_type"}
	var preview = Clock.new()
	preview.restore(_world.game_clock.snapshot())
	return _advance(preview, preview.advance_game_microseconds(elapsed))

func advance_real_seconds(seconds: float, mode: String = "ordinary") -> Dictionary:
	var binding := _validate_binding()
	if not binding.ok:
		return binding
	var preview = Clock.new()
	preview.restore(_world.game_clock.snapshot())
	var interval: Dictionary = preview.advance_real_seconds(seconds, mode)
	# Pause accumulates no backlog and does not dispatch queued current-time work.
	if interval.ok and mode == "paused":
		interval["trace"] = []
		return interval
	return _advance(preview, interval)

## Tavern settlement joins the detached time transaction before observers run.
func advance_purchase(item: Dictionary) -> Dictionary:
	var binding := _validate_binding()
	if not binding.ok: return binding
	var preview = Clock.new()
	preview.restore(_world.game_clock.snapshot())
	return _advance(preview, preview.advance_game_microseconds(int(item.minutes) * Clock.GAME_MICROSECONDS_PER_MINUTE), item)

## A booking is synchronous. A smaller segment bound allows partition replay
## without exposing a partially paid or partially slept journey.
func advance_stay(offer: Dictionary, segment_limit_us: int = Inn.HOUR_US) -> Dictionary:
	var binding := _validate_binding()
	if not binding.ok: return binding
	if segment_limit_us <= 0 or not Inn.at_counter(_world) or _world.metabolism.state.rate_context.asleep:
		return {"ok": false, "error": "unavailable"}
	if offer.is_empty() or offer != Inn.quote(0, offer.get("tier"), offer.get("hours")):
		return {"ok": false, "error": "invalid_quote"}
	if _world.wallet_copper() < offer.copper:
		return {"ok": false, "error": "insufficient_funds"}
	var preview = Clock.new()
	preview.restore(_world.game_clock.snapshot())
	return _advance(preview, preview.advance_game_microseconds(offer.hours * Inn.HOUR_US), {}, offer, segment_limit_us)

func _advance(preview: RefCounted, interval: Dictionary, purchase: Dictionary = {},
		stay: Dictionary = {}, segment_limit_us: int = Clock.MAX_GAME_MICROSECONDS) -> Dictionary:
	if not interval.ok:
		return interval
	var metabolism = _world.metabolism.fork()
	if metabolism == null: return {"ok": false, "error": "invalid_metabolism"}
	var random_stream = RandomStream.new(1701)
	if not random_stream.restore(_world.gameplay_random.snapshot()): return {"ok": false, "error": "invalid_gameplay_random"}
	# Start from a validated detached effect runtime, including current-time owners.
	var prepared: Dictionary = _runtime._prepare(0)
	if not prepared.ok:
		return prepared
	var effects: RefCounted = prepared.candidate
	var trace: Array = prepared.trace
	for entry in trace:
		if entry.kind == "action": entry["owned_speed_penalty"] = metabolism.penalty("speed")
	var remaining_game_microseconds: int = interval.elapsed_game_microseconds
	var sleeping := not stay.is_empty()
	var until_recovery_us := Inn.HOUR_US
	var elapsed_hours := 0
	if sleeping:
		metabolism.state.rate_context.asleep = true
	while remaining_game_microseconds > 0:
		var segment_game_microseconds: int = mini(remaining_game_microseconds, metabolism.state.tick_remaining_game_microseconds)
		if sleeping:
			segment_game_microseconds = mini(segment_game_microseconds, mini(until_recovery_us, segment_limit_us))
			until_recovery_us -= segment_game_microseconds
		var result: Dictionary = effects._run(effects._now_game_microseconds + segment_game_microseconds)
		if not result.ok: return result
		for entry in result.trace:
			if entry.kind == "action": entry["owned_speed_penalty"] = metabolism.penalty("speed")
		trace.append_array(result.trace)
		remaining_game_microseconds -= segment_game_microseconds
		metabolism.state.tick_remaining_game_microseconds -= segment_game_microseconds
		if metabolism.state.tick_remaining_game_microseconds == 0:
			metabolism.tick(random_stream)
			trace.append({"kind": "metabolism", "at": effects._now_game_microseconds,
				"bonus": effects._character.get("speed_bonus", 0), "owned_speed_penalty": metabolism.penalty("speed")})
		# At ties, effects and the complete needs tick consume their draws first.
		if sleeping and until_recovery_us == 0:
			elapsed_hours += 1
			var recovery := Inn.recover(effects._character, random_stream, stay, elapsed_hours, effects._now_game_microseconds)
			metabolism.recover_sleep(recovery.requested_fatigue_reduction)
			trace.append(recovery)
			until_recovery_us = Inn.HOUR_US
	if sleeping:
		metabolism.state.rate_context.asleep = false
	var provisions: Dictionary = _world.provisions.duplicate(true)
	var balance: int = _world.wallet_copper()
	if sleeping:
		balance -= stay.copper
		# An unusual legacy wallet can exceed the gold field after conversion.
		if balance / 100 > Clock.MAX_GAME_MICROSECONDS:
			return {"ok": false, "error": "wallet_overflow"}
	elif not purchase.is_empty():
		if balance < purchase.copper: return {"ok": false, "error": "insufficient_funds"}
		balance -= int(purchase.copper)
		for key in ["food", "water"]:
			if not _world.CharacterStats.integer_value(provisions.get(key), Clock.MAX_GAME_MICROSECONDS - int(purchase[key])):
				return {"ok": false, "error": "provision_overflow"}
			provisions[key] = int(provisions[key]) + int(purchase[key])
		metabolism.relieve(int(purchase.hunger), int(purchase.thirst), int(purchase.hunger) * 2)
	# The entire interval, including every draw and optional purchase, succeeded.
	# Only now commit, with reentrancy blocked through the observer notification.
	_busy = true
	_runtime._busy = true
	_runtime._commit(effects)
	_world.metabolism = metabolism
	_world.gameplay_random = random_stream
	if sleeping:
		_world.character.hp = effects._character.hp
	if sleeping or not purchase.is_empty():
		_world.provisions = provisions
		_world.character.gold = int(balance / 100)
		_world.character.silver = int((balance % 100) / 10)
		_world.character.copper = balance % 10
	_world.game_clock.conversion_remainder = preview.conversion_remainder
	var result: Dictionary = _world._advance_clock_only(interval.elapsed_game_microseconds)
	assert(result.ok, "Prevalidated synchronous clock commit must succeed")
	_runtime._busy = false
	_busy = false
	result["trace"] = trace
	return result
