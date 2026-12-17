extends SceneTree
## Run without arguments for regression checks, or select a walked checkpoint.
const World = preload("res://scripts/original_world.gd")
const Effects = preload("res://scripts/journey_effects.gd")
const START := Vector2i(35,36)
const APPROACHES := [[23,21,0], [24,21,0], [25,21,0], [32,6,2], [31,7,1], [31,8,1]]
const FOOTPRINTS := {
	69: [[25,13]], 70: [[26,16],[26,17]],
	73: [[21,16],[22,15],[22,16],[22,17],[23,16]],
	79: [[23,20],[24,20],[25,19],[25,20]], 86: [[32,7],[32,8]]
}
const TEST_SAVE := "user://duplicate-check.json"

func new_traveler():
	var draws: Array = []
	for index in range(21): draws.append(4)
	draws.append_array([20,20,20])
	var creation = preload("res://scripts/character_creation.gd").from_draws(draws)
	return preload("res://scripts/new_journey.gd").create("F05 traveler", creation).world

func walk_to(world, face: Array) -> bool:
	world.position = START
	var target := Vector2i(face[0], face[1])
	var route: Array = world.find_route(target)
	for next_cell in route:
		var direction: Vector2i = next_cell - world.position
		world.facing = World.DIRECTIONS.find(direction)
		if world.examinable_boundary(world.position, world.facing): world.interact()
		if not world.move(direction) or world.position != next_cell: return false
	world.facing = face[2]
	print(target, " steps ", route.size())
	return world.position == target and world.edge(target, world.facing) == 13

func verify_access() -> bool:
	var world = World.new()
	world.position = START
	var reachable := []
	for raw in FOOTPRINTS:
		for xy in FOOTPRINTS[raw]:
			var target := Vector2i(xy[0], xy[1])
			if world.cell(target).location != raw or not world.find_route(target).is_empty(): return false
			for facing in range(4):
				var approach: Vector2i = target - World.DIRECTIONS[facing]
				if not world.find_route(approach).is_empty():
					reachable.append([approach.x, approach.y, facing])
			# A legacy interior coordinate remains loadable without a service event.
			if raw in [79,86]:
				var old = new_traveler()
				old.position = target
				var before: Dictionary = old.save_snapshot()
				if old.save_game(TEST_SAVE) != OK or not old.load_game(TEST_SAVE): return false
				if not Effects.same_saved_value(before, old.save_snapshot()): return false
	if reachable.size() != APPROACHES.size(): return false
	for face in APPROACHES:
		var traveler = new_traveler()
		if face not in reachable or not walk_to(traveler, face): return false
		var before: Dictionary = traveler.save_snapshot()
		for attempt in range(2):
			traveler.interact()
			if traveler.journal != "No mechanism here is ready to use.": return false
			if traveler.move(World.DIRECTIONS[traveler.facing]) or traveler.journal != "Stone blocks your way.": return false
			if not Effects.same_saved_value(before, traveler.save_snapshot()): return false
			if traveler.save_game(TEST_SAVE) != OK or not traveler.load_game(TEST_SAVE): return false
			if not Effects.same_saved_value(before, traveler.save_snapshot()): return false
	return true

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		var passed := verify_access()
		print("Duplicate access checks passed" if passed else "Duplicate access check failed")
		quit(0 if passed else 1)
		return
	if not OS.get_user_data_dir().replace("\\", "/").contains("/tools/appdata-f05-duplicates/"):
		quit(1)
		return
	if args.size() != 1 or args[0] not in ["0","1","2","3","4","5","6"]:
		quit(1)
		return
	var checkpoint := int(args[0])
	if checkpoint == 0:
		quit(0)
		return
	var traveler = new_traveler()
	if not walk_to(traveler, APPROACHES[checkpoint-1]):
		quit(1)
		return
	traveler.character.name = "F05 check %d" % checkpoint
	quit(0 if traveler.save_game() == OK else 1)
