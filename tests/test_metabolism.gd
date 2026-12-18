extends SceneTree
const World = preload("res://scripts/original_world.gd")
const Metabolism = preload("res://scripts/journey_metabolism.gd")
const RandomStream = preload("res://scripts/journey_random.gd")
const Effects = preload("res://scripts/journey_effects.gd")
const M: int = 60000000
const SAVE := "user://s115-tests.json"
var checks := 0
var failures := 0

class Bytes extends RefCounted:
	var values: Array
	var cursor := 0
	func _init(input: Array): values = input
	func next_metabolism_byte() -> int:
		var result: int = values[cursor]
		cursor += 1
		return result

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(description)

func write_save(data: Dictionary) -> void:
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "", true, true))
	file.close()

func configured_world() -> RefCounted:
	var world = World.new()
	world.character.stat_display = {}
	world.character.speed = 13
	world.character.speed_penalty = 254
	world.character["custom_note"] = "keep"
	world.gameplay_random = RandomStream.new(1701)
	world.weather_seed = 1701
	world.set_secondary_stat("hunger", 100.5)
	world.set_secondary_stat("thirst", 60.25)
	world.set_secondary_stat("digestion", 130)
	world.activate_physical_speed()
	return world

func legacy_fixture(world, version: int) -> Dictionary:
	var data: Dictionary = world.save_snapshot()
	data.version = version
	data.erase("metabolism")
	data.erase("metabolism_legacy")
	data.needs = {"hunger": 18, "thirst": 16, "extension": 42}
	data.character["hunger"] = 999.5
	data.character["thirst"] = 777.25
	data.character["hunger_rate"] = 3.5
	data.character["digestion"] = 255.5
	if version < 9: data.erase("city_geometry_revision")
	if version < 8: data.erase("gameplay_random")
	if version < 7: data.erase("effects")
	if version < 5: data.erase("clock")
	return data

func _initialize() -> void:
	for source in ["hunger", "thirst"]:
		var starts: Array = [17, 49, 97] if source == "hunger" else [17, 33, 57]
		for index in range(3):
			for delta in [-1, 0, 1]:
				check(Metabolism.stage_index(source, starts[index] * 256 + delta) == index + (1 if delta >= 0 else 0), "Inclusive fixed-point stage boundary")
	for asleep in [false, true]:
		for hot in [false, true]:
			var model = Metabolism.new()
			model.state.rate_context = {"asleep": asleep, "hot": hot, "burdened": false}
			model.tick(Bytes.new([]))
			check(model.state.hunger_raw == (64 if asleep else 128), "Sleep hunger rate")
			check(model.state.thirst_raw == (64 if asleep else 128) + (20 if hot else 0), "Additive hot/sleep thirst rate")
	for target in range(7):
		var model = Metabolism.new()
		model.set_value("hunger", 255)
		model.set_value("thirst", 255)
		model.state.hunger_penalties[Metabolism.TARGETS[target]] = 255
		var draws := Bytes.new([128, 7, target, 128, 6])
		model.tick(draws)
		check(draws.cursor == 5 and model.state.hunger_penalties[Metabolism.TARGETS[target]] == 255, "Cap consumes rejection and target draws")
		check(model.state.thirst_penalties.speed == 1 and model.state.hunger_raw == 65280, "Hunger before thirst and saturated needs")
		model.set_value("hunger", 96)
		check(model.state.hunger_penalties[Metabolism.TARGETS[target]] == 255, "Leaving severe stage retains penalties")
		model.set_value("hunger", 16.99609375)
		check(model.state.hunger_penalties[Metabolism.TARGETS[target]] == 0 and model.state.thirst_penalties.speed == 1, "Normal stage clears only its owner")
	var whole = configured_world()
	var split = configured_world()
	check(whole.advance_game_microseconds(61*M+17).ok, "Long combined advance")
	for amount in [15*M-1, 1, 0, 15*M, 1, 31*M+16]:
		check(split.advance_game_microseconds(amount).ok, "Partition advance")
	check(whole.save_snapshot() == split.save_snapshot(), "Partitioned effects, needs and RNG identical")
	check(whole.character.speed_penalty == 254 and whole.character.speed_bonus == 0, "Other penalty preserved through bloating and effect expiry")
	var before: Dictionary = whole.save_snapshot()
	whole.advance_real_seconds(1000, "paused")
	check(whole.save_snapshot() == before, "Pause has no backlog, draws or context change")
	var ordinary = World.new()
	var accelerated = World.new()
	ordinary.gameplay_random = RandomStream.new(10)
	accelerated.gameplay_random = RandomStream.new(10)
	ordinary.weather_seed = 1701
	accelerated.weather_seed = 1701
	ordinary.advance_real_seconds(60)
	accelerated.advance_service_seconds(0.25)
	check(ordinary.save_snapshot() == accelerated.save_snapshot(), "Equivalent elapsed time in both conversion modes")
	check(not accelerated.metabolism.state.rate_context.asleep, "Accelerated time is not sleep")
	# Hand-computed movement at recovery and simultaneous effect expiry.
	for mode in ["recovery", "simultaneous"]:
		var world = World.new()
		world.character.speed = 13 if mode == "recovery" else 12
		if mode == "simultaneous":
			world.activate_physical_speed()
			world.advance_game_microseconds(30*M-3750000)
		world.set_secondary_stat("digestion", 130)
		world.metabolism.state.tick_remaining_game_microseconds = 3750000
		var result: Dictionary = world.advance_movement_clock(0.5)
		check(result.ok and is_equal_approx(result.walking_units, 2.5), "Piecewise movement: " + mode)
	# Severe Speed target is tested with actual stream selection, not patched RNG.
	var speed_seed := -1
	for seed_value in range(100):
		var random_stream = RandomStream.new(seed_value)
		if random_stream.next_metabolism_byte() < 128: continue
		var target: int = random_stream.next_metabolism_byte() & 7
		while target == 7: target = random_stream.next_metabolism_byte() & 7
		if target == 6:
			speed_seed = seed_value
			break
	check(speed_seed >= 0, "Find reproducible Speed penalty seed")
	var speed_world = World.new()
	speed_world.character.speed = 13
	speed_world.set_secondary_stat("hunger", 97)
	speed_world.gameplay_random = RandomStream.new(speed_seed)
	speed_world.metabolism.state.tick_remaining_game_microseconds = 3750000
	check(is_equal_approx(speed_world.advance_movement_clock(0.5).walking_units, 2.5), "Speed penalty integrates at actual draw boundary")
	# A late inventory-overflow failure occurs after a simulated severe tick.
	var buyer = configured_world()
	buyer.provisions.food = 9000000000000000
	buyer.metabolism.state.tick_remaining_game_microseconds = 1
	before = buyer.save_snapshot()
	check(not buyer.order_tavern("food_packet", buyer.menu_hour()), "Overflow purchase rejected")
	check(buyer.save_snapshot() == before, "Late failure discards needs, RNG, effects, money and time")
	var callback_attempts: Array = []
	buyer = World.new()
	buyer.provisions.food = 2
	buyer.game_time_advanced.connect(func(_start, _end): callback_attempts.append(buyer.consume_provision("food")))
	check(buyer.order_tavern("chili", buyer.menu_hour()), "Meal transaction succeeds")
	check(callback_attempts == [false] and buyer.provisions.food == 2, "Observer cannot consume during transaction")
	check(buyer.needs.hunger == 12.5 and buyer.metabolism.state.digestion == 12, "Elapsed hunger precedes meal relief/digestion")
	# Every current menu producer goes through the same atomic relief adapter.
	for item_id in buyer.tavern.items:
		var customer = World.new()
		if item_id in ["soup", "sandwich", "water_flask"]: customer.minutes = 420
		customer.set_secondary_stat("hunger", 100)
		customer.set_secondary_stat("thirst", 60)
		customer.set_secondary_stat("digestion", 100)
		var item: Dictionary = customer.tavern.items[item_id]
		check(customer.order_tavern(item_id, customer.menu_hour()), "Menu producer: " + item_id)
		var ticks: int = int(item.minutes) / 15
		check(customer.needs.hunger == 100 + ticks * 0.5 - item.hunger and customer.needs.thirst == 60 + ticks * 0.5 - item.thirst, "Source relief: " + item_id)
		check(customer.metabolism.state.digestion == 100 - ticks * 3 + item.hunger * 2, "Source digestion: " + item_id)
		check(customer.provisions.food == item.food and customer.provisions.water == item.water, "Purchased provisions are not consumed")
	for kind in ["food", "water"]:
		var user_world = World.new()
		user_world.set_secondary_stat("hunger" if kind == "food" else "thirst", 0.5)
		user_world.provisions[kind] = 1
		var clock_before: Dictionary = user_world.game_clock.snapshot()
		var rng_before: Dictionary = user_world.gameplay_random.snapshot()
		check(user_world.consume_provision(kind), "Explicit provision consumed")
		check(user_world.needs["hunger" if kind == "food" else "thirst"] == 0, "Fractional underflow reaches true zero")
		check(user_world.game_clock.snapshot() == clock_before and user_world.gameplay_random.snapshot() == rng_before, "Use has no extra time or random draw")
		before = user_world.save_snapshot()
		check(not user_world.consume_provision(kind) and user_world.save_snapshot() == before, "Empty use preserves persisted state")
	var loaded = World.new()
	whole = configured_world()
	whole.advance_game_microseconds(17*M+31)
	check(whole.save_game(SAVE) == OK and loaded.load_game(SAVE), "Current save/load")
	check(Effects.same_saved_value(whole.save_snapshot(), loaded.save_snapshot()), "Every current field round trips")
	whole.advance_game_microseconds(31*M); loaded.advance_game_microseconds(31*M)
	check(Effects.same_saved_value(whole.save_snapshot(), loaded.save_snapshot()), "Restored phase, penalties and stream continue identically")
	for version in range(3, 10):
		var data := legacy_fixture(whole, version)
		var original := data.duplicate(true)
		check(not loaded._validated_save(data).is_empty() and data == original, "Legacy validation preserves caller input")
		write_save(data)
		check(loaded.load_game(SAVE), "Legacy save version " + str(version))
		check(loaded.metabolism.state.digestion == 255 and loaded.metabolism.legacy.character_fields.digestion == 255.5, "Original digestion preserved separately")
		check(loaded.needs.hunger == (0 if version == 3 else 18) and not loaded.character.has("hunger"), "Authoritative needs replace shadows")
		check(loaded.character.speed_penalty == 254 and loaded.character.custom_note == "keep", "Unrelated fields preserved")
		check(Effects.same_saved_value({} if version == 3 else {"extension": 42}, loaded.metabolism.legacy.extra_needs), "Extra needs preserved after existing version-3 migration")
		check(loaded.save_game(SAVE) == OK and loaded.load_game(SAVE), "Migrated state resaves/reloads")
	# Checkpoint 3 starts at maximum digestion. Thirst continues during the pause.
	for step in range(128):
		loaded.wait_minutes()
	check(loaded.metabolism.state.digestion == 129 and loaded.needs.hunger == 18 and loaded.needs.thirst == 37 and loaded.needs_text().contains("Bloated"), "Migrated bloating persists through 10h40")
	loaded.wait_minutes()
	check(loaded.metabolism.state.digestion == 126 and loaded.needs.hunger == 18 and loaded.needs.thirst == 37.5 and loaded.needs_text().begins_with("Famished / ") and loaded.metabolism.penalty("speed") == 0, "Migrated bloating clears at 10h45 without hunger catch-up")
	check(loaded.load_game(SAVE), "Restore migrated fixture after extended wait")
	loaded.wait_minutes(5)
	var conflict: Dictionary = loaded.save_snapshot()
	conflict.needs.hunger = 99
	conflict.metabolism.hunger_raw = 99 * 256
	conflict.needs.thirst = 60
	conflict.metabolism.thirst_raw = 60 * 256
	conflict.metabolism.hunger_penalties.strength = 3
	conflict.metabolism.thirst_penalties.stamina = 2
	write_save(conflict)
	check(loaded.load_game(SAVE) and loaded.needs.hunger == 99 and loaded.metabolism.penalty("strength") == 3 and loaded.needs_text() == "Bloated / Parched", "Existing v10 preserves hunger and penalties")
	check(loaded.metabolism.penalty("stamina") == 2 and loaded.metabolism.state.tick_remaining_game_microseconds == 10*M, "Thirst penalty and tick phase survive")
	var repaired: Dictionary = loaded.save_snapshot()
	check(loaded.save_game(SAVE) == OK and loaded.load_game(SAVE) and Effects.same_saved_value(repaired, loaded.save_snapshot()), "Suspended v10 is stable")
	for supply in ["food", "water"]:
		var traveler = World.new()
		traveler.set_secondary_stat("hunger", 120.25)
		traveler.set_secondary_stat("digestion", 100 if supply == "food" else 114)
		traveler.metabolism.state.hunger_penalties.strength = 2
		traveler.provisions[supply] = 1
		var expected := 104.25 if supply == "food" else 120.25
		check(traveler.consume_provision(supply) and traveler.needs.hunger == expected and traveler.needs_text() == "Bloated / Refreshed", supply + " gives only its own relief")
		var stream_before: Dictionary = traveler.gameplay_random.snapshot()
		traveler.wait_minutes(15)
		check(traveler.needs.hunger == expected and traveler.needs_text().begins_with("Starving / ") and traveler.metabolism.penalty("strength") == 2 and traveler.gameplay_random.snapshot() == stream_before, supply + " recovery preserves hunger without new penalty draws")
	var fed = World.new()
	fed.set_secondary_stat("hunger", 16.75)
	fed.set_secondary_stat("digestion", 128)
	check(fed.metabolism.rate_raw("hunger") == 0, "Bloated hunger rate is zero")
	fed.wait_minutes(15)
	check(fed.needs.hunger == 16.75 and fed.metabolism.rate_raw("hunger") == 128, "Fed fraction survives recovery")
	fed.wait_minutes(15)
	check(fed.needs.hunger == 17.25, "Next interval resumes ordinary hunger")
	# Malformed input rejects atomically, including each scalar/state field.
	var good: Dictionary = loaded.save_snapshot()
	before = loaded.save_snapshot()
	for key in good.metabolism:
		var bad := good.duplicate(true); bad.metabolism[key] = null
		write_save(bad)
		check(not loaded.load_game(SAVE) and loaded.save_snapshot() == before, "Null metabolism field rejects atomically: " + key)
	for change in [{"hunger_raw": 65281}, {"hunger_raw": 0.5}, {"hunger_raw": true}, {"digestion": -1}, {"digestion": 255.5}, {"tick_remaining_game_microseconds": 0}, {"tick_remaining_game_microseconds": 900000001}, {"bloating_speed_penalty": 0}, {"extra": 1}, {"rate_context": {"asleep": 1, "hot": false}}]:
		var bad := good.duplicate(true); bad.metabolism.merge(change, true)
		write_save(bad)
		check(not loaded.load_game(SAVE) and loaded.save_snapshot() == before, "Invalid metabolism domain rejects atomically")
	for mutation in ["view", "shadow", "downgrade", "legacy", "owner"]:
		var bad := good.duplicate(true)
		match mutation:
			"view": bad.needs.hunger += 1
			"shadow": bad.character["digestion"] = 0
			"downgrade": bad.version = 9
			"legacy": bad.metabolism_legacy.character_fields["unknown"] = 3
			"owner": bad.metabolism.hunger_penalties.erase("speed")
		write_save(bad)
		check(not loaded.load_game(SAVE) and loaded.save_snapshot() == before, "Invalid envelope: " + mutation)
	# Chapter changes cannot instantiate new survival state or reseed the stream.
	loaded.position = Vector2i(49, 3); loaded.chapter = "city"; loaded.facing = 1
	write_save(loaded.save_snapshot())
	var stationary = World.new()
	check(stationary.load_game(SAVE) and stationary.advance_time(5), "Prepare equivalent chapter travel elapsed time")
	loaded.interact()
	check(loaded.chapter == "dungeon" and loaded.metabolism.snapshot() == stationary.metabolism.snapshot() and loaded.gameplay_random.snapshot() == stationary.gameplay_random.snapshot(), "Chapter entry preserves phase and charges existing five minutes once")
	stationary.advance_time(5)
	loaded.interact()
	check(loaded.chapter == "city" and loaded.metabolism.snapshot() == stationary.metabolism.snapshot(), "Return trip preserves phase")
	# Random-facing link draws follow the frame clock, not an invented arrival time.
	var arrival = configured_world()
	arrival.character.speed_penalty = 0
	arrival.metabolism.state.tick_remaining_game_microseconds = 1
	arrival.chapter = "dungeon"; arrival.position = Vector2i(40, 14); arrival.facing = 2
	if arrival.edge(arrival.position, 2) in [3, 4, 5, 6]: arrival.interact()
	var order_reference = configured_world()
	order_reference.character.speed_penalty = 0
	order_reference.metabolism.state.tick_remaining_game_microseconds = 1
	order_reference.advance_game_microseconds(1)
	var expected_facing: int = order_reference.gameplay_random.next_facing()
	arrival.advance_game_microseconds(1)
	check(arrival.move(arrival.DIRECTIONS[2], false) and arrival.facing == expected_facing, "Penalty draws precede subsequent random-facing arrival")
	check(arrival.gameplay_random.snapshot() == order_reference.gameplay_random.snapshot(), "Arrival and penalty RNG share the saved stream")
	buyer.game_time_advanced.disconnect(buyer.game_time_advanced.get_connections()[0].callable)
	print("S115 metabolism: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
