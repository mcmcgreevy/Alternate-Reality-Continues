extends SceneTree
const World = preload("res://scripts/original_world.gd")
var failures := 0
var checks := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func walk(world, path: Array) -> bool:
	for next_cell in path:
		var direction: int = World.DIRECTIONS.find(next_cell - world.position)
		if direction < 0: return false
		world.facing = direction
		if world.examinable_boundary(world.position, direction): world.interact()
		if not world.step() or world.position != next_cell: return false
	return true

func _initialize() -> void:
	for target in [Vector2i(8,27), Vector2i(9,27)]:
		var world = World.new()
		world.position = Vector2i(35,36)
		var outward: Array = world.find_route(target)
		check(not outward.is_empty() and walk(world, outward) and world.position == target, "Actual outward route reaches each approach")
		var home: Array = world.find_route(Vector2i(35,36))
		check(not home.is_empty() and walk(world, home) and world.position == Vector2i(35,36), "Actual return route preserves travel")
	# The held candidate remains directional and unmodified; lack of incoming
	# access is evidence for later review, not permission to change map topology.
	var world = World.new()
	world.position = Vector2i(35,36)
	check(world.find_route(Vector2i(26,12)).is_empty(), "Held incoming route remains unsupported")
	world.position = Vector2i(26,12)
	world.facing = 2
	world.interact()
	check(world.door_open(world.position, 2) and not world.door_open(Vector2i(26,13), 0), "Held pair stays independent")
	print("S126 access: %d checks, %d failures" % [checks, failures])
	quit(failures)
