extends SceneTree
const Creation = preload("res://scripts/character_creation.gd")
const NewJourney = preload("res://scripts/new_journey.gd")
const World = preload("res://scripts/original_world.gd")
var checks := 0
var failures := 0
var scene: Node

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func same_save(first: Dictionary, second: Dictionary) -> bool:
	# JSON restores numbers as floats; compare their persisted values, not Variant types.
	return JSON.parse_string(JSON.stringify(first, "", true, true)) == JSON.parse_string(JSON.stringify(second, "", true, true))

func key(code: int, unicode_value: int = 0) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.unicode = unicode_value
	event.pressed = true
	scene._unhandled_key_input(event)

func enter_name(value: String) -> void:
	for index in range(value.length()):
		key(KEY_NONE, value.unicode_at(index))
	key(KEY_ENTER)

func capture(filename: String) -> void:
	scene.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tools/reference/" + filename + ".png")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var minimum: Array = []
	minimum.resize(24)
	minimum.fill(0)
	var maximum: Array = []
	for index in range(24):
		maximum.append(7 if index < 21 else 63)
	var mixed: Array = []
	for lane in range(7):
		mixed.append_array([0, 3, 7])
	mixed.append_array([0, 31, 63])
	for example in [[minimum, 3, 63], [maximum, 24, 252], [mixed, 13, 157]]:
		var rolls := Creation.from_draws(example[0])
		check(Creation.valid_values(rolls), "Exact injected example is valid")
		for field in Creation.FIELDS:
			check(rolls[field] == (example[2] if field == "copper" else example[1]), "Exact sum for " + field)
		var result := NewJourney.create("Traveller", rolls)
		check(result.ok, "Complete candidate validates")
		var candidate = result.world
		check(candidate.character.hp == example[1] and candidate.character.max_hp == example[1], "HP roll initializes current and maximum")
		check(candidate.wallet_copper() == 100 + example[2], "Normalized wealth preserves gold plus rolled copper")
		check(candidate.position == Vector2i(35, 36) and candidate.facing == 0 and not candidate.in_tavern(), "New journey begins at Floating Gate")
		check(candidate.inventory.is_empty() and candidate.provisions == {"food": 3, "water": 3}, "No inherited prototype equipment or duplicate supplies")
		check(candidate.character.required_experience == 200 and candidate.character.stealth == 22 and candidate.character.level == 0, "Candidate source defaults")
		check(candidate.minutes == 360 and candidate.needs == {"hunger": 0.0, "thirst": 0.0}, "Fresh clock and approved neutral needs")
		check(candidate.stat_snapshot("speed").base == 13 and not candidate.primary_stats_text().contains("SPD"), "Speed fixed and hidden")
		check(candidate.save_game("user://s07-roundtrip.json") == OK, "New candidate can save")
		var restored = World.new()
		check(restored.load_game("user://s07-roundtrip.json") and same_save(restored.save_snapshot(), candidate.save_snapshot()), "All new journey state survives save/load")
	check(Creation.from_draws([0]).is_empty(), "Reject incomplete injection")
	minimum[0] = 8
	check(Creation.from_draws(minimum).is_empty(), "Reject out-of-range injection")
	minimum[0] = 0.0
	check(Creation.from_draws(minimum).is_empty(), "Reject fractional-typed injection")
	check(not NewJourney.create(" ", Creation.from_draws(mixed)).ok, "Reject blank name")
	check(not NewJourney.create("x".repeat(32), Creation.from_draws(mixed)).ok, "Reject oversized name")
	check(not NewJourney.create("Valid", {"speed": 13}).ok, "Reject incomplete portal selection")
	var first_draft = Creation.new(17)
	var second_draft = Creation.new(17)
	first_draft.begin()
	second_draft.begin()
	first_draft.advance(0.5)
	for frame in range(8):
		second_draft.advance(0.0625)
	check(first_draft.values == second_draft.values, "Equivalent frame partitions give identical isolated rolls")
	var travel_world = NewJourney.create("Gate explorer", Creation.from_draws(mixed)).world
	var tavern_path: Array[Vector2i] = travel_world.find_route(World.TAVERN_POSITION)
	check(not tavern_path.is_empty(), "Floating Gate has a route to Grimthorn's tavern")
	var completed_route := true
	for next_position in tavern_path:
		travel_world.facing = World.DIRECTIONS.find(next_position - travel_world.position)
		if not travel_world.can_move(World.DIRECTIONS[travel_world.facing]):
			travel_world.interact()
		completed_route = travel_world.step() and completed_route
	check(completed_route and travel_world.in_tavern(), "Created traveller can walk the route and enter the tavern")
	travel_world.leave_tavern()
	var dungeon_path: Array[Vector2i] = travel_world.find_route(Vector2i(49, 3))
	check(not dungeon_path.is_empty(), "New traveller can route onward to the Dungeon")
	for next_position in dungeon_path:
		travel_world.facing = World.DIRECTIONS.find(next_position - travel_world.position)
		if not travel_world.can_move(World.DIRECTIONS[travel_world.facing]):
			travel_world.interact()
		completed_route = travel_world.step() and completed_route
	travel_world.facing = 1
	travel_world.interact()
	check(completed_route and travel_world.chapter == "dungeon", "New traveller reaches and enters Dungeon")
	var character_at_transition: Dictionary = travel_world.character.duplicate(true)
	travel_world.interact()
	check(travel_world.chapter == "city" and travel_world.character == character_at_transition, "Created character survives return to City without reinitialization")

	scene = load("res://scenes/main.tscn").instantiate()
	scene.journey_path = "user://s07-existing.json"
	root.add_child(scene)
	scene.set_process(false)
	check(scene.creation_stage == "title" and not scene.has_journey, "Application starts at title")
	key(KEY_N)
	key(KEY_ENTER)
	check(scene.creation_stage == "name" and not scene.creation_error.is_empty(), "Blank name stays editable")
	enter_name("A".repeat(40))
	check(scene.creation_stage == "portal" and scene.creation_name.length() == 31, "Keyboard name input respects limit")
	key(KEY_ESCAPE)
	check(scene.creation_stage == "title" and not scene.has_journey, "First-run cancel returns to title")
	# An existing non-default journey with an active effect exercises atomicity.
	var existing = World.new()
	existing.character.name = "Existing traveller"
	existing.set_stat_display({})  # Canonical empty presentation map after v6+ loading.
	existing.test_physical_speed()
	existing.wait_minutes(3)
	check(existing.save_game(scene.journey_path) == OK, "Existing journey fixture saves")
	var saved_text := FileAccess.get_file_as_string(scene.journey_path)
	key(KEY_L)
	check(scene.creation_stage.is_empty() and scene.world.character.name == "Existing traveller", "Title load bypasses creation")
	check(same_save(scene.world.save_snapshot(), existing.save_snapshot()), "Existing load retains exact stats, supplies, effects and RNG")
	key(KEY_F2)
	var valid_path: String = scene.journey_path
	scene.journey_path = "user://s07-no-such-file.json"
	DirAccess.remove_absolute(scene.journey_path)
	key(KEY_L)
	check(scene.creation_stage == "title" and same_save(scene.world.save_snapshot(), existing.save_snapshot()), "Failed title load preserves live journey")
	scene.journey_path = valid_path
	key(KEY_ESCAPE)
	for cancel_stage in ["title", "name", "portal"]:
		var before: Dictionary = scene.world.save_snapshot()
		key(KEY_F2)
		if cancel_stage != "title":
			key(KEY_N)
		if cancel_stage == "portal":
			enter_name("Cancelled")
			scene._process(0.75)
		key(KEY_F5)
		key(KEY_ESCAPE)
		check(scene.creation_stage.is_empty() and scene.world.save_snapshot() == before, "Cancel preserves complete journey from " + cancel_stage)
		check(FileAccess.get_file_as_string(scene.journey_path) == saved_text, "Creation cannot overwrite save from " + cancel_stage)
	key(KEY_F2)
	key(KEY_N)
	enter_name("New traveller")
	var before_creation: Dictionary = scene.world.save_snapshot()
	var rolled_before: Dictionary = scene.creation_draft.values.duplicate(true)
	scene.application_focused = false
	scene._process(1.0)
	check(scene.creation_draft.values == rolled_before, "Focus loss pauses portal animation")
	scene.application_focused = true
	scene._process(1.0)
	check(scene.world.save_snapshot() == before_creation, "Rolling pauses world clock, effects and gameplay RNG")
	scene.creation_draft.values = Creation.from_draws(mixed)
	key(KEY_UP)
	check(scene.creation_stage.is_empty() and scene.world.character.name == "New traveller", "Up commits a new named journey")
	check(scene.world.character.hp == 13 and scene.world.wallet_copper() == 257, "Commit uses displayed values without reroll")
	check(not scene.world.is_travelling() and scene.held_key == 0, "Accept key cannot also start movement")
	check(scene.world.doors.is_empty(), "Preview doorway state cannot leak into committed journey")
	check(scene.world.physical_speed_remaining_game_microseconds() == 0 and scene.world.character.speed_bonus == 0, "Old effects do not leak into new character")
	check(FileAccess.get_file_as_string(scene.journey_path) == saved_text, "Confirmation leaves existing saved file intact")
	key(KEY_F9)
	check(same_save(scene.world.save_snapshot(), existing.save_snapshot()), "Existing save still loads unchanged after creation")
	key(KEY_F2)
	key(KEY_N)
	enter_name("Saved new traveller")
	key(KEY_SPACE)
	key(KEY_F5)
	var new_saved: Dictionary = scene.world.save_snapshot()
	key(KEY_F9)
	check(same_save(scene.world.save_snapshot(), new_saved) and scene.world.provisions == {"food": 3, "water": 3}, "Explicit new save reloads without adding supplies")
	if "--capture" in OS.get_cmdline_user_args():
		await capture("s07-new-journey")
		key(KEY_F2)
		await capture("s07-title")
		key(KEY_N)
		scene.creation_name = "W".repeat(31)
		await capture("s07-name")
		scene.creation_name = "Michael"
		key(KEY_ENTER)
		scene.creation_draft.values = Creation.from_draws(mixed)
		await capture("s07-portal")
	scene.music.stop()
	scene.music.stream = null
	scene.queue_free()
	await process_frame
	await process_frame
	print("S07 creation: %d checks, %d failures" % [checks, failures])
	quit(failures)
