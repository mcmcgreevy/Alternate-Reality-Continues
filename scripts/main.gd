extends Node2D
## Current-game input controller and immediate-mode HUD. World owns simulation state;
## OriginalView renders it, and TavernMusic owns the independent audio clock.
const World = preload("res://scripts/original_world.gd")
const Inn = preload("res://scripts/inn_lodging.gd")
var inn_open := false
var room_tier := 1
var stay_hours := 2
var pending_stay: Dictionary = {}
var inn_message := ""
const Music = preload("res://scripts/tavern_music.gd")
const WeatherEffects = preload("res://scripts/weather_effects.gd")
const FirstPerson = preload("res://scripts/original_view.gd")
const Creation = preload("res://scripts/character_creation.gd")
const NewJourney = preload("res://scripts/new_journey.gd")
@export var start_at_title := true
var journey_path := World.SAVE_PATH
var has_journey := false
var creation_stage := ""
var creation_name := ""
var creation_error := ""
var creation_draft: RefCounted
var creation_preview: RefCounted
const INK := Color("d9e0d9")
const DIM := Color("8b9b9b")
const AMBER := Color("e5b569")
const TEAL := Color("73c6bb")
const MOVE_KEYS = [KEY_W, KEY_S, KEY_A, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_Q, KEY_R]
const TURN_KEYS = [KEY_A, KEY_D, KEY_LEFT, KEY_RIGHT]
# Repeat intervals are real seconds, not simulation minutes.
const HOLD_DELAY := 0.35
const TURN_INTERVAL := 0.30
var hold_movement := true
var controls_path := "user://controls.cfg"
var rain_time := 0.0
var application_focused := true
var held_key: int = 0
var repeat_remaining := 0.0
var world = World.new()
var music = Music.new()
var weather_effects = WeatherEffects.new()
var font: Font = ThemeDB.fallback_font
var chapters: Dictionary
var show_chapters := false
var show_map := false
var guide_on := true
var show_brief := false
var show_order := false
var order_id := ""
var order_hour := -1
var guide_path: Array[Vector2i] = []
var guide_at := Vector2i(-999, -999)
var guide_chapter := ""
var guide_return := false
var tour_index := 3
var cached_tour_index := -1
const TOUR_POINTS = [Vector2i(0,0), Vector2i(1,32), Vector2i(36,32), Vector2i(49,3)]
const TOUR_NAMES = ["northwest", "southwest", "southeast", "City entrance"]
var tavern_art: Texture2D
var viewport := SubViewport.new()
var first_person = FirstPerson.new()

## Attach one world view and music player; world owns all journey state.
func _ready() -> void:
	var controls := ConfigFile.new()
	if controls.load(controls_path) == OK:
		hold_movement = bool(controls.get_value("movement", "hold", true))
	chapters = JSON.parse_string(FileAccess.get_file_as_string("res://data/chapters.json"))
	add_child(weather_effects)
	add_child(music)
	music.set_tavern(true)
	tavern_art = preload("res://assets/art/tavern-grimthorn-v2.png")
	viewport.size = Vector2i(1024, 576)
	viewport.msaa_3d = Viewport.MSAA_2X
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	viewport.add_child(first_person)
	first_person.sync(world)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	has_journey = not start_at_title
	if start_at_title:
		open_creation_menu()

## Simulation time runs while active; chapter overview and focus loss pause it.
func _process(delta: float) -> void:
	if not creation_stage.is_empty():
		if application_focused and creation_stage == "portal":
			creation_draft.advance(delta)
		queue_redraw()
		return
	rain_time = fmod(rain_time + delta, 60.0)
	if application_focused and not show_chapters and not inn_open:
		var elapsed: Dictionary = world.advance_movement_clock(delta)
		if elapsed.ok:
			advance_held_movement(delta, elapsed.walking_units)
	weather_effects.advance(world, delta, music.muted)
	first_person.sync(world)
	update_guide()
	queue_redraw()

func cancel_held_movement() -> void:
	held_key = 0
	repeat_remaining = 0.0

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN:
		application_focused = true
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		application_focused = false
		cancel_held_movement()

func _input(event: InputEvent) -> void:
	# Releases must reach us even when a UI control consumes keyboard input.
	if event is InputEventKey and not event.pressed and event.keycode == held_key:
		cancel_held_movement()

## The map is a live navigation aid, not a blocking menu. Tavern and modal screens block travel.
func movement_allowed() -> bool:
	return creation_stage.is_empty() and not inn_open and not (world.in_tavern() or show_chapters or show_brief or show_order or not order_id.is_empty())

## Translation begins a Speed-driven stride; turns remain discrete quarter turns.
func perform_movement(key_code: int) -> bool:
	if world.is_travelling():
		return false
	if key_code in TURN_KEYS:
		world.turn(-1 if key_code in [KEY_A, KEY_LEFT] else 1)
		return true
	var direction: Vector2i = world.DIRECTIONS[world.facing]
	if key_code in [KEY_S, KEY_DOWN]:
		direction = -direction
	elif key_code in [KEY_Q, KEY_R]:
		direction = world.DIRECTIONS[posmod(world.facing + (1 if key_code == KEY_R else -1), 4)]
	return world.begin_travel(direction)

## A tap completes one stride. Release cancels subsequent strides, not the current
## one. Discard excess travel delta after arrival so a stalled frame cannot skip cells.
func advance_held_movement(delta: float, walking_units: float = -1.0) -> void:
	var revision_before: int = world.revision
	if world.is_travelling():
		if not world.advance_travel(delta, walking_units):
			return
		music.set_tavern(world.in_tavern())
		if world.revision != revision_before or world.position == Vector2i(49, 3):
			cancel_held_movement()
	if held_key == 0:
		return
	if not hold_movement or not movement_allowed():
		cancel_held_movement()
		return
	if held_key in TURN_KEYS:
		repeat_remaining -= delta
		if repeat_remaining > 0:
			return
	if not perform_movement(held_key):
		cancel_held_movement()
		return
	repeat_remaining = TURN_INTERVAL

## Handle releases and control preferences before routing gameplay input.
## Any fresh key cancels the previous hold; releasing a different key cannot cancel the new one.
func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed():
		if event.keycode == held_key:
			cancel_held_movement()
		return
	if event.is_echo():
		return
	cancel_held_movement()
	if not creation_stage.is_empty():
		handle_creation_key(event)
		queue_redraw()
		return
	if inn_open:
		handle_inn_key(event.keycode)
		queue_redraw()
		return
	if event.keycode == KEY_F2:
		if not world.is_travelling():
			open_creation_menu()
		return
	# Do not rotate, interact or save from an uncommitted cell. Audio/map controls
	# remain usable; there is no queued action that can fire after key release.
	if world.is_travelling() and event.keycode not in [KEY_M, KEY_L, KEY_K, KEY_TAB, KEY_F6, KEY_H, KEY_C, KEY_ESCAPE]:
		world.journal = "Finish this stride before turning, interacting or saving."
		return
	if event.keycode == KEY_F7 and OS.is_debug_build():
		world.test_physical_speed()
		queue_redraw()
		return
	if event.keycode == KEY_F6:
		world.cycle_test_weather()
		first_person.sync(world)
		queue_redraw()
		return
	if event.keycode == KEY_H:
		hold_movement = not hold_movement
		var controls := ConfigFile.new()
		controls.set_value("movement", "hold", hold_movement)
		controls.save(controls_path)
		return
	if event.keycode in MOVE_KEYS and not world.in_tavern():
		if movement_allowed() and perform_movement(event.keycode) and hold_movement:
			held_key = event.keycode
			repeat_remaining = HOLD_DELAY
		return
	_handle_key(event)

## Route a single press through tavern menus first, then normal exploration controls.
## Repeated movement enters here too; interactions and purchases are never autorepeated.
func _handle_key(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.keycode in [KEY_M, KEY_L, KEY_K]:
		if event.keycode == KEY_M:
			music.toggle_mute()
		elif event.keycode == KEY_L:
			music.toggle_vocals()
		else: music.toggle_subtitles()
		music.set_tavern(world.in_tavern())
		return
	if show_chapters and event.keycode not in [KEY_C, KEY_ESCAPE]:
		return
	if world.in_tavern() and not show_chapters:
		if not order_id.is_empty():
			if event.keycode == KEY_Y:
				world.order_tavern(order_id, order_hour)
				order_id = ""
			elif event.keycode in [KEY_N, KEY_ESCAPE]:
				order_id = ""
			return
		if show_map and event.keycode in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_B, KEY_T]:
			return
		if show_order and event.keycode in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_T, KEY_ESCAPE]:
			if event.keycode in [KEY_5, KEY_ESCAPE]:
				show_order = false
			elif event.keycode == KEY_T:
				world.wait_minutes(60 - world.minutes % 60)
			else:
				order_id = world.tavern_menu()[event.keycode - KEY_1]
				order_hour = world.menu_hour()
			return
		match event.keycode:
			KEY_1, KEY_B:
				show_order = true
				show_brief = false
				return
			KEY_2:
				show_brief = not show_brief
				show_map = false
				return
			KEY_3:
				world.leave_tavern()
				show_brief = false
				show_order = false
				show_map = false
				music.set_tavern(world.in_tavern())
				first_person.sync(world)
				return
			KEY_4:
				world.wait_minutes()
				return
			KEY_W, KEY_S, KEY_A, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_Q, KEY_R, KEY_E, KEY_ENTER:
				world.journal = "You are visiting Tail of the Dog Tavern. Choose an option from the menu."
				return
	match event.keycode:
		# Frame-driven keyboard travel must not add a second action-time charge.
		KEY_F, KEY_J:
			if application_focused and not show_map and not show_order and not show_brief:
				world.consume_provision("food" if event.keycode == KEY_F else "water")
		KEY_W, KEY_UP: world.move(world.DIRECTIONS[world.facing], false)
		KEY_S, KEY_DOWN: world.move(-world.DIRECTIONS[world.facing], false)
		KEY_A, KEY_LEFT: world.turn(-1)
		KEY_D, KEY_RIGHT: world.turn(1)
		KEY_Q: world.move(world.DIRECTIONS[posmod(world.facing - 1, 4)], false)
		KEY_R: world.move(world.DIRECTIONS[posmod(world.facing + 1, 4)], false)
		KEY_TAB: show_map = not show_map
		KEY_G: guide_on = not guide_on
		KEY_V:
			if world.chapter == "dungeon":
				tour_index = (tour_index + 1) % TOUR_POINTS.size()
				guide_on = true
		KEY_B: world.meal()
		KEY_ESCAPE:
			show_chapters = false
			show_map = false
			show_brief = false
			show_order = false
		KEY_E, KEY_ENTER:
			if Inn.at_counter(world):
				inn_open = true
				show_map = false
				room_tier = 1
				stay_hours = 2
				inn_message = ""
				pending_stay = {}
			else:
				world.interact()
		KEY_SPACE:
			world.wait_minutes()
		KEY_C: show_chapters = not show_chapters
		KEY_F5: world.journal = "Journey saved." if world.save_game(journey_path) == OK else "Could not save the journey."
		KEY_F9:
			if not world.load_game(journey_path):
				world.journal = "No valid saved journey found."
			tour_index = 3
			show_order = false
			show_brief = false
	music.set_tavern(world.in_tavern())
	if world.chapter != "dungeon":
		tour_index = 3
	first_person.sync(world)

func label_at(text: String, x: float, y: float, size: int = 18, color: Color = INK) -> void:
	draw_string(font, Vector2(x, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func open_creation_menu() -> void:
	cancel_held_movement()
	creation_stage = "title"
	creation_error = ""
	creation_draft = null
	creation_preview = World.new()
	creation_preview.position = NewJourney.FLOATING_GATE
	creation_preview.facing = 0
	# Show the City beyond the doorway in the preview only. The confirmed world
	# retains its own untouched door state; this does not open a gameplay passage.
	var preview_door: String = creation_preview.door_key(NewJourney.FLOATING_GATE, 0)
	creation_preview.doors[creation_preview.CityGeometry.open_state_key(preview_door)] = true
	# A detached preview never changes the existing journey or its RNG stream.
	creation_preview.weather_override_index = 1
	first_person.built_revision = -1
	first_person.sync(creation_preview)
	music.set_tavern(false)
	weather_effects.stop_effects()
	queue_redraw()

func close_creation_menu() -> void:
	creation_stage = ""
	creation_draft = null
	creation_preview = null
	creation_error = ""
	cancel_held_movement()
	first_person.built_revision = -1
	first_person.sync(world)
	music.set_tavern(world.in_tavern())
	queue_redraw()

func reset_journey_panels() -> void:
	show_map = false
	show_chapters = false
	show_brief = false
	show_order = false
	order_id = ""
	order_hour = -1
	tour_index = 3
	guide_at = Vector2i(-999, -999)
	guide_path.clear()

func handle_creation_key(event: InputEventKey) -> void:
	if event.keycode == KEY_ESCAPE:
		if has_journey:
			close_creation_menu()
		else:
			creation_stage = "title"
			creation_draft = null
			creation_error = ""
		return
	if creation_stage == "title":
		if event.keycode == KEY_N:
			creation_name = ""
			creation_error = ""
			creation_stage = "name"
		elif event.keycode in [KEY_L, KEY_F9]:
			var loaded = World.new()
			if loaded.load_game(journey_path):
				world = loaded
				has_journey = true
				reset_journey_panels()
				close_creation_menu()
			else:
				creation_error = "No valid saved journey found. Your current journey is unchanged."
		return
	if creation_stage == "name":
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			creation_name = creation_name.strip_edges()
			if not Creation.valid_name(creation_name):
				creation_error = "Enter a name of 1 to 31 characters."
				return
			creation_error = ""
			creation_draft = Creation.new()
			creation_draft.begin()
			creation_stage = "portal"
		elif event.keycode == KEY_BACKSPACE:
			creation_name = creation_name.left(maxi(0, creation_name.length() - 1))
		elif not event.ctrl_pressed and not event.alt_pressed and not event.meta_pressed and event.unicode >= 32 and event.unicode != 127 and creation_name.length() < 31:
			creation_name += String.chr(event.unicode)
		return
	if creation_stage == "portal" and event.keycode in [KEY_SPACE, KEY_UP]:
		# Commit exactly the displayed values. Never roll again on acceptance.
		var result := NewJourney.create(creation_name, creation_draft.values.duplicate(true))
		if not result.ok:
			creation_error = result.error
			return
		world = result.world
		has_journey = true
		reset_journey_panels()
		close_creation_menu()

func draw_creation() -> void:
	draw_rect(Rect2(0, 0, 1152, 768), Color("091216"))
	label_at("A L T E R N A T E   R E A L I T Y", 56, 54, 17, AMBER)
	label_at("THE WAY BACK", 56, 101, 38)
	label_at("THE FLOATING GATE", 780, 88, 22, TEAL)
	# Original assets stay separate; this framing uses the approved Amiga cues
	# (seven upper slots, central view and separate copper) in our own UI style.
	panel(Rect2(48, 128, 1056, 488))
	draw_texture_rect_region(viewport.get_texture(), Rect2(64, 204, 1024, 392), Rect2(0, 92, 1024, 392))
	draw_rect(Rect2(64, 204, 1024, 392), Color(0.02, 0.04, 0.06, 0.35))
	if creation_stage == "portal":
		for lane in range(7):
			var x := 76 + lane * 144
			panel(Rect2(x, 140, 132, 88))
			label_at(Creation.LABELS[lane], x + 18, 165, 14, AMBER)
			label_at(str(creation_draft.values[Creation.FIELDS[lane]]), x + 48, 209, 34)
		panel(Rect2(826, 496, 242, 80))
		label_at("COPPER", 846, 522, 14, AMBER)
		label_at(str(creation_draft.values.copper), 968, 557, 31)
		label_at(creation_name, 84, 566, 24)
		label_at("[SPACE / UP] Cross the gate with these values", 56, 660, 24, TEAL)
		if not has_journey:
			label_at("One gold coin, three food packets and three water flasks accompany you.", 56, 699, 17, DIM)
	elif creation_stage == "name":
		panel(Rect2(160, 292, 832, 194))
		label_at("What is your name?", 192, 338, 28, AMBER)
		var name_width: float = font.get_string_size(creation_name + "_", HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		var name_size := mini(26, int(26 * 760 / maxf(1, name_width)))
		draw_string(font, Vector2(192, 395), creation_name + "_", HORIZONTAL_ALIGNMENT_LEFT, 760, name_size, INK)
		label_at("Up to 31 characters. [ENTER] Continue", 192, 452, 18, DIM)
		label_at("Your abilities will be chosen as you cross the portal.", 56, 660, 23, TEAL)
	else:
		panel(Rect2(248, 278, 656, 224))
		label_at("A new life in Xebec's Demise", 288, 327, 28, AMBER)
		label_at("[N] Create a new traveller", 288, 390, 25)
		label_at("[L] Load your saved journey", 288, 448, 25)
		label_at("Enter the City. Discover the way back.", 56, 660, 25, TEAL)
	if not creation_error.is_empty():
		label_at(creation_error, 56, 731, 16, AMBER)
	else:
		label_at("[ESC] Cancel and resume your journey" if has_journey else "[ESC] Return to the title", 56, 740, 17, DIM)
	if has_journey:
		label_at("Crossing replaces this unsaved journey. Your saved file stays intact until F5.", 56, 700, 16, AMBER)

func panel(rect: Rect2) -> void:
	draw_style_box(box(Color(0.045, 0.055, 0.060, 0.86), Color("514b40")), rect)

func box(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	return style

func _draw() -> void:
	if not creation_stage.is_empty():
		draw_creation()
		return
	draw_rect(Rect2(0, 0, 1152, 768), Color("091216"))
	label_at("A L T E R N A T E   R E A L I T Y", 24, 30, 15, AMBER)
	label_at("THE WAY BACK", 24, 63, 29)
	label_at("CITY + DUNGEON  /  FIRST EXCURSION", 720, 30, 13, DIM)
	label_at(world.clock_text(), 730, 63, 16, TEAL)
	draw_line(Vector2(24, 76), Vector2(1128, 76), Color("35484a"))
	var location_title: String = "Tail of the Dog Tavern" if world.in_tavern() else ("Xebec's Demise / City streets" if world.chapter == "city" else world.dungeon_region())
	if world.chapter == "city" and world.position == NewJourney.FLOATING_GATE:
		location_title = "Floating Gate / City Square"
	label_at(location_title, 24, 102, 18, AMBER)
	label_at("[H] Movement: " + ("HOLD" if hold_movement else "SINGLE STEP"), 650, 102, 14, DIM)
	label_at(world.weather_selector_label(), 430, 102, 13, AMBER if world.weather_override_index >= 0 else DIM)
	label_at(world.weather_label(), 900, 102, 13, DIM)
	panel(Rect2(22, 114, 858, 484))
	if show_map:
		draw_map()
	else:
		draw_texture_rect(tavern_art if world.in_tavern() else viewport.get_texture(), Rect2(24, 116, 854, 480), false)
		if world.weather_exposure().rain:
			draw_rain()
			draw_rect(Rect2(24, 116, 854, 454), Color(0.78, 0.87, 1.0, weather_effects.flash_opacity()))
		draw_rect(Rect2(24, 570, 854, 26), Color(0.03, 0.05, 0.07, 0.88))
		label_at(world.BEARINGS[world.facing] + " / " + world.coordinates(), 40, 589, 15, AMBER)
		label_at("CHOOSE FROM MENU     [TAB] MAP" if world.in_tavern() else "[E] " + context_action() + "     [TAB] MAP", 510, 589, 14, INK)
		if world.in_tavern():
			draw_set_transform(Vector2(0, -8), 0, Vector2(0.85, 0.95))
			draw_tavern()
			draw_set_transform(Vector2.ZERO)
	panel(Rect2(896, 114, 232, 230))
	label_at("THE TRAVELLER", 910, 145, 15, AMBER)
	if font.get_string_size(world.character.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x <= 204:
		label_at(world.character.name, 910, 178, 18)
	else:
		label_at(world.character.name.left(16), 910, 169, 13)
		label_at(world.character.name.substr(16), 910, 189, 13)
	label_at("Health  %d / %d" % [world.displayed_hit_points(), world.character.max_hp], 910, 215)
	label_at(world.primary_stats_text(), 910, 247, 15, DIM)
	if world.stat_snapshot("charisma").ok:
		label_at("CHR %d   INT %d   WIS %d   SKL %d" % [world.stat_snapshot("charisma").displayed, world.stat_snapshot("intelligence").displayed, world.stat_snapshot("wisdom").displayed, world.stat_snapshot("skill").displayed], 910, 265, 11, DIM)
	label_at(world.wallet_text(), 910, 287, 13, AMBER)
	label_at(world.needs_text(), 910, 309, 14, TEAL)
	var fatigue: String = world.metabolism.fatigue_text()
	label_at("Fatigue   " + fatigue, 910, 331, 14, TEAL if fatigue == "Rested" else AMBER)
	panel(Rect2(896, 347, 232, 251))
	label_at("SATCHEL", 910, 379, 15, AMBER)
	for i in range(world.inventory.size()):
		label_at("+  " + str(world.inventory[i]), 910, 416 + i * 31, 19, TEAL if world.inventory[i] == "Brass token" else INK)
	label_at("[F] Eat: %d Food Packets" % world.provisions.food, 910, 481, 16, DIM)
	label_at("[J] Drink: %d Water Flasks" % world.provisions.water, 910, 505, 16, DIM)
	label_at("OBJECTIVE", 910, 535, 14, AMBER)
	label_at("Explore. Return home.", 910, 563, 16)
	label_at("COMPLETE — welcome home." if world.flags.returned else "Return to Tail of the Dog.", 910, 588, 13, TEAL if world.flags.returned else DIM)
	if inn_open:
		draw_inn()
		label_at("Time pauses while you choose.   [F5] Save before booking    [F9] Load", 32, 642, 16, DIM)
		return
	label_at(world.journal, 32, 642, 16, TEAL)
	if world.in_tavern():
		var song_time_seconds: float = music.song_time()
		label_at("HAIL AND WELCOME  /  GRIMTHORN REDBEARD", 32, 675, 14, AMBER)
		label_at("[L] Lead vocal " + ("ON" if music.vocals_enabled else "OFF") + "   [K] Subtitles " + ("ON" if music.subtitles_enabled else "OFF") + "   [M] " + ("Muted" if music.muted else "Mute"), 650, 675, 13, DIM)
		label_at(music.current_subtitle(), 32, 710, 22)
		draw_rect(Rect2(32, 723, 1088, 3), Color("2d4146"))
		draw_rect(Rect2(32, 723, 1088 * song_time_seconds / music.LENGTH, 3), AMBER)
	else:
		label_at(guide_text() if guide_on else "Explore at your own pace. [G] Show guide", 32, 698, 19, DIM)
	label_at("Choose a numbered option  ESC Back  TAB Map  F2 New/Load  F5/F9 Save/Load" if world.in_tavern() else "W/S Step  A/D Turn  E Use  TAB Map  G Guide  F2 New/Load  F5/F9 Save/Load", 32, 748, 15, DIM)
	if show_chapters:
		draw_chapters()

func draw_rain() -> void:
	# Foreground rain stays inside the world view, never over maps or indoor art.
	for i in range(100):
		var x := 32.0 + fmod(float(i * 137) + rain_time * 28.0, 830.0)
		var y := 120.0 + fmod(float(i * 79) + rain_time * (320.0 + float(i % 5) * 35.0), 430.0)
		draw_line(Vector2(x, y), Vector2(x - 4.0, y + 15.0), Color(0.64, 0.77, 0.86, 0.35), 1.0)

func draw_tavern() -> void:
	panel(Rect2(65, 216, 680, 334))
	label_at("TAIL OF THE DOG  /  TAKE A SEAT", 89, 250, 23, AMBER)
	if show_order:
		if not order_id.is_empty():
			var item: Dictionary = world.tavern.items[order_id]
			label_at(item.name, 89, 300, 26, TEAL)
			label_at(item.detail, 89, 341, 19)
			label_at("Free of charge" if int(item.copper) == 0 else "Price: %d copper" % item.copper, 89, 386, 21, AMBER)
			label_at("Time: %d minute%s" % [item.minutes, "" if int(item.minutes) == 1 else "s"], 89, 421, 18, DIM)
			label_at("[Y] Order                     [N] Cancel", 89, 500, 22)
		else:
			label_at("FOOD & DRINK   /   %02d:00 MENU" % (world.menu_hour() % 24), 89, 286, 18, TEAL)
			var items: Array = world.tavern_menu()
			for i in range(items.size()):
				var item: Dictionary = world.tavern.items[items[i]]
				label_at("[%d] %s" % [i + 1, item.name], 89, 326 + 36 * i, 21)
				label_at("Free" if int(item.copper) == 0 else "%d copper" % item.copper, 570, 326 + 36 * i, 20, AMBER)
			label_at("[5] Back      [T] Wait for the next hourly menu", 89, 483, 18, TEAL)
			label_at("Select an item to see its details before ordering.", 89, 519, 16, DIM)
	elif show_brief:
		label_at("FIRST EXCURSION — playtest scenario", 89, 287, 20, TEAL)
		label_at("Leave the tavern and follow the guide to the Dungeon.", 89, 321, 18)
		label_at("Enter, walk west into the corridor, then retrace your steps.", 89, 350, 18)
		label_at("Use the arrival point to return to the City and come home.", 89, 379, 18)
		label_at("Try saving below ground and loading before you return.", 89, 413, 17, DIM)
		label_at("Your possessions and the world clock should carry through.", 89, 442, 17, DIM)
		label_at("[2] Back to choices                 [3] Leave the tavern", 89, 511, 19, AMBER)
	else:
		label_at("Grimthorn Redbeard tends the bar and sings by the fire.", 89, 287, 18, DIM)
		label_at("[1] Order food or drink", 89, 331, 21)
		label_at("[2] Review the excursion", 89, 371, 21)
		label_at("[3] Leave for the City", 89, 411, 21)
		label_at("[4] Sit a while                 5 minutes", 89, 451, 21)
		label_at("Welcome back. Your round trip is complete." if world.flags.returned else "First excursion: visit the Dungeon and return here.", 89, 493, 18, TEAL)
		label_at("Food and drink are served here. Provisions go in your satchel.", 89, 522, 15, DIM)

func handle_inn_key(code: int) -> void:
	inn_message = ""
	if code == KEY_F5:
		inn_message = "Journey saved before booking." if world.save_game(journey_path) == OK else "Save failed."
		return
	if code == KEY_F9:
		if world.load_game(journey_path):
			inn_open = false
			pending_stay = {}
			music.set_tavern(world.in_tavern())
		else:
			inn_message = "No valid journey found."
		return
	if code == KEY_ESCAPE:
		inn_open = false
		pending_stay = {}
		return
	if pending_stay.is_empty():
		match code:
			KEY_UP, KEY_W: room_tier = posmod(room_tier - 1, Inn.ROOMS.size())
			KEY_DOWN, KEY_S: room_tier = (room_tier + 1) % Inn.ROOMS.size()
			KEY_LEFT, KEY_A: stay_hours = maxi(1, stay_hours - 1)
			KEY_RIGHT, KEY_D: stay_hours = mini(12, stay_hours + 1)
			KEY_ENTER, KEY_KP_ENTER: pending_stay = Inn.quote(0, room_tier, stay_hours)
		return
	if code == KEY_N:
		pending_stay = {}
		inn_message = "Booking declined. No charge."
	elif code == KEY_Y:
		var result: Dictionary = world.book_stay(pending_stay)
		var cost: int = pending_stay.copper
		pending_stay = {}
		if not result.ok:
			inn_message = "Insufficient funds. No charge." if result.error == "insufficient_funds" else "Stay unavailable. No charge."
			return
		inn_open = false
		var healed := 0
		var restful := 0
		for entry in result.trace:
			if entry.kind == "sleep":
				healed += entry.healed
				if entry.restful: restful += 1
		world.journal = "Green Boar Inn  /  Slept %d h  /  %d restful  /  +%d HP  /  Paid %d copper" % [stay_hours, restful, healed, cost]

func draw_inn() -> void:
	draw_style_box(box(Color("101b1c"), Color("ae905e")), Rect2(24, 116, 854, 480))
	label_at("GREEN BOAR INN", 54, 161, 27, AMBER)
	label_at("LODGING    /    %d copper available" % world.wallet_copper(), 514, 158, 16, TEAL)
	draw_line(Vector2(54, 180), Vector2(848, 180), Color("45605a"))
	label_at("ROOM", 66, 209, 14, DIM)
	label_at("COPPER", 330, 209, 14, DIM)
	label_at("REST", 420, 209, 14, DIM)
	for tier in range(Inn.ROOMS.size()):
		var y := 237 + 30 * tier
		var offer := Inn.quote(0, tier, stay_hours)
		var tint := AMBER if room_tier == tier else INK
		if tier == room_tier:
			draw_rect(Rect2(54, y - 21, 445, 28), Color("294740"))
		label_at(Inn.ROOMS[tier], 66, y, 16, tint)
		label_at(str(offer.copper), 330, y, 16, tint)
		label_at("%d/256" % offer.threshold, 420, y, 14, tint)
	draw_line(Vector2(515, 205), Vector2(515, 509), Color("45605a"))
	label_at("LENGTH OF STAY", 544, 239, 14, DIM)
	label_at("%d hour%s" % [stay_hours, "" if stay_hours == 1 else "s"], 544, 278, 28, TEAL)
	label_at("One charge for up to 12 hours", 544, 310, 16, INK)
	label_at("Each restful hour restores", 544, 352, 16, DIM)
	label_at("up to 6 missing HP.", 544, 376, 16, DIM)
	var price: int = Inn.quote(0, room_tier, stay_hours).copper
	label_at("Total   %d copper" % price, 544, 435, 21, AMBER)
	if not pending_stay.is_empty():
		label_at("Pay and sleep?", 544, 480, 20, INK)
	label_at(inn_message, 54, 542, 16, AMBER)
	var prompt := "Up/down  Room      Left/right  Hours      Enter  Review      Esc  Leave"
	if not pending_stay.is_empty():
		prompt = "[Y] Pay and sleep       [N] Decline       [Esc] Leave"
	label_at(prompt, 54, 577, 17, TEAL)

func context_action() -> String:
	if Inn.at_counter(world): return "GREEN BOAR INN"
	return world.action_text()

## Cache pathfinding until position, chapter, return objective or tour destination changes.
func update_guide() -> void:
	if guide_at == world.position and guide_chapter == world.chapter and guide_return == world.flags.visited_dungeon and cached_tour_index == tour_index:
		return
	cached_tour_index = tour_index
	guide_at = world.position
	guide_chapter = world.chapter
	guide_return = world.flags.visited_dungeon
	guide_path = world.find_route(TOUR_POINTS[tour_index] if world.chapter == "dungeon" else world.destination())

func guide_text() -> String:
	if world.flags.returned and world.in_tavern():
		return "Round trip complete."
	if guide_path.is_empty():
		if world.chapter == "dungeon":
			if world.position != TOUR_POINTS[tour_index]:
				return "No route with current door rules. [V] Change destination."
			if tour_index != 3:
				return "Reached %s. [V] Guide to the next quadrant." % TOUR_NAMES[tour_index]
		return world.hint()
	var direction_index: int = world.DIRECTIONS.find(guide_path[0] - world.position)
	var instruction := "Step forward."
	if world.facing != direction_index:
		instruction = "Turn to face " + world.BEARINGS[direction_index].to_lower() + "."
	elif world.examinable_boundary(world.position, direction_index) and not world.door_open(world.position, direction_index):
		instruction = "Press E to examine the boundary ahead."
	return "%s  %d steps to %s." % [instruction, guide_path.size(), TOUR_NAMES[tour_index] if world.chapter == "dungeon" else ("Tail of the Dog Tavern" if world.flags.visited_dungeon else "the entrance")]

## Draw directional source edges and the live player marker from the same world used by movement.
func draw_map() -> void:
	var origin := Vector2(48, 207)
	var scale_px := 6.0
	var cells: Dictionary = world.maps[world.chapter].cells
	for key in cells:
		var parts: PackedStringArray = key.split(",")
		var cell_position := Vector2i(int(parts[0]), int(parts[1]))
		var cell_screen_position := origin + Vector2(cell_position) * scale_px
		draw_rect(Rect2(cell_screen_position, Vector2.ONE * scale_px), Color("18292e"))
		for direction_index in range(4):
			var boundary_code: int = world.edge(cell_position, direction_index)
			if boundary_code == 0:
				continue
			var edge_start: Vector2 = [Vector2.ZERO, Vector2(scale_px, 0), Vector2(0, scale_px), Vector2.ZERO][direction_index]
			var edge_end: Vector2 = [Vector2(scale_px, 0), Vector2(scale_px, scale_px), Vector2(scale_px, scale_px), Vector2(0, scale_px)][direction_index]
			draw_line(cell_screen_position + edge_start, cell_screen_position + edge_end, AMBER if boundary_code in [3, 4, 5, 6, 29] else Color("5d7075"), 1)
	if guide_on:
		var previous_screen_position: Vector2 = origin + (world.travel_position() + Vector2.ONE * 0.5) * scale_px
		for cell_position in guide_path:
			var next_screen_position := origin + (Vector2(cell_position) + Vector2.ONE * 0.5) * scale_px
			draw_line(previous_screen_position, next_screen_position, Color("66bdae"), 2)
			previous_screen_position = origin + (Vector2(world.step_destination(cell_position)) + Vector2.ONE * 0.5) * scale_px
	if world.chapter == "dungeon":
		draw_line(origin + Vector2(192, 0), origin + Vector2(192, 384), TEAL, 1)
		draw_line(origin + Vector2(0, 192), origin + Vector2(384, 192), TEAL, 1)
		for key in world.dungeon_links:
			var parts: PackedStringArray = key.split(",")
			draw_circle(origin + (Vector2(int(parts[0]), int(parts[1])) + Vector2.ONE * 0.5) * scale_px, 2, TEAL)
	var center: Vector2 = origin + (world.travel_position() + Vector2.ONE * 0.5) * scale_px
	draw_circle(center, 4, AMBER)
	draw_line(center, center + Vector2(world.DIRECTIONS[world.facing]) * 10, INK, 2)
	for cell_position in [World.TAVERN_POSITION, Vector2i(50, 3) if world.chapter == "city" else Vector2i(49, 3)]:
		if world.chapter == "dungeon" and cell_position == World.TAVERN_POSITION:
			continue
		var cell_screen_position := origin + (Vector2(cell_position) + Vector2.ONE * 0.5) * scale_px
		label_at("T" if cell_position == World.TAVERN_POSITION else "D", cell_screen_position.x - 4, cell_screen_position.y - 7, 13, AMBER)
	label_at("ORIGINAL GEOGRAPHY", 464, 239, 17, AMBER)
	label_at("Teal dots: original transitions" if world.chapter == "dungeon" else "T  Tail of the Dog Tavern", 464, 276, 17)
	label_at("D  Dungeon entrance", 464, 305, 17)
	label_at("Gold edges: doors / secrets", 464, 348, 15, DIM)
	label_at("One-way faces stay one-way.", 464, 375, 15, DIM)
	label_at("[G] Toggle route guide", 464, 421, 16, TEAL)
	if world.chapter == "dungeon":
		label_at("[V] Destination: " + TOUR_NAMES[tour_index], 464, 398, 15, TEAL)
	label_at("[TAB] Return to first person", 464, 450, 16, TEAL)
	label_at("All four level-one quadrants" if world.chapter == "dungeon" else "Other districts remain in progress.", 464, 502, 14, DIM)
	if world.chapter == "dungeon":
		label_at("Other floors and encounters pending", 464, 526, 14, DIM)
	label_at(world.coordinates(), 464, 561, 20, AMBER)

func draw_chapters() -> void:
	panel(Rect2(245, 145, 660, 464))
	label_at("A WORLD WITH ROOM TO GROW", 275, 188, 24, AMBER)
	var row_y := 235
	for chapter_id in chapters:
		label_at(chapters[chapter_id].title, 280, row_y, 22)
		label_at("PROTOTYPE" if chapters[chapter_id].status == "playable" else "PLANNED / NOT IMPLEMENTED", 545, row_y, 16, TEAL if chapters[chapter_id].status == "playable" else DIM)
		row_y += 43
	label_at("Historical chapter names; this connected slice is a new design.  [C] Close", 275, 580, 14, DIM)
