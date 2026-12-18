extends SceneTree
const World = preload("res://scripts/original_world.gd")
const Inn = preload("res://scripts/inn_lodging.gd")
const Clock = preload("res://scripts/game_clock.gd")
const Stream = preload("res://scripts/journey_random.gd")
const SAVE := "user://s141-test.json"
var failures := 0
var checks := 0
var scene: Node

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)

# JSON loads whole numbers as floats. Compare both representations through
# the actual save format while keeping in-memory rollback checks type-strict.
func persisted(data: Dictionary) -> Dictionary:
	return JSON.parse_string(JSON.stringify(data, "", true, true))

func guest():
	var draws: Array = []
	for index in range(21): draws.append(4)
	draws.append_array([20,20,20])
	var w = preload("res://scripts/new_journey.gd").create("Guest", preload("res://scripts/character_creation.gd").from_draws(draws)).world
	w.set_secondary_stat("hunger",18)
	w.set_secondary_stat("thirst",16)
	w.character.copper = 0
	w.position = Vector2i(9,43)
	w.facing = 2
	w.character.stat_display = {}
	w.character.hp = 10
	w.character.max_hp = 30
	w.character.gold = 0
	w.character.silver = 2
	w.weather_seed = 1701
	w.minutes = 1410
	w._bind_effect_clock()
	w.gameplay_random = Stream.new(42)
	return w

func key(code: int, echo := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	event.echo = echo
	scene._unhandled_key_input(event)

func _initialize():
	run.call_deferred()

func run():
	var file := FileAccess.open("res://docs/S140_canonical.csv", FileAccess.READ)
	file.get_csv_line()
	for marker in range(7):
		for tier in range(10):
			var row := file.get_csv_line()
			for hours in [1,12]:
				var offer := Inn.quote(marker,tier,hours)
				check(offer.copper == int(float(row[4])) and offer.threshold == int(row[5]), "Tariff %d/%d" % [marker,tier])
	for invalid in [0,13,-1,1.5,true,"2"]:
		check(Inn.quote(0,1,invalid).is_empty(), "Refuse invalid hours")
	var bed := Inn.quote(0,1,2)
	var w = guest()
	var stale := bed.duplicate()
	stale.copper = 1
	for invalid in [stale, {}, Inn.quote(1,1,2), {"tier":1,"hours":2}, Inn.quote(0,10,2)]:
		var snapshot: Dictionary = w.save_snapshot()
		check(not w.book_stay(invalid).ok and snapshot == w.save_snapshot(), "Invalid or foreign request")
	for pos in [Vector2i(32,41),Vector2i(9,44),Vector2i(8,44),Vector2i(10,44),Vector2i(8,45)]:
		w.position = pos
		check(not w.book_stay(bed).ok, "No duplicate service")
	w = guest()
	w.character.silver = 1
	w.character.copper = 9
	var before: Dictionary = w.save_snapshot()
	check(not w.book_stay(bed).ok and before == w.save_snapshot(), "One short")
	w = guest()
	w.game_clock.game_microseconds = Clock.MAX_GAME_MICROSECONDS - 2*Inn.HOUR_US + 1
	w._bind_effect_clock()
	before = w.save_snapshot()
	check(not w.book_stay(bed).ok and before == w.save_snapshot(), "Clock overflow")
	w = guest()
	w.game_clock.game_microseconds = Clock.MAX_GAME_MICROSECONDS - 2*Inn.HOUR_US
	w._bind_effect_clock()
	# Force an effect deadline overflow after the first simulated recovery.
	var runtime = w.journey_effects.runtime
	check(runtime.queue_events(w.JourneyEffects.OWNER,4,Clock.MAX_GAME_MICROSECONDS-1).ok, "Late event queued")
	before = w.save_snapshot()
	var queue_before: Dictionary = runtime.snapshot()
	check(not w.book_stay(bed).ok and before == w.save_snapshot() and runtime.snapshot() == queue_before, "Late failure rolls back")
	w = guest()
	w.game_clock.game_microseconds = Clock.MAX_GAME_MICROSECONDS - 2*Inn.HOUR_US
	check(w.book_stay(bed).ok and w.game_time_boundary() == Clock.MAX_GAME_MICROSECONDS, "Exact clock limit")
	w = guest()
	w.gameplay_random = Stream.new(0)
	var legacy: Dictionary = w.save_snapshot()
	legacy.version = 9
	legacy.erase("metabolism")
	legacy.erase("metabolism_legacy")
	var legacy_file := FileAccess.open(SAVE, FileAccess.WRITE)
	legacy_file.store_string(JSON.stringify(legacy, "", true, true))
	legacy_file.close()
	check(w.load_game(SAVE) and w.book_stay(bed).ok and w.save_game(SAVE) == OK, "Legacy booking")
	check(w.load_game(SAVE) and w.save_snapshot().version == 11 and w.wallet_copper() == 0 and w.character.hp == 16, "Migrated wake")
	w = guest()
	w.character.gold = Clock.MAX_GAME_MICROSECONDS
	w.character.silver = 20
	before = w.save_snapshot()
	check(not w.book_stay(bed).ok and before == w.save_snapshot(), "Unrepresentable change rolls back")
	var mixed_seed := 0
	for n in range(10000):
		var rng = Stream.new(n)
		if rng.next_metabolism_byte() >= 45 and rng.next_metabolism_byte() < 45:
			mixed_seed = n
			break
	print("Mixed seed ", mixed_seed)
	w = guest()
	w.gameplay_random = Stream.new(mixed_seed)
	w.metabolism.state.tick_remaining_game_microseconds /= 2
	w.set_secondary_stat("digestion",130)
	w.metabolism.state.rate_context.hot = true
	check(w.activate_physical_speed().ok, "Activate timed effect")
	check(w.save_game(SAVE) == OK, "Pre-stay save")
	var split = guest()
	check(split.load_game(SAVE), "Pre-stay reload")
	var observed := []
	w.game_time_advanced.connect(func(_start,_end):
		observed.append([w.wallet_copper(), w.character.hp, w.metabolism.state.rate_context.asleep, w.save_game(SAVE)]), CONNECT_ONE_SHOT)
	var result: Dictionary = w.book_stay(bed)
	check(result.ok and observed == [[0,16,false,ERR_BUSY]], "One awake notification and save guard")
	var events: Array = result.trace.filter(func(e): return e.kind == "sleep")
	check(events.size() == 2 and events[0].requested_fatigue_reduction == 1 and events[1].requested_fatigue_reduction == 7, "S116 mixed output")
	check(events[0].at == result.start_game_microseconds + Inn.HOUR_US and events[1].at == result.end_game_microseconds and w.minutes == 1530, "Midnight")
	check(w.metabolism.state.hunger_raw == 18*256+448 and w.metabolism.state.thirst_raw == 16*256+672, "Bloating and hot sleep")
	check(w.metabolism.state.tick_remaining_game_microseconds == 450000000 and w.character.speed_bonus == 0, "Phase and expiry")
	var replay = w.EffectClock.new(split,split.journey_effects.runtime).advance_stay(bed,333333333)
	check(replay.ok and result.trace == replay.trace and persisted(split.save_snapshot()) == persisted(w.save_snapshot()), "Irregular partition vs single transaction")
	var rng = Stream.new(mixed_seed)
	rng.next_metabolism_byte()
	rng.next_metabolism_byte()
	check(w.gameplay_random.snapshot() == rng.snapshot(), "Exactly two draws")
	check(w.save_game(SAVE) == OK and split.load_game(SAVE) and persisted(split.save_snapshot()) == persisted(w.save_snapshot()), "Wake reload")
	w.advance_game_microseconds(450000000)
	check(w.metabolism.state.hunger_raw == 18*256+576, "Awake rate restored")
	for byte in range(256):
		var stream = FixedDraw.new()
		stream.value = byte
		for tier in range(10):
			var offer := Inn.quote(0,tier,1)
			var record := Inn.recover({"hp":30,"max_hp":30},stream,offer,1,Inn.HOUR_US)
			check(record.restful == (byte < offer.threshold) and record.healed == 0, "Rest boundary at cap")
		check(stream.count == 10, "Every capped hour draws")
	for hp in [29,30,31]:
		w = guest()
		w.character.hp = hp
		w.character.gold = 16
		check(w.book_stay(Inn.quote(0,9,12)).ok and w.character.hp == maxi(30,hp) and w.wallet_copper() == 20, "12 hours capped and paid once")
	w = guest()
	w.set_secondary_stat("hunger",96)
	w.set_secondary_stat("thirst",56)
	var control = guest()
	control.set_secondary_stat("hunger",96)
	control.set_secondary_stat("thirst",56)
	control.metabolism.state.rate_context.asleep = true
	control.advance_game_microseconds(Inn.HOUR_US)
	var restful: bool = control.gameplay_random.next_metabolism_byte() < 45
	result = w.book_stay(Inn.quote(0,1,1))
	check(result.trace.back().restful == restful and w.gameplay_random.snapshot() == control.gameplay_random.snapshot() and w.metabolism.state.thirst_penalties == control.metabolism.state.thirst_penalties, "Severe draws precede recovery")
	scene = load("res://scenes/main.tscn").instantiate()
	scene.start_at_title = false
	scene.journey_path = SAVE
	root.add_child(scene)
	scene.set_process(false)
	scene.application_focused = true
	scene.world = guest()
	scene.world.gameplay_random = Stream.new(mixed_seed)
	before = scene.world.save_snapshot()
	key(KEY_E)
	scene._process(1.0)
	key(KEY_ENTER)
	key(KEY_Y,true)
	key(KEY_N)
	check(scene.inn_open and scene.world.save_snapshot() == before, "Decline, pause and echo")
	key(KEY_UP)
	key(KEY_RIGHT)
	check(scene.stay_hours == 3 and scene.room_tier == 0, "Picker")
	key(KEY_ESCAPE)
	check(not scene.inn_open and scene.world.save_snapshot() == before, "Cancel")
	key(KEY_E)
	key(KEY_ENTER)
	key(KEY_F5)
	key(KEY_F9)
	check(not scene.inn_open and persisted(scene.world.save_snapshot()) == persisted(before), "Reload discards unconfirmed stay")
	key(KEY_E)
	key(KEY_ENTER)
	key(KEY_Y)
	check(not scene.inn_open and scene.world.character.hp == 16 and scene.world.wallet_copper() == 0, "Confirm")
	key(KEY_F5)
	key(KEY_F9)
	key(KEY_Y)
	check(scene.world.minutes == 1530 and scene.world.position == Vector2i(9,43) and scene.world.facing == 2 and scene.world.character.hp == 16 and scene.world.wallet_copper() == 0, "No duplicate on reload")
	print("S141 ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)

class FixedDraw:
	extends RefCounted
	var value := 0
	var count := 0
	func next_metabolism_byte() -> int:
		count += 1
		return value
