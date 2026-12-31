extends SceneTree
const World = preload("res://scripts/original_world.gd")

func _initialize():
	if not OS.get_user_data_dir().replace("\\", "/").contains("/tools/appdata-s127-playtest/"):
		quit(1)
		return
	var world = World.new()
	world.position = Vector2i(25, 8)
	world.facing = 3
	world.character.name = "Arena traveler"
	var loaded = World.new()
	if world.save_game(World.SAVE_PATH) != OK or not loaded.load_game(World.SAVE_PATH):
		quit(1)
		return
	if loaded.position != world.position or loaded.facing != world.facing:
		quit(1)
		return
	print("Arena checkpoint verified. Press L to load.")
	quit()
