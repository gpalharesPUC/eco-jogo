extends Node2D
## Construtor/controlador das 21 fases do ECO.
##
## A mesma base monta todas as fases a partir de level_data.gd:
## visão que apaga, mapa da memória, sinos, portas, plataformas móveis,
## fragmentos, checkpoints, HUD e sequência do irmão.

const LevelData := preload("res://scripts/level_data.gd")
const PlayerScript := preload("res://scripts/player.gd")
const EchoSystemScript := preload("res://scripts/echo_system.gd")
const EchoSurfaceScript := preload("res://scripts/echo_surface.gd")
const EchoBackdropScript := preload("res://scripts/echo_backdrop.gd")
const EchoInteractableScript := preload("res://scripts/echo_interactable.gd")
const EchoDoorScript := preload("res://scripts/echo_door.gd")
const MovingPlatformScript := preload("res://scripts/moving_platform.gd")
const TemporaryPlatformScript := preload("res://scripts/temporary_platform.gd")
const WindZoneScript := preload("res://scripts/wind_zone.gd")
const ShadowEnemyScript := preload("res://scripts/shadow_enemy.gd")
const SilenceZoneScript := preload("res://scripts/silence_zone.gd")
const BossGuardianScript := preload("res://scripts/boss_guardian.gd")
const BrotherActorScript := preload("res://scripts/brother_actor.gd")
const BrotherPointScript := preload("res://scripts/brother_point.gd")
const ProceduralAudioScript := preload("res://scripts/procedural_audio.gd")
const VisionOverlayScript := preload("res://scripts/vision_overlay.gd")
const MemoryMapScript := preload("res://scripts/memory_map.gd")
const VignetteScript := preload("res://scripts/vignette.gd")

var level_id := 1
var data: Dictionary = {}
var player: CharacterBody2D
var echo_system: Node2D
var camera: Camera2D
var audio_lab: Node
var memory_map: Control
var brother_point: Area2D

var _doors: Dictionary = {}
var _moving_platforms: Dictionary = {}
var _temporary_platforms: Dictionary = {}
var _wind_zones: Array = []
var _wind_message_shown := false
var _enemies: Array = []
var _silence_zones: Array = []
var _silence_message_shown := false
var _boss: Node2D
var _boss_bells_lit := 0
var _hazard_invuln_timer := 0.0
var _cutscene := false
var _interactables: Dictionary = {}
var _checkpoint_index := 0
var _respawn_point := Vector2.ZERO
var _sequence_progress := 0
var _sequence_complete := false
var _shards_collected := 0
var _map_open := false
var _paused := false
var _completed := false
var _ending := false
var _time := 0.0
var _message_timer := 0.0
var _intro_timer := 0.0
var _tutorial_index := 0
var _pending_sequence_bells: Array = []
var _discover_timer := 0.0
var _fps_label: Label
var _fps_timer := 0.0
var _camera_target := Vector2.ZERO
var _backdrop: Node2D
var _foreground: Node2D

var _hud_layer: CanvasLayer
var _phase_label: Label
var _vision_label: Label
var _objective_label: Label
var _message_label: Label
var _echo_label: Label
var _echo_bar: ColorRect
var _echo_bar_bg: ColorRect
var _intro_panel: PanelContainer
var _intro_title: Label
var _intro_text: Label
var _pause_panel: PanelContainer
var _complete_panel: PanelContainer
var _complete_title: Label
var _complete_text: Label
var _next_button: Button
var _touch_controls: Array[Button] = []
var _boss_label: Label
var _boss_bar_bg: ColorRect
var _boss_bar: ColorRect
var _tutorial_panel: PanelContainer
var _tutorial_title: Label
var _tutorial_text: Label
var _tutorial_step_label: Label
var _tutorial_next_button: Button
var _tutorial_step := 0
var _tutorial_active := false


func _ready() -> void:
	_ensure_input_actions()
	level_id = GameState.current_level
	data = LevelData.get_level(level_id)
	_respawn_point = data["start"]
	_build_world()
	_build_hud()
	if level_id == 1 and GameState.needs_tutorial():
		_show_tutorial()
	else:
		_show_intro()
	_update_objective(String(data["objective"]))
	_discover_around_player(true)


func _ensure_input_actions() -> void:
	_ensure_action("map", [KEY_M, KEY_TAB])
	_ensure_action("pause_game", [KEY_P, KEY_ESCAPE])
	_ensure_action("menu", [KEY_F1])
	_ensure_action("hint", [KEY_H])


func _ensure_action(action_name: String, keys: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for key in keys:
		var exists := false
		for event in InputMap.action_get_events(action_name):
			if event is InputEventKey and (event as InputEventKey).physical_keycode == key:
				exists = true
		if not exists:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action_name, event)


func _build_world() -> void:
	# Céu em gradiente por fase. Na Fase 5, preto absoluto.
	var sky_layer := CanvasLayer.new()
	sky_layer.layer = -10
	add_child(sky_layer)
	var sky := Polygon2D.new()
	sky.polygon = PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1152.0, 0.0),
		Vector2(1152.0, 648.0), Vector2(0.0, 648.0),
	])
	sky.vertex_colors = PackedColorArray([
		data["sky_top"], data["sky_top"],
		data["sky_bottom"], data["sky_bottom"],
	])
	sky_layer.add_child(sky)

	audio_lab = ProceduralAudioScript.new()
	audio_lab.name = "ProceduralAudio"
	add_child(audio_lab)
	audio_lab.call_deferred("prewarm_common_sounds")

	_backdrop = _make_backdrop(0, -20)
	add_child(_backdrop)

	# Plataformas fixas.
	for platform_data in data["platforms"]:
		var surface: StaticBody2D = EchoSurfaceScript.new()
		surface.position = platform_data["position"]
		surface.set("size", platform_data["size"])
		surface.set("material_name", platform_data["material"])
		surface.set("detail_seed", platform_data["seed"])
		surface.set("decoration_amount", platform_data["decoration"])
		surface.set("vision_amount", data["vision"])
		surface.set("theme_tint", data["theme"])
		surface.collision_layer = 1
		surface.collision_mask = 0
		add_child(surface)

	# Portas e plataformas móveis.
	for door_data in data["doors"]:
		var door: StaticBody2D = EchoDoorScript.new()
		door.call("setup", door_data, data["vision"], data["theme"])
		add_child(door)
		_doors[String(door_data["id"])] = door
	for moving_data in data["moving_platforms"]:
		var moving: AnimatableBody2D = MovingPlatformScript.new()
		moving.call("setup", moving_data, data["vision"], data["theme"])
		add_child(moving)
		_moving_platforms[String(moving_data["id"])] = moving
	for temp_data in data.get("temporary_platforms", []):
		var temp: StaticBody2D = TemporaryPlatformScript.new()
		temp.call("setup", temp_data, data["theme"])
		temp.collision_layer = 1
		temp.collision_mask = 0
		temp.z_index = 4
		add_child(temp)
		_temporary_platforms[String(temp_data["id"])] = temp
	for wind_data in data.get("wind_zones", []):
		var wind: Node2D = WindZoneScript.new()
		wind.call("setup", wind_data, data["theme"])
		wind.z_index = 3
		add_child(wind)
		_wind_zones.append(wind)

	# Theo.
	player = PlayerScript.new()
	player.name = "Theo"
	player.position = data["start"]
	player.collision_layer = 2
	player.collision_mask = 1
	player.z_index = 10
	var player_collision := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 13.0
	capsule.height = 54.0
	player_collision.shape = capsule
	player_collision.position = Vector2(0.0, -27.0)
	player.add_child(player_collision)
	player.call("set_vision_amount", data["vision"])
	add_child(player)
	player.connect("jumped", _on_player_jumped)
	player.connect("landed", _on_player_landed)
	player.connect("stepped", _on_player_stepped)
	player.connect("cane_tapped", _on_player_cane_tapped)

	# Interagíveis depois do player para descoberta visual funcionar.
	for interactable_data in data["interactables"]:
		var interactable: Area2D = EchoInteractableScript.new()
		interactable.call("setup", interactable_data, data["vision"], data["theme"])
		interactable.z_index = 6
		add_child(interactable)
		_interactables[String(interactable_data["id"])] = interactable
		interactable.connect("activated", _on_interactable_activated)
		interactable.connect("discovered", _on_interactable_discovered)
		interactable.connect("collected", _on_shard_collected)

	# Objetivo / irmão.
	brother_point = BrotherPointScript.new()
	brother_point.name = "PontoDoIrmao"
	brother_point.position = data["goal"]
	brother_point.set("vision_amount", data["vision"])
	brother_point.set("theme_color", data["theme"])
	brother_point.collision_layer = 4
	brother_point.collision_mask = 2
	var goal_collision := CollisionShape2D.new()
	var goal_shape := RectangleShape2D.new()
	goal_shape.size = Vector2(92.0, 150.0)
	goal_collision.shape = goal_shape
	goal_collision.position = Vector2(25.0, -70.0)
	brother_point.add_child(goal_collision)
	brother_point.z_index = 5
	add_child(brother_point)
	brother_point.connect("reached", _on_goal_reached)

	for enemy_data in data.get("enemies", []):
		var enemy: Area2D = ShadowEnemyScript.new()
		enemy.call("setup", enemy_data, data["theme"])
		enemy.z_index = 7
		add_child(enemy)
		_enemies.append(enemy)
		enemy.connect("hit_player", _on_enemy_hit_player)
	for silence_data in data.get("silence_zones", []):
		var silence: Node2D = SilenceZoneScript.new()
		silence.call("setup", silence_data)
		silence.z_index = 2
		add_child(silence)
		_silence_zones.append(silence)
	if data.has("boss"):
		_boss = BossGuardianScript.new()
		_boss.call("setup", data["boss"], data["theme"])
		_boss.z_index = 8
		add_child(_boss)
		_boss.connect("damaged", _on_boss_damaged)
		_boss.connect("defeated", _on_boss_defeated)
		_boss.connect("state_changed", _update_boss_hud)

	_foreground = _make_backdrop(1, 18)
	add_child(_foreground)

	# Eco.
	echo_system = EchoSystemScript.new()
	echo_system.name = "EchoSystem"
	add_child(echo_system)
	echo_system.call("configure_for_level", data)
	echo_system.connect("status_changed", _on_echo_status_changed)
	echo_system.connect("pulse_details", _on_pulse_details)

	# Câmera.
	camera = Camera2D.new()
	camera.name = "Camera2D"
	camera.position = Vector2(clampf(player.position.x + 120.0, 576.0, float(data["width"]) - 576.0), 360.0)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.5
	camera.limit_left = 0
	camera.limit_right = int(data["width"])
	camera.limit_top = 0
	camera.limit_bottom = 720
	_camera_target = camera.position
	add_child(camera)
	camera.make_current()

	# Ambiente sonoro.
	var ambience := AudioStreamPlayer.new()
	ambience.name = "Ambience"
	ambience.stream = audio_lab.call("get_ambience")
	ambience.volume_db = -24.0
	add_child(ambience)
	ambience.play()


func _make_backdrop(layer_mode: int, z: int) -> Node2D:
	var backdrop: Node2D = EchoBackdropScript.new()
	backdrop.set("layer_mode", layer_mode)
	backdrop.set("level_width", data["width"])
	backdrop.set("detail_seed", 7 + level_id * 17 + layer_mode * 31)
	backdrop.set("vision_amount", data["vision"])
	backdrop.set("theme_tint", data["theme"])
	backdrop.set("weather", data["weather"])
	backdrop.set("level_id", level_id)
	backdrop.z_index = z
	return backdrop


func _build_hud() -> void:
	# Overlay de visão abaixo do HUD.
	var vision_layer := CanvasLayer.new()
	vision_layer.layer = 5
	add_child(vision_layer)
	var vision_overlay: ColorRect = VisionOverlayScript.new()
	vision_overlay.set("vision_amount", data["vision"])
	vision_layer.add_child(vision_overlay)
	var vignette: Control = VignetteScript.new()
	vision_layer.add_child(vignette)

	_hud_layer = CanvasLayer.new()
	_hud_layer.layer = 10
	add_child(_hud_layer)

	_add_hud_pill(Rect2(16.0, 14.0, 322.0, 72.0))
	_phase_label = _make_label(Vector2(30.0, 21.0), 17, Color.WHITE)
	_phase_label.text = "Fase %d — %s" % [level_id, data["title"]]
	_hud_layer.add_child(_phase_label)
	_vision_label = _make_label(Vector2(30.0, 50.0), 15, Color(0.82, 0.90, 1.0, 0.92))
	_vision_label.text = "Visão %d%%  •  Eco %d px" % [
		int(round(float(data["vision"]) * 100.0)),
		int(data["echo_range"]),
	]
	_hud_layer.add_child(_vision_label)

	_add_hud_pill(Rect2(350.0, 14.0, 476.0, 58.0))
	_objective_label = _make_label(Vector2(362.0, 22.0), 16, Color(1.0, 0.94, 0.78, 0.96))
	_objective_label.size = Vector2(452.0, 44.0)
	_objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hud_layer.add_child(_objective_label)

	_message_label = _make_label(Vector2(176.0, 528.0), 21, Color.WHITE)
	_message_label.size = Vector2(800.0, 64.0)
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hud_layer.add_child(_message_label)

	_echo_label = _make_label(Vector2(902.0, 566.0), 18, Color.WHITE)
	_echo_label.size = Vector2(226.0, 28.0)
	_echo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hud_layer.add_child(_echo_label)
	_echo_bar_bg = ColorRect.new()
	_echo_bar_bg.position = Vector2(902.0, 598.0)
	_echo_bar_bg.size = Vector2(226.0, 7.0)
	_echo_bar_bg.color = Color(1.0, 1.0, 1.0, 0.18)
	_hud_layer.add_child(_echo_bar_bg)
	_echo_bar = ColorRect.new()
	_echo_bar.position = _echo_bar_bg.position
	_echo_bar.size = Vector2(226.0, 7.0)
	_echo_bar.color = Color.WHITE
	_hud_layer.add_child(_echo_bar)

	_fps_label = _make_label(Vector2(972.0, 18.0), 14, Color(0.72, 0.82, 0.96, 0.72))
	_fps_label.size = Vector2(156.0, 24.0)
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fps_label.text = "ECO v0.4.6 • -- FPS"
	_hud_layer.add_child(_fps_label)
	var controls := _make_label(Vector2(24.0, 606.0), 15, Color(0.78, 0.86, 0.98, 0.82))
	controls.text = "A/D  W  ESPAÇO eco  M mapa  H pista  R voltar"
	_hud_layer.add_child(controls)

	# Mapa acima do HUD.
	var map_layer := CanvasLayer.new()
	map_layer.layer = 20
	add_child(map_layer)
	memory_map = MemoryMapScript.new()
	map_layer.add_child(memory_map)
	memory_map.call("setup", data)
	for interactable_data in data["interactables"]:
		memory_map.call("add_point", interactable_data["id"], interactable_data["position"],
			interactable_data["kind"], interactable_data.get("label", "Fragmento"))
	for door_data in data["doors"]:
		memory_map.call("add_point", door_data["id"], door_data["position"], "door", "Portão")
	for moving_data in data["moving_platforms"]:
		memory_map.call("add_point", moving_data["id"], moving_data["start"], "moving", "Plataforma móvel")
	for temp_data in data.get("temporary_platforms", []):
		memory_map.call("add_point", temp_data["id"], temp_data["position"], "temporary", "Eco temporário")
	for wind_index in data.get("wind_zones", []).size():
		var wind_data: Dictionary = data["wind_zones"][wind_index]
		memory_map.call("add_point", "vento_%d" % wind_index, wind_data["position"], "wind", "Vento")
	for enemy_index in data.get("enemies", []).size():
		var enemy_data: Dictionary = data["enemies"][enemy_index]
		memory_map.call("add_point", "sombra_%d" % enemy_index, enemy_data["from"], "enemy", "Sombra")
	for silence_index in data.get("silence_zones", []).size():
		var silence_data: Dictionary = data["silence_zones"][silence_index]
		memory_map.call("add_point", "silencio_%d" % silence_index, silence_data["position"], "silence", "Silêncio")
	if data.has("boss"):
		memory_map.call("add_point", "boss", data["boss"]["position"] + Vector2(0.0, -160.0), "boss", "Guardião")

	_build_boss_hud()
	_build_tutorial_panel()
	_build_intro_panel()
	_build_pause_panel()
	_build_complete_panel()
	_build_touch_controls()


func _make_label(position: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = position
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_panel(size: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size = size
	panel.position = (Vector2(1152.0, 648.0) - size) * 0.5
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.012, 0.028, 0.052, 0.94)
	style.border_color = Color(0.82, 0.90, 1.0, 0.72)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(28.0)
	panel.add_theme_stylebox_override("panel", style)
	panel.visible = false
	_hud_layer.add_child(panel)
	return panel


func _make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(220.0, 48.0)
	button.add_theme_font_size_override("font_size", 19)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.08, 0.13, 0.22, 0.96)
	normal.border_color = Color(0.82, 0.90, 1.0, 0.65)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(12)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.16, 0.24, 0.38, 0.98)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	return button


func _build_intro_panel() -> void:
	_intro_panel = _make_panel(Vector2(680.0, 330.0))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	_intro_panel.add_child(box)
	_intro_title = _make_label(Vector2.ZERO, 34, Color.WHITE)
	_intro_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_intro_title)
	_intro_text = _make_label(Vector2.ZERO, 21, Color(0.86, 0.92, 1.0))
	_intro_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intro_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_intro_text)
	var start_button := _make_button("Começar a escutar")
	start_button.pressed.connect(_close_intro)
	box.add_child(start_button)


func _build_pause_panel() -> void:
	_pause_panel = _make_panel(Vector2(460.0, 390.0))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	_pause_panel.add_child(box)
	var title := _make_label(Vector2.ZERO, 32, Color.WHITE)
	title.text = "Pausa"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var resume := _make_button("Continuar")
	resume.pressed.connect(_toggle_pause)
	box.add_child(resume)
	var map_button := _make_button("Mapa da memória")
	map_button.pressed.connect(func() -> void:
		_toggle_pause()
		_toggle_map()
	)
	box.add_child(map_button)
	var restart := _make_button("Reiniciar fase")
	restart.pressed.connect(func() -> void: get_tree().reload_current_scene())
	box.add_child(restart)
	var menu := _make_button("Menu de fases")
	menu.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	box.add_child(menu)


func _build_complete_panel() -> void:
	_complete_panel = _make_panel(Vector2(640.0, 400.0))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 15)
	_complete_panel.add_child(box)
	_complete_title = _make_label(Vector2.ZERO, 34, Color.WHITE)
	_complete_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_complete_title)
	_complete_text = _make_label(Vector2.ZERO, 20, Color(0.86, 0.92, 1.0))
	_complete_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_complete_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_complete_text)
	_next_button = _make_button("Próxima fase")
	_next_button.pressed.connect(_go_next_level)
	box.add_child(_next_button)
	var replay := _make_button("Jogar de novo")
	replay.pressed.connect(func() -> void: get_tree().reload_current_scene())
	box.add_child(replay)
	var menu := _make_button("Menu de fases")
	menu.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	box.add_child(menu)


func _build_touch_controls() -> void:
	if not DisplayServer.is_touchscreen_available():
		return
	var left := _make_touch_button("◀", Vector2(24.0, 500.0))
	var right := _make_touch_button("▶", Vector2(116.0, 500.0))
	var jump := _make_touch_button("PULAR", Vector2(930.0, 430.0))
	var map_button := _make_touch_button("MAPA", Vector2(930.0, 500.0))
	left.button_down.connect(func() -> void: player.call("set_touch_axis", -1.0))
	left.button_up.connect(func() -> void: player.call("set_touch_axis", 0.0))
	right.button_down.connect(func() -> void: player.call("set_touch_axis", 1.0))
	right.button_up.connect(func() -> void: player.call("set_touch_axis", 0.0))
	jump.pressed.connect(func() -> void: player.call("queue_touch_jump"))
	map_button.pressed.connect(_toggle_map)


func _make_touch_button(text: String, position: Vector2) -> Button:
	var button := _make_button(text)
	button.position = position
	button.custom_minimum_size = Vector2(82.0, 62.0)
	button.modulate.a = 0.72
	_hud_layer.add_child(button)
	_touch_controls.append(button)
	return button


func _show_intro() -> void:
	_intro_title.text = "%s\n%s" % [data["subtitle"], data["title"]]
	_intro_text.text = "%s\n\nVisão: %d%%   •   %s" % [
		data["intro"],
		int(round(float(data["vision"]) * 100.0)),
		data["lesson"],
	]
	_intro_panel.visible = true
	_intro_timer = 0.0
	player.call("set_controls_locked", true)


func _close_intro() -> void:
	_intro_panel.visible = false
	if not _completed and not _map_open and not _paused:
		player.call("set_controls_locked", false)
	_show_message(String(data["objective"]), 4.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("map") and not _completed:
		if _intro_panel.visible:
			_close_intro()
		_toggle_map()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause_game") and not _completed:
		if _map_open:
			_toggle_map()
		else:
			_toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("hint") and not _completed:
		_show_hint()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("restart") and not _completed:
		_return_to_checkpoint()
	elif event.is_action_pressed("quit_game"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _toggle_map() -> void:
	_map_open = bool(memory_map.call("toggle_map"))
	memory_map.call("set_player_position", player.global_position)
	player.call("set_controls_locked", _map_open or _paused or _intro_panel.visible or _completed)
	if _map_open:
		_discover_around_player(false)


func _toggle_pause() -> void:
	_paused = not _paused
	_pause_panel.visible = _paused
	player.call("set_controls_locked", _paused or _map_open or _intro_panel.visible or _completed)
	get_tree().paused = false


func _show_hint() -> void:
	if not data["sequence"].is_empty() and not _sequence_complete:
		var order := "madeira → pedra → metal" if level_id == 3 else "metal → pedra → madeira"
		_show_message("Pista: toque os sinos nesta ordem: %s. Progresso: %d/%d." % [
			order, _sequence_progress, data["sequence"].size()
		], 4.5)
		_play_sequence_clue()
	elif level_id == 4:
		_show_message("Pista: a voz verdadeira é mais grave e fica marcada no mapa.", 4.0)
	elif level_id == 2:
		_show_message("Pista: segure ESPAÇO até o eco carregar e solte perto do sino pesado.", 4.0)
	else:
		_show_message("Pista: emita eco perto de sinos e cristais; abra o mapa com M.", 4.0)


func _play_sequence_clue() -> void:
	var materials := {}
	for interactable_data in data["interactables"]:
		if interactable_data["kind"] == "sequence":
			materials[int(interactable_data["sequence_index"])] = interactable_data["material"]
	for step in data["sequence"].size():
		var sequence_index := int(data["sequence"][step])
		var material_name := String(materials.get(sequence_index, "pedra"))
		var timer := get_tree().create_timer(0.42 * float(step))
		timer.timeout.connect(func() -> void:
			_play_sound(audio_lab.call("get_bell", material_name, step), -8.0, 1.0)
		)


func _process(delta: float) -> void:
	_time += delta
	if _intro_panel.visible:
		_intro_timer += delta
		if _intro_timer > 7.0:
			_close_intro()
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0:
			_message_label.text = ""
	if player == null:
		return

	# Câmera com antecipação suave na direção do movimento.
	var lookahead := clampf(player.velocity.x * 0.42, -95.0, 95.0)
	var desired_x := clampf(player.global_position.x + 105.0 + lookahead,
		576.0, maxf(576.0, float(data["width"]) - 576.0))
	var desired_y := clampf(360.0 + (player.global_position.y - 500.0) * 0.16, 320.0, 395.0)
	_camera_target = Vector2(desired_x, desired_y)
	camera.position = camera.position.lerp(_camera_target, minf(delta * 3.8, 1.0))

	# Parallax leve: fundo anda menos que Theo; primeiro plano anda mais.
	if _backdrop != null:
		_backdrop.position.x = camera.position.x * 0.08
	if _foreground != null:
		_foreground.position.x = -camera.position.x * 0.045

	_update_checkpoints()
	_update_tutorials()
	_update_wind()
	_update_silence()
	_update_boss_hazards(delta)
	_discover_timer -= delta
	if _discover_timer <= 0.0:
		_discover_timer = 0.22
		_discover_around_player(false)
	if _map_open:
		memory_map.call("set_player_position", player.global_position)
	_update_fps_label(delta)

	if player.global_position.y > 790.0 and not _completed:
		_respawn()


func _update_checkpoints() -> void:
	var checkpoints: Array = data["checkpoints"]
	while _checkpoint_index + 1 < checkpoints.size() and player.global_position.x >= float(checkpoints[_checkpoint_index + 1]["x"]):
		_checkpoint_index += 1
		_respawn_point = checkpoints[_checkpoint_index]["point"]
		_update_objective(String(checkpoints[_checkpoint_index]["objective"]))


func _update_tutorials() -> void:
	var tutorials: Array = data["tutorials"]
	while _tutorial_index < tutorials.size() and player.global_position.x >= float(tutorials[_tutorial_index]["x"]):
		_show_message(String(tutorials[_tutorial_index]["text"]), 4.2)
		_tutorial_index += 1


func _discover_around_player(force: bool) -> void:
	var visual_radius := lerpf(150.0, 780.0, float(data["vision"]))
	if force:
		visual_radius = maxf(visual_radius, 320.0)
	memory_map.call("discover_circle", player.global_position, visual_radius)


func _return_to_checkpoint() -> void:
	# Resgate anti-preso: R volta ao último checkpoint e recomeça a
	# sequência de sinos, pra quem errou a ordem conseguir tentar de novo
	# sem reiniciar a fase inteira.
	if not _sequence_complete:
		_sequence_progress = 0
		for other in _interactables.values():
			if String(other.get("kind")) == "sequence":
				other.call("reset_activation")
				memory_map.call("mark_point", other.get("interactable_id"), false)
	_respawn()
	_show_message("Theo voltou ao último ponto seguro. A sequência recomeçou.", 3.5)


func _respawn() -> void:
	player.call("respawn_at", _respawn_point)
	_show_message("Theo respira e tenta de novo.", 2.2)
	await get_tree().create_timer(0.18).timeout
	if echo_system != null and not _completed:
		echo_system.call("emit_free_pulse", 0.35)


func _update_objective(text: String) -> void:
	_objective_label.text = text


func _show_message(text: String, duration: float = 3.5) -> void:
	_message_label.text = text
	_message_timer = duration


func _on_pulse_details(origin: Vector2, max_range: float, strength: float) -> void:
	memory_map.call("discover_circle", origin, max_range)
	if _boss != null and bool(_boss.get("exposed")) and strength >= 0.45:
		var core: Vector2 = _boss.call("core_position")
		if origin.distance_to(core) <= max_range + 40.0:
			_boss.call("take_echo_hit")


func _on_echo_status_changed(text: String, charge: float, ready: bool) -> void:
	_echo_label.text = text
	_echo_bar.size.x = 226.0 * clampf(charge, 0.0, 1.0)
	_echo_bar.color = Color(0.72, 1.0, 0.82) if ready else Color(0.72, 0.84, 1.0)


func _on_interactable_discovered(interactable: Area2D) -> void:
	memory_map.call("mark_point", interactable.get("interactable_id"), false)


func _on_shard_collected(interactable: Area2D) -> void:
	_shards_collected += 1
	memory_map.call("mark_point", interactable.get("interactable_id"), true)
	_play_sound(audio_lab.call("get_shard"), -10.0, 1.0)
	_show_message("Fragmento de memória %d/3 — %s" % [
		_shards_collected,
		String(interactable.get("lore_text")),
	], 4.5)


func _on_interactable_activated(interactable: Area2D) -> void:
	var kind := String(interactable.get("kind"))
	var material_name := String(interactable.get("material_name"))
	var target_id := String(interactable.get("target_id"))
	match kind:
		"switch":
			_play_sound(audio_lab.call("get_bell", material_name, 0), -7.0, 1.0)
			if _doors.has(target_id):
				_open_door(target_id)
				_show_message("O sino acordou. O portão abriu.", 3.5)
			elif _moving_platforms.has(target_id):
				(_moving_platforms[target_id] as Node).call("activate_platform")
				memory_map.call("mark_point", target_id, true)
				_show_message("A plataforma ouviu você e começou a se mover.", 3.5)
			memory_map.call("mark_point", interactable.get("interactable_id"), true)
		"sequence":
			_queue_sequence_bell(interactable)
		"boss_bell":
			_on_boss_bell(interactable)
		"false_call":
			_play_sound(audio_lab.call("get_brother_call"), -13.0, 1.28)
			_play_sound(audio_lab.call("get_error"), -15.0, 1.0)
			memory_map.call("mark_point", interactable.get("interactable_id"), true)
			_show_message("Essa voz é aguda demais. A água está imitando seu irmão.", 4.2)
			_update_objective("Ignore a voz aguda. Procure a chamada grave.")
		"real_call":
			_play_sound(audio_lab.call("get_brother_call"), -9.0, 0.82)
			if _doors.has(target_id):
				_open_door(target_id)
			memory_map.call("mark_point", interactable.get("interactable_id"), true)
			_show_message("É ele. A chamada grave abriu o caminho.", 4.0)
			_update_objective("Siga a chamada verdadeira até o objetivo.")


func _queue_sequence_bell(interactable: Area2D) -> void:
	# Se um eco tocar dois sinos, só o mais perto de Theo conta.
	if interactable not in _pending_sequence_bells:
		_pending_sequence_bells.append(interactable)
	if _pending_sequence_bells.size() == 1:
		call_deferred("_resolve_sequence_bells")


func _resolve_sequence_bells() -> void:
	if _pending_sequence_bells.is_empty():
		return
	var nearest: Area2D = _pending_sequence_bells[0]
	var nearest_distance := player.global_position.distance_to(nearest.global_position)
	for bell in _pending_sequence_bells:
		var distance := player.global_position.distance_to(bell.global_position)
		if distance < nearest_distance:
			nearest = bell
			nearest_distance = distance
	_pending_sequence_bells.clear()
	_handle_sequence_bell(nearest)


func _handle_sequence_bell(interactable: Area2D) -> void:
	if _sequence_complete:
		_play_sound(audio_lab.call("get_bell", interactable.get("material_name"), 2), -8.0, 1.0)
		return
	var expected := int(data["sequence"][_sequence_progress])
	var received := int(interactable.get("sequence_index"))
	if received == expected:
		_play_sound(audio_lab.call("get_bell", interactable.get("material_name"), _sequence_progress), -7.0, 1.0)
		interactable.call("mark_completed")
		memory_map.call("mark_point", interactable.get("interactable_id"), true)
		_sequence_progress += 1
		if _sequence_progress >= data["sequence"].size():
			_sequence_complete = true
			_play_sound(audio_lab.call("get_success"), -8.0, 1.0)
			var door_id := String(data.get("sequence_door", ""))
			if _doors.has(door_id):
				_open_door(door_id)
			_show_message("A sequência certa abriu o portão.", 4.0)
			_update_objective("Atravesse o portão e continue ouvindo.")
		else:
			_show_message("Som certo: %d/%d. Continue a sequência." % [
				_sequence_progress, data["sequence"].size()
			], 3.0)
	else:
		_play_sound(audio_lab.call("get_bell", interactable.get("material_name"), 0), -9.0, 0.82)
		_play_sound(audio_lab.call("get_error"), -13.0, 1.0)
		_sequence_progress = 0
		for other in _interactables.values():
			if String(other.get("kind")) == "sequence":
				other.call("reset_activation")
				memory_map.call("mark_point", other.get("interactable_id"), false)
		_show_message("Ordem errada. A sequência recomeçou. Aperte H para ouvir a pista.", 4.2)


func _open_door(door_id: String) -> void:
	var door: Node = _doors[door_id]
	if bool(door.get("is_open")):
		return
	door.call("open_door")
	memory_map.call("mark_point", door_id, true)
	_play_sound(audio_lab.call("get_door"), -11.0, 1.0)


func _on_goal_reached() -> void:
	if _completed or _ending:
		return
	# Nas fases com portão, o objetivo só conta depois de resolver o puzzle.
	for door in _doors.values():
		if not bool(door.get("is_open")):
			_show_message("O portão ainda está fechado. Resolva o puzzle do eco.", 3.5)
			return
	if _boss != null and not bool(_boss.get("is_defeated")):
		_show_message("O Guardião ainda guarda o irmão. Toque os sinos e quebre o núcleo.", 3.8)
		return
	if bool(data["brother_final"]):
		_start_brother_ending()
	else:
		_complete_level()


func _start_brother_ending() -> void:
	_ending = true
	player.call("set_controls_locked", true)
	brother_point.call("activate")
	_update_objective("Você está perto... continue ouvindo.")
	_show_message("Theo!", 4.5)
	if echo_system != null:
		echo_system.call("emit_from", brother_point.global_position + Vector2(76.0, -58.0), 620.0, 3.2, 1.0)
	_play_sound(audio_lab.call("get_brother_call"), -6.0, 0.92)
	await get_tree().create_timer(2.8).timeout
	_complete_level()


func _complete_level() -> void:
	if _completed:
		return
	_completed = true
	player.call("set_controls_locked", true)
	GameState.complete_level(level_id, _shards_collected)
	_play_sound(audio_lab.call("get_success"), -8.0, 1.0)
	if level_id >= 21:
		_complete_title.text = "ECO — o reencontro"
		_complete_text.text = "Theo encontrou o irmão depois do Guardião do Silêncio.\n\nFragmentos: %d/3\nEle não voltou a enxergar. Aprendeu outro jeito de ver." % _shards_collected
		_next_button.text = "Voltar ao menu"
	else:
		var next_data := LevelData.get_level(level_id + 1)
		_complete_title.text = "Fase %d concluída" % level_id
		_complete_text.text = "Fragmentos de memória: %d/3\n\nPróxima fase: %s\nVisão: %d%% — %s" % [
			_shards_collected,
			next_data["title"],
			int(round(float(next_data["vision"]) * 100.0)),
			next_data["lesson"],
		]
		_next_button.text = "Próxima fase"
	_complete_panel.visible = true


func _go_next_level() -> void:
	if level_id >= 21:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	else:
		GameState.start_level(level_id + 1)


func _play_sound(stream: AudioStream, volume_db: float, pitch: float) -> void:
	var player_node := AudioStreamPlayer.new()
	player_node.stream = stream
	player_node.volume_db = volume_db
	player_node.pitch_scale = pitch
	add_child(player_node)
	player_node.finished.connect(player_node.queue_free)
	player_node.play()


func _on_player_jumped() -> void:
	_play_sound(audio_lab.call("get_jump"), -16.0, randf_range(0.96, 1.04))


func _on_player_landed(strength: float) -> void:
	_play_sound(audio_lab.call("get_land", strength), lerpf(-18.0, -9.0, strength), 1.0)


func _on_player_stepped() -> void:
	_play_sound(audio_lab.call("get_footstep"), -22.0, randf_range(0.92, 1.08))


func _on_player_cane_tapped() -> void:
	_play_sound(audio_lab.call("get_cane_tap"), -20.0, randf_range(0.94, 1.06))


# Métodos usados pelo teste automático; não alteram o jogo normal.
func debug_complete_puzzles() -> void:
	for door_id in _doors.keys():
		_open_door(door_id)
	for moving in _moving_platforms.values():
		moving.call("activate_platform")
	for temp in _temporary_platforms.values():
		temp.call("activate", 8.0)
	_sequence_complete = true
	if _boss != null:
		_boss.call("debug_defeat")
	if _boss != null:
		_boss.call("debug_defeat")


func debug_state() -> Dictionary:
	return {
		"level_id": level_id,
		"vision": data["vision"],
		"player_position": player.global_position if player != null else Vector2.ZERO,
		"doors_open": _doors.values().all(func(door: Node) -> bool: return bool(door.get("is_open"))),
		"sequence_complete": _sequence_complete,
		"completed": _completed,
		"map_open": _map_open,
		"boss_hp": int(_boss.get("hp")) if _boss != null else -1,
		"boss_defeated": bool(_boss.get("is_defeated")) if _boss != null else false,
		"enemies": _enemies.size(),
		"silence_zones": _silence_zones.size(),
		"tutorial_active": _tutorial_active,
		"cutscene": _cutscene,
	}


func _update_fps_label(delta: float) -> void:
	_fps_timer -= delta
	if _fps_timer > 0.0 or _fps_label == null:
		return
	_fps_timer = 0.5
	_fps_label.text = "ECO v0.4.6 • %d FPS" % int(round(Engine.get_frames_per_second()))


func _add_hud_pill(rect: Rect2) -> void:
	var pill := Panel.new()
	pill.position = rect.position
	pill.size = rect.size
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.01, 0.025, 0.05, 0.58)
	style.border_color = Color(0.82, 0.90, 1.0, 0.28)
	style.set_border_width_all(1)
	style.set_corner_radius_all(16)
	pill.add_theme_stylebox_override("panel", style)
	_hud_layer.add_child(pill)


func _update_wind() -> void:
	if player == null:
		return
	var total := Vector2.ZERO
	for wind in _wind_zones:
		if bool(wind.call("contains_point", player.global_position)):
			total += wind.get("force")
	player.set("wind_force", total)
	if total.length() > 1.0 and not _wind_message_shown:
		_wind_message_shown = true
		_show_message("O vento empurra Theo. Observe o cachecol e os riscos no ar.", 3.2)


# --- Mini tutorial para quem ainda não tem jogo salvo ---

func _build_tutorial_panel() -> void:
	_tutorial_panel = _make_panel(Vector2(720.0, 430.0))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	_tutorial_panel.add_child(box)
	_tutorial_title = _make_label(Vector2.ZERO, 34, Color.WHITE)
	_tutorial_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_tutorial_title)
	_tutorial_text = _make_label(Vector2.ZERO, 22, Color(0.88, 0.93, 1.0))
	_tutorial_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tutorial_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tutorial_text.custom_minimum_size = Vector2(0.0, 150.0)
	box.add_child(_tutorial_text)
	_tutorial_step_label = _make_label(Vector2.ZERO, 17, Color(0.78, 0.86, 0.98, 0.9))
	_tutorial_step_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_tutorial_step_label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	var skip := _make_button("Pular tutorial")
	skip.pressed.connect(_finish_tutorial)
	row.add_child(skip)
	_tutorial_next_button = _make_button("Próximo")
	_tutorial_next_button.pressed.connect(_advance_tutorial)
	row.add_child(_tutorial_next_button)


func _tutorial_steps() -> Array:
	return [
		{
			"title": "Mini tutorial — andar e pular",
			"text": "Theo está perdendo a visão e procura o irmão.\n\nA / D ou setas: andar\nW ou seta para cima: pular\n\nSolte o pulo cedo para saltar mais baixo.",
		},
		{
			"title": "Mini tutorial — o eco é a visão",
			"text": "Toque ESPAÇO: eco rápido.\nSegure ESPAÇO e solte: eco forte, mais longe.\n\nO cenário aparece quando a onda toca nele e depois apaga. Memorize plataformas e buracos. Buraco não devolve som: é silêncio.",
		},
		{
			"title": "Mini tutorial — mapa e pista",
			"text": "M ou Tab: mapa da memória.\nEle só mostra o que Theo viu de perto ou ouviu pelo eco.\n\nH: pista sonora dos sinos.\nP ou Esc: pausa.  R: reiniciar a fase.",
		},
		{
			"title": "Mini tutorial — sinos e materiais",
			"text": "Emita eco perto de sinos e cristais para abrir portões e acordar plataformas.\n\nPedra, madeira, terra, folhas e metal soam diferente. Perto volta rápido e agudo; longe volta lento e grave.\n\nBoa escuta, Theo.",
		},
	]


func _show_tutorial() -> void:
	_tutorial_active = true
	_tutorial_step = 0
	_tutorial_panel.visible = true
	player.call("set_controls_locked", true)
	_update_tutorial_step()


func _update_tutorial_step() -> void:
	var steps := _tutorial_steps()
	var step: Dictionary = steps[_tutorial_step]
	_tutorial_title.text = String(step["title"])
	_tutorial_text.text = String(step["text"])
	var dots := ""
	for i in steps.size():
		dots += "● " if i == _tutorial_step else "○ "
	_tutorial_step_label.text = "%s  %d/%d" % [dots, _tutorial_step + 1, steps.size()]
	_tutorial_next_button.text = "Começar a Fase 1" if _tutorial_step >= steps.size() - 1 else "Próximo"


func _advance_tutorial() -> void:
	if _tutorial_step >= _tutorial_steps().size() - 1:
		_finish_tutorial()
	else:
		_tutorial_step += 1
		_update_tutorial_step()


func _finish_tutorial() -> void:
	_tutorial_active = false
	_tutorial_panel.visible = false
	GameState.mark_tutorial_seen()
	_show_intro()


# --- Sombras, silêncio e boss ---

func _on_enemy_hit_player() -> void:
	if _completed or _cutscene or _hazard_invuln_timer > 0.0:
		return
	_hazard_invuln_timer = 1.2
	_play_sound(audio_lab.call("get_error"), -10.0, 0.8)
	_show_message("Uma Sombra do Silêncio tocou Theo. Eco forte atordoa sombras.", 3.4)
	_respawn()


func _update_silence() -> void:
	if player == null or echo_system == null:
		return
	var factor := 1.0
	for zone in _silence_zones:
		if bool(zone.call("contains_point", player.global_position)):
			factor = minf(factor, float(zone.get("factor")))
	echo_system.call("set_silence_factor", factor)
	if factor < 1.0 and not _silence_message_shown:
		_silence_message_shown = true
		_show_message("Zona de silêncio: seu eco ficou curto. Saia da névoa roxa ou carregue o eco.", 4.0)


func _build_boss_hud() -> void:
	_boss_label = _make_label(Vector2(326.0, 82.0), 18, Color(1.0, 0.88, 0.66))
	_boss_label.size = Vector2(500.0, 26.0)
	_boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_layer.add_child(_boss_label)
	_boss_bar_bg = ColorRect.new()
	_boss_bar_bg.position = Vector2(376.0, 112.0)
	_boss_bar_bg.size = Vector2(400.0, 10.0)
	_boss_bar_bg.color = Color(1.0, 1.0, 1.0, 0.16)
	_hud_layer.add_child(_boss_bar_bg)
	_boss_bar = ColorRect.new()
	_boss_bar.position = _boss_bar_bg.position
	_boss_bar.size = _boss_bar_bg.size
	_boss_bar.color = Color(1.0, 0.62, 0.34)
	_hud_layer.add_child(_boss_bar)
	_update_boss_hud()


func _update_boss_hud() -> void:
	var visible_boss := _boss != null
	if _boss_label != null:
		_boss_label.visible = visible_boss
		_boss_bar_bg.visible = visible_boss
		_boss_bar.visible = visible_boss
	if not visible_boss:
		return
	var hp := int(_boss.get("hp"))
	var max_hp := int(_boss.get("max_hp"))
	_boss_bar.size.x = 400.0 * float(hp) / float(maxi(max_hp, 1))
	if bool(_boss.get("is_defeated")):
		_boss_label.text = "Guardião do Silêncio — quebrado"
	elif bool(_boss.get("exposed")):
		_boss_label.text = "NÚCLEO EXPOSTO — eco carregado nele!"
	else:
		_boss_label.text = "Guardião do Silêncio  •  sinos %d/3" % _boss_bells_lit


func _on_boss_bell(interactable: Area2D) -> void:
	if _boss == null or bool(_boss.get("is_defeated")) or bool(_boss.get("exposed")):
		return
	_play_sound(audio_lab.call("get_bell", interactable.get("material_name"), _boss_bells_lit), -6.0, 1.0)
	interactable.call("mark_completed")
	memory_map.call("mark_point", interactable.get("interactable_id"), true)
	_boss_bells_lit += 1
	if _boss_bells_lit >= 3:
		_boss_bells_lit = 0
		_boss.call("expose_core", 9.0)
		_play_sound(audio_lab.call("get_boss_roar"), -8.0, 1.0)
		_show_message("Os três sinos quebraram o escudo. Eco carregado no núcleo!", 4.0)
		_update_objective("Núcleo exposto: segure ESPAÇO e solte perto do Guardião.")
	else:
		_show_message("Sino do Guardião: %d/3." % _boss_bells_lit, 2.6)
	_update_boss_hud()


func _on_boss_damaged(hp: int) -> void:
	_play_sound(audio_lab.call("get_boss_hit"), -7.0, 1.0)
	_play_sound(audio_lab.call("get_boss_roar"), -11.0, 0.9)
	# Sinos voltam para o próximo ciclo.
	for interactable in _interactables.values():
		if String(interactable.get("kind")) == "boss_bell":
			interactable.call("reset_activation")
	_boss_bells_lit = 0
	if hp > 0:
		_show_message("O núcleo rachou! Restam %d golpes. Toque os sinos de novo." % hp, 3.6)
		_update_objective("Toque os 3 sinos para expor o núcleo outra vez.")
	_update_boss_hud()


func _update_boss_hazards(delta: float) -> void:
	_hazard_invuln_timer = maxf(_hazard_invuln_timer - delta, 0.0)
	if _boss == null or player == null or _completed or _cutscene:
		return
	if bool(_boss.get("is_defeated")) or _hazard_invuln_timer > 0.0:
		return
	for hazard in _boss.call("get_hazards"):
		var pos: Vector2 = hazard["position"]
		var radius := float(hazard["radius"])
		var player_center := player.global_position + Vector2(0.0, -27.0)
		if player_center.distance_to(pos) <= radius:
			_hazard_invuln_timer = 1.4
			_play_sound(audio_lab.call("get_error"), -9.0, 0.75)
			_show_message("O Guardião acertou Theo. Pule as ondas e fuja dos fragmentos.", 3.4)
			_respawn()
			return


func _on_boss_defeated() -> void:
	_update_boss_hud()
	_play_reunion_cutscene()


func _play_reunion_cutscene() -> void:
	if _cutscene or _completed:
		return
	_cutscene = true
	_ending = true
	player.call("set_controls_locked", true)
	_update_objective("O silêncio quebrou.")
	_show_message("O Guardião do Silêncio se dissolve...", 3.2)
	_play_sound(audio_lab.call("get_boss_roar"), -12.0, 0.72)
	if echo_system != null:
		echo_system.call("emit_from", _boss.global_position + Vector2(-40.0, -180.0), 720.0, 3.4, 1.0)
	await get_tree().create_timer(2.4).timeout
	# Irmão entra andando da direita, guiado pelo eco.
	var brother: Node2D = BrotherActorScript.new()
	brother.position = Vector2(player.global_position.x + 430.0, player.global_position.y)
	brother.z_index = 11
	brother.set("walk_amount", 1.0)
	add_child(brother)
	_play_sound(audio_lab.call("get_brother_call"), -6.0, 0.92)
	_show_message("Theo!", 3.0)
	var tween := create_tween()
	tween.tween_property(brother, "position:x", player.global_position.x + 74.0, 3.4)
	await tween.finished
	brother.set("walk_amount", 0.0)
	_show_message("— Você me ouviu?", 3.2)
	await get_tree().create_timer(3.0).timeout
	_show_message("— Eu nunca parei de escutar.", 3.6)
	if echo_system != null:
		echo_system.call("emit_from", brother.global_position + Vector2(-20.0, -70.0), 560.0, 3.0, 0.9)
	await get_tree().create_timer(3.2).timeout
	_show_message("Theo não voltou a enxergar.\nAprendeu outro jeito de ver.", 4.2)
	_update_objective("Você está perto... e agora não está sozinho.")
	await get_tree().create_timer(3.6).timeout
	_cutscene = false
	_complete_level()
