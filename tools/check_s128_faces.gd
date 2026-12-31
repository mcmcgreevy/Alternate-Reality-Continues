extends SceneTree
const World = preload("res://scripts/original_world.gd")
const INNER := [Vector3i(16,2,0),Vector3i(16,2,2),Vector3i(6,7,1),Vector3i(6,7,3),
	Vector3i(6,8,1),Vector3i(6,8,3),Vector3i(16,12,0),Vector3i(16,12,1),
	Vector3i(16,12,2),Vector3i(16,12,3)]

func _initialize():
	for face in INNER:
		var world = World.new()
		world.position = Vector2i(face.x, face.y)
		world.facing = face.z
		if world.edge(world.position, face.z) != 3 or world.step():
			quit(1)
			return
		world.interact()
		var message: String = world.journal
		var crossed: bool = world.step()
		print(face, " ", message, " ", crossed, " ", world.position)
		if message == "The Arena is not accessible yet." or not crossed or world.position != Vector2i(face.x, face.y) + World.DIRECTIONS[face.z]:
			quit(1)
			return
	quit()
