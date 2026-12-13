extends Control
## Mapa da memória.
##
## Ele não é um minimapa comum: só mostra o que Theo viu de perto ou ouviu
## pelo eco. Nas fases finais, abrir o mapa é consultar a própria memória.

var level_title := ""
var level_width := 2700.0
var vision_amount := 0.0
var platforms: Array = []
var discovered_platforms: Dictionary = {}
var points: Array = []
var player_position := Vector2.ZERO
var goal_position := Vector2.ZERO
var goal_discovered := false

var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size
	visible = false


func setup(data: Dictionary) -> void:
	level_title = String(data.get("title", ""))
	level_width = float(data.get("width", 2700.0))
	vision_amount = float(data.get("vision", 0.0))
	platforms = []
	platforms.append_array(data.get("platforms", []))
	for temp in data.get("temporary_platforms", []):
		platforms.append({"position": temp["position"], "size": temp["size"], "material": "metal"})
	goal_position = data.get("goal", Vector2.ZERO)
	discovered_platforms.clear()
	points.clear()
	goal_discovered = false
	queue_redraw()


func add_point(id: String, position: Vector2, kind: String, label: String) -> void:
	points.append({
		"id": id,
		"position": position,
		"kind": kind,
		"label": label,
		"discovered": false,
		"completed": false,
	})


func discover_circle(center: Vector2, radius: float) -> void:
	var changed := false
	for i in platforms.size():
		var platform: Dictionary = platforms[i]
		var rect := Rect2(platform["position"] - platform["size"] * 0.5, platform["size"])
		if rect.grow(radius * 0.35).has_point(center) or center.distance_to(platform["position"]) <= radius + platform["size"].x * 0.35:
			if not bool(discovered_platforms.get(i, false)):
				discovered_platforms[i] = true
				changed = true
	for point in points:
		if center.distance_to(point["position"]) <= radius and not bool(point["discovered"]):
			point["discovered"] = true
			changed = true
	if center.distance_to(goal_position) <= radius and not goal_discovered:
		goal_discovered = true
		changed = true
	if changed and visible:
		queue_redraw()


func mark_point(id: String, completed: bool = false) -> void:
	for point in points:
		if String(point["id"]) == id:
			point["discovered"] = true
			if completed:
				point["completed"] = true
	if visible:
		queue_redraw()


func set_player_position(position: Vector2) -> void:
	player_position = position
	if visible:
		queue_redraw()


func toggle_map() -> bool:
	visible = not visible
	queue_redraw()
	return visible


func _process(delta: float) -> void:
	_time += delta
	if visible:
		queue_redraw()


func _draw() -> void:
	if not visible:
		return
	var viewport := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, viewport), Color(0.0, 0.0, 0.0, 0.82))
	var panel := Rect2(Vector2(56.0, 48.0), viewport - Vector2(112.0, 96.0))
	draw_rect(panel, Color(0.015, 0.03, 0.055, 0.96))
	draw_rect(panel, Color(0.82, 0.90, 1.0, 0.72), false, 2.0)

	var font := get_theme_default_font()
	draw_string(font, panel.position + Vector2(28.0, 42.0), "MAPA DA MEMÓRIA",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color.WHITE)
	draw_string(font, panel.position + Vector2(28.0, 72.0),
		"%s  •  visão %d%%  •  M/Tab fecha" % [level_title, int(round(vision_amount * 100.0))],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.76, 0.84, 0.96, 0.9))

	var map_rect := Rect2(panel.position + Vector2(34.0, 104.0),
		panel.size - Vector2(68.0, 168.0))
	# Grade de memória.
	for i in range(0, 13):
		var x := map_rect.position.x + map_rect.size.x * float(i) / 12.0
		draw_line(Vector2(x, map_rect.position.y), Vector2(x, map_rect.end.y),
			Color(0.55, 0.68, 0.88, 0.10), 1.0, true)
	for i in range(0, 7):
		var y := map_rect.position.y + map_rect.size.y * float(i) / 6.0
		draw_line(Vector2(map_rect.position.x, y), Vector2(map_rect.end.x, y),
			Color(0.55, 0.68, 0.88, 0.08), 1.0, true)

	# Plataformas descobertas.
	for i in platforms.size():
		if not bool(discovered_platforms.get(i, false)):
			continue
		var platform: Dictionary = platforms[i]
		var rect := Rect2(platform["position"] - platform["size"] * 0.5, platform["size"])
		var mapped := Rect2(_map_point(rect.position, map_rect),
			rect.size * Vector2(map_rect.size.x / level_width, map_rect.size.y / 760.0))
		mapped.size.x = maxf(mapped.size.x, 8.0)
		mapped.size.y = maxf(mapped.size.y, 5.0)
		var material_color := _material_color(String(platform.get("material", "pedra")))
		draw_rect(mapped, Color(material_color.r, material_color.g, material_color.b, 0.34))
		draw_rect(mapped, Color(material_color.r, material_color.g, material_color.b, 0.92), false, 2.0)
		draw_line(mapped.position, mapped.position + Vector2(mapped.size.x, 0.0),
			Color.WHITE, 2.4, true)

	# Pontos de interesse.
	for point in points:
		if not bool(point["discovered"]):
			continue
		var pos := _map_point(point["position"], map_rect)
		var kind := String(point["kind"])
		var completed := bool(point["completed"])
		var color := Color(0.72, 1.0, 0.82) if completed else _kind_color(kind)
		var pulse := 1.0 + sin(_time * 3.0) * 0.12
		match kind:
			"shard":
				draw_colored_polygon(PackedVector2Array([
					pos + Vector2(0.0, -9.0) * pulse,
					pos + Vector2(7.0, 0.0) * pulse,
					pos + Vector2(0.0, 9.0) * pulse,
					pos + Vector2(-7.0, 0.0) * pulse,
				]), Color(color.r, color.g, color.b, 0.92))
			"sequence", "switch":
				draw_arc(pos, 9.0 * pulse, 0.0, TAU, 28, color, 2.4, true)
				draw_circle(pos, 3.0, color)
			"false_call":
				draw_line(pos + Vector2(-7.0, -7.0), pos + Vector2(7.0, 7.0), color, 2.4, true)
				draw_line(pos + Vector2(7.0, -7.0), pos + Vector2(-7.0, 7.0), color, 2.4, true)
			_:
				draw_circle(pos, 7.0 * pulse, color)
		if String(point["label"]) != "" and kind != "shard":
			var label_offset := Vector2(12.0, -12.0)
			if kind == "sequence" and String(point["label"]).contains("madeira"):
				label_offset = Vector2(-72.0, 28.0)
			elif kind == "switch":
				label_offset = Vector2(12.0, 24.0)
			elif kind == "door":
				label_offset = Vector2(-18.0, -16.0)
			draw_string(font, pos + label_offset, String(point["label"]),
				HORIZONTAL_ALIGNMENT_LEFT, 190, 14, Color(0.88, 0.93, 1.0, 0.88))

	if goal_discovered:
		var goal_pos := _map_point(goal_position, map_rect)
		draw_arc(goal_pos, 14.0 + sin(_time * 3.2) * 2.0, 0.0, TAU, 36,
			Color(1.0, 0.90, 0.58), 2.6, true)
		draw_string(font, goal_pos + Vector2(-58.0, -22.0), "objetivo",
			HORIZONTAL_ALIGNMENT_LEFT, 110, 15, Color(1.0, 0.92, 0.66))

	# Theo.
	var player_pos := _map_point(player_position, map_rect)
	draw_circle(player_pos, 15.0 + sin(_time * 3.4) * 2.0, Color(1.0, 1.0, 1.0, 0.16))
	draw_circle(player_pos, 7.0, Color.WHITE)
	draw_arc(player_pos, 12.0, 0.0, TAU, 32, Color.WHITE, 2.0, true)
	draw_string(font, player_pos + Vector2(-14.0, 30.0), "Theo",
		HORIZONTAL_ALIGNMENT_LEFT, 80, 15, Color.WHITE)

	var discovered_count := discovered_platforms.size()
	var legend := "Plataformas lembradas: %d/%d   •   eco desenha o que falta" % [discovered_count, platforms.size()]
	draw_string(font, panel.position + Vector2(28.0, panel.size.y - 28.0), legend,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.76, 0.84, 0.96, 0.9))


func _map_point(world: Vector2, map_rect: Rect2) -> Vector2:
	return map_rect.position + Vector2(
		clampf(world.x / level_width, 0.0, 1.0) * map_rect.size.x,
		clampf(world.y / 760.0, 0.0, 1.0) * map_rect.size.y
	)


func _material_color(material_name: String) -> Color:
	match material_name:
		"madeira":
			return Color(0.95, 0.68, 0.38)
		"terra":
			return Color(0.82, 0.62, 0.42)
		"folhas":
			return Color(0.52, 0.94, 0.66)
		"metal":
			return Color(0.72, 0.86, 1.0)
		_:
			return Color(0.78, 0.88, 1.0)


func _kind_color(kind: String) -> Color:
	match kind:
		"shard":
			return Color(1.0, 0.86, 0.46)
		"false_call":
			return Color(1.0, 0.48, 0.48)
		"real_call":
			return Color(0.72, 1.0, 0.82)
		_:
			return Color(0.82, 0.92, 1.0)
