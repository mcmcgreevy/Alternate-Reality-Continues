extends SceneTree
## Exercise each side from a fresh world so a prior open key cannot mask asymmetry.
const World = preload("res://scripts/original_world.gd")
const START = Vector2i(35,36)
const FACES = [Vector3i(27,7,3), Vector3i(26,9,1), Vector3i(17,16,1), Vector3i(34,46,3)]

func restored(world):
	var path := "user://s131.json"
	var loaded = World.new()
	if world.save_game(path) != OK or not loaded.load_game(path):
		return null
	if loaded.position != world.position or loaded.facing != world.facing or loaded.chapter != "city":
		return null
	if loaded.doors != world.doors or loaded.flags != world.flags or loaded.game_clock.snapshot() != world.game_clock.snapshot():
		return null
	return loaded

func exercise(start: Vector2i, facing: int, code: int, reverse_code: int) -> bool:
	var world = World.new()
	world.position = start
	world.facing = facing
	var reverse := (facing + 2) % 4
	var target: Vector2i = start + World.DIRECTIONS[facing]
	if world.edge(start, facing) != code or world.edge(target, reverse) != reverse_code:
		return false
	world = restored(world)
	if world == null:
		return false
	var initial := JSON.stringify(world.save_snapshot())
	if world.step() or JSON.stringify(world.save_snapshot()) != initial:
		return false
	print(start, " direction ", facing, " before ", world.action_text())
	world.interact()
	if code == 13:
		return not world.step() and JSON.stringify(world.save_snapshot()) == initial and restored(world) != null
	if world.action_text() != "PASSAGE OPEN" or not world.door_open(start, facing):
		return false
	if world.position != start or world.facing != facing or world.door_open(target, reverse):
		return false
	var opened = restored(world)
	if opened == null or not opened.step() or opened.position != target or opened.facing != facing:
		return false
	var arrived = restored(opened)
	if arrived == null:
		return false
	arrived.facing = reverse
	if arrived.step():
		return false
	arrived.interact()
	var returned: bool = arrived.step()
	print("cross to ",target," reverse after examination ",returned)
	return returned == (reverse_code == 5) and arrived.position == (start if returned else target) and restored(arrived) != null

func _initialize():
	if not OS.get_user_data_dir().replace("\\", "/").contains("/tools/appdata-s131-research/"):
		quit(1)
		return
	for face in FACES:
		var start := Vector2i(face.x,face.y)
		var target: Vector2i = start + World.DIRECTIONS[face.z]
		var reverse_code := 5 if start == Vector2i(17,16) else 13
		for endpoint in [start,target]:
			var world = World.new()
			world.position = START
			var path = world.find_route(endpoint)
			print(endpoint, " route steps ",path.size())
			for cell in path:
				world.facing = World.DIRECTIONS.find(cell - world.position)
				if world.examinable_boundary(world.position,world.facing):
					world.interact()
				if not world.step() or world.position != cell:
					quit(1)
					return
		if not exercise(start,face.z,5,reverse_code) or not exercise(target,(face.z+2)%4,reverse_code,5):
			push_error(str(face))
			quit(1)
			return
	# Exercise a detached copy only. Never write the candidate wall to the map.
	var variant = World.new()
	variant.maps = variant.maps.duplicate(true)
	variant.position = START
	var destination := Vector2i(33,46)
	if variant.find_route(destination).size() != 12:
		quit(1)
		return
	variant.cell(Vector2i(34,46)).edges[3] = 13
	var detour = variant.find_route(destination)
	if detour.size() != 48:
		quit(1)
		return
	for cell in detour:
		variant.facing = World.DIRECTIONS.find(cell - variant.position)
		if variant.examinable_boundary(variant.position, variant.facing):
			variant.interact()
		if not variant.step() or variant.position != cell:
			quit(1)
			return
	print("S131 passed, detached detour walked in ", detour.size(), " steps")
	quit()
