extends SceneTree
## Teste rápido de desenvolvimento (não roda no F5 normal).
##
## Exemplo:
## godot --headless --path . --script res://tests/smoke_test.gd
##
## Ele abre a Fase 1, confere chão/movimento/pulo/eco/áudios/checkpoints
## e dispara o final. Se algo falhar, imprime ECO_TEST_FAIL e sai com erro.

var _failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var packed_scene := load("res://scenes/level_1.tscn") as PackedScene
	_check(packed_scene != null, "cena principal carrega")
	if packed_scene == null:
		_finish()
		return

	var level := packed_scene.instantiate()
	root.add_child(level)
	await _wait_seconds(0.65)

	var player := level.get_node("Player") as CharacterBody2D
	var echo_system := level.get_node("EchoSystem")
	var audio_lab := level.get_node("AudioLab")
	var brother_point := level.get_node("BrotherPoint")

	_check(player.is_on_floor(), "Theo começa apoiado no chão")
	_check(InputMap.has_action("echo"), "ação de eco existe")
	_check(InputMap.has_action("jump"), "ação de pulo existe")

	# Áudios procedurais precisam ter dados e não ser silêncio puro.
	_check_audio(audio_lab.call("get_click", 0.0), "clique do eco")
	_check_audio(audio_lab.call("get_click", 1.0), "clique forte do eco")
	for material_name in ["pedra", "madeira", "terra", "folhas", "metal"]:
		_check_audio(audio_lab.call("get_echo_return", material_name),
			"retorno de " + material_name)
	_check_audio(audio_lab.call("get_brother_call"), "chamada do irmão")
	_check_audio(audio_lab.call("get_ambience"), "ambiente")

	# Eco forte alcança superfícies e cenário.
	echo_system.call("emit_free_pulse", 1.0)
	await _wait_seconds(0.42)
	var revealed_surfaces := 0
	for surface in get_nodes_in_group("echo_surfaces"):
		if not (surface.get("_pulses") as Array).is_empty():
			revealed_surfaces += 1
	_check(revealed_surfaces >= 2, "eco revela superfícies")
	await _maybe_screenshot("eco")

	# Movimento horizontal.
	var start_x := player.global_position.x
	Input.action_press("move_right")
	await _wait_seconds(0.55)
	Input.action_release("move_right")
	_check(player.global_position.x > start_x + 45.0, "Theo anda para a direita")

	# Pulo.
	await _wait_seconds(0.35)
	var start_y := player.global_position.y
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	Input.action_release("jump")
	await _wait_seconds(0.22)
	_check(player.global_position.y < start_y - 18.0, "Theo pula")

	# Cada trecho principal precisa sustentar o jogador.
	var checkpoints: Array[Vector2] = [
		Vector2(655.0, 500.0),
		Vector2(1035.0, 520.0),
		Vector2(1485.0, 520.0),
		Vector2(1855.0, 440.0),
		Vector2(2185.0, 475.0),
	]
	for checkpoint in checkpoints:
		player.call("respawn_at", checkpoint)
		await _wait_seconds(0.28)
		_check(player.is_on_floor(), "checkpoint sustenta Theo em %s" % str(checkpoint))

	# Final: entrar no ponto do irmão trava o controle e inicia a sequência.
	player.call("respawn_at", Vector2(2385.0, 475.0))
	await _wait_seconds(0.45)
	_check(bool(level.get("_ending_started")), "sequência final inicia")
	_check(bool(player.get("controls_locked")), "controles travam no final")
	await _wait_seconds(1.15)
	var center_message := level.get_node("HUD/CenterMessage") as Label
	_check(center_message.text.contains("Theo"), "texto do irmão aparece")
	await _maybe_screenshot("final")

	_finish()


func _wait_seconds(seconds: float) -> void:
	await create_timer(seconds).timeout


func _maybe_screenshot(name: String) -> void:
	for arg in OS.get_cmdline_user_args():
		var prefix := "--eco-screenshot-" + name + "="
		if arg.begins_with(prefix):
			var path := arg.trim_prefix(prefix)
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			var error := image.save_png(path)
			_check(error == OK, "captura salva em " + path)


func _check_audio(stream: AudioStreamWAV, label: String) -> void:
	_check(stream != null and stream.data.size() > 1000, label + " gera áudio")
	if stream == null:
		return
	var peak := 0
	var step := maxi(2, stream.data.size() / 400)
	if step % 2 == 1:
		step += 1
	for i in range(0, stream.data.size() - 1, step):
		peak = maxi(peak, absi(stream.data.decode_s16(i)))
	_check(peak > 250, label + " não é silêncio")


func _check(condition: bool, label: String) -> void:
	if condition:
		print("ECO_TEST_OK: ", label)
	else:
		_failures.append(label)
		push_error("ECO_TEST_FAIL: " + label)


func _finish() -> void:
	if _failures.is_empty():
		print("ECO_TEST_PASS")
		quit(0)
	else:
		print("ECO_TEST_FAILED: ", _failures)
		quit(1)
