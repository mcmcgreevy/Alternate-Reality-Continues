extends SceneTree
const World = preload("res://scripts/original_world.gd")

func restore(world, old_geometry := false):
	var path := "user://s127-check.json"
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
	if loaded.position != world.position or loaded.facing != world.facing or loaded.doors != world.doors or loaded.flags != world.flags or loaded.game_clock.snapshot() != world.game_clock.snapshot():
		return null
	return loaded

func _initialize():
	if not OS.get_user_data_dir().replace("\\", "/").contains("/tools/appdata-s127-research/"):
		quit(1)
		return
	var world = World.new()
	world.position = Vector2i(35, 36)
	var route = world.find_route(Vector2i(25, 8))
	if route.size() != 58:
		quit(1)
		return
	for next in route:
		world.facing = world.DIRECTIONS.find(next - world.position)
		if world.examinable_boundary(world.position, world.facing):
			world.interact()
		if not world.step() or world.position != next:
			quit(1)
			return
	for x in [25, 24]:
		for heading in range(4):
			world.position = Vector2i(x, 8)
			world.facing = heading
			var loaded = restore(world)
			if loaded == null or restore(world, true) == null:
				print("reload failed ", x, " ", heading)
				quit(1)
				return
			if heading != (3 if x == 25 else 1):
				continue
			for action in ["interact", "step"]:
				var test = restore(loaded)
				if test == null:
					quit(1)
					return
				test.call(action)
				if (test.journal == "The Arena is not accessible yet.") != (x == 25):
					push_error("Wrong Arena feedback for " + action)
					quit(1)
					return
				print(x, " ", action, " ", test.position, " ", test.facing, " ", test.journal)
				if test.position != loaded.position or test.facing != heading or test.doors != loaded.doors or test.flags != loaded.flags or test.game_clock.snapshot() != loaded.game_clock.snapshot() or restore(test) == null:
					quit(1)
					return
	world.position = Vector2i(25, 8)
	world.facing = 1
	world.journal = ""
	if world.begin_travel(Vector2i.LEFT) or world.journal != "The Arena is not accessible yet." or world.facing != 1:
		quit(1)
		return
	print("All headings and both boundary actions passed")
	quit()
