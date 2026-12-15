extends SceneTree
const World = preload("res://scripts/original_world.gd")
const NewJourney = preload("res://scripts/new_journey.gd")
const Creation = preload("res://scripts/character_creation.gd")

func _initialize() -> void:
	if not OS.get_user_data_dir().replace("\\", "/").contains("/tools/appdata-s115-playtest/"):
		push_error("Use the isolated S115 launcher.")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_valid_int() or int(args[0]) not in [0, 1, 2, 3]:
		quit(1)
		return
	var checkpoint := int(args[0])
	if checkpoint == 0:
		print("Isolated save retained. Choose Load Journey.")
		quit(0)
		return
	var draws: Array = []
	for index in range(21): draws.append(4)
	draws.append_array([20, 20, 20])
	var created: Dictionary = NewJourney.create("S115 checkpoint %d" % checkpoint, Creation.from_draws(draws))
	if not created.ok:
		push_error(str(created))
		quit(1)
		return
	var world = created.world
	world.gameplay_random = world.JourneyRandom.new(1701)
	if checkpoint == 1:
		world.position = World.TAVERN_POSITION
		world.set_secondary_stat("hunger", 32)
		world.set_secondary_stat("thirst", 31)
		world.metabolism.state.hunger_penalties.strength = 2
		world.metabolism.state.thirst_penalties.stamina = 2
	elif checkpoint == 2:
		world.set_secondary_stat("digestion", 130)
	else:
		world.position = Vector2i(49, 3)
		world.facing = 1
		world.activate_physical_speed()
	var data: Dictionary = world.save_snapshot()
	if checkpoint == 3:
		data.version = 9
		data.erase("metabolism")
		data.erase("metabolism_legacy")
		data.needs = {"hunger": 18, "thirst": 16, "old_extension": 42}
		data.character["digestion"] = 255.5
		data.character["hunger"] = 999.5
		data.character["custom_note"] = "S115 compatibility checkpoint"
	if world._validated_save(data).is_empty():
		push_error("Invalid playtest fixture")
		quit(1)
		return
	var error: Error = world.save_store.write(World.SAVE_PATH, JSON.stringify(data, "", true, true))
	print("S115 checkpoint %d prepared. Choose Load Journey." % checkpoint)
	quit(0 if error == OK else 1)
