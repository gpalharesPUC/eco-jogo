extends Area2D
## Sombra do Silêncio: patrulha no escuro e só aparece bem no eco.
## Eco forte perto dela a atordoa por alguns segundos.

signal hit_player

var patrol_from := Vector2.ZERO
var patrol_to := Vector2.ZERO
var speed := 72.0
var theme_color := Color(0.72, 0.82, 1.0)

var _t := 0.0
var _direction := 1.0
var _stun_timer := 0.0
var _reveal_timer := 0.0
var _time := 0.0
var _player_ref: Node2D


func setup(data: Dictionary, theme: Color) -> void:
	patrol_from = data["from"]
	patrol_to = data["to"]
	speed = float(data.get("speed", 72.0))
	theme_color = theme
	position = patrol_from
	add_to_group("echo_points")
	add_to_group("shadow_enemies")
	collision_layer = 8
	collision_mask = 2
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 30.0
	shape.shape = circle
	shape.position = Vector2(0.0, -34.0)
	add_child(shape)
	body_entered.connect(_on_body_entered)


func receive_pulse(origin: Vector2, max_range: float, duration: float, _color: Color, strength: float, _speed: float) -> void:
	if origin.distance_to(global_position) <= max_range:
		_reveal_timer = maxf(_reveal_timer, duration)
		if strength >= 0.45 and origin.distance_to(global_position) <= 430.0:
			_stun_timer = maxf(_stun_timer, 3.0)


func is_stunned() -> bool:
	return _stun_timer > 0.0


func _process(delta: float) -> void:
	_time += delta
	_reveal_timer = maxf(_reveal_timer - delta, 0.0)
	_stun_timer = maxf(_stun_timer - delta, 0.0)
	if _stun_timer <= 0.0:
		var length := patrol_from.distance_to(patrol_to)
		if length > 1.0:
			_t += _direction * speed * delta / length
			if _t >= 1.0:
				_t = 1.0
				_direction = -1.0
			elif _t <= 0.0:
				_t = 0.0
				_direction = 1.0
			position = patrol_from.lerp(patrol_to, _t)
	if _is_near_player():
		queue_redraw()


func _is_near_player() -> bool:
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("player") as Node2D
	return _player_ref == null or absf(_player_ref.global_position.x - global_position.x) < 850.0


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and _stun_timer <= 0.0:
		hit_player.emit()


func _draw() -> void:
	if not _is_near_player():
		return
	var alpha := 0.18 + clampf(_reveal_timer, 0.0, 1.0) * 0.72
	if _stun_timer > 0.0:
		alpha *= 0.45
	var bob := sin(_time * 3.2) * 4.0
	var cloak := PackedVector2Array([
		Vector2(-24.0, 0.0), Vector2(-16.0, -58.0 + bob), Vector2(0.0, -78.0 + bob),
		Vector2(18.0, -58.0 + bob), Vector2(26.0, 0.0), Vector2(10.0, -10.0),
		Vector2(0.0, 2.0), Vector2(-12.0, -10.0),
	])
	draw_colored_polygon(cloak, Color(0.01, 0.01, 0.04, alpha))
	draw_polyline(PackedVector2Array([cloak[0], cloak[1], cloak[2], cloak[3], cloak[4]]),
		Color(theme_color.r, theme_color.g, theme_color.b, alpha * 0.8), 2.0, true)
	# Olhos vazios: dois cortes de luz.
	var eye_color := Color(1.0, 0.32, 0.28, alpha) if _stun_timer <= 0.0 else Color(0.7, 0.8, 1.0, alpha)
	draw_line(Vector2(-11.0, -58.0 + bob), Vector2(-3.0, -58.0 + bob), eye_color, 3.0, true)
	draw_line(Vector2(4.0, -58.0 + bob), Vector2(12.0, -58.0 + bob), eye_color, 3.0, true)
	if _stun_timer > 0.0:
		draw_arc(Vector2(0.0, -86.0 + bob), 14.0, _time * 4.0, _time * 4.0 + PI * 1.4, 18,
			Color(1, 1, 1, alpha), 2.0, true)
