extends SceneTree
## Research fixtures never use the player's save directory.
const World = preload("res://scripts/original_world.gd")
const GATE = Vector2i(53,22)
const START = Vector2i(35,36)
const MESSAGE = "The Palace is not accessible yet."

func reload_checkpoint(world, old_geometry := false):
	var path := "user://s129.json"
	var loaded = World.new()
	if old_geometry:
		var fixture: Dictionary = world.save_snapshot()
		fixture.city_geometry_revision = 4
		if world.save_store.write(path, JSON.stringify(fixture, "", true, true)) != OK:
			return null
	elif world.save_game(path) != OK:
		return null
	if not loaded.load_game(path):
		return null
	# Character defaults and numeric JSON types normalize on first load.
	# Compare the stable journey fields, independently of that normalization.
	if loaded.position != world.position or loaded.facing != world.facing or loaded.chapter != world.chapter:
		return null
	if loaded.doors != world.doors or loaded.flags != world.flags or loaded.game_clock.snapshot() != world.game_clock.snapshot():
		return null
	if loaded.minutes != world.minutes or loaded.minute_fraction != world.minute_fraction:
		return null
	return loaded

func exercise(face: Vector3i, expected_code: int) -> bool:
	var world = World.new()
	world.position = START
	var target := Vector2i(face.x, face.y)
	var path = world.find_route(target)
	for cell in path:
		world.facing = World.DIRECTIONS.find(cell - world.position)
		if world.examinable_boundary(world.position, world.facing):
			world.interact()
		if not world.step() or world.position != cell:
			return false
	if path.is_empty():
		world.position = target
	if path.size() != {Vector2i(59,16):46, Vector2i(52,22):31}.get(target, 0):
		return false
	print(face, " route steps ", path.size(), " fixture ", path.is_empty())
	world.facing = face.z
	if world.position != target or world.edge(target, face.z) != expected_code:
		return false
	var loaded = reload_checkpoint(world)
	if loaded == null:
		return false
	var before := JSON.stringify(loaded.save_snapshot())
	if loaded.step() or before != JSON.stringify(loaded.save_snapshot()):
		return false
	print("closed attempt ", loaded.journal)
	var exterior := expected_code in [37, 38]
	if (loaded.journal == MESSAGE) != exterior:
		return false
	loaded.journal = ""
	loaded.interact()
	print("examine ", loaded.journal)
	if (loaded.journal == MESSAGE) != exterior:
		return false
	if exterior:
		if JSON.stringify(loaded.save_snapshot()) != before or reload_checkpoint(loaded) == null:
			return false
		loaded.facing = (face.z + 2) % 4
		loaded.journal = ""
		if loaded.begin_travel(World.DIRECTIONS[face.z]) or loaded.journal != MESSAGE:
			return false
		loaded.facing = face.z
	if expected_code != 3:
		return not loaded.step() and JSON.stringify(loaded.save_snapshot()) == before and reload_checkpoint(loaded) != null
	if not loaded.door_open(target, face.z) or loaded.position != target or loaded.facing != face.z:
		return false
	if loaded.game_clock.snapshot() != world.game_clock.snapshot():
		return false
	var opened = reload_checkpoint(loaded)
	if opened == null or not opened.step() or opened.position != target + World.DIRECTIONS[face.z]:
		return false
	print("crossed ", opened.position, " facing ", opened.facing, " ", opened.chapter)
	if opened.chapter != "city" or opened.facing != face.z or reload_checkpoint(opened) == null:
		return false
	opened.facing = (face.z + 2) % 4
	opened.interact()
	var returned: bool = opened.step()
	print("reverse after examination ", returned, " ", opened.position)
	var expected_position = GATE if face.z == 1 else Vector2i(52,22)
	return returned == (face.z == 1) and opened.position == expected_position and reload_checkpoint(opened) != null

func _initialize():
	if not OS.get_user_data_dir().replace("\\", "/").contains("/tools/appdata-s129-research/"):
		quit(1)
		return
	var cases := {Vector3i(59,16,2):37, Vector3i(52,22,1):38, Vector3i(53,22,1):3, Vector3i(53,22,3):3, Vector3i(59,17,0):13}
	for face in cases:
		if not exercise(face, cases[face]):
			push_error(str(face))
			quit(1)
			return
	var world = World.new()
	world.position = START
	for cell in [GATE, Vector2i(54,22), Vector2i(59,17), Vector2i(61,21)]:
		print("route to ", cell, " steps ", world.find_route(cell).size())
		if not world.find_route(cell).is_empty():
			quit(1)
			return
		for heading in range(4):
			var fixture = World.new()
			fixture.position = cell
			fixture.facing = heading
			if reload_checkpoint(fixture) == null or reload_checkpoint(fixture, true) == null:
				quit(1)
				return
	print("S129 passed")
	quit()
