extends SceneTree
## Benchmark simples: mede FPS médio em fases representativas.

func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var game_state := root.get_node("GameState")
	for level_id in [1, 17, 21]:
		game_state.set("current_level", level_id)
		var level: Node = load("res://scenes/campaign_level.tscn").instantiate()
		root.add_child(level)
		await create_timer(0.5).timeout
		level.call("_close_intro")
		var player := level.get("player") as CharacterBody2D
		Input.action_press("move_right")
		var frames := 0
		var start := Time.get_ticks_msec()
		while Time.get_ticks_msec() - start < 4000:
			await process_frame
			frames += 1
			if frames % 48 == 0:
				(level.get("echo_system") as Node).call("emit_free_pulse", 0.8)
			if player.global_position.y > 760.0:
				player.global_position = Vector2(300.0, 500.0)
				player.velocity = Vector2.ZERO
		Input.action_release("move_right")
		var elapsed := float(Time.get_ticks_msec() - start) / 1000.0
		print("ECO_PERF level=%d frames=%d seconds=%.2f fps=%.1f draw_calls=%d objects=%d" % [
			level_id,
			frames,
			elapsed,
			float(frames) / elapsed,
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		])
		level.queue_free()
		await process_frame
	quit(0)
