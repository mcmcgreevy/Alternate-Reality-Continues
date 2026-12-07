extends SceneTree
const World = preload("res://scripts/original_world.gd")
const CHECKPOINTS := [[5,18,1], [6,18,3], [4,23,1], [5,23,3]]

func _initialize() -> void:
	if not OS.get_user_data_dir().replace("\\", "/").contains("/tools/appdata-s121-playtest/"):
		push_error("Use the isolated S121 launcher.")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_valid_int():
		quit(1)
		return
	var checkpoint := int(args[0])
	if checkpoint < 0 or checkpoint > 5:
		quit(1)
		return
	if checkpoint == 0:
		print("Existing isolated save retained. Choose Load Journey.")
		quit(0)
		return
	var location: Array = CHECKPOINTS[0 if checkpoint == 5 else checkpoint - 1]
	var world = World.new()
	world.position = Vector2i(location[0], location[1])
	world.facing = location[2]
	world.character.name = "Door checkpoint %d" % checkpoint
	var fixture: Dictionary = world.save_snapshot()
	if checkpoint == 5:
		fixture.city_geometry_revision = 3
		fixture.doors = {"city:5,18:1": false, "city:6,18:3": true}
	var error: Error = world.save_store.write(World.SAVE_PATH, JSON.stringify(fixture, "", true, true))
	print("Checkpoint %d prepared. Choose Load Journey." % checkpoint)
	quit(0 if error == OK else 1)
