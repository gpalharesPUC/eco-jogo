extends Area2D
## Objetos que respondem ao eco: sinos, cristais, fragmentos e vozes.
##
## Eles só são desenhados quando Theo ainda enxerga um pouco ou quando o
## pulso chega neles. Ao serem descobertos, entram no mapa da memória.

const EchoReveal := preload("res://scripts/echo_reveal.gd")

signal activated(interactable: Area2D)
signal discovered(interactable: Area2D)
signal collected(interactable: Area2D)

var interactable_id := ""
var kind := "switch"
var material_name := "pedra"
var target_id := ""
var min_strength := 0.0
var sequence_index := -1
var label_text := ""
var lore_text := ""
var vision_amount := 0.0
var theme_color := Color.WHITE
var is_discovered := false
var is_activated := false
var is_collected := false

var _pulses: Array = []
var _time := 0.0
var _activation_flash := 0.0
var _swing := 0.0
var _player_ref: Node2D
var _redraw_timer := 0.0


func setup(data: Dictionary, level_vision: float, level_theme: Color) -> void:
	interactable_id = String(data.get("id", ""))
	kind = String(data.get("kind", "switch"))
	material_name = String(data.get("material", "pedra"))
	target_id = String(data.get("target", ""))
	min_strength = float(data.get("min_strength", 0.0))
	sequence_index = int(data.get("sequence_index", -1))
	label_text = String(data.get("label", ""))
	lore_text = String(data.get("text", ""))
	vision_amount = level_vision
	theme_color = level_theme
	global_position = data.get("position", Vector2.ZERO)


func _ready() -> void:
	add_to_group("echo_interactables")
	collision_layer = 4
	collision_mask = 2
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 52.0
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_body_entered)


func receive_pulse(
	origin: Vector2,
	max_range: float,
	duration: float,
	color: Color,
	strength: float,
	speed: float
) -> void:
	_pulses.append(EchoReveal.make_pulse(origin, max_range, duration, color, strength, speed))
	var distance_to_origin := origin.distance_to(global_position)
	if distance_to_origin <= max_range:
		_mark_discovered()
	# Puzzles exigem proximidade: eco forte de longe revela, mas não resolve
	# tudo sozinho. Isso obriga Theo a chegar perto e escutar o material.
	var trigger_distance := 285.0
	if kind == "switch" and min_strength > 0.0:
		trigger_distance = 350.0
	if distance_to_origin <= trigger_distance and strength >= min_strength:
		_trigger()
	queue_redraw()


func reset_activation() -> void:
	is_activated = false
	_activation_flash = 0.0
	queue_redraw()


func mark_completed() -> void:
	is_activated = true
	_activation_flash = 1.0
	_swing = 1.0
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_activation_flash = maxf(0.0, _activation_flash - delta * 0.85)
	_swing = maxf(0.0, _swing - delta * 0.55)
	_pulses = EchoReveal.clean_pulses(_pulses)
	# Descoberta visual nas fases em que Theo ainda enxerga.
	if not is_discovered and vision_amount > 0.02:
		var player := _player()
		if player != null:
			var visual_radius := lerpf(180.0, 760.0, vision_amount)
			if player.global_position.distance_to(global_position) <= visual_radius:
				_mark_discovered()
	_redraw_timer -= delta
	if _is_near_player(980.0) and (not _pulses.is_empty() or _activation_flash > 0.0 or _redraw_timer <= 0.0):
		_redraw_timer = 1.0 / 30.0
		queue_redraw()


func _player() -> Node2D:
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("player") as Node2D
	return _player_ref


func _is_near_player(radius: float) -> bool:
	var player := _player()
	return player == null or absf(player.global_position.x - global_position.x) <= radius


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	_mark_discovered()
	if kind == "shard" and not is_collected:
		is_collected = true
		_activation_flash = 1.0
		collected.emit(self)
		queue_redraw()
	elif kind in ["false_call", "real_call"]:
		_trigger()


func _trigger() -> void:
	if kind == "shard" or is_collected:
		return
	if is_activated and kind != "sequence":
		return
	_activation_flash = 1.0
	_swing = 1.0
	if kind != "sequence":
		is_activated = true
	activated.emit(self)
	queue_redraw()


func _mark_discovered() -> void:
	if is_discovered:
		return
	is_discovered = true
	discovered.emit(self)


func _draw() -> void:
	if is_collected or not _is_near_player(980.0):
		return
	var reveal := EchoReveal.strongest_at(_pulses, global_position)
	var alpha := float(reveal["alpha"])
	var player := _player()
	if player != null and vision_amount > 0.0:
		var distance := player.global_position.distance_to(global_position)
		var visual_alpha := vision_amount * clampf(1.0 - distance / 820.0, 0.0, 1.0)
		alpha = maxf(alpha, visual_alpha)
	alpha = maxf(alpha, _activation_flash)
	if alpha <= 0.015:
		return

	var color: Color = reveal["color"]
	if float(reveal["alpha"]) < alpha * 0.65:
		color = theme_color
	var bob := sin(_time * 2.0 + float(interactable_id.hash() % 10)) * 3.0
	var center := Vector2(0.0, bob)

	# Halo e anéis de escuta.
	draw_circle(center, 31.0 + sin(_time * 2.4) * 2.5,
		Color(color.r, color.g, color.b, 0.055 * alpha))
	for ring in 2:
		var radius := 22.0 + float(ring) * 11.0 + sin(_time * 2.0 + float(ring)) * 2.0
		draw_arc(center, radius, _time * 0.35 + float(ring), _time * 0.35 + PI * 1.45 + float(ring),
			36, Color(color.r, color.g, color.b, (0.34 - float(ring) * 0.11) * alpha), 1.5, true)

	match kind:
		"shard":
			_draw_shard(center, alpha, color)
		"false_call", "real_call":
			_draw_call(center, alpha, color)
		"sequence":
			_draw_bell(center, alpha, color, true)
		_:
			if material_name == "metal":
				_draw_crystal(center, alpha, color)
			else:
				_draw_bell(center, alpha, color, false)

	if is_activated:
		draw_arc(center, 46.0, 0.0, TAU, 48,
			Color(0.72, 1.0, 0.82, 0.55 * alpha), 2.0, true)


func _draw_bell(center: Vector2, alpha: float, color: Color, is_sequence: bool) -> void:
	var swing_angle := sin(_time * 7.0) * 0.28 * _swing
	var top := center + Vector2(0.0, -34.0)
	var bell_center := center + Vector2(sin(swing_angle) * 18.0, 4.0)
	draw_line(top + Vector2(-24.0, 0.0), top + Vector2(24.0, 0.0),
		Color(0.62, 0.70, 0.82, 0.75 * alpha), 4.0, true)
	draw_line(top, bell_center + Vector2(0.0, -18.0),
		Color(color.r, color.g, color.b, 0.72 * alpha), 2.0, true)

	var bell := PackedVector2Array([
		bell_center + Vector2(-10.0, -20.0),
		bell_center + Vector2(10.0, -20.0),
		bell_center + Vector2(17.0, 12.0),
		bell_center + Vector2(22.0, 20.0),
		bell_center + Vector2(-22.0, 20.0),
		bell_center + Vector2(-17.0, 12.0),
	])
	draw_colored_polygon(bell, _material_fill(alpha))
	draw_polyline(PackedVector2Array([bell[0], bell[1], bell[2], bell[3], bell[4], bell[5], bell[0]]),
		Color(color.r, color.g, color.b, 0.92 * alpha), 2.2, true)
	draw_circle(bell_center + Vector2(sin(swing_angle) * 8.0, 25.0), 4.5,
		Color(1.0, 1.0, 1.0, 0.92 * alpha))
	if is_sequence:
		# Forma interna diferente por material: pedra quadrada, madeira
		# triângulo, metal círculo. Ajuda quem joga sem depender só da cor.
		match material_name:
			"pedra":
				draw_rect(Rect2(bell_center + Vector2(-6.0, -7.0), Vector2(12.0, 12.0)),
					Color(1.0, 1.0, 1.0, 0.72 * alpha), false, 1.8)
			"madeira":
				draw_polyline(PackedVector2Array([
					bell_center + Vector2(0.0, -10.0),
					bell_center + Vector2(9.0, 7.0),
					bell_center + Vector2(-9.0, 7.0),
					bell_center + Vector2(0.0, -10.0),
				]), Color(1.0, 1.0, 1.0, 0.72 * alpha), 1.8, true)
			_:
				draw_arc(bell_center, 8.0, 0.0, TAU, 28,
					Color(1.0, 1.0, 1.0, 0.72 * alpha), 1.8, true)


func _draw_crystal(center: Vector2, alpha: float, color: Color) -> void:
	var pulse := 1.0 + sin(_time * 3.2) * 0.06 + _activation_flash * 0.18
	var points := PackedVector2Array([
		center + Vector2(0.0, -27.0) * pulse,
		center + Vector2(13.0, -6.0) * pulse,
		center + Vector2(8.0, 22.0) * pulse,
		center + Vector2(-8.0, 22.0) * pulse,
		center + Vector2(-13.0, -6.0) * pulse,
	])
	draw_colored_polygon(points, Color(0.10, 0.22, 0.34, 0.88 * alpha))
	draw_polyline(PackedVector2Array([points[0], points[1], points[2], points[3], points[4], points[0]]),
		Color(color.r, color.g, color.b, 0.95 * alpha), 2.2, true)
	draw_line(points[0], center + Vector2(0.0, 24.0),
		Color(1.0, 1.0, 1.0, 0.55 * alpha), 1.4, true)
	draw_circle(center, 4.0 + _activation_flash * 4.0,
		Color(1.0, 1.0, 1.0, 0.9 * alpha))


func _draw_shard(center: Vector2, alpha: float, color: Color) -> void:
	var spin := sin(_time * 2.6) * 0.35
	var points := PackedVector2Array([
		center + Vector2(0.0, -20.0),
		center + Vector2(13.0 + spin * 5.0, 0.0),
		center + Vector2(0.0, 22.0),
		center + Vector2(-13.0 - spin * 5.0, 0.0),
	])
	draw_colored_polygon(points, Color(0.95, 0.82, 0.48, 0.42 * alpha))
	draw_polyline(PackedVector2Array([points[0], points[1], points[2], points[3], points[0]]),
		Color(1.0, 0.90, 0.58, 0.95 * alpha), 2.0, true)
	draw_circle(center, 3.2, Color(1.0, 1.0, 1.0, 0.95 * alpha))
	for i in 6:
		var angle := _time * 1.8 + TAU * float(i) / 6.0
		var pos := center + Vector2.from_angle(angle) * 27.0
		draw_circle(pos, 1.5, Color(color.r, color.g, color.b, 0.55 * alpha))


func _draw_call(center: Vector2, alpha: float, color: Color) -> void:
	# Fita presa num galho. A verdadeira é mais baixa e estável; a falsa
	# vibra rápido demais, como uma voz imitada pela água.
	var branch_start := center + Vector2(-34.0, -42.0)
	var branch_end := center + Vector2(22.0, -28.0)
	draw_line(branch_start, branch_end, Color(0.58, 0.68, 0.80, 0.72 * alpha), 3.5, true)
	var ribbon := PackedVector2Array()
	var speed := 2.1 if kind == "real_call" else 5.4
	for i in 9:
		var p := float(i) / 8.0
		var sway := sin(_time * speed - p * 5.5) * (2.0 + p * 7.0)
		ribbon.append(branch_end + Vector2(sway, p * 52.0))
	draw_polyline(ribbon, Color(0.78, 0.84, 0.92, 0.28 * alpha), 7.0, true)
	draw_polyline(ribbon, Color(1.0, 1.0, 1.0, 0.88 * alpha), 3.2, true)
	for ring in 3:
		var phase := fmod(_time * (0.45 if kind == "real_call" else 0.85) + float(ring) / 3.0, 1.0)
		draw_arc(center, lerpf(18.0, 58.0, phase), 0.0, TAU, 48,
			Color(color.r, color.g, color.b, (1.0 - phase) * 0.28 * alpha), 1.4, true)


func _material_fill(alpha: float) -> Color:
	match material_name:
		"madeira":
			return Color(0.16, 0.09, 0.045, 0.92 * alpha)
		"metal":
			return Color(0.08, 0.13, 0.20, 0.92 * alpha)
		"folhas":
			return Color(0.04, 0.14, 0.08, 0.92 * alpha)
		_:
			return Color(0.07, 0.10, 0.15, 0.92 * alpha)
