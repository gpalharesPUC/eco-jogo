extends StaticBody2D
## Plataforma/parede desenhada por código e revelada pelo eco.
##
## A colisão fica na cena (CollisionShape2D), mas o visual nasce aqui:
## corpo com profundidade, sombra projetada, estratos, rachaduras, pedras,
## grama ou tábuas conforme o material, raízes penduradas e poeira luminosa.
## Cada fatia da plataforma acende quando a onda realmente chega nela.

const EchoReveal := preload("res://scripts/echo_reveal.gd")

@export var size := Vector2(320.0, 72.0)
@export_enum("pedra", "terra", "madeira", "folhas", "metal") var material_name := "pedra"
@export var detail_seed := 1
@export var decoration_amount := 1.0
@export_range(0.0, 1.0) var vision_amount := 0.0
@export var theme_tint := Color.WHITE

var _pulses: Array = []
var _time := 0.0
var _player_ref: Node2D
var _redraw_timer := 0.0


func _ready() -> void:
	add_to_group("echo_surfaces")
	# Segurança para quem criar uma plataforma nova e esquecer a colisão:
	# se não houver CollisionShape2D, criamos um do tamanho exportado.
	if get_node_or_null("CollisionShape2D") == null:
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


func _process(delta: float) -> void:
	_time += delta
	if not _pulses.is_empty():
		_pulses = EchoReveal.clean_pulses(_pulses)
	# Otimização: plataforma longe da câmera não redesenha; animação
	# ambiente roda a 30 Hz e o pulso do eco continua imediato.
	if not _is_near_player(800.0):
		return
	_redraw_timer -= delta
	if not _pulses.is_empty() or _redraw_timer <= 0.0:
		_redraw_timer = 1.0 / 30.0
		queue_redraw()


func _player() -> Node2D:
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("player") as Node2D
	return _player_ref


func _is_near_player(radius: float) -> bool:
	var player := _player()
	return player == null or absf(player.global_position.x - global_position.x) <= radius + size.x * 0.5


func _reveal_at(local_point: Vector2) -> Dictionary:
	var global_point := to_global(local_point)
	var reveal := EchoReveal.strongest_at(_pulses, global_point)
	var alpha := float(reveal["alpha"])
	var color: Color = reveal["color"]
	if vision_amount > 0.0:
		var player := _player()
		if player != null:
			var distance := player.global_position.distance_to(global_point)
			var visual_alpha := vision_amount * clampf(1.0 - distance / 900.0, 0.0, 1.0)
			if visual_alpha > alpha:
				alpha = visual_alpha
				color = theme_tint
				reveal["front"] = 0.0
	reveal["alpha"] = alpha
	reveal["color"] = color
	return reveal


func _draw() -> void:
	if (_pulses.is_empty() and vision_amount <= 0.01) or not _is_near_player(800.0):
		return

	var half := size * 0.5
	var segment_count := clampi(int(size.x / 72.0), 4, 10)
	var segment_width := size.x / float(segment_count)

	# 1) Sombra profunda única: volume sem multiplicar draw calls.
	var shadow_reveal := _reveal_at(Vector2(0.0, -half.y + 10.0))
	var shadow_alpha := float(shadow_reveal["alpha"])
	if shadow_alpha > 0.012:
		draw_colored_polygon(PackedVector2Array([
			Vector2(-half.x + 14.0, -half.y + 16.0),
			Vector2(half.x + 14.0, -half.y + 16.0),
			Vector2(half.x + 6.0, half.y + 22.0),
			Vector2(-half.x + 6.0, half.y + 22.0),
		]), Color(0.0, 0.008, 0.025, 0.55 * shadow_alpha))

	# 2) Corpo da plataforma, também em fatias para a onda varrer o cenário.
	for i in segment_count:
		var x0 := -half.x + segment_width * float(i)
		var x1 := x0 + segment_width + 1.0
		var center := Vector2((x0 + x1) * 0.5, -half.y + 12.0)
		var reveal := _reveal_at(center)
		var alpha := float(reveal["alpha"])
		if alpha <= 0.012:
			continue
		var echo_color: Color = reveal["color"]
		var front := float(reveal["front"])
		var bottom0 := _bottom_y(i, half.y)
		var bottom1 := _bottom_y(i + 1, half.y)
		var body := PackedVector2Array([
			Vector2(x0, -half.y),
			Vector2(x1, -half.y),
			Vector2(x1, bottom1),
			Vector2(x0, bottom0),
		])

		draw_colored_polygon(body, _body_color(alpha, i))
		# Chanfro iluminado no topo e sombra na base: volume imediato.
		var bevel := PackedVector2Array([
			Vector2(x0, -half.y),
			Vector2(x1, -half.y),
			Vector2(x1, -half.y + 11.0),
			Vector2(x0, -half.y + 13.0),
		])
		if i % 2 == 0:
			draw_colored_polygon(bevel, Color(0.72, 0.82, 0.94, 0.13 * alpha))
		var underside := PackedVector2Array([
			Vector2(x0, bottom0 - 17.0),
			Vector2(x1, bottom1 - 17.0),
			Vector2(x1, bottom1),
			Vector2(x0, bottom0),
		])
		if i % 2 == 1:
			draw_colored_polygon(underside, Color(0.0, 0.0, 0.0, 0.30 * alpha))
		if i % 4 == 0:
			draw_line(Vector2(x0, -half.y + 8.0), Vector2(x0, bottom0 - 5.0),
				Color(0.0, 0.0, 0.0, 0.20 * alpha), 1.4, true)
		if i % 3 == 0:
			_draw_strata(x0, x1, half.y, alpha, i)
			_draw_material_details(x0, x1, half.y, alpha, echo_color, i)

		# Brilho neon do topo: halo largo + linha principal + fio claro.
		var top_a := Vector2(x0, -half.y)
		var top_b := Vector2(x1, -half.y)
		draw_line(top_a, top_b, _with_alpha(echo_color, 0.13 * alpha + 0.10 * front), 8.0, true)
		draw_line(top_a, top_b, _with_alpha(echo_color, 0.82 * alpha), 2.6, true)

		# Laterais ganham contorno para o jogador entender a borda do buraco.
		if i == 0:
			draw_line(
				Vector2(x0, -half.y),
				Vector2(x0, bottom0),
				_with_alpha(echo_color, 0.62 * alpha),
				2.2,
				true
			)
		if i == segment_count - 1:
			draw_line(
				Vector2(x1 - 1.0, -half.y),
				Vector2(x1 - 1.0, bottom1),
				_with_alpha(echo_color, 0.62 * alpha),
				2.2,
				true
			)

		if i % 3 == 0:
			_draw_top_decoration(center.x, -half.y, alpha, echo_color, i)
		if i % 4 == 0:
			_draw_hanging_roots(center.x, bottom0, alpha, i)

	_draw_revealed_dust(half)


func _draw_strata(x0: float, x1: float, half_y: float, alpha: float, index: int) -> void:
	# Camadas internas dão volume sem precisar de textura.
	for layer in range(1, 3):
		var y := -half_y + size.y * (0.24 * float(layer))
		var wobble := sin(float(index) * 1.7 + float(detail_seed) + float(layer)) * 2.0
		var color := Color(0.55, 0.68, 0.82, 0.10 * alpha)
		if material_name == "terra":
			color = Color(0.82, 0.62, 0.42, 0.10 * alpha)
		elif material_name == "madeira":
			color = Color(0.95, 0.72, 0.45, 0.12 * alpha)
		draw_line(Vector2(x0, y + wobble), Vector2(x1, y - wobble), color, 1.2, true)


func _draw_material_details(
	x0: float,
	x1: float,
	half_y: float,
	alpha: float,
	echo_color: Color,
	index: int
) -> void:
	var random_a := _hash01(index * 17 + detail_seed * 101)
	var random_b := _hash01(index * 31 + detail_seed * 57)
	var center_x := (x0 + x1) * 0.5

	match material_name:
		"madeira":
			# Tábuas verticais, veios e pregos.
			if index % 3 == 0:
				draw_line(
					Vector2(x0, -half_y + 3.0),
					Vector2(x0, half_y - 5.0),
					Color(0.05, 0.025, 0.012, 0.55 * alpha),
					2.0,
					true
				)
			if random_a > 0.45:
				var y := -half_y + 14.0 + random_b * maxf(size.y - 28.0, 8.0)
				draw_arc(Vector2(center_x, y), 4.5, 0.2, TAU - 0.4, 12,
					Color(0.9, 0.68, 0.42, 0.28 * alpha), 1.1, true)
			if index % 6 == 2:
				draw_circle(Vector2(center_x, -half_y + 9.0), 1.7,
					Color(0.9, 0.92, 0.95, 0.65 * alpha))
		"terra":
			# Pedrinhas e pequenas raízes dentro da terra.
			if random_a > 0.38:
				var stone_pos := Vector2(
					lerpf(x0 + 3.0, x1 - 3.0, random_b),
					-half_y + 16.0 + random_a * maxf(size.y - 30.0, 8.0)
				)
				draw_circle(stone_pos, lerpf(2.0, 4.6, random_b),
					Color(0.72, 0.62, 0.50, 0.30 * alpha))
			if random_b > 0.58:
				var root_points := PackedVector2Array()
				for step in 5:
					var p := float(step) / 4.0
					root_points.append(Vector2(
						center_x + sin(p * 5.0 + float(index)) * 4.0,
						-half_y + 5.0 + p * size.y * 0.48
					))
				draw_polyline(root_points, Color(0.78, 0.60, 0.40, 0.30 * alpha), 1.3, true)
		"folhas":
			if random_a > 0.30:
				var leaf_pos := Vector2(center_x, -half_y + 12.0 + random_b * size.y * 0.55)
				_draw_leaf(leaf_pos, lerpf(5.0, 9.0, random_b),
					lerpf(-0.8, 0.8, random_a), Color(0.55, 0.95, 0.68, 0.34 * alpha))
		"metal":
			if index % 4 == 0:
				draw_circle(Vector2(center_x, -half_y + 10.0), 2.0,
					_with_alpha(echo_color, 0.55 * alpha))
			draw_line(Vector2(x0, half_y - 8.0), Vector2(x1, half_y - 8.0),
				Color(0.75, 0.85, 1.0, 0.18 * alpha), 1.2, true)
		_: # pedra
			# Rachadura fina descendo do topo em algumas fatias.
			if random_a > 0.62:
				var crack := PackedVector2Array()
				var crack_x := center_x
				for step in 5:
					var p := float(step) / 4.0
					crack_x += lerpf(-3.0, 3.0, _hash01(index * 43 + step * 7))
					crack.append(Vector2(crack_x, -half_y + 4.0 + p * size.y * 0.58))
				draw_polyline(crack, Color(0.72, 0.84, 1.0, 0.34 * alpha), 1.25, true)
			if random_b > 0.55:
				draw_circle(
					Vector2(center_x, -half_y + 18.0 + random_a * maxf(size.y - 34.0, 8.0)),
					lerpf(1.6, 3.4, random_a),
					Color(0.78, 0.88, 1.0, 0.24 * alpha)
				)


func _draw_top_decoration(x: float, top_y: float, alpha: float, echo_color: Color, index: int) -> void:
	if decoration_amount <= 0.01:
		return
	var chance := _hash01(index * 71 + detail_seed * 13)
	if material_name == "madeira":
		# Pequenos fiapos de madeira levantados pelo vento.
		if chance > 0.72:
			var sway := sin(_time * 2.1 + float(index)) * 1.6
			draw_line(Vector2(x, top_y), Vector2(x + sway, top_y - 7.0),
				Color(0.95, 0.76, 0.50, 0.45 * alpha), 1.2, true)
		return

	if chance <= 0.42:
		return
	# Grama/fern: três lâminas balançando em ritmos diferentes.
	for blade in 3:
		var offset := float(blade - 1) * 3.2
		var height := lerpf(9.0, 19.0, _hash01(index * 19 + blade * 29)) * decoration_amount
		var sway := sin(_time * 1.65 + float(index) * 0.7 + float(blade)) * 2.6
		var base := Vector2(x + offset, top_y)
		var middle := base + Vector2(sway * 0.35, -height * 0.58)
		var tip := base + Vector2(sway + offset * 0.35, -height)
		var color := Color(0.72, 0.96, 0.82, 0.52 * alpha)
		if material_name == "pedra":
			color = _with_alpha(echo_color, 0.42 * alpha)
		draw_polyline(PackedVector2Array([base, middle, tip]), color, 1.35, true)


func _draw_hanging_roots(x: float, bottom_y: float, alpha: float, index: int) -> void:
	if _hash01(index * 97 + detail_seed * 31) <= 0.68:
		return
	var length := lerpf(22.0, 54.0, _hash01(index * 53)) * decoration_amount
	var points := PackedVector2Array()
	for step in 7:
		var p := float(step) / 6.0
		var sway := sin(_time * 1.25 + float(index) + p * 3.2) * (1.5 + p * 3.0)
		points.append(Vector2(x + sway, bottom_y + p * length))
	draw_polyline(points, Color(0.62, 0.78, 0.72, 0.34 * alpha), 1.5, true)
	_draw_leaf(points[points.size() - 1], 6.0, sin(_time + float(index)) * 0.5,
		Color(0.65, 0.95, 0.76, 0.36 * alpha))


func _draw_revealed_dust(half: Vector2) -> void:
	# Poeira suspensa só existe visualmente onde o eco passou.
	for i in 5:
		var local := Vector2(
			lerpf(-half.x, half.x, _hash01(i * 37 + detail_seed * 17)),
			-half.y - lerpf(8.0, 72.0, _hash01(i * 61 + detail_seed * 23))
		)
		local.x += sin(_time * 0.55 + float(i) * 1.7) * 5.0
		local.y += cos(_time * 0.42 + float(i)) * 3.0
		var reveal := _reveal_at(local)
		var alpha := float(reveal["alpha"])
		if alpha <= 0.03:
			continue
		var color: Color = reveal["color"]
		draw_circle(local, lerpf(1.0, 2.4, _hash01(i * 13)), _with_alpha(color, 0.38 * alpha))


func _body_color(alpha: float, index: int) -> Color:
	var variation := lerpf(-0.012, 0.018, _hash01(index * 23 + detail_seed))
	match material_name:
		"terra":
			return Color(0.075 + variation, 0.048 + variation, 0.032, 0.94 * alpha)
		"madeira":
			return Color(0.085 + variation, 0.052 + variation, 0.030, 0.94 * alpha)
		"folhas":
			return Color(0.025, 0.075 + variation, 0.045, 0.94 * alpha)
		"metal":
			return Color(0.045, 0.065 + variation, 0.09, 0.94 * alpha)
		_:
			return Color(0.032 + variation, 0.052 + variation, 0.078, 0.94 * alpha)


func _bottom_y(index: int, half_y: float) -> float:
	# Base irregular: a plataforma parece um pedaço de ruína, não um retângulo.
	var irregularity := lerpf(-5.0, 9.0, _hash01(index * 41 + detail_seed * 19))
	return half_y + irregularity


func _draw_leaf(center: Vector2, length: float, angle: float, color: Color) -> void:
	var direction := Vector2.from_angle(angle)
	var side := direction.orthogonal()
	var points := PackedVector2Array([
		center - direction * length * 0.5,
		center + side * length * 0.28,
		center + direction * length * 0.5,
		center - side * length * 0.28,
	])
	draw_colored_polygon(points, color)


func _with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, clampf(alpha, 0.0, 1.0))


func _hash01(value: int) -> float:
	var hashed := sin(float(value) * 127.1 + float(detail_seed) * 311.7) * 43758.5453
	return hashed - floor(hashed)
