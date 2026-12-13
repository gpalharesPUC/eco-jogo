extends AnimatableBody2D
## Plataforma móvel acordada pelo eco.
## Ela carrega Theo de verdade e desenha correntes/engrenagens animadas.

const EchoReveal := preload("res://scripts/echo_reveal.gd")

var platform_id := ""
var start_point := Vector2.ZERO
var end_point := Vector2.ZERO
var size := Vector2(220.0, 42.0)
var material_name := "madeira"
var move_speed := 72.0
var vision_amount := 0.0
var theme_color := Color.WHITE
var is_active := false

var _progress := 0.0
var _direction := 1.0
var _pulses: Array = []
var _time := 0.0
var _redraw_timer := 0.0


func setup(data: Dictionary, level_vision: float, level_theme: Color) -> void:
	platform_id = String(data.get("id", ""))
	start_point = data.get("start", Vector2.ZERO)
	end_point = data.get("end", Vector2.ZERO)
	size = data.get("size", Vector2(220.0, 42.0))
	material_name = String(data.get("material", "madeira"))
	move_speed = float(data.get("speed", 72.0))
	vision_amount = level_vision
	theme_color = level_theme
	global_position = start_point


func _ready() -> void:
	add_to_group("echo_surfaces")
	add_to_group("moving_platforms")
	collision_layer = 1
	collision_mask = 0
	sync_to_physics = true
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	add_child(collision)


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


func get_echo_material() -> String:
	return material_name


func activate_platform() -> void:
	is_active = true


func _physics_process(delta: float) -> void:
	_time += delta
	if is_active:
		var distance := start_point.distance_to(end_point)
		if distance > 1.0:
			_progress += _direction * move_speed * delta / distance
			if _progress >= 1.0:
				_progress = 1.0
				_direction = -1.0
			elif _progress <= 0.0:
				_progress = 0.0
				_direction = 1.0
			var eased := _progress * _progress * (3.0 - 2.0 * _progress)
			global_position = start_point.lerp(end_point, eased)
	_pulses = EchoReveal.clean_pulses(_pulses)
	_redraw_timer -= delta
	if not _pulses.is_empty() or is_active or _redraw_timer <= 0.0:
		_redraw_timer = 1.0 / 30.0
		queue_redraw()


func _draw() -> void:
	var reveal := EchoReveal.strongest_at(_pulses, global_position)
	var alpha := float(reveal["alpha"])
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and vision_amount > 0.0:
		var distance := player.global_position.distance_to(global_position)
		alpha = maxf(alpha, vision_amount * clampf(1.0 - distance / 860.0, 0.0, 1.0))
	if is_active:
		alpha = maxf(alpha, 0.24)
	if alpha <= 0.015:
		return
	var color: Color = reveal["color"]
	if float(reveal["alpha"]) < alpha * 0.65:
		color = theme_color
	var half := size * 0.5

	# Correntes para cima, com balanço leve.
	for side in [-0.78, 0.78]:
		var anchor := Vector2(half.x * side, -half.y)
		var top := anchor + Vector2(sin(_time * 1.4 + side) * 4.0, -118.0)
		draw_line(anchor, top, Color(0.66, 0.74, 0.86, 0.48 * alpha), 2.0, true)
		for link in 7:
			var pos := anchor.lerp(top, float(link) / 6.0)
			draw_arc(pos, 3.2, 0.0, TAU, 12,
				Color(color.r, color.g, color.b, 0.42 * alpha), 1.1, true)

	# Sombra, corpo e tábuas.
	draw_rect(Rect2(Vector2(-half.x + 9.0, -half.y + 13.0), size),
		Color(0.0, 0.0, 0.0, 0.44 * alpha))
	draw_rect(Rect2(-half, size), Color(0.11, 0.065, 0.035, 0.96 * alpha))
	draw_rect(Rect2(-half, size), Color(color.r, color.g, color.b, 0.88 * alpha), false, 2.4)
	for i in range(1, 6):
		var x := -half.x + size.x * float(i) / 6.0
		draw_line(Vector2(x, -half.y + 3.0), Vector2(x, half.y - 3.0),
			Color(0.03, 0.018, 0.008, 0.55 * alpha), 2.0, true)
	draw_line(Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Color(1.0, 1.0, 1.0, 0.72 * alpha), 2.0, true)

	# Engrenagens laterais girando quando ativa.
	for side_value in [-1.0, 1.0]:
		var side: float = side_value
		var center := Vector2(side * (half.x - 18.0), 0.0)
		var rotation: float = _time * (2.4 if is_active else 0.25) * side
		draw_arc(center, 11.0, 0.0, TAU, 28,
			Color(color.r, color.g, color.b, 0.72 * alpha), 2.0, true)
		for tooth in 6:
			var angle: float = rotation + TAU * float(tooth) / 6.0
			draw_line(center + Vector2.from_angle(angle) * 7.0,
				center + Vector2.from_angle(angle) * 14.0,
				Color(0.88, 0.92, 0.98, 0.72 * alpha), 2.0, true)
