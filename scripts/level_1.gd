extends Node2D
## Fase 1 do ECO: "Onde o mundo responde".
##
## Este script costura a experiência: câmera suave, introdução, HUD mínima,
## checkpoints invisíveis, queda/renascimento, sons do corpo do Theo,
## controles de toque e a sequência final com o eco do irmão.

const CHECKPOINTS := [
	{"x": 0.0, "point": Vector2(150.0, 540.0), "objective": "Ouça o caminho."},
	{"x": 610.0, "point": Vector2(655.0, 500.0), "objective": "O eco guarda o que os olhos não veem."},
	{"x": 990.0, "point": Vector2(1035.0, 520.0), "objective": "Cuidado: o silêncio também é um buraco."},
	{"x": 1430.0, "point": Vector2(1485.0, 520.0), "objective": "Você atravessou o vazio."},
	{"x": 1810.0, "point": Vector2(1855.0, 440.0), "objective": "Mais alto. Confie na memória do som."},
	{"x": 2130.0, "point": Vector2(2185.0, 475.0), "objective": "Alguém esteve aqui."},
]

@onready var player: CharacterBody2D = $Player
@onready var echo_system: Node2D = $EchoSystem
@onready var brother_point: Area2D = $BrotherPoint
@onready var camera: Camera2D = $Camera2D
@onready var audio_lab: Node = $AudioLab
@onready var ambience_player: AudioStreamPlayer = $AmbiencePlayer
@onready var body_audio: AudioStreamPlayer2D = $BodyAudio

@onready var eco_label: Label = $HUD/EcoLabel
@onready var charge_back: ColorRect = $HUD/ChargeBack
@onready var charge_fill: ColorRect = $HUD/ChargeFill
@onready var objective_label: Label = $HUD/ObjectiveLabel
@onready var title_label: Label = $HUD/TitleLabel
@onready var subtitle_label: Label = $HUD/SubtitleLabel
@onready var center_message: Label = $HUD/CenterMessage
@onready var prompt_label: Label = $HUD/PromptLabel
@onready var fade_rect: ColorRect = $HUD/FadeRect
@onready var letterbox_top: ColorRect = $HUD/LetterboxTop
@onready var letterbox_bottom: ColorRect = $HUD/LetterboxBottom
@onready var touch_controls: Control = $HUD/TouchControls

var _checkpoint_index := 0
var _respawn_point := Vector2(150.0, 540.0)
var _is_respawning := false
var _ending_started := false
var _camera_target := Vector2(430.0, 392.0)
var _objective_tween: Tween
var _touch_left := false
var _touch_right := false


func _init() -> void:
	_ensure_input_actions()


func _ready() -> void:
	randomize()
	camera.make_current()
	camera.global_position = _camera_target

	echo_system.status_changed.connect(_on_echo_status_changed)
	player.jumped.connect(_on_player_jumped)
	player.landed.connect(_on_player_landed)
	player.stepped.connect(_on_player_stepped)
	player.cane_tapped.connect(_on_player_cane_tapped)
	brother_point.reached.connect(_on_brother_reached)

	_setup_touch_controls()
	_start_ambience()
	_play_intro()


func _process(delta: float) -> void:
	_update_camera(delta)
	_update_checkpoints()

	if player.global_position.y > 795.0 and not _is_respawning and not _ending_started:
		_respawn_after_fall()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
	elif event.is_action_pressed("quit_game"):
		get_tree().quit()
	elif event is InputEventScreenTouch and event.pressed:
		touch_controls.visible = true


func _update_camera(delta: float) -> void:
	if _ending_started:
		_camera_target = Vector2(2185.0, 365.0)
	else:
		var look_ahead := float(player.get("facing")) * 82.0
		_camera_target = Vector2(
			clampf(player.global_position.x + look_ahead, 430.0, 2185.0),
			clampf(player.global_position.y - 118.0, 318.0, 425.0)
		)

	# Câmera com inércia: acompanha sem grudar, como uma respiração.
	var weight := 1.0 - pow(0.0015, delta)
	camera.global_position = camera.global_position.lerp(_camera_target, weight)


func _update_checkpoints() -> void:
	if _ending_started or not player.is_on_floor():
		return
	for i in range(CHECKPOINTS.size() - 1, -1, -1):
		var checkpoint: Dictionary = CHECKPOINTS[i]
		if player.global_position.x >= float(checkpoint["x"]):
			if i > _checkpoint_index:
				_checkpoint_index = i
				_respawn_point = checkpoint["point"]
				_show_objective(String(checkpoint["objective"]))
			break


func _respawn_after_fall() -> void:
	_is_respawning = true
	player.set_controls_locked(true)
	_play_body_sound(audio_lab.call("get_land", 0.25), -13.0, 0.72)

	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, 0.28)
	tween.tween_callback(func() -> void:
		player.respawn_at(_respawn_point)
		camera.global_position = Vector2(
			clampf(_respawn_point.x + 82.0, 430.0, 2185.0),
			clampf(_respawn_point.y - 118.0, 318.0, 425.0)
		)
	)
	tween.tween_interval(0.16)
	tween.tween_property(fade_rect, "color:a", 0.0, 0.42)
	tween.tween_callback(func() -> void:
		player.set_controls_locked(false)
		_is_respawning = false
		# Um eco pequeno e gratuito para Theo se reorientar.
		echo_system.emit_free_pulse(0.22)
	)


func _play_intro() -> void:
	title_label.modulate.a = 0.0
	subtitle_label.modulate.a = 0.0
	prompt_label.modulate.a = 0.0
	center_message.modulate.a = 0.0
	objective_label.modulate.a = 0.0
	letterbox_top.offset_bottom = 54.0
	letterbox_bottom.offset_top = -54.0

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(title_label, "modulate:a", 1.0, 1.15).set_delay(0.35)
	tween.tween_property(subtitle_label, "modulate:a", 0.92, 1.2).set_delay(1.05)
	tween.chain()
	tween.tween_interval(1.65)
	tween.set_parallel(true)
	tween.tween_property(title_label, "modulate:a", 0.0, 0.9)
	tween.tween_property(subtitle_label, "modulate:a", 0.0, 0.9)
	tween.tween_property(letterbox_top, "offset_bottom", 0.0, 1.0)
	tween.tween_property(letterbox_bottom, "offset_top", 0.0, 1.0)
	tween.chain()
	tween.tween_callback(func() -> void:
		if _ending_started:
			return
		_show_objective("Ouça o caminho.")
		prompt_label.text = "A/D ou setas: andar   •   W/↑: pular   •   ESPAÇO: eco   •   segure para eco forte"
		var prompt_tween := create_tween()
		prompt_tween.tween_property(prompt_label, "modulate:a", 0.72, 0.7)
		prompt_tween.tween_interval(5.2)
		prompt_tween.tween_property(prompt_label, "modulate:a", 0.0, 1.0)
		# Primeiro eco automático, bem fraco: o jogador entende a linguagem.
		echo_system.emit_free_pulse(0.0)
	)


func _on_brother_reached() -> void:
	if _ending_started:
		return
	_ending_started = true
	player.set_controls_locked(true)
	player.velocity = Vector2.ZERO
	player.set("facing", 1.0)
	brother_point.activate()
	_show_objective("")
	prompt_label.modulate.a = 0.0

	# Barras de cinema voltam devagar.
	var bars := create_tween()
	bars.set_parallel(true)
	bars.tween_property(letterbox_top, "offset_bottom", 58.0, 1.15)
	bars.tween_property(letterbox_bottom, "offset_top", -58.0, 1.15)

	await get_tree().create_timer(0.75).timeout

	# O eco vem do irmão e atravessa Theo: o mundo responde de volta.
	var brother_origin := brother_point.global_position + Vector2(76.0, -72.0)
	echo_system.emit_from(brother_origin, 560.0, 3.1, 1.0)
	_play_positional_sound(
		audio_lab.call("get_brother_call"),
		brother_origin,
		-7.0,
		1.0
	)

	center_message.text = "“Theo!”"
	var message_tween := create_tween()
	message_tween.tween_property(center_message, "modulate:a", 1.0, 0.85)
	message_tween.tween_interval(1.55)
	message_tween.tween_property(center_message, "modulate:a", 0.0, 0.75)
	message_tween.tween_callback(func() -> void:
		center_message.text = "Você está perto... continue ouvindo."
		var second := create_tween()
		second.tween_property(center_message, "modulate:a", 0.96, 0.9)
		second.tween_interval(2.4)
		second.tween_callback(func() -> void:
			prompt_label.text = "Fim da Fase 1   •   R: ouvir de novo"
			var prompt := create_tween()
			prompt.tween_property(prompt_label, "modulate:a", 0.78, 0.8)
		)
	)


func _show_objective(text: String) -> void:
	if _objective_tween != null and _objective_tween.is_valid():
		_objective_tween.kill()
	objective_label.text = text
	if text.is_empty():
		_objective_tween = create_tween()
		_objective_tween.tween_property(objective_label, "modulate:a", 0.0, 0.5)
		return
	_objective_tween = create_tween()
	_objective_tween.tween_property(objective_label, "modulate:a", 0.82, 0.55)
	_objective_tween.tween_interval(3.4)
	_objective_tween.tween_property(objective_label, "modulate:a", 0.34, 1.0)


func _on_echo_status_changed(text: String, charge: float, ready: bool) -> void:
	eco_label.text = text
	eco_label.modulate = Color(1.0, 1.0, 1.0, 0.92) if ready else Color(0.72, 0.78, 0.88, 0.78)
	charge_fill.size.x = charge_back.size.x * clampf(charge, 0.0, 1.0)
	charge_fill.color = Color(1.0, 1.0, 1.0, 0.88) if ready else Color(0.72, 0.80, 0.94, 0.72)


func _start_ambience() -> void:
	ambience_player.stream = audio_lab.call("get_ambience")
	ambience_player.volume_db = -25.0
	ambience_player.play()


func _on_player_jumped() -> void:
	_play_body_sound(audio_lab.call("get_jump"), -17.0, randf_range(0.96, 1.05))


func _on_player_landed(strength: float) -> void:
	_play_body_sound(audio_lab.call("get_land", strength), lerpf(-19.0, -10.0, strength),
		lerpf(1.08, 0.82, strength))


func _on_player_stepped() -> void:
	_play_body_sound(audio_lab.call("get_footstep"), -24.0, randf_range(0.92, 1.08))


func _on_player_cane_tapped() -> void:
	_play_body_sound(audio_lab.call("get_cane_tap"), -21.0, randf_range(0.95, 1.07))


func _play_body_sound(stream: AudioStream, volume_db: float, pitch: float) -> void:
	_play_positional_sound(stream, player.global_position + Vector2(0.0, -24.0), volume_db, pitch)


func _play_positional_sound(
	stream: AudioStream,
	world_position: Vector2,
	volume_db: float,
	pitch: float
) -> void:
	body_audio.global_position = world_position
	body_audio.stream = stream
	body_audio.volume_db = volume_db
	body_audio.pitch_scale = pitch
	body_audio.play()


func _setup_touch_controls() -> void:
	touch_controls.visible = DisplayServer.is_touchscreen_available()
	var left_button := touch_controls.get_node("LeftButton") as Button
	var right_button := touch_controls.get_node("RightButton") as Button
	var jump_button := touch_controls.get_node("JumpButton") as Button

	left_button.button_down.connect(func() -> void:
		_touch_left = true
		_update_touch_axis()
	)
	left_button.button_up.connect(func() -> void:
		_touch_left = false
		_update_touch_axis()
	)
	right_button.button_down.connect(func() -> void:
		_touch_right = true
		_update_touch_axis()
	)
	right_button.button_up.connect(func() -> void:
		_touch_right = false
		_update_touch_axis()
	)
	jump_button.button_down.connect(func() -> void:
		player.queue_touch_jump()
	)


func _update_touch_axis() -> void:
	var axis := 0.0
	if _touch_left:
		axis -= 1.0
	if _touch_right:
		axis += 1.0
	player.set_touch_axis(axis)


func _ensure_input_actions() -> void:
	# O project.godot já traz as ações; isto é uma rede de segurança para o
	# jogo continuar rodando se alguém apagar uma ação sem querer.
	_add_key_action("move_left", [KEY_A, KEY_LEFT])
	_add_key_action("move_right", [KEY_D, KEY_RIGHT])
	_add_key_action("jump", [KEY_W, KEY_UP])
	_add_key_action("echo", [KEY_SPACE])
	_add_key_action("restart", [KEY_R])
	_add_key_action("quit_game", [KEY_ESCAPE])


func _add_key_action(action_name: StringName, keys: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for key in keys:
		var already_exists := false
		for existing_event in InputMap.action_get_events(action_name):
			if existing_event is InputEventKey:
				var key_event := existing_event as InputEventKey
				if key_event.physical_keycode == key or key_event.keycode == key:
					already_exists = true
					break
		if not already_exists:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action_name, event)
