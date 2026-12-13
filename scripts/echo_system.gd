extends Node2D
## Sistema de ecolocalização do ECO.
##
## Toque em ESPAÇO: eco normal.
## Segure ESPAÇO: Theo carrega o som; ao soltar, o eco vai mais longe,
## dura mais e exige recarga maior. O mesmo vale para clique/toque segurado.
##
## Campanha inicial: a visão cai de 85% para 0% em 5 fases, enquanto o
## eco cresce de 220 px/1,25 s para 365 px/2,10 s. Os valores de cada fase
## ficam em scripts/level_data.gd e são aplicados por configure_for_level().
## Você pode mudar esses valores no Inspetor, sem mexer no código.

const EchoReveal := preload("res://scripts/echo_reveal.gd")

signal status_changed(text: String, charge: float, ready: bool)
signal pulse_emitted(strength: float)
signal pulse_details(origin: Vector2, max_range: float, strength: float)

@export_group("Eco da fase atual")
@export var echo_range := 250.0
@export var echo_duration := 1.5
@export var echo_color := Color.WHITE
## Recarga do eco totalmente carregado. O eco rápido recarrega antes.
@export var echo_cooldown := 2.0

@export_group("Eco carregado")
@export var charged_echo_range := 435.0
@export var charged_echo_duration := 2.45
@export var charge_time := 0.78
@export var quick_echo_cooldown := 0.55
@export var pulse_speed := 625.0

var _player: Node2D
var _audio_lab: Node
var _pulses: Array = []
var _base_echo_range := 0.0
var _base_echo_duration := 0.0
var _base_charged_range := 0.0
var _base_charged_duration := 0.0
var silence_factor := 1.0
var _scheduled_returns: Array = []
var _audio_players: Array[AudioStreamPlayer2D] = []
var _next_audio_player := 0

var _charging := false
var _charge := 0.0
var _cooldown_remaining := 0.0
var _cooldown_total := 0.0
var _last_status := ""
var _time := 0.0


func _ready() -> void:
	add_to_group("echo_system")
	z_index = 24
	_player = get_tree().get_first_node_in_group("player") as Node2D
	_audio_lab = get_tree().get_first_node_in_group("procedural_audio")
	_create_audio_pool()
	_emit_status(true)


func _exit_tree() -> void:
	for player in _audio_players:
		player.stop()
		player.stream = null


func _unhandled_input(event: InputEvent) -> void:
	if _player == null or bool(_player.get("controls_locked")):
		return

	if event.is_action_pressed("echo"):
		_begin_charge()
		get_viewport().set_input_as_handled()
	elif event.is_action_released("echo"):
		_release_charge()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			if mouse_event.pressed:
				_begin_charge()
			else:
				_release_charge()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		if touch_event.pressed:
			_begin_charge()
		else:
			_release_charge()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_time += delta
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node2D
	if _audio_lab == null:
		_audio_lab = get_tree().get_first_node_in_group("procedural_audio")

	if _cooldown_remaining > 0.0:
		_cooldown_remaining = maxf(0.0, _cooldown_remaining - delta)

	if _charging:
		_charge = clampf(_charge + delta / maxf(charge_time, 0.01), 0.0, 1.0)
		if _player != null and _player.has_method("set_charge_visual"):
			_player.call("set_charge_visual", _charge)

	_update_scheduled_returns(delta)
	_pulses = EchoReveal.clean_pulses(_pulses)
	_emit_status()
	if _charging or not _pulses.is_empty():
		queue_redraw()


## Eco gratuito usado ao renascer, para o jogador se orientar sem punição.
func emit_free_pulse(strength: float = 0.25) -> void:
	if _player == null:
		return
	_emit_pulse(strength, false)


## Pulso vindo de outro ponto do mundo (o irmão, no fim da fase).
func emit_from(origin: Vector2, max_range: float, duration: float, strength: float = 1.0) -> void:
	_create_pulse(origin, max_range, duration, echo_color, strength)
	_schedule_returns(origin, max_range, strength, true)


func configure_for_level(data: Dictionary) -> void:
	echo_range = float(data.get("echo_range", echo_range))
	echo_duration = float(data.get("echo_duration", echo_duration))
	echo_color = data.get("echo_color", echo_color)
	echo_cooldown = float(data.get("cooldown", echo_cooldown))
	charged_echo_range = float(data.get("charged_range", charged_echo_range))
	charged_echo_duration = float(data.get("charged_duration", charged_echo_duration))
	_base_echo_range = echo_range
	_base_echo_duration = echo_duration
	_base_charged_range = charged_echo_range
	_base_charged_duration = charged_echo_duration
	silence_factor = 1.0
	_emit_status(true)


func set_silence_factor(value: float) -> void:
	silence_factor = clampf(value, 0.25, 1.0)
	if _base_echo_range > 0.0:
		echo_range = _base_echo_range * silence_factor
		echo_duration = _base_echo_duration * lerpf(0.65, 1.0, silence_factor)
		charged_echo_range = _base_charged_range * silence_factor
		charged_echo_duration = _base_charged_duration * lerpf(0.65, 1.0, silence_factor)


func is_ready() -> bool:
	return _cooldown_remaining <= 0.0 and not _charging


func _begin_charge() -> void:
	if _cooldown_remaining > 0.0 or _charging:
		return
	_charging = true
	_charge = 0.0
	_emit_status(true)


func _release_charge() -> void:
	if not _charging:
		return
	_charging = false
	var strength := _ease_charge(_charge)
	_charge = 0.0
	if _player != null and _player.has_method("set_charge_visual"):
		_player.call("set_charge_visual", 0.0)
	_emit_pulse(strength, true)


func _emit_pulse(strength: float, apply_cooldown: bool) -> void:
	if _player == null:
		return
	var eased := clampf(strength, 0.0, 1.0)
	var max_range := lerpf(echo_range, charged_echo_range, eased)
	var duration := lerpf(echo_duration, charged_echo_duration, eased)
	var origin := _player.global_position + Vector2(0.0, -49.0)

	if apply_cooldown:
		_cooldown_total = lerpf(quick_echo_cooldown, echo_cooldown, pow(eased, 1.35))
		_cooldown_remaining = _cooldown_total

	_create_pulse(origin, max_range, duration, echo_color, eased)
	_play_at(_audio_lab.call("get_click", eased), origin, lerpf(-10.0, -4.0, eased),
		lerpf(1.12, 0.82, eased))
	_schedule_returns(origin, max_range, eased, false)
	pulse_emitted.emit(eased)
	_emit_status(true)


func _create_pulse(
	origin: Vector2,
	max_range: float,
	duration: float,
	color: Color,
	strength: float
) -> void:
	var pulse := EchoReveal.make_pulse(origin, max_range, duration, color, strength, pulse_speed)
	_pulses.append(pulse)

	# O cenário inteiro escuta o mesmo pulso; cada parte acende na sua vez.
	for node in get_tree().get_nodes_in_group("echo_surfaces"):
		node.call("receive_pulse", origin, max_range, duration, color, strength, pulse_speed)
	for node in get_tree().get_nodes_in_group("echo_backdrops"):
		node.call("receive_pulse", origin, max_range, duration, color, strength, pulse_speed)
	for node in get_tree().get_nodes_in_group("echo_points"):
		node.call("receive_pulse", origin, max_range, duration, color, strength, pulse_speed)
	for node in get_tree().get_nodes_in_group("echo_interactables"):
		node.call("receive_pulse", origin, max_range, duration, color, strength, pulse_speed)
	pulse_details.emit(origin, max_range, strength)


func _schedule_returns(
	origin: Vector2,
	max_range: float,
	strength: float,
	from_brother: bool
) -> void:
	if _player == null or _audio_lab == null:
		return

	var space_state := get_world_2d().direct_space_state
	var exclude: Array[RID] = []
	if _player is CollisionObject2D:
		exclude.append((_player as CollisionObject2D).get_rid())

	var candidates: Array = []
	var seen := {}
	var ray_count := 24 if OS.has_feature("web") else 40
	for i in ray_count:
		var angle := TAU * float(i) / float(ray_count)
		var direction := Vector2.from_angle(angle)
		var query := PhysicsRayQueryParameters2D.create(
			origin,
			origin + direction * max_range,
			1,
			exclude
		)
		query.collide_with_areas = false
		query.collide_with_bodies = true
		var hit := space_state.intersect_ray(query)
		if hit.is_empty():
			continue

		var collider: Object = hit["collider"]
		var hit_position: Vector2 = hit["position"]
		var distance := origin.distance_to(hit_position)
		if distance < 24.0:
			continue
		var material_name := "pedra"
		if collider.has_method("get_echo_material"):
			material_name = String(collider.call("get_echo_material"))

		# Agrupa retornos parecidos para não virar uma metralhadora de sons.
		var distance_bin := int(distance / 58.0)
		var key := "%d_%s_%d" % [collider.get_instance_id(), material_name, distance_bin]
		if seen.has(key):
			continue
		seen[key] = true
		candidates.append({
			"position": hit_position,
			"distance": distance,
			"material": material_name,
		})

	# Buraco/vazio: nenhum retorno. O silêncio também é informação.
	if candidates.is_empty():
		return

	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["distance"]) < float(b["distance"])
	)

	# No máximo nove retornos, espalhados entre perto e longe.
	var selected: Array = []
	var max_returns := 7
	if candidates.size() <= max_returns:
		selected = candidates
	else:
		for i in max_returns:
			var index := int(round(float(i) * float(candidates.size() - 1) / float(max_returns - 1)))
			selected.append(candidates[index])

	for candidate in selected:
		var distance := float(candidate["distance"])
		var distance_ratio := clampf(distance / max_range, 0.0, 1.0)
		# Perto: volta rápido e agudo. Longe: demora e fica grave.
		var delay := distance / pulse_speed + 0.025
		var pitch := lerpf(1.48, 0.60, distance_ratio)
		var volume := lerpf(-8.0, -23.0, distance_ratio) + strength * 2.5
		if from_brother:
			volume -= 3.0
		_scheduled_returns.append({
			"time": delay,
			"position": candidate["position"],
			"material": candidate["material"],
			"pitch": pitch,
			"volume": volume,
		})


func _update_scheduled_returns(delta: float) -> void:
	if _audio_lab == null:
		return
	var pending: Array = []
	for item in _scheduled_returns:
		item["time"] = float(item["time"]) - delta
		if float(item["time"]) <= 0.0:
			var stream: AudioStream = _audio_lab.call("get_echo_return", String(item["material"]))
			_play_at(stream, item["position"], float(item["volume"]), float(item["pitch"]))
		else:
			pending.append(item)
	_scheduled_returns = pending


func _create_audio_pool() -> void:
	for i in 10:
		var player := AudioStreamPlayer2D.new()
		player.max_distance = 950.0
		player.attenuation = 1.15
		player.bus = "Master"
		add_child(player)
		_audio_players.append(player)


func _play_at(stream: AudioStream, world_position: Vector2, volume_db: float, pitch: float) -> void:
	if stream == null or _audio_players.is_empty():
		return
	var player := _audio_players[_next_audio_player]
	_next_audio_player = (_next_audio_player + 1) % _audio_players.size()
	player.global_position = world_position
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.play()


func _emit_status(force: bool = false) -> void:
	var text := "Eco: Pronto"
	var ready := true
	if _charging:
		text = "Eco: Carregando..."
		ready = false
	elif _cooldown_remaining > 0.0:
		text = "Eco: Recarregando..."
		ready = false

	var charge_for_hud := _charge
	if _cooldown_remaining > 0.0 and _cooldown_total > 0.0:
		charge_for_hud = 1.0 - _cooldown_remaining / _cooldown_total
	elif not _charging:
		charge_for_hud = 1.0

	var signature := "%s|%.3f|%s" % [text, charge_for_hud, str(ready)]
	if force or signature != _last_status:
		_last_status = signature
		status_changed.emit(text, charge_for_hud, ready)


func _ease_charge(value: float) -> float:
	# Toque rápido continua sendo eco normal; segurar ganha força de verdade.
	if value < 0.10:
		return 0.0
	var normalized := clampf((value - 0.10) / 0.90, 0.0, 1.0)
	return normalized * normalized * (3.0 - 2.0 * normalized)


func _draw() -> void:
	for pulse in _pulses:
		_draw_pulse(pulse)


func _draw_pulse(pulse: Dictionary) -> void:
	var origin: Vector2 = pulse["origin"]
	var max_range := float(pulse["range"])
	var strength := float(pulse["strength"])
	var color: Color = pulse["color"]
	var elapsed := Time.get_ticks_msec() / 1000.0 - float(pulse["start_time"])
	var radius := minf(pulse_speed * elapsed, max_range)
	var progress := clampf(radius / max_range, 0.0, 1.0)
	var fade := pow(1.0 - progress, 1.35)
	if fade <= 0.008:
		return

	# Halo inicial no ponto de emissão.
	if elapsed < 0.22:
		var flash := 1.0 - elapsed / 0.22
		draw_circle(origin, lerpf(7.0, 24.0, 1.0 - flash),
			Color(color.r, color.g, color.b, 0.16 * flash))
		draw_arc(origin, lerpf(10.0, 42.0, 1.0 - flash), 0.0, TAU, 48,
			Color(color.r, color.g, color.b, 0.42 * flash), 1.8, true)

	# Anel principal com brilho, corpo e fio claro.
	var width := lerpf(2.2, 4.6, strength)
	draw_arc(origin, radius, 0.0, TAU, 40,
		Color(color.r, color.g, color.b, 0.10 * fade), width * 4.2, true)
	draw_arc(origin, radius, 0.0, TAU, 40,
		Color(color.r, color.g, color.b, 0.78 * fade), width, true)

	# Ondas secundárias atrás da frente, como reverberação visual.
	for trail in range(1, 3):
		var trail_radius := radius - float(trail) * lerpf(17.0, 27.0, strength)
		if trail_radius <= 4.0:
			continue
		var trail_alpha := fade * (0.24 - float(trail) * 0.055)
		draw_arc(origin, trail_radius, 0.0, TAU, 36,
			Color(color.r, color.g, color.b, trail_alpha), 1.35, true)

	# Arcos interrompidos girando devagar: leitura de sonar, sem poluir.
	var arc_count := 6
	for i in arc_count:
		var start := _time * 0.22 + TAU * float(i) / float(arc_count)
		var length := lerpf(0.20, 0.38, strength)
		draw_arc(origin, radius + 7.0, start, start + length, 12,
			Color(color.r, color.g, color.b, 0.34 * fade), 1.25, true)

	# Partículas presas à frente da onda.
	var particle_count := int(lerpf(7.0, 13.0, strength)) if OS.has_feature("web") else int(lerpf(14.0, 26.0, strength))
	for i in particle_count:
		var angle := TAU * float(i) / float(particle_count)
		angle += sin(float(i) * 12.9898) * 0.035
		var jitter := sin(float(i) * 78.233 + elapsed * 5.0) * 3.2
		var pos := origin + Vector2.from_angle(angle) * (radius + jitter)
		var particle_alpha := fade * lerpf(0.20, 0.62, _hash01(i * 17))
		draw_circle(pos, lerpf(0.9, 2.2, _hash01(i * 31)),
			Color(color.r, color.g, color.b, particle_alpha))

	# Pequenos raios radiais apenas no eco forte.
	if strength > 0.35:
		for i in 8:
			var angle := TAU * float(i) / 8.0 + _time * 0.05
			var direction := Vector2.from_angle(angle)
			var inner := origin + direction * maxf(radius - 22.0, 0.0)
			var outer := origin + direction * (radius + 5.0)
			draw_line(inner, outer,
				Color(color.r, color.g, color.b, 0.16 * fade * strength), 1.1, true)


func _hash01(value: int) -> float:
	var hashed := sin(float(value) * 127.1) * 43758.5453
	return hashed - floor(hashed)
