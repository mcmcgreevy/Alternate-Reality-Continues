extends SceneTree
var checks := 0
var failures := 0

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.start_at_title = false  # Existing-journey fixture; creation has its own suite.
	root.add_child(scene)
	scene.set_process(false)
	check(scene.world.primary_stats_text() == "STR 12     STA 12", "Existing stat labels hide unrevealed Speed")
	scene.world.set_stat_base("strength", 13.75)
	scene.world.set_stat_modifiers("strength", 5, 2)
	check(scene.world.primary_stats_text().begins_with("STR 16"), "HUD uses effective value, not fractional base")
	scene.world.set_stat_display({"strength": 100, "hp": 500})
	check(scene.world.primary_stats_text().begins_with("STR 100") and scene.world.displayed_hit_points() == 500, "Presentation values reach HUD")
	check(scene.world.stat_snapshot("strength").effective == 16 and scene.world.character.hp == 24, "Presentation leaves gameplay values intact")
	check(not scene.world.primary_stats_text().contains("SPD"), "Normal UI hides Speed before reveal")
	scene.world.character.speed_revealed = true
	scene.world.apply_stat_actions([{"target": "speed_bonus", "operation": "add", "operand_width": 1, "block_count": 1, "block_gap": 0, "parameter": 5}])
	check(not scene.world.primary_stats_text().contains("SPD") and scene.world.stat_snapshot("speed").effective == 18, "Speed action remains effective without exposing SPD after reveal")
	check(scene.font.get_string_size(scene.world.primary_stats_text(), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x <= 218, "Stat line fits its panel")
	if "--capture" in OS.get_cmdline_user_args():
		scene.queue_redraw()
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tools/reference/s08-stats.png")
	scene.world.set_stat_display({})
	check(scene.world.primary_stats_text().begins_with("STR 16") and scene.world.displayed_hit_points() == 24, "Clearing presentation returns HUD to actual stats")
	scene.music.stop()
	scene.music.stream = null
	scene.queue_free()
	await process_frame
	await process_frame
	print("S08 scene: %d checks, %d failures" % [checks, failures])
	quit(failures)
