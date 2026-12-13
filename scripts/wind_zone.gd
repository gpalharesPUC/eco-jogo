extends Node2D
## Zona de vento visível pelo eco: empurra Theo e mostra riscos no ar.

var zone_rect := Rect2()
var force := Vector2.ZERO
var theme_color := Color(0.75, 0.88, 1.0)

var _time := 0.0
var _redraw_timer := 0.0
var _player_ref: Node2D


func setup(data: Dictionary, theme: Color) -> void:
	position = data["position"]
	zone_rect = Rect2(-Vector2(data["size"]) * 0.5, data["size"])
	force = data.get("force", Vector2(-90.0, 0.0))
	theme_color = theme
	add_to_group("wind_zones")


func contains_point(point: Vector2) -> bool:
	return Rect2(global_position + zone_rect.position, zone_rect.size).has_point(point)


func _process(delta: float) -> void:
	_time += delta
	_redraw_timer -= delta
	if _redraw_timer <= 0.0 and _is_near_player():
		_redraw_timer = 1.0 / 24.0
		queue_redraw()


func _is_near_player() -> bool:
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("player") as Node2D
	return _player_ref == null or absf(_player_ref.global_position.x - global_position.x) < 850.0


func _draw() -> void:
	if not _is_near_player():
		return
	var direction := signf(force.x) if absf(force.x) > 1.0 else 1.0
	for i in 12:
		var seed := float(i) * 37.0
		var travel := fmod(_time * (90.0 + absf(force.x) * 0.7) + seed * 11.0, zone_rect.size.x)
		var x := zone_rect.position.x + (travel if direction > 0.0 else zone_rect.size.x - travel)
		var y := zone_rect.position.y + fmod(seed * 13.0, zone_rect.size.y)
		y += sin(_time * 2.0 + seed) * 5.0
		var length := lerpf(34.0, 78.0, fmod(seed, 1.0))
		draw_line(Vector2(x, y), Vector2(x + direction * length, y - 3.0),
			Color(theme_color.r, theme_color.g, theme_color.b, 0.20), 1.6, true)
