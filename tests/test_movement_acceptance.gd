extends SceneTree
const World = preload("res://scripts/original_world.gd")
var scene: Node
var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func key(code: int, pressed := true) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = pressed
	scene._unhandled_key_input(event)

func reset_corridor() -> void:
	scene.world = World.new()
	scene.cancel_held_movement()
	scene.application_focused = true
	scene.show_chapters = false
	scene.show_map = false
	scene.show_order = false
	scene.show_brief = false
	scene.order_id = ""
	scene.hold_movement = true
	scene.world.chapter = "dungeon"
	for cell_key in scene.world.maps.dungeon.cells:
		var xy = cell_key.split(",")
		var start := Vector2i(int(xy[0]), int(xy[1]))
		for direction_index in range(4):
			var direction: Vector2i = scene.world.DIRECTIONS[direction_index]
			var valid := true
			for step in range(6):
				var cell: Vector2i = start + direction * step
				if not scene.world.has_cell(cell) or scene.world.edge(cell, direction_index) not in [0,1,2,7] or scene.world.dungeon_links.has("%d,%d" % [cell.x,cell.y]) or cell == Vector2i(49,3):
					valid = false
			if valid:
				scene.world.position = start
				scene.world.facing = direction_index
				return
	check(false, "Find original six-cell corridor")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	scene.start_at_title = false  # Existing-journey fixture; creation has its own suite.
	scene.controls_path = "user://s06-controls.cfg"
	root.add_child(scene)
	scene.set_process(false)
	for fps in [30,60,144]:
		reset_corridor()
		var start: Vector2i = scene.world.position
		var direction: Vector2i = scene.world.DIRECTIONS[scene.world.facing]
		var time_start: int = scene.world.game_time_boundary()
		key(KEY_W)
		key(KEY_W, false)
		for frame in range(fps / 2): scene._process(1.0 / fps)
		check(scene.world.travel_position().is_equal_approx(Vector2(start) + Vector2(direction) * 0.5), "Half-tile position at %d FPS" % fps)
		check(scene.first_person.camera.position.is_equal_approx(Vector3(scene.world.travel_position().x * scene.first_person.CELL, scene.first_person.EYE, scene.world.travel_position().y * scene.first_person.CELL)), "Camera follows fractional tile at %d FPS" % fps)
		for frame in range(fps / 2 + 1): scene._process(1.0 / fps)
		check(scene.world.position == start + direction and not scene.world.is_travelling(), "Released tap completes one tile within one frame at %d FPS" % fps)
		check(absi(scene.world.game_time_boundary() - time_start - int(round((1.0 + 1.0 / fps) * 15000000))) <= 1, "Continuous clock charged once at %d FPS" % fps)
		# Cross a walking-rate threshold so the expiry affects distance visibly.
		reset_corridor()
		scene.world.character.speed = 12.75
		scene.world.activate_physical_speed()
		scene.world.advance_game_microseconds(1800000000 - 3750000)
		check(scene.world.walking_speed() == 6, "Fractional base plus bonus starts at rate 6")
		key(KEY_W)
		key(KEY_W, false)
		for frame in range(fps / 2): scene._process(1.0 / fps)
		check(is_equal_approx(scene.world.travel_progress, 5.0 / 12.0), "Expiry integrates old/new walking rates at %d FPS" % fps)
		check(scene.world.walking_speed() == 4 and scene.world.character.speed_bonus == 0, "Expiry removes bonus once at %d FPS" % fps)
	reset_corridor()
	scene.world.character.speed = 12.75
	scene.world.activate_physical_speed()
	scene.world.advance_game_microseconds(1800000000 - 3750000)
	key(KEY_W)
	key(KEY_W, false)
	scene._process(0.5)
	check(is_equal_approx(scene.world.travel_progress, 5.0 / 12.0), "Delayed frame spanning expiry matches regular frames")
	reset_corridor()
	scene.world.character.speed = 0
	scene.world.activate_physical_speed()
	scene.world.advance_game_microseconds(1800000000 - 52500000)
	var zero_rate_start: Vector2i = scene.world.position
	var zero_rate_direction: Vector2i = scene.world.DIRECTIONS[scene.world.facing]
	key(KEY_W)
	scene._process(4.0)
	check(scene.world.position == zero_rate_start + zero_rate_direction, "Stride completed before zero-Speed expiry is retained")
	check(scene.world.walking_speed() == 0 and not scene.world.is_travelling() and scene.held_key == 0, "Zero final rate cannot start a subsequent stride")
	reset_corridor()
	scene.world.character.speed = 0
	scene.world.activate_physical_speed()
	scene.world.advance_game_microseconds(1800000000 - 22500000)
	key(KEY_W)
	key(KEY_W, false)
	scene._process(2.0)
	check(is_equal_approx(scene.world.travel_progress, 0.5), "Expiry to zero freezes an unfinished stride at actual distance")
	scene._process(2.0)
	check(is_equal_approx(scene.world.travel_progress, 0.5), "Zero Speed adds no further travel")
	reset_corridor()
	var start: Vector2i = scene.world.position
	var direction: Vector2i = scene.world.DIRECTIONS[scene.world.facing]
	var time_start: int = scene.world.game_time_boundary()
	key(KEY_W)
	scene._process(10.0)
	check(scene.world.position == start + direction and is_zero_approx(scene.world.travel_progress), "Delayed frame commits at most one cell and drops excess travel")
	check(scene.world.game_time_boundary() == time_start + 150000000, "Delayed frame retains all simulation time")
	key(KEY_W, false)
	scene._process(1.0)
	check(scene.held_key == 0 and not scene.world.is_travelling(), "Release completes current stride without queued extra movement")
	reset_corridor()
	start = scene.world.position
	check(scene.world.save_game() == OK, "Centered fixture saves")
	key(KEY_W)
	scene._process(0.25)
	var progress: float = scene.world.travel_progress
	var facing: int = scene.world.facing
	key(KEY_D)
	key(KEY_E)
	key(KEY_F9)
	check(scene.world.facing == facing and scene.world.travel_progress == progress, "Turn/interact/load do not act mid-stride")
	key(KEY_C)
	time_start = scene.world.game_time_boundary()
	scene._process(5)
	check(scene.world.travel_progress == progress and scene.world.game_time_boundary() == time_start, "Overview pauses travel and time")
	key(KEY_C)
	scene._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	scene._process(5)
	check(scene.world.travel_progress == progress and scene.world.game_time_boundary() == time_start, "Focus pause has no backlog")
	scene._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	scene._process(0.75)
	key(KEY_F9)
	check(scene.world.position == start and scene.held_key == 0 and not scene.world.is_travelling(), "Restore clears transient movement and held input")
	scene._process(2)
	check(scene.world.position == start and not scene.world.is_travelling(), "Restore does not replay held input later")
	for row in [[0.0,0,0,0],[6.99,0,0,2],[7.0,0,0,4],[12.99,0,0,4],[13.0,0,0,6],[13.0,5,0,6],[19.0,0,0,8],[25.0,0,12,6],[999.0,0,0,36]]:
		scene.world.character.speed = row[0]
		scene.world.character.speed_bonus = row[1]
		scene.world.character.speed_penalty = row[2]
		check(scene.world.walking_speed() == row[3], "Walking threshold and cap: " + str(row))
	scene.music.stop()
	scene.music.stream = null
	scene.queue_free()
	await process_frame
	await process_frame
	print("S06 movement acceptance: %d checks, %d failures" % [checks,failures])
	quit(failures)
