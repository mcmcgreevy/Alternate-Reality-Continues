extends SceneTree
const World = preload("res://scripts/original_world.gd")
const CHECKPOINTS := [[12,27,2], [12,28,0], [12,29,2], [12,30,0],
	[54,48,2], [54,49,0], [12,57,1], [13,57,3], [17,58,2], [17,59,0]]

func _initialize() -> void:
	if not OS.get_user_data_dir().replace("\\", "/").contains("/tools/appdata-s112-playtest/"):
		push_error("Use the isolated S112 launcher.")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_valid_int():
		quit(1)
		return
	var checkpoint := int(args[0])
	if checkpoint < 0 or checkpoint > 11:
		quit(1)
		return
	if checkpoint == 0:
		print("Existing isolated save retained. Choose Load Journey.")
		quit(0)
		return
	var location: Array = CHECKPOINTS[0 if checkpoint == 11 else checkpoint - 1]
	var world = World.new()
	world.position = Vector2i(location[0], location[1])
	world.facing = location[2]
	world.character.name = "Door checkpoint %d" % checkpoint
	var fixture: Dictionary = world.save_snapshot()
	if checkpoint == 11:
		fixture.city_geometry_revision = 2
		fixture.doors = {"city:12,27:2": false, "city:12,28:0": true}
	var error: Error = world.save_store.write(World.SAVE_PATH, JSON.stringify(fixture, "", true, true))
	print("Checkpoint %d prepared. Choose Load Journey." % checkpoint)
	quit(0 if error == OK else 1)
