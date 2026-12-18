extends SceneTree
const World = preload("res://scripts/original_world.gd")
const Model = preload("res://scripts/journey_metabolism.gd")
const Stream = preload("res://scripts/journey_random.gd")
const Inn = preload("res://scripts/inn_lodging.gd")
const Clock = preload("res://scripts/game_clock.gd")
const SAVE := "user://s116-tests.json"
var checks := 0
var failures := 0

class Draws extends RefCounted:
	var bytes: Array
	var cursor := 0
	func _init(sequence: Array): bytes = sequence
	func next_metabolism_byte() -> int:
		cursor += 1
		return bytes[cursor-1]

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)

func traveler(fatigue: float):
	var w = World.new()
	w.character.stat_display = {}
	w.character.speed = 13
	w.position = Vector2i(9,43)
	w.facing = 2
	w.weather_seed = 1701
	w.gameplay_random = Stream.new(0)
	w.set_secondary_stat("fatigue", fatigue)
	return w

func boundaries():
	var stages := ["Rested","Weary","Tired","Very Tired"]
	for index in range(3):
		var threshold: int = [41,73,97][index]
		for offset in [-1,0,1]:
			var m = Model.new()
			var raw: int = threshold*256 + offset
			m.set_value("fatigue",raw/256.0)
			check(m.fatigue_text() == stages[index + int(offset >= 0)], "Stage at %d raw" % raw)
	for hot in [false,true]:
		for burdened in [false,true]:
			for asleep in [false,true]:
				var m = Model.new()
				m.set_hot(hot)
				m.set_burdened(burdened)
				m.state.rate_context.asleep = asleep
				var expected := 0 if asleep else 128 + 20*int(hot) + 32*int(burdened)
				m.state.fatigue_raw = 255
				m.tick(Draws.new([]))
				check(m.state.fatigue_raw == 255+expected and m.secondary("fatigue_rate").value == expected/256.0, "Rate and carry")
	var w = traveler(1.5)
	check(not w.set_secondary_stat("fatigue_rate",1).ok and not w.set_secondary_stat("fatigue",0.1).ok, "Strict active inputs")
	check(w.book_stay(Inn.quote(0,0,2)).ok and w.secondary_stat_snapshot("fatigue").value == 0, "Underflow discards fraction")
	check(w.advance_service_seconds(0.25).ok and w.metabolism.state.fatigue_raw == 128, "Awake acceleration")

func penalties():
	for gate in range(256):
		var m = Model.new()
		m.set_value("fatigue",96.5)
		var target := gate % 7
		var draws := Draws.new([gate,7,target])
		m.tick(draws)
		check(draws.cursor == (3 if gate >= 128 else 1) and m.penalty(Model.TARGETS[target]) == int(gate >= 128), "Post-growth gate %d" % gate)
	var m = Model.new()
	m.set_value("hunger",97)
	m.set_value("thirst",57)
	m.set_value("fatigue",254.75)
	m.state.fatigue_penalties.speed = 255
	var ordered := Draws.new([128,0,128,1,255,7,6])
	m.tick(ordered)
	check(m.state.hunger_penalties.strength == 1 and m.state.thirst_penalties.intelligence == 1 and ordered.cursor == 7, "Draw order")
	check(m.state.fatigue_raw == 65280 and m.state.fatigue_penalties.speed == 255, "Both caps")
	var w = traveler(97)
	for seed_value in range(1000):
		var stream = Stream.new(seed_value)
		if stream.next_metabolism_byte() < 128: continue
		if (stream.next_metabolism_byte() & 7) == 6:
			w.gameplay_random = Stream.new(seed_value)
			break
	w.metabolism.state.tick_remaining_game_microseconds = 3750000
	check(is_equal_approx(w.advance_movement_clock(0.5).walking_units,2.5) and w.metabolism.penalty("speed") == 1, "Speed changes mid-stride")

func lodging():
	var bed := Inn.quote(0,1,2)
	var w = traveler(44.5)
	w.character.strength_penalty = 1
	w.set_secondary_stat("thirst",20)
	w.metabolism.state.hunger_penalties.strength = 3
	w.metabolism.state.thirst_penalties.strength = 4
	w.metabolism.state.fatigue_penalties.strength = 2
	check(w.stat_snapshot("strength").penalty == 10, "Independent pre-stay penalties")
	var result: Dictionary = w.book_stay(bed)
	check(result.ok and w.secondary_stat_snapshot("fatigue").value == 36.5 and w.stat_snapshot("strength").penalty == 8, "Only fatigue clears")
	check(w.save_game(SAVE) == OK and w.load_game(SAVE) and w.secondary_stat_snapshot("fatigue").value == 36.5 and w.stat_snapshot("strength").penalty == 8, "No replay on wake")
	w = traveler(98)
	w.metabolism.state.fatigue_penalties.strength = 2
	w.metabolism.set_hot(true)
	w.metabolism.set_burdened(true)
	var stream = Stream.new(0)
	stream.next_metabolism_byte()
	stream.next_metabolism_byte()
	check(w.book_stay(Inn.quote(0,1,1)).ok and w.secondary_stat_snapshot("fatigue").value == 97, "Ordinary sleep")
	check(w.book_stay(Inn.quote(0,1,1)).ok and w.secondary_stat_snapshot("fatigue").value == 90, "Restful sleep")
	check(w.gameplay_random.snapshot() == stream.snapshot() and w.metabolism.penalty("strength") == 2, "No severe draws asleep, intermediate retains penalties")
	w = traveler(44)
	w.metabolism.state.fatigue_penalties.strength = 2
	w.game_clock.game_microseconds = Clock.MAX_GAME_MICROSECONDS - 2*Inn.HOUR_US
	w._bind_effect_clock()
	var runtime = w.journey_effects.runtime
	check(runtime.queue_events(w.JourneyEffects.OWNER,4,Clock.MAX_GAME_MICROSECONDS-1).ok, "Late interrupt")
	var before: Dictionary = w.save_snapshot()
	check(not w.book_stay(bed).ok and before == w.save_snapshot(), "Rollback after one recovery")

func write_save(data: Dictionary):
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify(data,"",true,true))
	file.close()

func migration():
	var w = traveler(0)
	w.metabolism.state.tick_remaining_game_microseconds = 1234
	var loaded = World.new()
	for version in range(3,11):
		for pair in [[null,0],[0.1,25],[40.5,10368],[255.5,65280],[1000000,65280]]:
			var data: Dictionary = w.save_snapshot()
			data.version = version
			if version == 10:
				data.metabolism.version = 1
				data.metabolism.erase("fatigue_raw")
				data.metabolism.erase("fatigue_penalties")
				data.metabolism.rate_context.erase("burdened")
			else:
				data.erase("metabolism")
				data.erase("metabolism_legacy")
			if version < 9: data.erase("city_geometry_revision")
			if version < 8: data.erase("gameplay_random")
			if version < 7: data.erase("effects")
			if version < 5: data.erase("clock")
			if pair[0] != null:
				data.character.fatigue = pair[0]
				data.character.fatigue_rate = 123.25
			write_save(data)
			check(loaded.load_game(SAVE) and loaded.metabolism.state.fatigue_raw == pair[1], "Migrate v%d" % version)
			check(loaded.metabolism.state.tick_remaining_game_microseconds == (1234 if version == 10 else Model.INTERVAL_US), "Keep phase")
			check(loaded.save_game(SAVE) == OK and loaded.load_game(SAVE) and loaded.save_snapshot().version == 11, "Upgrade reload")
			var fields: Dictionary = loaded.metabolism.legacy.character_fields
			check(fields.get("fatigue") == pair[0] and fields.get("fatigue_rate") == (null if pair[0] == null else 123.25) and not loaded.character.has("fatigue"), "Inactive legacy values")
	for field in ["raw","target","penalty","context","shadow","downgrade","normal"]:
		var data: Dictionary = w.save_snapshot()
		match field:
			"raw": data.metabolism.fatigue_raw = 65281
			"target": data.metabolism.fatigue_penalties.erase("speed")
			"penalty": data.metabolism.fatigue_penalties.speed = 256
			"context": data.metabolism.rate_context.burdened = 1
			"shadow": data.character.fatigue = 0
			"downgrade": data.version = 10
			"normal": data.metabolism.fatigue_penalties.skill = 1
		write_save(data)
		var before: Dictionary = loaded.save_snapshot()
		check(not loaded.load_game(SAVE) and loaded.save_snapshot() == before, "Atomic rejection " + field)

func continuation():
	var w = traveler(96.5)
	w.position = Vector2i(49,3)
	w.facing = 1
	w.wait_minutes(5)
	for chapter in ["city","dungeon"]:
		check(w.chapter == chapter and w.save_game(SAVE) == OK, "Save in " + chapter)
		var split = World.new()
		check(split.load_game(SAVE), "Reload in " + chapter)
		w.advance_game_microseconds(Inn.HOUR_US)
		for part in [1,Model.INTERVAL_US-1,0,3*Model.INTERVAL_US]:
			split.advance_game_microseconds(part)
		check(w.JourneyEffects.same_saved_value(w.save_snapshot(),split.save_snapshot()), "Partition and RNG in " + chapter)
		w.interact()
	check(w.chapter == "city" and w.secondary_stat_snapshot("fatigue").value == 101, "Shared phase across both crossings")

func _initialize():
	boundaries()
	penalties()
	lodging()
	migration()
	continuation()
	print("S116 ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
