extends SceneTree
## Run only through the isolated S07 launcher. Never replace an existing test save.
const World = preload("res://scripts/original_world.gd")

func _initialize() -> void:
	if not OS.get_environment("APPDATA").replace("\\", "/").ends_with("/tools/appdata-s07-playtest"):
		push_error("Use tools/start_s07_playtest.ps1 to isolate this fixture.")
		quit(1)
		return
	var world = World.new()
	if not world.save_store.readable_path(World.SAVE_PATH).is_empty() and FileAccess.file_exists(world.save_store.readable_path(World.SAVE_PATH)):
		print("Existing isolated playtest save retained.")
		quit(0)
		return
	world.character.name = "Before the gate"
	world.character.strength = 17.75
	world.provisions = {"food": 7, "water": 5}
	world.needs = {"hunger": 4, "thirst": 6}
	world.gameplay_random.next_facing()
	world.activate_physical_speed()
	world.wait_minutes(3)
	var result: int = world.save_game()
	print("Isolated existing-journey fixture prepared: Before the gate, food 7, water 5.")
	quit(0 if result == OK else 1)
