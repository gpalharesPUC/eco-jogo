extends Control
## Menu principal do ECO: campanha em 21 fases, visão que apaga e progresso.

const LevelData := preload("res://scripts/level_data.gd")

var _time := 0.0
var _status_label: Label
var _redraw_timer := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()


func _process(delta: float) -> void:
	_time += delta
	_redraw_timer -= delta
	if _redraw_timer <= 0.0:
		_redraw_timer = 1.0 / 30.0
		queue_redraw()


func _draw() -> void:
	var viewport := size
	# Céu em um único polígono com gradiente de vértices.
	draw_polygon(PackedVector2Array([
		Vector2.ZERO, Vector2(viewport.x, 0.0), viewport, Vector2(0.0, viewport.y),
	]), PackedColorArray([
		Color(0.015, 0.035, 0.09), Color(0.015, 0.035, 0.09),
		Color(0.16, 0.10, 0.16), Color(0.16, 0.10, 0.16),
	]))
	# Lua e halo.
	var moon := Vector2(viewport.x * 0.82, viewport.y * 0.20)
	draw_circle(moon, 92.0, Color(0.82, 0.90, 1.0, 0.06))
	draw_circle(moon, 46.0, Color(0.94, 0.96, 1.0, 0.82))
	draw_circle(moon + Vector2(-18.0, -10.0), 40.0, Color(0.03, 0.05, 0.11, 0.42))
	# Colinas e árvores em silhueta.
	for layer in 3:
		var base_y := viewport.y * (0.68 + float(layer) * 0.09)
		var points := PackedVector2Array()
		for i in 25:
			var x := viewport.x * float(i) / 24.0
			var y := base_y + sin(float(i) * 0.7 + float(layer) * 1.7) * (18.0 - float(layer) * 4.0)
			points.append(Vector2(x, y))
		points.append(Vector2(viewport.x, viewport.y))
		points.append(Vector2(0.0, viewport.y))
		draw_colored_polygon(points, Color(0.01, 0.025, 0.05, 0.55 + float(layer) * 0.16))
	# Anéis de eco saindo de Theo no rodapé.
	var theo := Vector2(viewport.x * 0.075, viewport.y * 0.86)
	for ring in 4:
		var phase := fmod(_time * 0.32 + float(ring) / 4.0, 1.0)
		draw_arc(theo, lerpf(28.0, 230.0, phase), 0.0, TAU, 96,
			Color(1.0, 1.0, 1.0, (1.0 - phase) * 0.22), 1.6, true)
	_draw_theo(theo)
	# Folhas/vaga-lumes.
	for i in 24:
		var pos := Vector2(
			fmod(float(i) * 173.0 + _time * 18.0, viewport.x),
			fmod(float(i) * 97.0 + sin(_time + float(i)) * 18.0, viewport.y * 0.72)
		)
		var glow := 0.35 + 0.65 * pow(0.5 + 0.5 * sin(_time * 2.2 + float(i)), 2.0)
		draw_circle(pos, 2.0, Color(0.92, 1.0, 0.72, 0.42 * glow))


func _draw_theo(feet: Vector2) -> void:
	var bob := sin(_time * 2.1) * 1.2
	var hip := feet + Vector2(0.0, -34.0 + bob)
	var shoulder := feet + Vector2(2.0, -56.0 + bob)
	var head := shoulder + Vector2(3.0, -14.0)
	# Cachecol.
	var scarf := PackedVector2Array()
	for i in 9:
		var p := float(i) / 8.0
		scarf.append(shoulder + Vector2(-p * 42.0, p * 9.0 + sin(_time * 4.6 - p * 6.0) * (1.5 + p * 4.0)))
	draw_polyline(scarf, Color(0.72, 0.80, 0.92, 0.88), 4.0, true)
	# Pernas, casaco, braços, cabeça e bengala.
	draw_polyline(PackedVector2Array([hip, feet + Vector2(-8.0, -17.0), feet + Vector2(-10.0, 0.0)]),
		Color(0.72, 0.80, 0.90, 0.92), 6.0, true)
	draw_polyline(PackedVector2Array([hip, feet + Vector2(9.0, -17.0), feet + Vector2(12.0, 0.0)]),
		Color(0.94, 0.97, 1.0, 0.98), 6.0, true)
	var coat := PackedVector2Array([
		shoulder + Vector2(-10.0, 0.0), shoulder + Vector2(10.0, 0.0),
		hip + Vector2(12.0, 5.0), hip + Vector2(-12.0, 5.0),
	])
	draw_colored_polygon(coat, Color(0.10, 0.15, 0.23, 0.98))
	draw_polyline(PackedVector2Array([coat[0], coat[1], coat[2], coat[3], coat[0]]),
		Color.WHITE, 2.0, true)
	draw_polyline(PackedVector2Array([shoulder + Vector2(7.0, 3.0), shoulder + Vector2(18.0, 16.0), shoulder + Vector2(24.0, 28.0)]),
		Color.WHITE, 5.0, true)
	draw_line(shoulder + Vector2(24.0, 28.0), feet + Vector2(42.0, -1.0), Color.WHITE, 2.6, true)
	draw_circle(head, 13.0, Color(0.86, 0.90, 0.96, 0.98))
	draw_arc(head, 13.0, 0.0, TAU, 42, Color.WHITE, 2.0, true)
	draw_arc(head + Vector2(5.0, 1.0), 3.6, PI * 0.12, PI * 0.88, 12,
		Color(0.05, 0.07, 0.10), 1.6, true)


func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	var title := _label("ECO", 48, Color.WHITE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(title)
	var subtitle := _label("Theo aprende a enxergar ouvindo  •  v0.4.4 • 21 fases + boss", 20, Color(0.84, 0.91, 1.0))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(subtitle)
	# Transparência: deixar claro, dentro do jogo, que foi feito com IA.
	var credits := _label("Feito com IA — ideia e direção de Gustavo, código e arte em colaboração com a Muse (Meta AI)", 13, Color(0.72, 0.8, 0.94, 0.85))
	credits.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(credits)

	var continue_button := _button("Continuar — Fase %d" % GameState.current_level)
	continue_button.pressed.connect(func() -> void: GameState.start_level(GameState.current_level))
	root.add_child(continue_button)

	var grid := GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	root.add_child(grid)
	for summary in LevelData.get_all_summaries():
		grid.add_child(_make_level_card(summary))

	_status_label = _label(_progress_text(), 17, Color(0.78, 0.86, 0.98, 0.92))
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_status_label)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 14)
	root.add_child(footer)
	var how := _button("Como jogar")
	how.pressed.connect(_show_how_to_play)
	footer.add_child(how)
	var reset := _button("Apagar progresso")
	reset.pressed.connect(_reset_progress)
	footer.add_child(reset)
	var quit := _button("Sair")
	quit.pressed.connect(func() -> void: get_tree().quit())
	footer.add_child(quit)


func _make_level_card(summary: Dictionary) -> Button:
	var level_id := int(summary["id"])
	var unlocked := GameState.is_unlocked(level_id)
	var completed := GameState.is_completed(level_id)
	var vision_percent := int(round(float(summary["vision"]) * 100.0))
	var state := "concluída" if completed else ("liberada" if unlocked else "bloqueada")
	if level_id == 21:
		state = "★ BOSS ★" if unlocked else "★ BOSS bloqueado ★"
	var button := _button("Fase %d\n%s\nVisão %d%% • %s" % [
		level_id,
		summary["title"],
		vision_percent,
		state,
	])
	button.custom_minimum_size = Vector2(142.0, 104.0)
	button.add_theme_font_size_override("font_size", 11)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.disabled = not unlocked
	button.pressed.connect(func() -> void: GameState.start_level(level_id))
	return button


func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(240.0, 44.0)
	button.add_theme_font_size_override("font_size", 18)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.025, 0.055, 0.10, 0.88)
	normal.border_color = Color(0.82, 0.90, 1.0, 0.58)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(14)
	normal.set_content_margin_all(12.0)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.10, 0.17, 0.28, 0.96)
	hover.border_color = Color.WHITE
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(0.01, 0.02, 0.04, 0.72)
	disabled.border_color = Color(0.45, 0.52, 0.64, 0.35)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_disabled_color", Color(0.55, 0.62, 0.74, 0.8))
	return button


func _progress_text() -> String:
	var completed_count := 0
	var shard_count := 0
	for level_id in range(1, 22):
		if GameState.is_completed(level_id):
			completed_count += 1
		shard_count += int(GameState.shards_by_level.get(str(level_id), 0))
	return "Progresso: %d/21 fases concluídas • %d/63 fragmentos de memória" % [completed_count, shard_count]


func _show_how_to_play() -> void:
	_status_label.text = "A/D anda • W pula • ESPAÇO eco (segure = forte) • M mapa • H pista • plataformas cristalinas só vivem enquanto o eco dura"


func _reset_progress() -> void:
	GameState.reset_progress()
	get_tree().reload_current_scene()
