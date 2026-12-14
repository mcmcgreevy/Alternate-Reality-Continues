extends SceneTree
const World = preload("res://scripts/original_world.gd")
var scene: Node
var checks := 0
var failures := 0

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(description)

func key(code: int, echo := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	event.echo = echo
	scene._unhandled_key_input(event)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	scene.start_at_title = false
	scene.journey_path = "user://s115-scene.json"
	scene.controls_path = "user://s115-controls.cfg"
	root.add_child(scene)
	scene.set_process(false)
	scene.application_focused = true
	scene.world.provisions = {"food": 5, "water": 5}
	scene.world.set_secondary_stat("hunger", 32)
	scene.world.set_secondary_stat("thirst", 31)
	var before: int = scene.world.game_time_boundary()
	key(KEY_F); key(KEY_J)
	check(scene.world.needs.hunger == 16 and scene.world.needs.thirst == 16, "Eat/Drink keyboard relief in tavern")
	check(scene.world.provisions == {"food": 4, "water": 4} and scene.world.game_time_boundary() == before, "One provision each and no extra time")
	key(KEY_F, true)
	check(scene.world.provisions.food == 4, "Autorepeat cannot consume")
	scene.show_order = true; key(KEY_F); scene.show_order = false
	scene.show_brief = true; key(KEY_F); scene.show_brief = false
	scene.show_map = true; key(KEY_J); scene.show_map = false
	scene.order_id = "chili"; key(KEY_F); scene.order_id = ""
	scene.show_chapters = true; key(KEY_F); scene.show_chapters = false
	scene.application_focused = false; key(KEY_J); scene.application_focused = true
	check(scene.world.provisions == {"food": 4, "water": 4}, "Modal, paused and unfocused screens block provision use")
	scene.world.chapter = "dungeon"
	scene.world.position = Vector2i(49, 3)
	scene.world.set_secondary_stat("digestion", 100)
	key(KEY_F)
	check(scene.world.metabolism.state.digestion == 128 and scene.world.needs_text().ends_with("Bloated"), "Satisfied use in Dungeon can bloat")
	check(scene.world.walking_speed() == 4 and not scene.world.primary_stats_text().contains("SPD"), "Movement penalty without revealing Speed")
	key(KEY_F5)
	scene.world.metabolism.state.tick_remaining_game_microseconds = 1
	scene.world.advance_game_microseconds(1)
	check(scene.world.walking_speed() == 6 and scene.world.metabolism.state.bloating_speed_penalty == 0, "Digestion recovers movement")
	key(KEY_F9)
	check(scene.world.metabolism.state.digestion == 128 and scene.world.provisions.food == 3, "Keyboard reload restores digestion and inventory")
	scene.world.travel_direction = Vector2i.UP
	key(KEY_J)
	check(scene.world.provisions.water == 4, "Cannot consume during an active stride")
	scene.world.travel_direction = Vector2i.ZERO
	scene.world.provisions.water = 0
	key(KEY_J)
	check(scene.world.journal.contains("no Water Flasks"), "Empty inventory feedback")
	scene.world.set_secondary_stat("digestion", 0)
	for hunger in [0, 17, 49, 97]:
		for thirst in [0, 17, 33, 57]:
			scene.world.set_secondary_stat("hunger", hunger)
			scene.world.set_secondary_stat("thirst", thirst)
			var label: String = scene.world.needs_text().replace(" / Bloated", "")
			check(scene.font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x <= 204, "Every need-stage label fits")
	for label in ["[F] Eat: 99 Food Packets", "[J] Drink: 99 Water Flasks"]:
		check(scene.font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x <= 204, "Provision label fits")
	if "--capture" in OS.get_cmdline_user_args():
		for chapter in ["city", "dungeon"]:
			scene.world.chapter = chapter
			scene.world.position = World.TAVERN_POSITION if chapter == "city" else Vector2i(49, 3)
			scene.world.provisions = {"food": 3, "water": 3}
			scene.world.set_secondary_stat("hunger", 17)
			scene.world.set_secondary_stat("thirst", 33)
			scene.world.set_secondary_stat("digestion", 130)
			scene.world.journal = "You eat a Food Packet. " + scene.world.needs_text()
			scene.first_person.sync(scene.world)
			scene.queue_redraw()
			await process_frame
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://tools/reference/s115-" + chapter + ".png")
	scene.music.stop()
	scene.music.stream = null
	scene.queue_free()
	await process_frame
	await process_frame
	print("S115 input/UI: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
