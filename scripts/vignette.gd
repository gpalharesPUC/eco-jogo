extends Control
## Vinheta suave desenhada por código.
## Escurece as bordas para concentrar o olhar no eco, sem imagem externa.

@export var strength := 0.52
@export var steps := 10


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return

	# Bordas em camadas: barato, leve e sem shader.
	for i in steps:
		var p := float(i) / float(steps)
		var inset_x := rect.size.x * 0.20 * p
		var inset_y := rect.size.y * 0.24 * p
		var alpha := strength * pow(1.0 - p, 2.4) / float(steps) * 3.2
		var color := Color(0.0, 0.0, 0.0, clampf(alpha, 0.0, 0.20))
		var band := Rect2(
			Vector2(inset_x, inset_y),
			rect.size - Vector2(inset_x, inset_y) * 2.0
		)
		draw_rect(band, color, false, maxf(rect.size.x, rect.size.y) / float(steps) * 0.72)
