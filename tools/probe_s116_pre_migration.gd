extends SceneTree
## Historical loader observation for main caf3deb. No player saves or disk writes.
const World = preload("res://scripts/original_world.gd")

func _initialize():
	var world = World.new()
	world.character.stat_display = {}
	var count := 0
	for version in range(3,11):
		for value in [null, 0.1, 40.5, 255.5, 1000000]:
			var data: Dictionary = world.save_snapshot()
			data.version = version
			if version < 10:
				data.erase("metabolism")
				data.erase("metabolism_legacy")
			if version < 9: data.erase("city_geometry_revision")
			if version < 8: data.erase("gameplay_random")
			if version < 7: data.erase("effects")
			if version < 5: data.erase("clock")
			if value != null:
				data.character.fatigue = value
				data.character.fatigue_rate = 123.25
			var checked: Dictionary = world._validated_save(JSON.parse_string(JSON.stringify(data, "", true, true)))
			if checked.is_empty() or checked.data.character.get("fatigue") != value or (value != null and checked.data.character.fatigue_rate != 123.25):
				push_error(str([version,value]))
				quit(1)
				return
			count += 1
	print(count, " legacy fatigue validation cases passed")
	quit()
