extends StaticBody2D
## Porta de pedra/metal que abre quando um sino ou chamada verdadeira acorda.

const EchoReveal := preload("res://scripts/echo_reveal.gd")

var door_id := ""
var size := Vector2(56.0, 170.0)
var material_name := "pedra"
var vision_amount := 0.0
var theme_color := Color.WHITE
var is_open := false

var _open_amount := 0.0
var _pulses: Array = []
var _time := 0.0
var _collision: CollisionShape2D
var _shape: RectangleShape2D
var _redraw_timer := 0.0


func setup(data: Dictionary, level_vision: float, level_theme: Color) -> void:
	door_id = String(data.get("id", ""))
	size = data.get("size", Vector2(56.0, 170.0))
	material_name = String(data.get("material", "pedra"))
	vision_amount = level_vision
	theme_color = level_theme
	global_position = data.get("position", Vector2.ZERO)


func _ready() -> void:
	add_to_group("echo_surfaces")
	add_to_group("echo_doors")
	collision_layer = 1
	collision_mask = 0
	_collision = CollisionShape2D.new()
	_shape = RectangleShape2D.new()
	_shape.size = size
	_collision.shape = _shape
	add_child(_collision)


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


func open_door() -> void:
	is_open = true


func _process(delta: float) -> void:
	_time += delta
	var target := 1.0 if is_open else 0.0
	_open_amount = move_toward(_open_amount, target, delta * 0.72)
	if _collision != null and _shape != null:
		var remaining := maxf(1.0 - _open_amount, 0.02)
		_shape.size = Vector2(size.x, size.y * remaining)
		_collision.position.y = size.y * _open_amount * 0.5
		_collision.disabled = _open_amount > 0.92
	_pulses = EchoReveal.clean_pulses(_pulses)
	_redraw_timer -= delta
	if not _pulses.is_empty() or _open_amount != target or _redraw_timer <= 0.0:
		_redraw_timer = 1.0 / 30.0
		queue_redraw()


func _draw() -> void:
	var reveal := EchoReveal.strongest_at(_pulses, global_position)
	var alpha := float(reveal["alpha"])
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and vision_amount > 0.0:
		var distance := player.global_position.distance_to(global_position)
		alpha = maxf(alpha, vision_amount * clampf(1.0 - distance / 840.0, 0.0, 1.0))
	if alpha <= 0.015:
		return
	var color: Color = reveal["color"]
	if float(reveal["alpha"]) < alpha * 0.65:
		color = theme_color

	var half := size * 0.5
	var visible_height := size.y * (1.0 - _open_amount)
	var top := -half.y + size.y * _open_amount
	# Sombra e moldura.
	draw_rect(Rect2(Vector2(-half.x + 10.0, top + 12.0), Vector2(size.x, visible_height)),
		Color(0.0, 0.0, 0.0, 0.42 * alpha))
	var fill := Color(0.055, 0.075, 0.105, 0.96 * alpha)
	if material_name == "metal":
		fill = Color(0.045, 0.075, 0.115, 0.96 * alpha)
	draw_rect(Rect2(Vector2(-half.x, top), Vector2(size.x, visible_height)), fill)
	draw_rect(Rect2(Vector2(-half.x, top), Vector2(size.x, visible_height)),
		Color(color.r, color.g, color.b, 0.82 * alpha), false, 2.4)

	# Placas, rebites e símbolo de sino no centro.
	var rows := 5
	for row in rows:
		var y := top + visible_height * float(row + 1) / float(rows + 1)
		if y > half.y - 6.0:
			continue
		draw_line(Vector2(-half.x + 5.0, y), Vector2(half.x - 5.0, y),
			Color(0.72, 0.82, 0.94, 0.20 * alpha), 1.3, true)
	for side in [-1.0, 1.0]:
		for row in 6:
			var y := top + 16.0 + float(row) * maxf((visible_height - 32.0) / 5.0, 1.0)
			if y < half.y - 8.0:
				draw_circle(Vector2(side * (half.x - 8.0), y), 2.2,
					Color(0.88, 0.92, 0.98, 0.62 * alpha))
	var center := Vector2(0.0, top + visible_height * 0.42)
	draw_arc(center, 15.0 + sin(_time * 2.0) * 1.5, 0.0, TAU, 36,
		Color(color.r, color.g, color.b, 0.72 * alpha), 2.0, true)
	draw_circle(center, 3.5, Color(1.0, 1.0, 1.0, 0.9 * alpha))
