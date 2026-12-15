extends SceneTree
const World = preload("res://scripts/original_world.gd")
const Geometry = preload("res://scripts/city_geometry.gd")
const PAIRS := [[12,27,2], [12,29,2], [54,48,2], [12,57,1], [17,58,2],
	[5,18,1], [4,23,1], [8,27,1]]
const PATH := "user://s112-regression.json"
var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func write_fixture(data: Dictionary) -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "", true, true))
	file.close()

func _initialize() -> void:
	for pair in PAIRS:
		var first := Vector2i(pair[0], pair[1])
		var direction: int = pair[2]
		var second: Vector2i = first + World.DIRECTIONS[direction]
		var reverse := posmod(direction + 2, 4)
		for from_reverse in [false, true]:
			var world = World.new()
			world.position = second if from_reverse else first
			world.facing = reverse if from_reverse else direction
			var start: Vector2i = world.position
			check(world.edge(first, direction) == 3 and world.edge(second, reverse) == 3, "Reviewed map faces unchanged")
			check(not world.step(), "New journey door starts closed")
			world.interact()
			check(world.door_open(first, direction) and world.door_open(second, reverse), "Both renderer-facing queries share opening")
			check(world.begin_travel(World.DIRECTIONS[world.facing]), "Opened door starts animated movement")
			world.advance_travel(0.01)
			check(world.is_travelling(), "Movement stays in progress")
			world.advance_travel(10.0)
			check(not world.is_travelling() and world.position != start, "Movement finishes through shared doorway")
			world.facing = posmod(world.facing + 2, 4)
			check(world.step() and world.position == start, "Immediate return needs no second opening")
			world.wait_minutes(60)
			check(world.door_open(first, direction), "Waiting does not close door")
			world.position = Vector2i(49,3)
			world.facing = 1
			world.interact()
			check(world.chapter == "dungeon", "Actual chapter entry")
			world.interact()
			check(world.chapter == "city" and world.door_open(first, direction), "Chapter round trip retains opening")
			check(world.save_game(PATH) == OK, "Current save succeeds")
			var restored = World.new()
			check(restored.load_game(PATH) and restored.door_open(second, reverse), "Current save restores shared opening")
		# Every supported legacy format preserves either legitimate old face.
		for version in range(3, 10):
			for revision in (range(1, Geometry.REVISION) if version == 9 else [0]):
				for states in [[false,false], [true,false], [false,true], [true,true]]:
					var source = World.new()
					var fixture: Dictionary = source.save_snapshot()
					fixture.version = version
					fixture.erase("metabolism")
					fixture.erase("metabolism_legacy")
					if version == 9: fixture.city_geometry_revision = revision
					else: fixture.erase("city_geometry_revision")
					if version < 8: fixture.erase("gameplay_random")
					if version < 7: fixture.erase("effects")
					if version < 5: fixture.erase("clock")
					var first_key: String = source.door_key(first, direction)
					var second_key: String = source.door_key(second, reverse)
					fixture.doors = {first_key: states[0], second_key: states[1], "city:6,7:1": true, "city:7,7:3": false, "dungeon:12,27:2": true}
					write_fixture(fixture)
					var restored = World.new()
					check(restored.load_game(PATH), "Legacy fixture loads")
					check(restored.door_open(first, direction) == (states[0] or states[1]) and restored.door_open(second, reverse) == (states[0] or states[1]), "Legacy OR preserves either prior opening")
					check(not restored.doors.has(second_key), "Reverse duplicate retired")
					check(restored.doors.get("city:6,7:1") == true and restored.doors.get("city:7,7:3") == false and restored.doors.get("dungeon:12,27:2") == true, "Excluded directional and other-chapter keys preserved")
					check(restored.save_game(PATH) == OK and restored.load_game(PATH) and restored.save_snapshot().city_geometry_revision == Geometry.REVISION, "Migration resaves stably at the current revision")
	print("S112/S121/S126 street doors: %d checks, %d failures" % [checks, failures])
	quit(failures)
