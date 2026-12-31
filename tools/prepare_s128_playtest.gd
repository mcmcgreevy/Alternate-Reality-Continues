extends SceneTree

const World = preload("res://scripts/original_world.gd")
const APPROACHES := [Vector3i(16,1,2), Vector3i(5,7,1), Vector3i(5,8,1), Vector3i(16,13,0)]
const MESSAGE := "The Arena is not accessible yet."

func _initialize():
	if not OS.get_user_data_dir().replace("\\", "/").contains("/tools/appdata-s128-playtest/"):
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or args[0] not in ["1", "2", "3", "4"]:
		quit(1)
		return
	var approach: Vector3i = APPROACHES[int(args[0]) - 1]
	var world = World.new()
	world.position = Vector2i(approach.x, approach.y)
	world.facing = approach.z
	world.character.name = "Arena traveler"
	var test = World.new()
	if world.save_game() != OK or not test.load_game() or test.position != world.position or test.facing != world.facing:
		quit(1)
		return
	var before := JSON.stringify(test.save_snapshot())
	test.interact()
	if test.journal != MESSAGE or JSON.stringify(test.save_snapshot()) != before:
		quit(1)
		return
	test.journal = ""
	if test.step() or test.journal != MESSAGE or JSON.stringify(test.save_snapshot()) != before:
		quit(1)
		return
	test.facing = (approach.z + 2) % 4
	test.journal = ""
	if test.begin_travel(World.DIRECTIONS[approach.z]) or test.journal != MESSAGE:
		quit(1)
		return
	print("Verified ", approach, ". Press L to load.")
	quit()
