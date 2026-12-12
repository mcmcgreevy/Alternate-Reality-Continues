extends SceneTree
## Research check of the proposed byte adapter against the existing Godot stream.
## This file is not imported by gameplay and does not add production methods.
const JourneyRandom = preload("res://scripts/journey_random.gd")
var checks := 0

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		push_error(description)
		quit(1)
		assert(false, description)

func draw_byte(stream: RefCounted) -> int:
	return stream.generator.randi() & 255

func _initialize() -> void:
	for seed_value in [1, 1701, 2147483646]:
		var combined = JourneyRandom.new(seed_value)
		var reference = JourneyRandom.new(seed_value)
		for index in range(32):
			var byte_value := draw_byte(combined)
			check(byte_value == (reference.generator.randi() & 255), "Byte must consume exactly one raw draw")
			check(byte_value >= 0 and byte_value <= 255, "Unsigned byte domain")
			check(combined.next_facing() == reference.next_facing(), "Existing facing interleaving preserved")
		var encoded := JSON.stringify(combined.snapshot())
		var restored = JourneyRandom.new(99)
		check(restored.restore(JSON.parse_string(encoded)), "Decimal seed/state JSON round trip")
		for index in range(32):
			check(draw_byte(combined) == draw_byte(restored), "Byte continuation after restore")
			check(combined.next_facing() == restored.next_facing(), "Facing continuation after restore")
		check(combined.snapshot() == restored.snapshot(), "Same final stream state")
	print("S125 RNG contract: %d checks passed; no production adapter installed" % checks)
	quit(0)
