extends SceneTree
const World = preload("res://scripts/original_world.gd")
const Geometry = preload("res://scripts/city_geometry.gd")
const SAVE_PATH := "user://s122-regression.json"
var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func approach(world, face_key: String) -> void:
	var parts := face_key.split(":")
	var coordinates := parts[1].split(",")
	world.chapter = parts[0]
	world.position = Vector2i(int(coordinates[0]), int(coordinates[1]))
	world.facing = int(parts[2])

func repeated(world) -> void:
	var before: Dictionary = world.save_snapshot()
	var revision_before: int = world.revision
	world.interact()
	check(world.journal == "The door is already open.", "Repeated opening reports current state")
	check(world.doors == before.doors, "Repeated interaction preserves persisted doors")
	check(world.revision == revision_before, "Repeated interaction does not invalidate geometry")
	check(world.game_clock.snapshot() == before.clock, "Repeated interaction costs no time")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for pair in Geometry.SHARED_DOOR_PAIRS:
		for first_face in pair:
			var world = World.new()
			approach(world, first_face)
			world.interact()
			check(world.journal == "The door opens.", "First opening feedback retained")
			for face in pair:
				approach(world, face)
				repeated(world)
			check(world.save_game(SAVE_PATH) == OK, "Open door saves")
			var restored = World.new()
			check(restored.load_game(SAVE_PATH), "Open door loads")
			for face in pair:
				approach(restored, face)
				repeated(restored)
	# Synthetic source faces isolate dispatch without changing production map data.
	for chapter in ["city", "dungeon"]:
		for boundary_code in [3, 4, 5, 6, 29]:
			var world = World.new()
			world.chapter = chapter
			world.position = Vector2i(10, 30)
			world.facing = 0
			world.maps = world.maps.duplicate(true)
			world.maps[chapter].cells["10,30"].edges[0] = boundary_code
			var allowed: bool = world.examinable_boundary(world.position, world.facing)
			world.interact()
			if boundary_code in [3, 4]:
				check(world.journal == "The door opens.", "Independent ordinary face opens")
				repeated(world)
			elif boundary_code in [5, 6]:
				world.interact()
				check(world.journal == "A concealed passage opens.", "Secret dispatch unchanged")
			else:
				check(not allowed and world.doors.is_empty(), "Unsupported service face stays closed")
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.start_at_title = false
	root.add_child(scene)
	scene.set_process(false)
	approach(scene.world, Geometry.SHARED_DOOR_PAIRS[8][0])
	for expected in ["The door opens.", "The door is already open."]:
		var event := InputEventKey.new()
		event.keycode = KEY_E
		event.pressed = true
		scene._unhandled_key_input(event)
		check(scene.world.journal == expected, "Production E routing supplies HUD journal")
	scene.free()
	print("S122 feedback: %d checks, %d failures" % [checks, failures])
	quit(failures)
