extends Node2D
## Cenário em profundidade revelado pelo eco.
##
## layer_mode = 0: fundo distante e meio-termo (colinas, árvores e ruínas).
## layer_mode = 1: primeiro plano (cipós e folhas nas bordas da tela).
## Nada aqui colide; é memória visual. Quando o eco apaga, volta o preto.

const EchoReveal := preload("res://scripts/echo_reveal.gd")

@export_enum("fundo", "primeiro_plano") var layer_mode := 0
@export var level_width := 2700.0
@export var detail_seed := 7
@export_range(0.0, 1.0) var vision_amount := 0.0
@export var theme_tint := Color.WHITE
@export var weather := "poeira"
@export var level_id := 1

var _pulses: Array = []
var _time := 0.0
var _player_ref: Node2D
var _redraw_timer := 0.0


func _ready() -> void:
	add_to_group("echo_backdrops")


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


func _process(delta: float) -> void:
	_time += delta
	if not _pulses.is_empty():
		_pulses = EchoReveal.clean_pulses(_pulses)
	_redraw_timer -= delta
	if not _pulses.is_empty() or _redraw_timer <= 0.0:
		_redraw_timer = 1.0 / 15.0
		queue_redraw()


func _player() -> Node2D:
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("player") as Node2D
	return _player_ref


func _visible_x_range() -> Vector2:
	var player := _player()
	var center := player.global_position.x if player != null else 576.0
	return Vector2(center - 690.0, center + 690.0)


func _x_visible(x: float, margin: float = 180.0) -> bool:
	var range_x := _visible_x_range()
	return x >= range_x.x - margin and x <= range_x.y + margin


func _vision_alpha(reveal: Dictionary, cap: float, point: Vector2) -> float:
	var alpha := float(reveal["alpha"]) * cap
	if vision_amount > 0.0:
		var player := _player()
		if player != null:
			var distance := player.global_position.distance_to(point)
			var visual := vision_amount * cap * clampf(1.0 - distance / 1050.0, 0.0, 1.0)
			alpha = maxf(alpha, visual)
	return alpha


func _draw() -> void:
	if _pulses.is_empty() and vision_amount <= 0.01 and weather not in ["chuva", "folhas", "vagalumes"]:
		return
	if layer_mode == 1:
		_draw_foreground()
		_draw_weather()
	else:
		_draw_sky()
		_draw_distant_ridge()
		_draw_ruins()
		_draw_trees()
		_draw_props()
		_draw_dust()


func _draw_distant_ridge() -> void:
	# Colina/ruína distante em segmentos: cada pedaço acende na sua vez.
	var step := 190.0
	var range_x := _visible_x_range()
	var x := maxf(-80.0, floor(range_x.x / step) * step)
	while x < minf(level_width + 80.0, range_x.y + step):
		var y0 := _ridge_y(x)
		var y1 := _ridge_y(x + step)
		var midpoint := Vector2(x + step * 0.5, (y0 + y1) * 0.5)
		var reveal := EchoReveal.strongest_at(_pulses, midpoint)
		var alpha := _vision_alpha(reveal, 0.34, midpoint)
		if alpha > 0.012:
			var polygon := PackedVector2Array([
				Vector2(x, y0),
				Vector2(x + step + 1.0, y1),
				Vector2(x + step + 1.0, 735.0),
				Vector2(x, 735.0),
			])
			draw_colored_polygon(polygon, Color(0.012, 0.026, 0.052, alpha))
			var color: Color = reveal["color"]
			draw_line(Vector2(x, y0), Vector2(x + step, y1),
				_with_alpha(color, alpha * 0.72), 1.6, true)
		x += step


func _draw_ruins() -> void:
	# Arcos quebrados contam, sem texto, que Theo atravessa um lugar antigo.
	var arches := [
		{"x": 760.0, "base": 500.0, "width": 230.0, "height": 285.0},
		{"x": 1545.0, "base": 520.0, "width": 270.0, "height": 320.0},
		{"x": 2320.0, "base": 475.0, "width": 310.0, "height": 350.0},
	]
	for arch_index in arches.size():
		var arch: Dictionary = arches[arch_index]
		if not _x_visible(float(arch["x"]), 260.0):
			continue
		var center_x := float(arch["x"])
		var base_y := float(arch["base"])
		var width := float(arch["width"])
		var height := float(arch["height"])
		var left_x := center_x - width * 0.5
		var right_x := center_x + width * 0.5
		var top_y := base_y - height

		_draw_column(Vector2(left_x, base_y), height * 0.72, arch_index * 2 + 1)
		_draw_column(Vector2(right_x, base_y), height * 0.58, arch_index * 2 + 2)

		# Arco em pequenos segmentos, com uma falha proposital.
		var segments := 12
		for i in segments:
			if i in [4, 11]:
				continue
			var a0 := PI + PI * float(i) / float(segments)
			var a1 := PI + PI * float(i + 1) / float(segments)
			var p0 := Vector2(center_x + cos(a0) * width * 0.5, top_y + height * 0.34 + sin(a0) * height * 0.34)
			var p1 := Vector2(center_x + cos(a1) * width * 0.5, top_y + height * 0.34 + sin(a1) * height * 0.34)
			var reveal := EchoReveal.strongest_at(_pulses, (p0 + p1) * 0.5)
			var alpha := _vision_alpha(reveal, 0.52, (p0 + p1) * 0.5)
			if alpha <= 0.012:
				continue
			var color: Color = reveal["color"]
			draw_line(p0, p1, _with_alpha(color, alpha), 3.2, true)

		# Pedras caídas na base do arco.
		for stone in 4:
			var stone_pos := Vector2(
				center_x + lerpf(-width * 0.48, width * 0.48, _hash01(arch_index * 31 + stone * 17)),
				base_y - lerpf(2.0, 18.0, _hash01(arch_index * 43 + stone * 11))
			)
			var reveal := EchoReveal.strongest_at(_pulses, stone_pos)
			var alpha := _vision_alpha(reveal, 0.42, stone_pos)
			if alpha > 0.012:
				draw_circle(stone_pos, lerpf(3.0, 8.0, _hash01(stone * 7 + arch_index)),
					Color(0.45, 0.58, 0.74, alpha))


func _draw_column(base: Vector2, height: float, seed_offset: int) -> void:
	var segments := 5
	for i in segments:
		var p0 := float(i) / float(segments)
		var p1 := float(i + 1) / float(segments)
		var y0 := base.y - height * p0
		var y1 := base.y - height * p1
		var lean0 := sin(p0 * 2.2 + float(seed_offset)) * 3.0
		var lean1 := sin(p1 * 2.2 + float(seed_offset)) * 3.0
		var midpoint := Vector2(base.x + (lean0 + lean1) * 0.5, (y0 + y1) * 0.5)
		var reveal := EchoReveal.strongest_at(_pulses, midpoint)
		var alpha := _vision_alpha(reveal, 0.48, midpoint)
		if alpha <= 0.012:
			continue
		var half_width := lerpf(17.0, 12.0, p0)
		var polygon := PackedVector2Array([
			Vector2(base.x - half_width + lean0, y0),
			Vector2(base.x + half_width + lean0, y0),
			Vector2(base.x + half_width + lean1, y1),
			Vector2(base.x - half_width + lean1, y1),
		])
		draw_colored_polygon(polygon, Color(0.018, 0.034, 0.060, alpha))
		var color: Color = reveal["color"]
		draw_line(polygon[0], polygon[3], _with_alpha(color, alpha * 0.72), 1.5, true)
		draw_line(polygon[1], polygon[2], _with_alpha(color, alpha * 0.45), 1.2, true)


func _draw_trees() -> void:
	var trees := [
		{"x": 185.0, "base": 540.0, "height": 300.0},
		{"x": 555.0, "base": 525.0, "height": 245.0},
		{"x": 1015.0, "base": 520.0, "height": 330.0},
		{"x": 1395.0, "base": 520.0, "height": 260.0},
		{"x": 1785.0, "base": 500.0, "height": 315.0},
		{"x": 2135.0, "base": 490.0, "height": 275.0},
		{"x": 2525.0, "base": 475.0, "height": 340.0},
	]
	for tree_index in trees.size():
		var tree: Dictionary = trees[tree_index]
		if not _x_visible(float(tree["x"]), 240.0):
			continue
		var base := Vector2(float(tree["x"]), float(tree["base"]))
		var height := float(tree["height"])
		var sway := sin(_time * 0.72 + float(tree_index) * 1.9) * 4.0
		var top := base + Vector2(sway, -height)
		var reveal := EchoReveal.strongest_at(_pulses, base + Vector2(0.0, -height * 0.45))
		var alpha := _vision_alpha(reveal, 0.58, base + Vector2(0.0, -height * 0.45))
		if alpha <= 0.012:
			continue
		var color: Color = reveal["color"]
		var trunk_color := Color(0.020, 0.038, 0.052, alpha)
		var line_color := _with_alpha(color, alpha * 0.78)

		# Tronco afunilado com leve curva.
		var trunk := PackedVector2Array()
		var trunk_right := PackedVector2Array()
		for step in 9:
			var p := float(step) / 8.0
			var center := base.lerp(top, p)
			center.x += sin(p * PI) * 9.0 * (1.0 if tree_index % 2 == 0 else -1.0)
			var half_width := lerpf(15.0, 4.0, p)
			trunk.append(center + Vector2(-half_width, 0.0))
			trunk_right.append(center + Vector2(half_width, 0.0))
		trunk_right.reverse()
		trunk.append_array(trunk_right)
		draw_colored_polygon(trunk, trunk_color)
		draw_polyline(trunk, line_color, 1.35, true)

		# Galhos principais e secundários.
		var branch_starts: Array[float] = [0.62, 0.86]
		for branch_index in branch_starts.size():
			var p: float = branch_starts[branch_index]
			var start := base.lerp(top, p)
			var side := -1.0 if (branch_index + tree_index) % 2 == 0 else 1.0
			var length := lerpf(118.0, 62.0, p)
			var end := start + Vector2(side * length, -length * 0.48)
			end.x += sway * p
			var middle := start.lerp(end, 0.52) + Vector2(0.0, -13.0)
			draw_polyline(PackedVector2Array([start, middle, end]), line_color,
				lerpf(4.2, 2.0, p), true)
			var twig_end := end + Vector2(side * 34.0, -30.0)
			draw_line(end, twig_end, _with_alpha(color, alpha * 0.55), 1.4, true)

		# Folhas pontilhadas pelo eco, balançando em ritmos diferentes.
		for leaf in 6:
			var leaf_angle := _hash01(tree_index * 101 + leaf * 17) * TAU
			var leaf_radius := lerpf(24.0, 96.0, _hash01(tree_index * 67 + leaf * 29))
			var leaf_pos := top + Vector2(
				cos(leaf_angle) * leaf_radius,
				-38.0 + sin(leaf_angle) * leaf_radius * 0.48
			)
			leaf_pos.x += sin(_time * 1.1 + float(leaf)) * 2.4
			leaf_pos.y += cos(_time * 0.9 + float(leaf) * 1.7) * 1.8
			var leaf_alpha := alpha * lerpf(0.16, 0.46, _hash01(leaf * 13 + tree_index))
			_draw_leaf(leaf_pos, lerpf(7.0, 14.0, _hash01(leaf * 7)),
				leaf_angle + sin(_time + float(leaf)) * 0.25,
				Color(0.55, 0.88, 0.70, leaf_alpha))

		# Copa sugerida por arcos, não por uma massa sólida: parece memória.
		for ring in 1:
			var center := top + Vector2(sin(float(ring) * 2.1 + float(tree_index)) * 34.0,
				-18.0 - float(ring) * 17.0)
			var radius := 58.0 + float(ring) * 24.0
			var start_angle := PI * lerpf(0.92, 1.18, _hash01(tree_index * 13 + ring))
			var end_angle := PI * lerpf(1.82, 2.08, _hash01(tree_index * 29 + ring))
			draw_arc(center, radius, start_angle, end_angle, 34,
				_with_alpha(color, alpha * (0.34 - float(ring) * 0.06)), 1.5, true)


func _draw_dust() -> void:
	for i in 18:
		var pos := Vector2(
			lerpf(-40.0, level_width, _hash01(i * 37 + detail_seed)),
			lerpf(70.0, 650.0, _hash01(i * 61 + detail_seed * 3))
		)
		if not _x_visible(pos.x, 40.0):
			continue
		pos.x += sin(_time * 0.36 + float(i) * 1.31) * 7.0
		pos.y += cos(_time * 0.29 + float(i) * 0.83) * 5.0
		var reveal := EchoReveal.strongest_at(_pulses, pos)
		var alpha := _vision_alpha(reveal, 0.42, pos)
		if alpha <= 0.015:
			continue
		var color: Color = reveal["color"]
		draw_circle(pos, lerpf(0.8, 2.3, _hash01(i * 17)), _with_alpha(color, alpha))


func _draw_foreground() -> void:
	# Cipós no topo e folhas embaixo criam moldura e profundidade.
	var range_x := _visible_x_range()
	var x := maxf(-60.0, floor(range_x.x / 145.0) * 145.0)
	var index := int(maxf(x, 0.0) / 145.0)
	while x < minf(level_width + 80.0, range_x.y + 180.0):
		var length := lerpf(105.0, 285.0, _hash01(index * 41 + detail_seed))
		var sway := sin(_time * 0.9 + float(index) * 1.7) * 7.0
		var points := PackedVector2Array()
		for step in 9:
			var p := float(step) / 8.0
			points.append(Vector2(
				x + sin(p * 4.4 + float(index)) * 9.0 + sway * p,
				-24.0 + p * length
			))
		var midpoint := points[4]
		var reveal := EchoReveal.strongest_at(_pulses, midpoint)
		var alpha := _vision_alpha(reveal, 0.40, midpoint)
		if alpha > 0.012:
			var color: Color = reveal["color"]
			draw_polyline(points, Color(0.010, 0.030, 0.030, alpha), 5.0, true)
			draw_polyline(points, _with_alpha(color, alpha * 0.72), 1.45, true)
			for leaf_step in [3, 6]:
				var leaf_pos := points[leaf_step]
				_draw_leaf(leaf_pos, lerpf(10.0, 18.0, _hash01(index * 19 + leaf_step)),
					sin(_time + float(index + leaf_step)) * 0.7,
					Color(0.45, 0.88, 0.68, alpha * 0.62))
		x += lerpf(260.0, 340.0, _hash01(index * 23 + 5))
		index += 1

	# Silhuetas baixas no rodapé, como mato muito perto da câmera.
	x = maxf(-40.0, floor(range_x.x / 145.0) * 145.0)
	index = int(maxf(x, 0.0) / 145.0)
	while x < minf(level_width + 60.0, range_x.y + 120.0):
		var height := lerpf(34.0, 92.0, _hash01(index * 53 + detail_seed))
		var base := Vector2(x, 735.0)
		var reveal := EchoReveal.strongest_at(_pulses, base + Vector2(0.0, -height * 0.5))
		var alpha := _vision_alpha(reveal, 0.30, base + Vector2(0.0, -height * 0.5))
		if alpha > 0.012:
			var sway := sin(_time * 1.15 + float(index)) * 5.0
			for blade in 2:
				var offset := float(blade - 2) * 7.0
				var tip := base + Vector2(offset * 1.8 + sway, -height * lerpf(0.65, 1.0, _hash01(index + blade)))
				draw_polyline(PackedVector2Array([
					base + Vector2(offset, 0.0),
					base + Vector2(offset + sway * 0.3, -height * 0.55),
					tip,
				]), Color(0.35, 0.78, 0.62, alpha), 2.0, true)
		x += 145.0
		index += 1


func _ridge_y(x: float) -> float:
	return 462.0 + sin(x * 0.006 + 1.4) * 38.0 + sin(x * 0.017) * 13.0


func _draw_leaf(center: Vector2, length: float, angle: float, color: Color) -> void:
	var direction := Vector2.from_angle(angle)
	var side := direction.orthogonal()
	draw_colored_polygon(PackedVector2Array([
		center - direction * length * 0.5,
		center + side * length * 0.30,
		center + direction * length * 0.5,
		center - side * length * 0.30,
	]), color)


func _with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, clampf(alpha, 0.0, 1.0))


func _hash01(value: int) -> float:
	var hashed := sin(float(value) * 127.1 + float(detail_seed) * 311.7) * 43758.5453
	return hashed - floor(hashed)


func _draw_sky() -> void:
	if vision_amount <= 0.01:
		return
	var player := _player()
	var center_x := player.global_position.x if player != null else 576.0
	# Lua/sol baixo e nuvens lentas: só existem enquanto Theo ainda enxerga.
	var moon := Vector2(center_x + 360.0, 118.0)
	var moon_alpha := vision_amount * 0.72
	draw_circle(moon, 54.0, Color(theme_tint.r, theme_tint.g, theme_tint.b, 0.10 * moon_alpha))
	draw_circle(moon, 30.0, Color(0.96, 0.97, 1.0, 0.72 * moon_alpha))
	draw_circle(moon + Vector2(-11.0, -7.0), 26.0, Color(0.02, 0.04, 0.09, 0.34 * moon_alpha))
	for i in 6:
		var cloud_x := center_x - 720.0 + fmod(float(i) * 263.0 + _time * (4.0 + float(i)), 1500.0)
		var cloud_y := 72.0 + float(i % 4) * 42.0
		var cloud_alpha := vision_amount * 0.075
		for puff in 3:
			var offset := Vector2(float(puff - 2) * 42.0, sin(float(puff) + float(i)) * 5.0)
			var center := Vector2(cloud_x, cloud_y) + offset
			var ellipse := PackedVector2Array()
			for point_index in 14:
				var angle := TAU * float(point_index) / 24.0
				ellipse.append(center + Vector2(cos(angle) * 52.0, sin(angle) * 15.0))
			draw_colored_polygon(ellipse, Color(0.82, 0.88, 1.0, cloud_alpha))
	# Pássaros distantes nas fases com visão.
	if vision_amount > 0.30:
		for i in 5:
			var bird := Vector2(center_x - 520.0 + fmod(_time * 22.0 + float(i) * 190.0, 1120.0),
				128.0 + float(i) * 24.0 + sin(_time * 2.0 + float(i)) * 5.0)
			var flap := sin(_time * 9.0 + float(i)) * 5.0
			draw_polyline(PackedVector2Array([
				bird + Vector2(-13.0, flap), bird, bird + Vector2(13.0, flap)
			]), Color(0.05, 0.07, 0.12, vision_amount * 0.62), 2.0, true)


func _draw_weather() -> void:
	var player := _player()
	if player == null:
		return
	var center := player.global_position
	var base_alpha := maxf(vision_amount, 0.18)
	if weather == "chuva":
		for i in 32:
			var x := center.x - 620.0 + fmod(float(i) * 97.0 + _time * 260.0, 1240.0)
			var y := fmod(float(i) * 61.0 + _time * 520.0, 760.0) - 40.0
			draw_line(Vector2(x, y), Vector2(x - 7.0, y + 24.0),
				Color(0.72, 0.86, 1.0, 0.20 * base_alpha), 1.2, true)
	elif weather == "folhas":
		for i in 14:
			var x := center.x - 620.0 + fmod(float(i) * 137.0 + _time * 34.0, 1240.0)
			var y := fmod(float(i) * 83.0 + _time * 42.0, 720.0)
			x += sin(_time * 1.7 + float(i)) * 18.0
			_draw_leaf(Vector2(x, y), 10.0, _time + float(i),
				Color(0.72, 0.86, 0.52, 0.34 * base_alpha))
	elif weather == "vagalumes":
		for i in 18:
			var pos := Vector2(
				center.x - 620.0 + fmod(float(i) * 151.0, 1240.0) + sin(_time * 0.9 + float(i)) * 22.0,
				180.0 + fmod(float(i) * 67.0, 430.0) + cos(_time * 1.1 + float(i)) * 14.0
			)
			var glow := 0.35 + 0.65 * pow(0.5 + 0.5 * sin(_time * 2.4 + float(i) * 1.7), 2.0)
			draw_circle(pos, 5.5, Color(0.82, 1.0, 0.55, 0.10 * glow))
			draw_circle(pos, 1.8, Color(0.92, 1.0, 0.66, 0.72 * glow))


func _draw_props() -> void:
	# Identidade por fase com poucos traços: poste, cerca, placa, cristal,
	# poça ou sino distante, só perto da câmera.
	var range_x := _visible_x_range()
	var spacing := 460.0
	var start_index := int(maxf(range_x.x, 0.0) / spacing)
	for index in range(start_index, start_index + 4):
		var x := 260.0 + float(index) * spacing + _hash01(index * 19 + level_id) * 90.0
		if x > level_width - 120.0 or not _x_visible(x, 120.0):
			continue
		var base := Vector2(x, 535.0 + sin(float(index) * 1.7) * 18.0)
		var reveal := EchoReveal.strongest_at(_pulses, base + Vector2(0.0, -70.0))
		var alpha := _vision_alpha(reveal, 0.62, base + Vector2(0.0, -70.0))
		if alpha <= 0.015:
			continue
		var color: Color = reveal["color"]
		var line := _with_alpha(color, alpha)
		match level_id:
			1, 3:
				# Cerca de jardim/bosque.
				for post in 4:
					var px := base.x + float(post - 1) * 34.0
					draw_line(Vector2(px, base.y), Vector2(px, base.y - 58.0), line, 4.0, true)
				draw_line(base + Vector2(-58.0, -42.0), base + Vector2(78.0, -36.0), line, 3.0, true)
			2, 8:
				# Poste torto com halo.
				draw_line(base, base + Vector2(8.0, -150.0), line, 5.0, true)
				draw_line(base + Vector2(8.0, -150.0), base + Vector2(42.0, -142.0), line, 4.0, true)
				draw_circle(base + Vector2(48.0, -138.0), 22.0, Color(1.0, 0.86, 0.55, alpha * 0.16))
				draw_circle(base + Vector2(48.0, -138.0), 7.0, Color(1.0, 0.90, 0.62, alpha))
			4:
				# Poça que reflete o eco.
				draw_arc(base, 58.0, 0.08, PI - 0.08, 20, Color(0.62, 0.82, 1.0, alpha * 0.8), 2.0, true)
				draw_line(base + Vector2(-42.0, 8.0), base + Vector2(42.0, 8.0), Color(0.62, 0.82, 1.0, alpha * 0.45), 2.0, true)
			6, 9, 10:
				# Sino distante em arco.
				draw_line(base + Vector2(-42.0, 0.0), base + Vector2(-42.0, -132.0), line, 5.0, true)
				draw_line(base + Vector2(42.0, 0.0), base + Vector2(42.0, -132.0), line, 5.0, true)
				draw_arc(base + Vector2(0.0, -132.0), 42.0, PI, TAU, 18, line, 4.0, true)
				var swing := sin(_time * 1.4 + float(index)) * 7.0
				draw_circle(base + Vector2(swing, -96.0), 15.0, Color(theme_tint.r, theme_tint.g, theme_tint.b, alpha * 0.75))
			_:
				# Cristal de eco.
				draw_colored_polygon(PackedVector2Array([
					base + Vector2(-20.0, 0.0), base + Vector2(0.0, -92.0), base + Vector2(22.0, 0.0),
				]), Color(theme_tint.r, theme_tint.g, theme_tint.b, alpha * 0.42))
				draw_polyline(PackedVector2Array([
					base + Vector2(-20.0, 0.0), base + Vector2(0.0, -92.0),
					base + Vector2(22.0, 0.0), base + Vector2(-20.0, 0.0),
				]), line, 2.0, true)
