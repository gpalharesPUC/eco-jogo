extends SceneTree
## Teste automático da campanha de 21 fases.
##
## Rode com:
## godot --headless --path . --script res://tests/campaign_smoke_test.gd
##
## Ele instancia cada fase, confere visão/eco, mapa, puzzles, plataformas,
## áudio procedural e conclusão. Não substitui o playtest humano, mas evita
## entregar fase quebrada ou impossível de concluir por erro de código.

var failures: Array[String] = []


func _initialize() -> void:
	_run()


func _check(condition: bool, message: String) -> void:
	if condition:
		print("[OK] ", message)
	else:
		failures.append(message)
		printerr("[FALHA] ", message)


func _run() -> void:
	await process_frame
	var game_state := root.get_node_or_null("GameState")
	_check(game_state != null, "autoload GameState existe")
	if game_state == null:
		_finish()
		return

	var menu_scene: PackedScene = load("res://scenes/main_menu.tscn")
	_check(menu_scene != null, "menu principal carrega")
	var menu := menu_scene.instantiate()
	root.add_child(menu)
	await process_frame
	await process_frame
	_check(menu.get_child_count() > 0, "menu monta interface")
	menu.queue_free()
	await process_frame

	# Regressão v0.4.3: nenhuma parede alta pode ficar antes do objetivo,
	# senão a fase fica impossível de finalizar (bug das fases 5 a 10).
	var level_data: GDScript = load("res://scripts/level_data.gd")
	for summary in level_data.call("get_all_summaries"):
		var data: Dictionary = level_data.call("get_level", int(summary["id"]))
		var goal: Vector2 = data["goal"]
		var blocked := false
		for platform in data["platforms"]:
			var pos: Vector2 = platform["position"]
			var size: Vector2 = platform["size"]
			if size.x <= 60.0 and size.y >= 200.0 \
					and pos.x < goal.x and pos.x > goal.x - 400.0 \
					and pos.y - size.y * 0.5 < goal.y - 130.0:
				blocked = true
		_check(not blocked, "Fase %d: objetivo alcançável, sem parede antes dele" % int(summary["id"]))

	# Mini tutorial só sem jogo salvo/progresso.
	game_state.set("tutorial_seen", false)
	game_state.set("unlocked_level", 1)
	(game_state.get("completed_levels") as Dictionary).clear()
	(game_state.get("shards_by_level") as Dictionary).clear()
	game_state.set("current_level", 1)
	var tutorial_level: Node = load("res://scenes/campaign_level.tscn").instantiate()
	root.add_child(tutorial_level)
	await process_frame
	await process_frame
	_check(bool(tutorial_level.call("debug_state")["tutorial_active"]),
		"sem save: mini tutorial aparece antes da Fase 1")
	tutorial_level.call("_finish_tutorial")
	await process_frame
	_check(not bool(tutorial_level.call("debug_state")["tutorial_active"]),
		"mini tutorial fecha e libera a Fase 1")
	tutorial_level.queue_free()
	await process_frame

	var expected_vision: Array = [0.85, 0.62, 0.38, 0.16, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	for level_id in range(1, 22):
		game_state.set("current_level", level_id)
		var scene: PackedScene = load("res://scenes/campaign_level.tscn")
		var level := scene.instantiate()
		root.add_child(level)
		await physics_frame
		await physics_frame
		await process_frame

		var state: Dictionary = level.call("debug_state")
		_check(int(state["level_id"]) == level_id, "fase %d abre" % level_id)
		_check(absf(float(state["vision"]) - expected_vision[level_id - 1]) < 0.001,
			"fase %d tem visão %d%%" % [level_id, int(expected_vision[level_id - 1] * 100.0)])

		var player := level.get("player") as CharacterBody2D
		_check(player != null, "fase %d tem Theo" % level_id)
		# Fecha introdução e deixa Theo assentar no chão.
		level.call("_close_intro")
		for i in 10:
			await physics_frame
		_check(player.is_on_floor(), "fase %d: Theo começa apoiado" % level_id)

		# Eco revela e alimenta o mapa.
		var echo_system: Node = level.get("echo_system")
		echo_system.call("emit_free_pulse", 0.8)
		await process_frame
		var memory_map: Control = level.get("memory_map")
		_check(int(memory_map.get("discovered_platforms").size()) > 0,
			"fase %d: eco desenha plataformas no mapa" % level_id)
		level.call("_toggle_map")
		await process_frame
		_check(bool(level.call("debug_state")["map_open"]), "fase %d: mapa abre" % level_id)
		level.call("_toggle_map")

		# Anda e pula sem travar.
		var start_x := player.global_position.x
		Input.action_press("move_right")
		for i in 18:
			await physics_frame
		Input.action_release("move_right")
		_check(player.global_position.x > start_x + 35.0, "fase %d: Theo anda" % level_id)
		player.velocity.y = -520.0
		await physics_frame
		_check(not player.is_on_floor(), "fase %d: Theo sai do chão ao pular" % level_id)
		for i in 25:
			await physics_frame

		# Puzzles: sequência, portas e plataformas móveis.
		if level_id in [3, 5, 6, 7, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20]:
			var interactables: Dictionary = level.get("_interactables")
			var sequence_bells: Array = []
			for interactable in interactables.values():
				if String(interactable.get("kind")) == "sequence":
					sequence_bells.append(interactable)
			sequence_bells.sort_custom(func(a: Node, b: Node) -> bool:
				return int(a.get("sequence_index")) < int(b.get("sequence_index"))
			)
			for bell in sequence_bells:
				level.call("_handle_sequence_bell", bell)
				await process_frame
			_check(bool(level.call("debug_state")["sequence_complete"]),
				"fase %d: sequência de sinos conclui" % level_id)
		level.call("debug_complete_puzzles")
		await process_frame
		_check(bool(level.call("debug_state")["doors_open"]),
			"fase %d: portões abrem" % level_id)
		if level_id in [7, 8, 9, 10, 12, 13, 15, 17, 18, 19, 20, 21]:
			var temps: Dictionary = level.get("_temporary_platforms")
			_check(not temps.is_empty() and bool(temps.values()[0].call("is_active")),
				"fase %d: plataforma temporária ativa" % level_id)
		if level_id in [8, 10, 12, 15, 16, 18, 20, 21]:
			var winds: Array = level.get("_wind_zones")
			_check(not winds.is_empty(), "fase %d: zona de vento existe" % level_id)
			player.global_position = winds[0].global_position
			level.call("_update_wind")
			_check(absf((player.get("wind_force") as Vector2).x) > 1.0,
				"fase %d: vento empurra Theo" % level_id)

		# Áudio dos puzzles gera amostras audíveis.
		var audio_lab: Node = level.get("audio_lab")
		for stream_name in ["get_bell", "get_success", "get_error", "get_shard", "get_door"]:
			var stream: AudioStreamWAV
			if stream_name == "get_bell":
				stream = audio_lab.call(stream_name, "metal", 1)
			else:
				stream = audio_lab.call(stream_name)
			_check(stream != null and stream.data.size() > 1000,
				"fase %d: áudio %s gera dados" % [level_id, stream_name])

		if level_id in [11, 13, 17, 19, 20]:
			_check(int(level.call("debug_state")["enemies"]) > 0,
				"fase %d: sombras inimigas existem" % level_id)
		if level_id in [13, 16, 17, 18, 19, 20]:
			_check(int(level.call("debug_state")["silence_zones"]) > 0,
				"fase %d: zona de silêncio existe" % level_id)
		if level_id == 21:
			_check(bool(level.call("debug_state")["boss_defeated"]),
				"fase 21: boss pode ser derrotado")

		# Conclusão e desbloqueio.
		level.call("_complete_level")
		await process_frame
		_check(bool(level.call("debug_state")["completed"]),
			"fase %d: conclusão registra" % level_id)
		_check(int(game_state.get("unlocked_level")) >= mini(level_id + 1, 21),
			"fase %d: próxima fase desbloqueia" % level_id)

		level.queue_free()
		await process_frame
		await physics_frame

	_finish()


func _finish() -> void:
	if failures.is_empty():
		print("ECO_CAMPAIGN_SMOKE_OK")
		quit(0)
	else:
		printerr("ECO_CAMPAIGN_SMOKE_FAILED: ", failures)
		quit(1)
