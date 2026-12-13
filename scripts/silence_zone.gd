extends Node2D
## Zona de silêncio: o ar "engole" o eco, reduzindo alcance e duração.

var zone_rect := Rect2()
var factor := 0.55

var _time := 0.0
var _redraw_timer := 0.0
var _player_ref: Node2D


func setup(data: Dictionary) -> void:
	position = data["position"]
	zone_rect = Rect2(-Vector2(data["size"]) * 0.5, data["size"])
	factor = float(data.get("factor", 0.55))
	add_to_group("silence_zones")


func contains_point(point: Vector2) -> bool:
	return Rect2(global_position + zone_rect.position, zone_rect.size).has_point(point)


func _process(delta: float) -> void:
	_time += delta
	_redraw_timer -= delta
	if _redraw_timer <= 0.0 and _is_near_player():
		_redraw_timer = 1.0 / 15.0
		queue_redraw()


func _is_near_player() -> bool:
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("player") as Node2D
	return _player_ref == null or absf(_player_ref.global_position.x - global_position.x) < 900.0


func _draw() -> void:
	if not _is_near_player():
		return
	draw_rect(zone_rect, Color(0.02, 0.0, 0.05, 0.30))
	draw_rect(zone_rect, Color(0.62, 0.48, 1.0, 0.28), false, 2.0)
	for i in 7:
		var x := zone_rect.position.x + fmod(float(i) * 173.0 + _time * 12.0, zone_rect.size.x)
		var y := zone_rect.position.y + fmod(float(i) * 97.0, zone_rect.size.y)
		draw_arc(Vector2(x, y), 22.0 + sin(_time + float(i)) * 5.0, 0.4, PI - 0.4, 14,
			Color(0.72, 0.58, 1.0, 0.20), 1.6, true)
