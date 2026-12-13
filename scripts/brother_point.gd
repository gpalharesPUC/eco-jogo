extends Area2D
## Ponto de Eco do Irmão.
##
## Antes da chegada, ele só aparece se o eco de Theo tocar o lugar:
## pegadas, uma fita presa na pedra e a silhueta distante do irmão.
## Ao entrar na área, a fase assume a sequência final.

const EchoReveal := preload("res://scripts/echo_reveal.gd")

signal reached

var vision_amount := 0.0
var theme_color := Color.WHITE

var _pulses: Array = []
var _time := 0.0
var _activated := false
var _activation_time := 0.0


func _ready() -> void:
	add_to_group("echo_points")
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
	queue_redraw()


func activate() -> void:
	_activated = true
	_activation_time = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if _activated:
		_activation_time += delta
	if not _pulses.is_empty() or _activated or vision_amount > 0.01:
		_pulses = EchoReveal.clean_pulses(_pulses)
		queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if _activated:
		return
	if body.is_in_group("player"):
		reached.emit()


func _draw() -> void:
	var reveal := EchoReveal.strongest_at(_pulses, global_position + Vector2(35.0, -62.0))
	var alpha := float(reveal["alpha"])
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and vision_amount > 0.0:
		var distance := player.global_position.distance_to(global_position)
		alpha = maxf(alpha, vision_amount * clampf(1.0 - distance / 900.0, 0.0, 1.0))
	if _activated:
		# Na sequência final, a lembrança fica um pouco mais presente,
		# mas continua frágil e distante.
		var sequence_alpha := clampf(_activation_time / 1.4, 0.0, 1.0)
		alpha = maxf(alpha, sequence_alpha * 0.82)
	if alpha <= 0.012:
		return

	var color: Color = reveal["color"]
	if float(reveal["alpha"]) < alpha * 0.65:
		color = theme_color
	_draw_footprints(alpha, color)
	_draw_ribbon(alpha, color)
	_draw_brother(alpha, color)
	if _activated:
		_draw_memory_rings(alpha, color)


func _draw_footprints(alpha: float, color: Color) -> void:
	for i in 6:
		var x := -118.0 + float(i) * 24.0
		var y := -2.0 + (3.0 if i % 2 == 0 else -2.0)
		var footprint_alpha := alpha * lerpf(0.18, 0.52, float(i) / 5.0)
		draw_circle(Vector2(x, y), 3.4, Color(color.r, color.g, color.b, footprint_alpha))
		draw_circle(Vector2(x + 5.0, y + 1.0), 2.0,
			Color(color.r, color.g, color.b, footprint_alpha * 0.8))


func _draw_ribbon(alpha: float, color: Color) -> void:
	# Uma fita presa num galho: sinal de que alguém passou por ali.
	var branch_start := Vector2(104.0, -154.0)
	var branch_end := Vector2(132.0, -138.0)
	draw_line(branch_start, branch_end, Color(0.55, 0.66, 0.78, 0.55 * alpha), 3.0, true)
	var ribbon_points := PackedVector2Array()
	for i in 9:
		var p := float(i) / 8.0
		var sway := sin(_time * 2.3 - p * 5.5) * (2.0 + p * 7.0)
		ribbon_points.append(branch_end + Vector2(sway, p * 48.0))
	draw_polyline(ribbon_points, Color(0.78, 0.84, 0.92, 0.28 * alpha), 7.0, true)
	draw_polyline(ribbon_points, Color(1.0, 1.0, 1.0, 0.82 * alpha), 3.2, true)
	draw_circle(branch_end, 3.0, Color(color.r, color.g, color.b, 0.8 * alpha))


func _draw_brother(alpha: float, color: Color) -> void:
	# Silhueta um pouco maior que Theo, de costas/meio perfil, braço levantado.
	var base := Vector2(76.0, 0.0)
	var sway := sin(_time * 1.35) * 1.6
	var hip := base + Vector2(sway * 0.3, -34.0)
	var shoulder := base + Vector2(sway, -58.0)
	var head := shoulder + Vector2(2.0, -15.0)
	var line := Color(color.r, color.g, color.b, 0.78 * alpha)
	var soft := Color(color.r, color.g, color.b, 0.30 * alpha)

	# Halo de memória atrás dele.
	draw_circle(head + Vector2(0.0, 12.0), 48.0,
		Color(color.r, color.g, color.b, 0.045 * alpha))
	draw_arc(head + Vector2(0.0, 12.0), 48.0, 0.0, TAU, 64,
		Color(color.r, color.g, color.b, 0.13 * alpha), 1.2, true)

	# Pernas e tronco.
	draw_polyline(PackedVector2Array([hip, base + Vector2(-9.0, -17.0), base + Vector2(-11.0, 0.0)]),
		soft, 6.0, true)
	draw_polyline(PackedVector2Array([hip, base + Vector2(8.0, -18.0), base + Vector2(12.0, 0.0)]),
		line, 5.2, true)
	var torso := PackedVector2Array([
		shoulder + Vector2(-10.0, 0.0),
		shoulder + Vector2(10.0, 0.0),
		hip + Vector2(11.0, 3.0),
		hip + Vector2(-11.0, 3.0),
	])
	draw_colored_polygon(torso, Color(0.035, 0.055, 0.080, 0.72 * alpha))
	draw_polyline(PackedVector2Array([torso[0], torso[1], torso[2], torso[3], torso[0]]),
		line, 1.8, true)

	# Braço levantado chamando; o outro segura a ponta de um cachecol.
	var raised_hand := shoulder + Vector2(-24.0, -25.0 + sin(_time * 2.0) * 2.0)
	draw_polyline(PackedVector2Array([
		shoulder + Vector2(-7.0, 2.0),
		shoulder + Vector2(-18.0, -10.0),
		raised_hand,
	]), line, 4.6, true)
	draw_circle(raised_hand, 3.2, line)
	draw_polyline(PackedVector2Array([
		shoulder + Vector2(8.0, 2.0),
		shoulder + Vector2(17.0, 15.0),
		shoulder + Vector2(13.0, 29.0),
	]), soft, 4.4, true)

	# Cabeça e cabelo.
	draw_circle(head, 12.0, Color(0.045, 0.065, 0.090, 0.82 * alpha))
	draw_arc(head, 12.0, 0.0, TAU, 42, line, 1.8, true)
	var hair := PackedVector2Array()
	for i in 11:
		var p := float(i) / 10.0
		var angle := lerpf(PI * 0.95, PI * 2.05, p)
		hair.append(head + Vector2(cos(angle) * 12.8, sin(angle) * 12.8 - 1.0))
	hair.append(head + Vector2(7.0, -4.0))
	hair.append(head + Vector2(0.0, -7.0))
	hair.append(head + Vector2(-8.0, -3.0))
	draw_colored_polygon(hair, Color(0.92, 0.96, 1.0, 0.72 * alpha))

	# Cachecol do irmão voando na direção contrária: eles estão se procurando.
	var scarf := PackedVector2Array()
	for i in 9:
		var p := float(i) / 8.0
		scarf.append(shoulder + Vector2(
			p * 38.0,
			4.0 + sin(_time * 3.4 - p * 6.0) * (1.5 + p * 4.0)
		))
	draw_polyline(scarf, soft, 6.0, true)
	draw_polyline(scarf, line, 3.0, true)


func _draw_memory_rings(alpha: float, color: Color) -> void:
	var center := Vector2(76.0, -58.0)
	for ring in 3:
		var phase := fmod(_activation_time * 0.42 + float(ring) / 3.0, 1.0)
		var radius := lerpf(24.0, 150.0, phase)
		var ring_alpha := (1.0 - phase) * 0.30 * alpha
		draw_arc(center, radius, 0.0, TAU, 96,
			Color(color.r, color.g, color.b, ring_alpha), 1.5, true)
