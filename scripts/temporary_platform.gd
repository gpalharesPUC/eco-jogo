extends StaticBody2D
## Plataforma de eco temporário.
##
## Ela só fica sólida enquanto o eco ainda está "vivo" nela. Quando o
## tempo acaba, pisca como aviso e some, obrigando Theo a emitir outro
## pulso ou atravessar rápido.

var platform_id := ""
var size := Vector2(180.0, 34.0)
var material_name := "metal"
var active_time := 3.2
var theme_color := Color.WHITE

var _timer := 0.0
var _shape: CollisionShape2D
var _time := 0.0
var _redraw_timer := 0.0


func setup(data: Dictionary, theme: Color) -> void:
	platform_id = String(data.get("id", ""))
	position = data["position"]
	size = data.get("size", Vector2(180.0, 34.0))
	material_name = String(data.get("material", "metal"))
	active_time = float(data.get("active_time", 3.2))
	theme_color = theme
	add_to_group("echo_surfaces")
	add_to_group("temporary_platforms")
	_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	_shape.shape = rect
	_shape.disabled = true
	add_child(_shape)


func get_echo_material() -> String:
	return material_name


func is_active() -> bool:
	return _timer > 0.0


func receive_pulse(origin: Vector2, max_range: float, _duration: float, _color: Color, strength: float, _speed: float) -> void:
	if origin.distance_to(global_position) <= max_range + size.x * 0.45:
		activate(active_time + strength * 0.8)


func activate(duration: float) -> void:
	_timer = maxf(_timer, duration)
	if _shape != null:
		_shape.set_deferred("disabled", false)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if _timer > 0.0:
		_timer -= delta
		if _timer <= 0.0:
			_timer = 0.0
			if _shape != null:
				_shape.set_deferred("disabled", true)
		queue_redraw()
	else:
		_redraw_timer -= delta
		if _redraw_timer <= 0.0:
			_redraw_timer = 1.0 / 20.0
			queue_redraw()


func _draw() -> void:
	var half := size * 0.5
	var active := _timer > 0.0
	var ratio := clampf(_timer / maxf(active_time, 0.01), 0.0, 1.0)
	var warning := active and _timer < 0.65 and int(_time * 10.0) % 2 == 0
	var alpha := 0.92 if active else 0.16
	if warning:
		alpha = 0.38
	var body := PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x - 12.0, half.y), Vector2(-half.x + 12.0, half.y),
	])
	draw_colored_polygon(body, Color(0.05, 0.12, 0.18, alpha * 0.82))
	draw_polyline(PackedVector2Array([body[0], body[1], body[2], body[3], body[0]]),
		Color(theme_color.r, theme_color.g, theme_color.b, alpha), 2.4, true)
	# Cristais nas pontas e barra do tempo restante.
	for side in [-1.0, 1.0]:
		var tip := Vector2(side * (half.x - 8.0), -half.y - 14.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(side * (half.x - 18.0), -half.y), tip,
			Vector2(side * (half.x + 2.0), -half.y),
		]), Color(theme_color.r, theme_color.g, theme_color.b, alpha * 0.75))
	if active:
		draw_rect(Rect2(-half.x, half.y + 7.0, size.x, 4.0), Color(1, 1, 1, 0.16))
		draw_rect(Rect2(-half.x, half.y + 7.0, size.x * ratio, 4.0),
			Color(theme_color.r, theme_color.g, theme_color.b, 0.9))
	else:
		draw_line(Vector2(-half.x + 14.0, 0.0), Vector2(half.x - 14.0, 0.0),
			Color(theme_color.r, theme_color.g, theme_color.b, 0.28), 1.4, true)
