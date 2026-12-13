extends Node2D
## Guardião do Silêncio — boss da Fase 21.
##
## Ciclo da luta:
## 1. Escudo fechado: toque os 3 sinos da arena.
## 2. Núcleo exposto por alguns segundos.
## 3. Acerte o núcleo com eco carregado.
## Repetir até quebrar o silêncio. Ele ataca com ondas no chão e
## fragmentos que caem; pular e usar plataformas temporárias salva Theo.

signal state_changed
signal damaged(hp: int)
signal defeated

var max_hp := 6
var hp := 6
var exposed := false
var is_defeated := false
var theme_color := Color(1.0, 0.88, 0.62)

var _expose_timer := 0.0
var _attack_timer := 2.6
var _attack_count := 0
var _time := 0.0
var _flash := 0.0
var _waves: Array = []
var _shards: Array = []
var _player_ref: Node2D
var _reveal_timer := 0.0


func setup(data: Dictionary, theme: Color) -> void:
	position = data.get("position", Vector2(2150.0, 500.0))
	max_hp = int(data.get("hp", 6))
	hp = max_hp
	theme_color = theme
	add_to_group("boss")
	add_to_group("echo_points")


func receive_pulse(origin: Vector2, max_range: float, duration: float, _color: Color, _strength: float, _speed: float) -> void:
	if origin.distance_to(core_position()) <= max_range + 120.0:
		_reveal_timer = maxf(_reveal_timer, duration)
		queue_redraw()


func core_position() -> Vector2:
	return global_position + Vector2(-38.0, -178.0)


func expose_core(duration: float = 9.0) -> void:
	if is_defeated:
		return
	exposed = true
	_expose_timer = duration
	state_changed.emit()
	queue_redraw()


func take_echo_hit() -> bool:
	if not exposed or is_defeated:
		return false
	hp = maxi(hp - 1, 0)
	exposed = false
	_expose_timer = 0.0
	_flash = 1.0
	damaged.emit(hp)
	state_changed.emit()
	if hp <= 0:
		is_defeated = true
		_waves.clear()
		_shards.clear()
		defeated.emit()
	else:
		_attack_timer = minf(_attack_timer, 1.4)
	queue_redraw()
	return true


func debug_defeat() -> void:
	hp = 0
	exposed = false
	is_defeated = true
	_waves.clear()
	_shards.clear()
	damaged.emit(hp)
	state_changed.emit()
	defeated.emit()
	queue_redraw()


func get_hazards() -> Array:
	var hazards: Array = []
	for wave in _waves:
		hazards.append({"position": Vector2(float(wave["x"]), global_position.y - 18.0), "radius": 42.0, "kind": "wave"})
	for shard in _shards:
		if float(shard["y"]) > 120.0:
			hazards.append({"position": Vector2(float(shard["x"]), float(shard["y"])), "radius": 34.0, "kind": "shard"})
	return hazards


func _process(delta: float) -> void:
	_time += delta
	_reveal_timer = maxf(_reveal_timer - delta, 0.0)
	_flash = maxf(_flash - delta * 2.2, 0.0)
	if exposed:
		_expose_timer -= delta
		if _expose_timer <= 0.0:
			exposed = false
			state_changed.emit()
	if not is_defeated:
		_attack_timer -= delta
		if _attack_timer <= 0.0:
			_spawn_attack()
			var rage := float(max_hp - hp) / float(max_hp)
			_attack_timer = lerpf(3.4, 1.9, rage)
	# Ondas no chão.
	var waves: Array = []
	for wave in _waves:
		wave["x"] = float(wave["x"]) - float(wave["speed"]) * delta
		if float(wave["x"]) > global_position.x - 1750.0:
			waves.append(wave)
	_waves = waves
	# Fragmentos que caem.
	var shards: Array = []
	for shard in _shards:
		shard["vy"] = float(shard["vy"]) + 620.0 * delta
		shard["y"] = float(shard["y"]) + float(shard["vy"]) * delta
		if float(shard["y"]) < global_position.y + 30.0:
			shards.append(shard)
	_shards = shards
	queue_redraw()


func _spawn_attack() -> void:
	_attack_count += 1
	var rage := float(max_hp - hp) / float(max_hp)
	_waves.append({"x": global_position.x - 95.0, "speed": lerpf(250.0, 360.0, rage)})
	if _attack_count % 2 == 0:
		var player := _player()
		var target_x := player.global_position.x if player != null else global_position.x - 700.0
		_shards.append({"x": target_x, "y": 40.0, "vy": 40.0})
		if hp <= 3:
			_shards.append({"x": target_x + 190.0, "y": 10.0, "vy": 20.0})


func _player() -> Node2D:
	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("player") as Node2D
	return _player_ref


func _draw() -> void:
	var dissolve := (0.35 if is_defeated else 1.0) * (0.22 + clampf(_reveal_timer, 0.0, 1.0) * 0.78)
	var bob := sin(_time * 1.35) * 7.0
	var base := Vector2(0.0, bob)
	var cloak := PackedVector2Array([
		base + Vector2(-92.0, 0.0), base + Vector2(-70.0, -205.0),
		base + Vector2(-28.0, -285.0), base + Vector2(42.0, -300.0),
		base + Vector2(92.0, -205.0), base + Vector2(108.0, 0.0),
		base + Vector2(48.0, -28.0), base + Vector2(0.0, 4.0), base + Vector2(-48.0, -28.0),
	])
	draw_colored_polygon(cloak, Color(0.008, 0.008, 0.03, 0.96 * dissolve))
	draw_polyline(PackedVector2Array([cloak[0], cloak[1], cloak[2], cloak[3], cloak[4], cloak[5]]),
		Color(theme_color.r, theme_color.g, theme_color.b, 0.72 * dissolve), 3.0, true)
	# Braços longos.
	var arm_swing := sin(_time * 1.8) * 14.0
	draw_polyline(PackedVector2Array([
		base + Vector2(-58.0, -205.0), base + Vector2(-132.0, -132.0 + arm_swing),
		base + Vector2(-150.0, -58.0 + arm_swing),
	]), Color(0.02, 0.02, 0.06, 0.96 * dissolve), 24.0, true)
	draw_polyline(PackedVector2Array([
		base + Vector2(66.0, -205.0), base + Vector2(132.0, -140.0 - arm_swing),
		base + Vector2(146.0, -66.0 - arm_swing),
	]), Color(0.02, 0.02, 0.06, 0.96 * dissolve), 24.0, true)
	# Máscara e chifres.
	var mask := base + Vector2(2.0, -258.0)
	draw_circle(mask, 42.0, Color(0.88, 0.90, 0.96, 0.96 * dissolve))
	draw_arc(mask, 42.0, 0.0, TAU, 48, Color(theme_color.r, theme_color.g, theme_color.b, dissolve), 3.0, true)
	draw_arc(mask + Vector2(-34.0, -28.0), 34.0, PI * 0.75, PI * 1.65, 20, Color.WHITE, 7.0, true)
	draw_arc(mask + Vector2(38.0, -28.0), 34.0, PI * 1.35, PI * 2.25, 20, Color.WHITE, 7.0, true)
	var eye := Color(1.0, 0.30, 0.26, dissolve)
	draw_line(mask + Vector2(-24.0, -4.0), mask + Vector2(-7.0, -4.0), eye, 5.0, true)
	draw_line(mask + Vector2(9.0, -4.0), mask + Vector2(26.0, -4.0), eye, 5.0, true)
	draw_arc(mask + Vector2(1.0, 18.0), 15.0, PI * 0.15, PI * 0.85, 18,
		Color(0.05, 0.06, 0.10, dissolve), 4.0, true)
	# Núcleo e escudo.
	var core := base + Vector2(-38.0, -178.0)
	var pulse := 1.0 + sin(_time * 5.0) * 0.12
	if exposed:
		draw_circle(core, 46.0 * pulse, Color(1.0, 0.72, 0.30, 0.20))
		draw_circle(core, 27.0 * pulse, Color(1.0, 0.82, 0.42, 0.96))
		draw_circle(core, 12.0, Color.WHITE)
	else:
		draw_circle(core, 20.0, Color(0.55, 0.62, 0.78, 0.55 * dissolve))
		for ring in 3:
			draw_arc(core, 48.0 + float(ring) * 17.0, _time * (0.5 + float(ring) * 0.22),
				_time * (0.5 + float(ring) * 0.22) + PI * 1.45, 36,
				Color(0.72, 0.82, 1.0, (0.55 - float(ring) * 0.12) * dissolve), 3.0, true)
	if _flash > 0.0:
		draw_circle(core, lerpf(90.0, 30.0, _flash), Color(1, 1, 1, _flash * 0.55))
	# Ondas e fragmentos.
	for wave in _waves:
		var local_x := float(wave["x"]) - global_position.x
		var wave_base := Vector2(local_x, 0.0)
		draw_arc(wave_base, 42.0, PI, TAU, 24, Color(0.78, 0.88, 1.0, 0.92), 6.0, true)
		draw_arc(wave_base, 27.0, PI, TAU, 20, Color.WHITE, 3.0, true)
	for shard in _shards:
		var local := Vector2(float(shard["x"]) - global_position.x, float(shard["y"]) - global_position.y)
		draw_line(local + Vector2(0.0, -54.0), local, Color(1.0, 0.45, 0.38, 0.55), 3.0, true)
		draw_colored_polygon(PackedVector2Array([
			local + Vector2(-13.0, -24.0), local + Vector2(13.0, -24.0), local + Vector2(0.0, 16.0),
		]), Color(0.75, 0.82, 1.0, 0.92))
