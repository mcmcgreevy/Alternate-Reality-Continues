extends SceneTree
const World = preload("res://scripts/original_world.gd")
const Journey = preload("res://scripts/new_journey.gd")
const Creation = preload("res://scripts/character_creation.gd")

func _initialize() -> void:
	if not OS.get_user_data_dir().replace("\\", "/").contains("/tools/appdata-s141-playtest/"):
		push_error("Run Play-S141.cmd to isolate the checkpoint.")
		quit(1)
		return
	var draws: Array = []
	for index in range(21): draws.append(4)
	draws.append_array([20,20,20])
	var world = Journey.create("Green Boar guest", Creation.from_draws(draws)).world
	world.position = Vector2i(10,43)
	world.facing = 3
	world.minutes = 1410
	world.character.hp = 10
	world.character.max_hp = 30
	world.character.gold = 0
	world.character.silver = 2
	world.character.copper = 0
	# The first bed hour is ordinary and the second restful on the saved stream.
	world.gameplay_random = World.JourneyRandom.new(0)
	var error: Error = world.save_game()
	if error != OK: push_error("Checkpoint save failed")
	quit(0 if error == OK else 1)
