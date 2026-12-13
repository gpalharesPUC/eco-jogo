extends Node2D
## Irmão de Theo no filminho final, desenhado por código.

var walk_amount := 0.0
var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var bob := absf(sin(_time * 7.0)) * 3.0 * walk_amount
	var hip := Vector2(0.0, -42.0 - bob)
	var shoulder := Vector2(-2.0, -72.0 - bob)
	var head := shoulder + Vector2(-3.0, -17.0)
	var swing := sin(_time * 7.0) * 13.0 * walk_amount
	# Pernas e braços.
	draw_polyline(PackedVector2Array([hip, Vector2(-6.0 - swing * 0.4, -20.0), Vector2(-9.0 - swing, 0.0)]),
		Color(0.55, 0.62, 0.78, 0.95), 7.0, true)
	draw_polyline(PackedVector2Array([hip, Vector2(6.0 + swing * 0.4, -20.0), Vector2(9.0 + swing, 0.0)]),
		Color(0.82, 0.88, 0.98, 0.98), 7.0, true)
	draw_polyline(PackedVector2Array([shoulder, Vector2(-20.0, -48.0 - bob), Vector2(-30.0, -34.0 - bob)]),
		Color(1, 1, 1, 0.98), 6.0, true)
	draw_polyline(PackedVector2Array([shoulder + Vector2(8.0, 2.0), Vector2(18.0, -46.0 - bob), Vector2(14.0, -28.0 - bob)]),
		Color(0.78, 0.84, 0.94, 0.95), 6.0, true)
	# Casaco, cabeça, cabelo e fita igual à da mochila de Theo.
	draw_colored_polygon(PackedVector2Array([
		shoulder + Vector2(-13.0, 0.0), shoulder + Vector2(13.0, 0.0),
		hip + Vector2(15.0, 6.0), hip + Vector2(-15.0, 6.0),
	]), Color(0.08, 0.14, 0.22, 0.98))
	draw_polyline(PackedVector2Array([
		shoulder + Vector2(-13.0, 0.0), shoulder + Vector2(13.0, 0.0),
		hip + Vector2(15.0, 6.0), hip + Vector2(-15.0, 6.0), shoulder + Vector2(-13.0, 0.0),
	]), Color.WHITE, 2.0, true)
	draw_circle(head, 16.0, Color(0.90, 0.92, 0.97, 0.98))
	draw_arc(head, 16.0, PI * 0.95, PI * 2.05, 24, Color(0.10, 0.12, 0.18), 7.0, true)
	draw_arc(head + Vector2(-6.0, 1.0), 4.2, PI * 0.12, PI * 0.88, 12, Color(0.05, 0.07, 0.10), 1.8, true)
	draw_line(shoulder + Vector2(-12.0, 8.0), shoulder + Vector2(-24.0, 24.0 + sin(_time * 3.0) * 3.0),
		Color(0.92, 0.30, 0.34, 0.95), 4.0, true)
	# Halo de eco ao redor dele.
	draw_arc(Vector2(0.0, -52.0), 58.0 + sin(_time * 2.0) * 5.0, 0.0, TAU, 48,
		Color(1.0, 0.92, 0.72, 0.28), 2.0, true)
