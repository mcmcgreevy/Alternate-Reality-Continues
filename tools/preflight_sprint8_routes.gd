extends SceneTree
## Sprint 8 feasibility only. Walk the current City without granting access.
const World = preload("res://scripts/original_world.gd")

func _initialize():
	for approach in [Vector3i(25,8,3), Vector3i(16,1,2), Vector3i(5,7,1), Vector3i(5,8,1), Vector3i(16,13,0)]:
		var world = World.new()
		world.position = Vector2i(35,36)
		var target := Vector2i(approach.x,approach.y)
		var path: Array = world.find_route(target)
		for next in path:
			world.facing = world.DIRECTIONS.find(next - world.position)
			if world.examinable_boundary(world.position,world.facing):
				world.interact()
			if not world.step() or world.position != next:
				push_error(str([target,world.position,next]))
				quit(1)
				return
		world.facing = approach.z
		if world.position != target or world.edge(target,world.facing) != 38:
			push_error(str(target))
			quit(1)
			return
		world.interact()
		var message: String = world.journal
		if world.step() or world.position != target or world.facing != approach.z:
			push_error(str(approach))
			quit(1)
			return
		print(approach, " steps ", path.size(), " / ", message, " / ", world.journal)
	quit()
