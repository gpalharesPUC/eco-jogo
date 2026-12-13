extends SceneTree
## Capturas para inspeção visual da campanha.

func _initialize() -> void:
	_run()


func _save(path: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(path)
	print("CAPTURED ", path, " ", image.get_size())


func _run() -> void:
	await process_frame
	var game_state := root.get_node("GameState")
	var menu: Node = load("res://scenes/main_menu.tscn").instantiate()
	root.add_child(menu)
	await create_timer(0.8).timeout
	await _save("/tmp/eco-campanha-menu.png")
	menu.queue_free()
	await process_frame

	# Captura do mini tutorial sem save.
	game_state.set("tutorial_seen", false)
	game_state.set("unlocked_level", 1)
	(game_state.get("completed_levels") as Dictionary).clear()
	(game_state.get("shards_by_level") as Dictionary).clear()
	game_state.set("current_level", 1)
	var tutorial_level: Node = load("res://scenes/campaign_level.tscn").instantiate()
	root.add_child(tutorial_level)
	await create_timer(0.45).timeout
	await _save("/tmp/eco-campanha-tutorial.png")
	tutorial_level.call("_finish_tutorial")
	tutorial_level.queue_free()
	await process_frame

	for level_id in [1, 15, 21]:
		game_state.set("current_level", level_id)
		var level: Node = load("res://scenes/campaign_level.tscn").instantiate()
		root.add_child(level)
		await create_timer(0.35).timeout
		level.call("_close_intro")
		var player := level.get("player") as CharacterBody2D
		var positions := {1: Vector2(760.0, 500.0), 15: Vector2(2000.0, 415.0), 21: Vector2(1930.0, 540.0)}
		player.global_position = positions[level_id]
		player.velocity = Vector2.ZERO
		var camera := level.get("camera") as Camera2D
		camera.position = Vector2(player.global_position.x + 80.0, 360.0)
		await create_timer(0.25).timeout
		if level_id == 15:
			level.set("_sequence_progress", 4)
		if level_id == 21:
			var boss: Node = level.get("_boss")
			if boss != null:
				boss.set("_attack_timer", 30.0)
				boss.call("expose_core", 9.0)
		(level.get("echo_system") as Node).call("emit_free_pulse", 0.3 if level_id == 21 else 0.85)
		await create_timer(0.38).timeout
		await _save("/tmp/eco-campanha-fase%d.png" % level_id)
		if level_id == 15:
			(level.get("memory_map") as Control).call("discover_circle", Vector2(2050.0, 400.0), 5000.0)
			level.call("_toggle_map")
			await create_timer(0.25).timeout
			await _save("/tmp/eco-campanha-mapa.png")
		level.queue_free()
		await process_frame
	quit(0)
