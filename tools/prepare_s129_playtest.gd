extends SceneTree
const World = preload("res://scripts/original_world.gd")

func _initialize():
	var args := OS.get_cmdline_user_args()
	if not OS.get_user_data_dir().replace("\\", "/").contains("/tools/appdata-s129-playtest/"):
		quit(1)
		return
	if args.size() != 1 or args[0] not in ["1", "2"]:
		quit(1)
		return
	var world = World.new()
	world.position = Vector2i(59,16) if args[0] == "1" else Vector2i(52,22)
	world.facing = 2 if args[0] == "1" else 1
	var loaded = World.new()
	if world.save_game() != OK or not loaded.load_game() or loaded.position != world.position or loaded.facing != world.facing:
		quit(1)
		return
	loaded.interact()
	print(loaded.position, " ", loaded.journal)
	quit(0 if loaded.journal == "The Palace is not accessible yet." else 1)
