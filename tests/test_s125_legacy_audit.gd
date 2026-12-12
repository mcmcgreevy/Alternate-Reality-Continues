extends SceneTree
## Research of currently accepted saves, not a version-10 migration implementation.
const World = preload("res://scripts/original_world.gd")
const Effects = preload("res://scripts/journey_effects.gd")
const SAVE := "user://s125-legacy-audit.json"
var checks := 0
var failures := 0
var observations: Array = []

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(description)

func version_copy(snapshot: Dictionary, version: int) -> Dictionary:
	var result := snapshot.duplicate(true)
	result.version = version
	if version < 9: result.erase("city_geometry_revision")
	if version < 8: result.erase("gameplay_random")
	if version < 7: result.erase("effects")
	if version < 5: result.erase("clock")
	return result

func observe(world, input: Dictionary, label: String, expected: bool) -> void:
	var original := input.duplicate(true)
	var live: Dictionary = world.save_snapshot()
	var candidate: Dictionary = world._validated_save(input)
	check(not candidate.is_empty() == expected, label + " acceptance")
	check(input == original, label + " caller dictionary preserved")
	check(world.save_snapshot() == live, label + " live state and RNG preserved during validation")
	var row := {"case": label, "accepted": not candidate.is_empty()}
	if not candidate.is_empty():
		row["needs"] = candidate.data.needs
		row["digestion"] = candidate.data.character.get("digestion", "absent")
		row["shadow_hunger"] = candidate.data.character.get("hunger", "absent")
		row["hunger_rate"] = candidate.data.character.get("hunger_rate", "absent")
		row["unknown_metabolism_retained_in_candidate"] = candidate.data.has("metabolism")
	observations.append(row)

func _initialize() -> void:
	var world = World.new()
	world.character["custom_note"] = "preserve extension"
	world.character["digestion"] = 0
	world.character["speed_penalty"] = 254
	world.needs = {"hunger": 18, "thirst": 16}
	world.activate_physical_speed()
	world.advance_real_seconds(0.123456789)
	var current: Dictionary = world.save_snapshot()
	for version in range(3, 10):
		var legacy := version_copy(current, version)
		observe(world, legacy, "version_%d" % version, true)
		var file := FileAccess.open(SAVE, FileAccess.WRITE)
		file.store_string(JSON.stringify(legacy))
		file.close()
		var loaded = World.new()
		check(loaded.load_game(SAVE), "Actual JSON load version %d" % version)
		check(loaded.character.speed_penalty == 254 and loaded.character.custom_note == "preserve extension", "Unrelated penalties/extensions preserved")
		check(loaded.needs.hunger == (0 if version == 3 else 18), "Current version-specific need migration")
		check(loaded.position == world.position and loaded.chapter == world.chapter, "Migration does not reposition")
		if version >= 8:
			check(loaded.gameplay_random.snapshot() == world.gameplay_random.snapshot(), "Saved RNG continuation retained")
		if version >= 7:
			check(Effects.same_saved_value(loaded.journey_effects.save_payload(), world.journey_effects.save_payload()), "Effect state retained")
	for digestion in [0, 127, 255, 255.5, 256, 1000000, -1, 1000001]:
		var legacy: Dictionary = current.duplicate(true)
		legacy.character.digestion = digestion
		observe(world, legacy, "digestion_" + str(digestion), digestion >= 0 and digestion <= 1000000)
	var shadow: Dictionary = current.duplicate(true)
	shadow.character["hunger"] = 999.5
	shadow.character["thirst"] = 777.25
	shadow.character["hunger_rate"] = 3.5
	shadow.character["thirst_rate"] = 4.5
	shadow.needs["extra"] = 42
	observe(world, shadow, "conflicting_secondary_shadows_and_extra_need", true)
	for version in range(3, 10):
		var injected := version_copy(current, version)
		injected["metabolism"] = {"version": 999, "unrecognized": true}
		observe(world, injected, "unknown_metabolism_in_version_%d" % version, true)
	var injected := current.duplicate(true)
	injected["metabolism"] = {"version": 999}
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify(injected))
	file.close()
	var loaded = World.new()
	check(loaded.load_game(SAVE), "Current loader accepts unknown metabolism payload")
	check(not loaded.save_snapshot().has("metabolism"), "Current resave drops unknown metabolism payload")
	var result := {"observations": observations, "checks": checks, "failures": failures,
		"scope": "Current versions 3-9 only; no version-10 migration or user-save scan"}
	var output := FileAccess.open("res://tools/reference/s125-legacy-audit.json", FileAccess.WRITE)
	output.store_string(JSON.stringify(result, "  ", true, true) + "\n")
	output.close()
	print("S125 legacy audit: %d checks, %d failures, %d observations" % [checks, failures, observations.size()])
	quit(0 if failures == 0 else 1)
