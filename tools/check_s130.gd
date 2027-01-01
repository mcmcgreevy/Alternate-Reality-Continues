extends SceneTree
## Compare lateral entries with the City-facing approach from independent saves.
const World = preload("res://scripts/original_world.gd")
const START := Vector2i(35,36)
const GATES := {Vector2i(35,0): 2, Vector2i(0,36): 1, Vector2i(35,63): 0}

func restored(world, old_geometry := false):
	# Prevent simultaneous test processes from replacing another run's fixture.
	var path := "user://s130-%d.json" % OS.get_process_id()
	var loaded = World.new()
	if old_geometry:
		var fixture: Dictionary = world.save_snapshot()
		fixture.city_geometry_revision = 4
		if world.save_store.write(path, JSON.stringify(fixture, "", true, true)) != OK:
			return null
	elif world.save_game(path) != OK:
		return null
	if not loaded.load_game(path) or loaded.chapter != "city":
		return null
	if loaded.position != world.position or loaded.facing != world.facing:
		return null
	if loaded.doors != world.doors or loaded.flags != world.flags or loaded.game_clock.snapshot() != world.game_clock.snapshot():
		return null
	return loaded

func open_face(world) -> bool:
	var initial := JSON.stringify(world.save_snapshot())
	if world.edge(world.position,world.facing) != 3 or world.step() or JSON.stringify(world.save_snapshot()) != initial:
		return false
	var position: Vector2i = world.position
	var heading: int = world.facing
	var clock: Dictionary = world.game_clock.snapshot()
	world.interact()
	return world.position == position and world.facing == heading and world.game_clock.snapshot() == clock and world.door_open(position,heading)

func exercise(gate: Vector2i, exit_heading: int, side: int) -> bool:
	var approach := (exit_heading + 2 + side) % 4
	var origin: Vector2i = gate - World.DIRECTIONS[approach]
	var world = World.new()
	world.position = START
	var path = world.find_route(origin)
	print(origin, " heading ", approach, " steps ", path.size(), " uses gate ", path.has(gate))
	if path.is_empty() or path.has(gate):
		return false
	for cell in path:
		world.facing = World.DIRECTIONS.find(cell - world.position)
		if world.examinable_boundary(world.position, world.facing):
			world.interact()
		if not world.step() or world.position != cell:
			return false
	world.facing = approach
	world = restored(world)
	if world == null or world.position != origin:
		return false
	if side == 0:
		if not open_face(world):
			return false
	else:
		var initial := JSON.stringify(world.save_snapshot())
		world.interact()
		if world.edge(origin,approach) != 0 or JSON.stringify(world.save_snapshot()) != initial:
			return false
		print("lateral examine ",world.journal)
	var ready = restored(world)
	if ready == null or not ready.step() or ready.position != gate or ready.facing != approach or ready.chapter != "city":
		return false
	var arrived = restored(ready)
	if arrived == null:
		return false
	if side != 0:
		arrived.facing = (approach + 2) % 4
		var before_reverse := JSON.stringify(arrived.save_snapshot())
		arrived.interact()
		if arrived.edge(gate, arrived.facing) != 13 or arrived.step() or JSON.stringify(arrived.save_snapshot()) != before_reverse:
			return false
	# A gate-side door has its own saved key even after opening the street side.
	arrived.facing = exit_heading
	if not open_face(arrived):
		return false
	var opened = restored(arrived)
	if opened == null or not opened.step() or opened.position != gate + World.DIRECTIONS[exit_heading] or opened.facing != exit_heading:
		return false
	opened.facing = (exit_heading + 2) % 4
	if opened.door_open(opened.position,opened.facing) != (side == 0):
		return false
	return restored(opened) != null

func _initialize():
	if not OS.get_user_data_dir().replace("\\", "/").contains("/tools/appdata-s130-research/"):
		quit(1)
		return
	for gate in GATES:
		for side in [-1,0,1]:
			if not exercise(gate,GATES[gate],side):
				push_error(str([gate,side]))
				quit(1)
				return
		for heading in range(4):
			var fixture = World.new()
			fixture.position = gate
			fixture.facing = heading
			if restored(fixture) == null or restored(fixture,true) == null:
				push_error(str(["reload",gate,heading]))
				quit(1)
				return
			if heading == (GATES[gate] + 2) % 4:
				# Even an examined outer edge cannot lead outside the City map.
				var message := "The Wilderness is not accessible yet."
				var snapshot := JSON.stringify(fixture.save_snapshot())
				fixture.interact()
				if fixture.journal != message or JSON.stringify(fixture.save_snapshot()) != snapshot:
					quit(1)
					return
				fixture.journal = ""
				if fixture.step() or fixture.journal != message or JSON.stringify(fixture.save_snapshot()) != snapshot:
					quit(1)
					return
				fixture.journal = ""
				if fixture.begin_travel(World.DIRECTIONS[heading]) or fixture.journal != message or fixture.is_travelling():
					quit(1)
					return
	print("S130 routes, directional openings and reloads passed")
	quit()
