extends RefCounted
## Authoritative S115 state. S123–S125 resolve ST rules and approved adaptations.
## Fixed-point needs use 256 units per point; contributions never share storage.
const Stats = preload("res://scripts/character_stats.gd")
const INTERVAL_US: int = 900000000
const MAX_RAW: int = 65280
const TARGETS := ["strength", "intelligence", "wisdom", "skill", "stamina", "charisma", "speed"]
const SHADOWS := ["hunger", "thirst", "digestion", "hunger_rate", "thirst_rate"]
var state: Dictionary = fresh_state()
var legacy: Dictionary = {"version": 1, "source_save_version": 0, "character_fields": {}, "extra_needs": {}}

static func empty_penalties() -> Dictionary:
	var result := {}
	for stat in TARGETS: result[stat] = 0
	return result

static func fresh_state() -> Dictionary:
	return {"version": 1, "hunger_raw": 0, "thirst_raw": 0, "digestion": 0,
		"hunger_penalties": empty_penalties(), "thirst_penalties": empty_penalties(),
		"bloating_speed_penalty": 0, "tick_remaining_game_microseconds": INTERVAL_US,
		"rate_context": {"asleep": false, "hot": false}}

static func exact_keys(value: Variant, keys: Array) -> bool:
	if not value is Dictionary or value.size() != keys.size(): return false
	for key in keys:
		if not value.has(key): return false
	return true

static func stage_index(source: String, raw: int) -> int:
	var boundaries: Array = [17, 49, 97] if source == "hunger" else [17, 33, 57]
	var result := 0
	for boundary in boundaries:
		if raw >= boundary * 256: result += 1
	return result

func restore(payload: Variant, compatibility: Variant = legacy) -> bool:
	if not exact_keys(payload, fresh_state().keys()) or not Stats.integer_value(payload.version, 1) or payload.version != 1:
		return false
	for source in ["hunger", "thirst"]:
		if not Stats.integer_value(payload[source + "_raw"], MAX_RAW): return false
		var owned = payload[source + "_penalties"]
		if not exact_keys(owned, TARGETS): return false
		for amount in owned.values():
			if not Stats.integer_value(amount, 255): return false
			if stage_index(source, int(payload[source + "_raw"])) == 0 and amount != 0: return false
	if not Stats.integer_value(payload.digestion, 255): return false
	if not Stats.integer_value(payload.bloating_speed_penalty, 4) or payload.bloating_speed_penalty != (4 if payload.digestion >= 128 else 0): return false
	if not Stats.integer_value(payload.tick_remaining_game_microseconds, INTERVAL_US) or payload.tick_remaining_game_microseconds < 1: return false
	if not exact_keys(payload.rate_context, ["asleep", "hot"]): return false
	for value in payload.rate_context.values():
		if not value is bool: return false
	if not valid_legacy(compatibility): return false
	state = payload.duplicate(true)
	for field in ["version", "hunger_raw", "thirst_raw", "digestion", "bloating_speed_penalty", "tick_remaining_game_microseconds"]:
		state[field] = int(state[field])
	for source in ["hunger", "thirst"]:
		for stat in TARGETS: state[source + "_penalties"][stat] = int(state[source + "_penalties"][stat])
	legacy = compatibility.duplicate(true)
	return true

static func valid_legacy(value: Variant) -> bool:
	if not exact_keys(value, ["version", "source_save_version", "character_fields", "extra_needs"]): return false
	if not Stats.integer_value(value.version, 1) or value.version != 1: return false
	if not Stats.integer_value(value.source_save_version, 9) or value.source_save_version in [1, 2]: return false
	if not value.character_fields is Dictionary or not value.extra_needs is Dictionary: return false
	for key in value.character_fields:
		if key not in SHADOWS or not Stats.real_value(value.character_fields[key]): return false
	for key in value.extra_needs:
		if not key is String or key in ["hunger", "thirst"] or not Stats.integer_value(value.extra_needs[key], 100): return false
	if value.source_save_version == 0 and (not value.character_fields.is_empty() or not value.extra_needs.is_empty()): return false
	return true

## Called only after the existing legacy envelope/stat validation, on a copy.
func migrate(save_data: Dictionary) -> void:
	state = fresh_state()
	legacy = {"version": 1, "source_save_version": int(save_data.version), "character_fields": {}, "extra_needs": {}}
	for source in ["hunger", "thirst"]:
		state[source + "_raw"] = int(save_data.needs[source]) * 256
	for key in save_data.needs:
		if key not in ["hunger", "thirst"]: legacy.extra_needs[key] = save_data.needs[key]
	for key in SHADOWS:
		if save_data.character.has(key):
			legacy.character_fields[key] = save_data.character[key]
			save_data.character.erase(key)
	state.digestion = mini(255, int(legacy.character_fields.get("digestion", 0)))
	resolve_status()

func snapshot() -> Dictionary:
	return state.duplicate(true)

func fork() -> RefCounted:
	var copy = get_script().new()
	if not copy.restore(state, legacy): return null
	return copy

func needs_view() -> Dictionary:
	return {"hunger": float(state.hunger_raw) / 256.0, "thirst": float(state.thirst_raw) / 256.0}

func penalty(stat: String) -> int:
	return int(state.hunger_penalties.get(stat, 0)) + int(state.thirst_penalties.get(stat, 0)) + (int(state.bloating_speed_penalty) if stat == "speed" else 0)

func rate_raw(source: String) -> int:
	# Sample before digestion decays. The recovery interval was spent bloated.
	if source == "hunger" and state.bloating_speed_penalty != 0: return 0
	return (64 if state.rate_context.asleep else 128) + (20 if source == "thirst" and state.rate_context.hot else 0)

func secondary(stat: String) -> Dictionary:
	if stat in ["hunger", "thirst"]: return {"ok": true, "value": float(state[stat + "_raw"]) / 256.0}
	if stat == "digestion": return {"ok": true, "value": state.digestion}
	if stat in ["hunger_rate", "thirst_rate"]: return {"ok": true, "value": float(rate_raw(stat.trim_suffix("_rate"))) / 256.0}
	return {"ok": false, "error": "unknown_metabolism_stat"}

func set_value(stat: String, value: Variant) -> Dictionary:
	if stat in ["hunger", "thirst"]:
		if not Stats.real_value(value, 255) or float(value) * 256 != floorf(float(value) * 256):
			return {"ok": false, "error": "invalid_fixed_point_need"}
		state[stat + "_raw"] = int(value * 256)
	elif stat == "digestion":
		if not Stats.integer_value(value, 255): return {"ok": false, "error": "invalid_digestion"}
		state.digestion = int(value)
	else:
		return {"ok": false, "error": "derived_rate_is_read_only"}
	resolve_status()
	return {"ok": true}

func resolve_status() -> void:
	state.bloating_speed_penalty = 4 if state.digestion >= 128 else 0
	# Remake rule for both existing saves and new crossings into bloating.
	# Preserve Fed fractions but bring conflicting stages back to 16 points.
	if state.bloating_speed_penalty and stage_index("hunger", state.hunger_raw) > 0:
		state.hunger_raw = 16 * 256
	for source in ["hunger", "thirst"]:
		if stage_index(source, state[source + "_raw"]) == 0: state[source + "_penalties"] = empty_penalties()

func relieve(hunger_points: int, thirst_points: int, digestion_added: int) -> void:
	state.hunger_raw = maxi(0, state.hunger_raw - hunger_points * 256)
	state.thirst_raw = maxi(0, state.thirst_raw - thirst_points * 256)
	state.digestion = mini(255, state.digestion + digestion_added)
	resolve_status()

func tick(random_stream: RefCounted) -> void:
	for source in ["hunger", "thirst"]:
		state[source + "_raw"] = mini(MAX_RAW, state[source + "_raw"] + rate_raw(source))
	state.digestion = maxi(0, state.digestion - 3)
	resolve_status()
	# Always consume gate/target draws, even when a selected contribution is capped.
	for source in ["hunger", "thirst"]:
		if stage_index(source, state[source + "_raw"]) != 3: continue
		if random_stream.next_metabolism_byte() < 128: continue
		var target: int = random_stream.next_metabolism_byte() & 7
		while target == 7: target = random_stream.next_metabolism_byte() & 7
		var owned: Dictionary = state[source + "_penalties"]
		owned[TARGETS[target]] = mini(255, owned[TARGETS[target]] + 1)
	state.tick_remaining_game_microseconds = INTERVAL_US

func status_text() -> String:
	var hunger_labels := ["Fed", "Famished", "Hungry", "Starving"]
	var thirst_labels := ["Refreshed", "Thirsty", "Very Thirsty", "Parched"]
	return "%s / %s%s" % [hunger_labels[stage_index("hunger", state.hunger_raw)],
		thirst_labels[stage_index("thirst", state.thirst_raw)], " / Bloated" if state.bloating_speed_penalty else ""]
