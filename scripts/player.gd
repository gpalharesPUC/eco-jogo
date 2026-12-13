extends CharacterBody2D
## Theo: movimento de plataforma + desenho animado por código.
##
## A origem do nó fica nos pés. O visual é uma silhueta clara e delicada:
## cabelo, olhos fechados, casaco, cachecol ao vento, braços, pernas e
## bengala. As animações são procedurais e leves: respirar, andar, correr
## o cachecol, pular, cair, pousar com squash e preparar o eco.

signal jumped
signal landed(strength: float)
signal stepped
signal cane_tapped

@export var walk_speed := 238.0
@export var ground_acceleration := 1900.0
@export var air_acceleration := 1050.0
@export var gravity := 1450.0
@export var jump_velocity := -565.0
@export var coyote_time := 0.11
@export var jump_buffer_time := 0.12

var facing := 1.0
var controls_locked := false
var vision_amount := 0.0
var wind_force := Vector2.ZERO
var touch_axis := 0.0

var _time := 0.0
var _walk_cycle := 0.0
var _last_step_index := 0
var _coyote_timer := 0.0
var _jump_buffer_timer := 0.0
var _was_on_floor := false
var _fall_speed_before_land := 0.0
var _squash := 0.0
var _stretch := 0.0
var _charge_visual := 0.0
var _charge_target := 0.0
var _landing_dust: Array = []


func _ready() -> void:
	add_to_group("player")
	floor_snap_length = 9.0
	safe_margin = 0.08


func _physics_process(delta: float) -> void:
	_time += delta
	_update_timers(delta)

	var axis := 0.0
	if not controls_locked:
		axis = Input.get_axis("move_left", "move_right") + touch_axis
		axis = clampf(axis, -1.0, 1.0)

	if absf(axis) > 0.05:
		facing = signf(axis)

	var acceleration := ground_acceleration if is_on_floor() else air_acceleration
	var target_speed := axis * walk_speed + wind_force.x * (1.0 if absf(axis) > 0.05 else 0.55)
	velocity.x = move_toward(velocity.x, target_speed, acceleration * delta)

	# Gravidade com peso: sobe um pouco flutuante, cai com decisão.
	if not is_on_floor():
		var gravity_scale := 1.0
		if velocity.y > 45.0:
			gravity_scale = 1.28
		elif absf(velocity.y) < 95.0:
			gravity_scale = 0.82
		velocity.y += gravity * gravity_scale * delta
		_fall_speed_before_land = maxf(_fall_speed_before_land, velocity.y)
	else:
		_coyote_timer = coyote_time
		if velocity.y > 0.0:
			velocity.y = 0.0

	if not controls_locked and Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = jump_buffer_time

	if _jump_buffer_timer > 0.0 and (is_on_floor() or _coyote_timer > 0.0):
		velocity.y = jump_velocity
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
		_stretch = 1.0
		jumped.emit()

	# Pulo variável: soltar cedo encurta o salto e ajuda na precisão.
	if Input.is_action_just_released("jump") and velocity.y < -235.0:
		velocity.y = -235.0

	var was_on_floor := is_on_floor()
	move_and_slide()

	if not was_on_floor and is_on_floor():
		var strength := clampf(_fall_speed_before_land / 780.0, 0.12, 1.0)
		_squash = lerpf(0.35, 1.0, strength)
		_spawn_landing_dust(strength)
		landed.emit(strength)
		_fall_speed_before_land = 0.0
	elif is_on_floor():
		_fall_speed_before_land = 0.0

	_update_animation(delta)
	queue_redraw()


func queue_touch_jump() -> void:
	if not controls_locked:
		_jump_buffer_timer = jump_buffer_time


func set_touch_axis(value: float) -> void:
	touch_axis = clampf(value, -1.0, 1.0)


func set_charge_visual(value: float) -> void:
	_charge_target = clampf(value, 0.0, 1.0)


func set_vision_amount(value: float) -> void:
	vision_amount = clampf(value, 0.0, 1.0)
	queue_redraw()


func set_controls_locked(value: bool) -> void:
	controls_locked = value
	if value:
		touch_axis = 0.0
		_charge_target = 0.0


func respawn_at(point: Vector2) -> void:
	global_position = point
	velocity = Vector2.ZERO
	facing = 1.0
	_squash = 0.0
	_stretch = 0.0
	_landing_dust.clear()
	queue_redraw()


func _update_timers(delta: float) -> void:
	_coyote_timer = maxf(0.0, _coyote_timer - delta)
	_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)
	_squash = move_toward(_squash, 0.0, delta * 5.2)
	_stretch = move_toward(_stretch, 0.0, delta * 4.6)
	_charge_visual = move_toward(_charge_visual, _charge_target, delta * 5.5)


func _update_animation(delta: float) -> void:
	var horizontal_speed := absf(velocity.x)
	if is_on_floor() and horizontal_speed > 18.0:
		_walk_cycle += delta * lerpf(6.0, 11.5, horizontal_speed / walk_speed)
		var step_index := int(floor(_walk_cycle / PI))
		if step_index != _last_step_index:
			_last_step_index = step_index
			if step_index % 2 == 0:
				cane_tapped.emit()
			else:
				stepped.emit()
	else:
		# Volta devagar para a pose de descanso.
		var nearest: float = round(_walk_cycle / PI) * PI
		_walk_cycle = lerpf(_walk_cycle, nearest, minf(delta * 7.0, 1.0))

	var alive_dust: Array = []
	if is_on_floor() and absf(velocity.x) > 35.0:
		var ripple_phase := fmod(_walk_cycle, PI) / PI
		draw_arc(Vector2(0.0, 1.0), lerpf(7.0, 24.0, ripple_phase), PI * 1.04, PI * 1.96, 24,
			Color(1.0, 1.0, 1.0, (1.0 - ripple_phase) * 0.16), 1.2, true)
	for particle in _landing_dust:
		particle["age"] = float(particle["age"]) + delta
		particle["position"] = particle["position"] + particle["velocity"] * delta
		particle["velocity"] = particle["velocity"] * pow(0.08, delta)
		if float(particle["age"]) < float(particle["life"]):
			alive_dust.append(particle)
	_landing_dust = alive_dust


func _spawn_landing_dust(strength: float) -> void:
	var count := int(lerpf(7.0, 18.0, strength))
	for i in count:
		var side := -1.0 if i % 2 == 0 else 1.0
		var spread := randf_range(0.25, 1.0)
		_landing_dust.append({
			"position": Vector2(side * randf_range(2.0, 10.0), -2.0),
			"velocity": Vector2(side * randf_range(24.0, 78.0) * spread,
				-randf_range(8.0, 34.0) * strength),
			"age": 0.0,
			"life": randf_range(0.35, 0.75),
			"radius": randf_range(1.2, 3.2),
		})


func _draw() -> void:
	_draw_shadow_and_dust()
	_draw_charge_aura()

	var speed_ratio := clampf(absf(velocity.x) / walk_speed, 0.0, 1.0)
	var grounded := is_on_floor()
	var breathing := sin(_time * 2.15) * 0.85
	var bob := breathing * 0.45
	if grounded and speed_ratio > 0.05:
		bob += absf(sin(_walk_cycle)) * -2.1
	elif not grounded:
		bob += clampf(velocity.y * 0.004, -2.0, 2.4)

	var lean := facing * speed_ratio * 3.2
	if _charge_visual > 0.03:
		lean -= facing * _charge_visual * 2.0

	# Squash no pouso e stretch no salto, sempre a partir dos pés.
	var scale_x := 1.0 + _squash * 0.13 - _stretch * 0.055
	var scale_y := 1.0 - _squash * 0.15 + _stretch * 0.075
	draw_set_transform(Vector2(0.0, bob), 0.0, Vector2(scale_x, scale_y))

	_draw_scarf(lean, speed_ratio)
	_draw_backpack_and_coat_tail(lean, speed_ratio, grounded)
	_draw_legs(grounded, speed_ratio)
	_draw_torso_and_arms(lean, grounded, speed_ratio)
	_draw_head(lean)
	_draw_breath(lean)
	_draw_cane(lean, grounded, speed_ratio)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_shadow_and_dust() -> void:
	var shadow_alpha := 0.34 if is_on_floor() else 0.16
	var shadow_width := 25.0 if is_on_floor() else 17.0
	var shadow := PackedVector2Array()
	for i in 25:
		var angle := TAU * float(i) / 24.0
		shadow.append(Vector2(cos(angle) * shadow_width, 2.0 + sin(angle) * 4.2))
	draw_colored_polygon(shadow, Color(0.0, 0.0, 0.0, shadow_alpha))
	draw_polyline(shadow, Color(1.0, 1.0, 1.0, 0.10), 1.0, true)

	if is_on_floor() and absf(velocity.x) > 35.0:
		var ripple_phase := fmod(_walk_cycle, PI) / PI
		draw_arc(Vector2(0.0, 1.0), lerpf(7.0, 24.0, ripple_phase), PI * 1.04, PI * 1.96, 24,
			Color(1.0, 1.0, 1.0, (1.0 - ripple_phase) * 0.16), 1.2, true)
	for particle in _landing_dust:
		var age_ratio := float(particle["age"]) / float(particle["life"])
		var alpha := (1.0 - age_ratio) * 0.42
		draw_circle(particle["position"], float(particle["radius"]),
			Color(0.92, 0.96, 1.0, alpha))


func _draw_charge_aura() -> void:
	# Um ponto de luz constante no peito: Theo nunca some por completo.
	var pulse := 0.5 + 0.5 * sin(_time * 2.4)
	draw_circle(Vector2(0.0, -36.0), 15.0 + pulse * 2.0,
		Color(1.0, 1.0, 1.0, 0.035 + _charge_visual * 0.05))
	draw_circle(Vector2(0.0, -36.0), 2.2, Color(1.0, 1.0, 1.0, 0.88))

	if _charge_visual <= 0.02:
		return
	var center := Vector2(facing * 5.0, -49.0)
	for ring in 3:
		var radius := lerpf(13.0, 34.0, _charge_visual) + float(ring) * 7.0
		var alpha := (0.30 - float(ring) * 0.075) * _charge_visual
		var start := _time * (1.2 + float(ring) * 0.35) + float(ring) * 1.7
		draw_arc(center, radius, start, start + PI * 1.45, 36,
			Color(1.0, 1.0, 1.0, alpha), 1.6, true)
	for i in 10:
		var angle := _time * 2.6 + TAU * float(i) / 10.0
		var radius := lerpf(24.0, 15.0, _charge_visual)
		var pos := center + Vector2.from_angle(angle) * radius
		draw_circle(pos, 1.35, Color(1.0, 1.0, 1.0, 0.55 * _charge_visual))


func _draw_scarf(lean: float, speed_ratio: float) -> void:
	# Cachecol: memória de cor vira só luz na Fase 1; ele mostra o vento.
	var neck := Vector2(lean - facing * 2.0, -43.0)
	var points := PackedVector2Array()
	for i in 9:
		var p := float(i) / 8.0
		var wave := sin(_time * 5.2 - p * 6.5) * (1.4 + p * 3.6)
		var length := 25.0 + speed_ratio * 17.0 + _charge_visual * 5.0
		points.append(neck + Vector2(-facing * p * length + wind_force.x * p * 0.10, p * 7.0 + wave))
	draw_polyline(points, Color(0.55, 0.12, 0.16, 0.30).lerp(Color(0.48, 0.58, 0.72, 0.30), 1.0 - vision_amount), 6.5, true)
	draw_polyline(points, Color(0.82, 0.18, 0.22, 0.92).lerp(Color(0.82, 0.88, 0.96, 0.88), 1.0 - vision_amount), 3.2, true)
	draw_circle(points[points.size() - 1], 2.5, Color(1.0, 1.0, 1.0, 0.9))
	var second := PackedVector2Array()
	for i in 7:
		var p := float(i) / 6.0
		second.append(neck + Vector2(-facing * p * (17.0 + speed_ratio * 10.0),
			4.0 + p * 10.0 + sin(_time * 4.4 - p * 5.0) * (1.0 + p * 2.5)))
	draw_polyline(second, Color(0.58, 0.68, 0.82, 0.62), 2.4, true)
	for fringe in 3:
		var end := points[points.size() - 1]
		draw_line(end, end + Vector2(-facing * (3.0 + float(fringe)), 4.0 + float(fringe) * 1.5),
			Color(0.86, 0.92, 1.0, 0.72), 1.1, true)


func _draw_legs(grounded: bool, speed_ratio: float) -> void:
	var hip := Vector2(0.0, -27.0)
	var front_foot := Vector2(facing * 6.0, -1.0)
	var back_foot := Vector2(-facing * 6.0, -1.0)
	var front_knee := Vector2(facing * 5.0, -14.0)
	var back_knee := Vector2(-facing * 4.0, -14.0)

	if grounded and speed_ratio > 0.04:
		var swing := sin(_walk_cycle) * lerpf(7.0, 14.0, speed_ratio)
		var lift_front := maxf(cos(_walk_cycle), 0.0) * 6.0 * speed_ratio
		var lift_back := maxf(-cos(_walk_cycle), 0.0) * 6.0 * speed_ratio
		front_foot = Vector2(facing * (5.0 + swing), -1.0 - lift_front)
		back_foot = Vector2(facing * (-5.0 - swing), -1.0 - lift_back)
		front_knee = hip.lerp(front_foot, 0.52) + Vector2(facing * 3.5, -1.0)
		back_knee = hip.lerp(back_foot, 0.52) + Vector2(facing * 2.0, -1.0)
	elif not grounded:
		if velocity.y < -60.0:
			front_foot = Vector2(facing * 10.0, -8.0)
			back_foot = Vector2(-facing * 8.0, -3.0)
			front_knee = Vector2(facing * 8.0, -17.0)
			back_knee = Vector2(-facing * 3.0, -15.0)
		else:
			front_foot = Vector2(facing * 8.0, -2.0)
			back_foot = Vector2(-facing * 10.0, -7.0)
			front_knee = Vector2(facing * 6.0, -14.0)
			back_knee = Vector2(-facing * 7.0, -16.0)

	_draw_limb(hip + Vector2(-facing * 2.0, 0.0), back_knee, back_foot,
		Color(0.46, 0.53, 0.64, 0.88), 5.0)
	_draw_limb(hip + Vector2(facing * 2.0, 0.0), front_knee, front_foot,
		Color(0.78, 0.84, 0.92, 0.98), 5.4)
	_draw_shoe(back_foot, Color(0.70, 0.76, 0.84, 0.9))
	_draw_shoe(front_foot, Color(1.0, 1.0, 1.0, 0.98))


func _draw_torso_and_arms(lean: float, grounded: bool, speed_ratio: float) -> void:
	var shoulder := Vector2(lean, -43.0)
	var hip := Vector2(lean * 0.35, -27.0)
	var coat := PackedVector2Array([
		shoulder + Vector2(-facing * 7.0, 1.0),
		shoulder + Vector2(facing * 7.0, 0.0),
		hip + Vector2(facing * 8.5, 3.0),
		hip + Vector2(-facing * 9.0, 4.0),
	])
	draw_colored_polygon(coat, Color(0.16, 0.21, 0.28, 0.98))
	draw_polyline(PackedVector2Array([coat[0], coat[1], coat[2], coat[3], coat[0]]),
		Color(0.96, 0.98, 1.0, 0.92), 1.8, true)
	# Abertura do casaco e botão de luz.
	draw_line(shoulder + Vector2(facing * 1.5, 2.0), hip + Vector2(facing * 2.0, 2.0),
		Color(0.82, 0.88, 0.96, 0.55), 1.2, true)
	draw_circle(shoulder + Vector2(facing * 2.0, 8.0), 1.5,
		Color(1.0, 1.0, 1.0, 0.9))

	var arm_swing := sin(_walk_cycle) * 7.0 * speed_ratio if grounded else 3.0
	var back_hand := shoulder + Vector2(-facing * (7.0 + arm_swing * 0.35), 15.0)
	var front_hand := shoulder + Vector2(facing * (10.0 - arm_swing * 0.22), 13.0)
	if not grounded:
		back_hand = shoulder + Vector2(-facing * 11.0, 5.0)
		front_hand = shoulder + Vector2(facing * 12.0, 8.0)
	if _charge_visual > 0.03:
		front_hand = front_hand.lerp(shoulder + Vector2(facing * 13.0, 5.0), _charge_visual)
		back_hand = back_hand.lerp(shoulder + Vector2(-facing * 9.0, 9.0), _charge_visual)

	_draw_limb(shoulder + Vector2(-facing * 5.0, 2.0),
		shoulder + Vector2(-facing * 9.0, 9.0), back_hand,
		Color(0.52, 0.60, 0.71, 0.90), 4.6)
	_draw_limb(shoulder + Vector2(facing * 5.0, 2.0),
		shoulder + Vector2(facing * 10.0, 8.0), front_hand,
		Color(0.82, 0.88, 0.95, 0.98), 5.0)
	draw_circle(back_hand, 2.7, Color(0.86, 0.90, 0.96, 0.95))
	draw_circle(front_hand, 2.9, Color(1.0, 1.0, 1.0, 1.0))


func _draw_head(lean: float) -> void:
	var head_center := Vector2(lean + facing * 2.0, -52.0 - _charge_visual * 1.5)
	# Rosto em luz suave, sem virar um círculo genérico.
	draw_circle(head_center, 10.5, Color(0.80, 0.85, 0.92, 0.98))
	draw_arc(head_center, 10.5, 0.0, TAU, 40,
		Color(0.97, 0.99, 1.0, 0.94), 1.8, true)

	# Cabelo com pontas animadas pelo movimento.
	var hair := PackedVector2Array()
	for i in 13:
		var p := float(i) / 12.0
		var angle := lerpf(PI * 0.92, PI * 2.08, p)
		var radius := 11.2 + sin(p * PI * 5.0 + _time * 2.0) * 1.1
		hair.append(head_center + Vector2(cos(angle) * radius, sin(angle) * radius - 1.0))
	hair.append(head_center + Vector2(facing * 7.0, -3.0))
	hair.append(head_center + Vector2(facing * 2.0, -6.0))
	hair.append(head_center + Vector2(-facing * 4.0, -4.0))
	hair.append(head_center + Vector2(-facing * 9.0, -2.0))
	draw_colored_polygon(hair, Color(0.07, 0.09, 0.13, 0.98))
	draw_polyline(hair, Color(0.96, 0.98, 1.0, 0.48), 1.15, true)

	# O olho abre menos a cada fase. Na Fase 5, só resta a linha fechada.
	var eye_center := head_center + Vector2(facing * 4.2, 0.5)
	var blink := 1.0
	if fmod(_time, 3.7) > 3.52:
		blink = 0.08
	var openness := vision_amount * blink
	if openness > 0.10:
		draw_circle(eye_center, 2.7, Color(0.96, 0.98, 1.0, 0.96))
		draw_circle(eye_center + Vector2(facing * 0.7, 0.0), lerpf(0.7, 1.45, openness),
			Color(0.04, 0.06, 0.10, 0.96))
		draw_arc(eye_center, 3.2, PI * 1.08, PI * 1.92, 12,
			Color(0.05, 0.07, 0.10, 0.82), 1.25, true)
	else:
		draw_arc(eye_center, 3.2, PI * 0.12, PI * 0.88, 12,
			Color(0.05, 0.07, 0.10, 0.92), 1.45, true)
	# Nariz, boca e orelha em traços mínimos.
	draw_line(head_center + Vector2(facing * 9.2, 1.5),
		head_center + Vector2(facing * 10.4, 3.2),
		Color(0.08, 0.10, 0.14, 0.72), 1.2, true)
	var mouth_open := _charge_visual * 2.4
	draw_arc(head_center + Vector2(facing * 5.5, 5.4), 2.4 + mouth_open * 0.35,
		PI * 0.15, PI * 0.85, 10, Color(0.08, 0.10, 0.14, 0.82), 1.2, true)
	draw_arc(head_center + Vector2(-facing * 6.5, 1.0), 3.0,
		PI * 0.55, PI * 1.55, 12, Color(0.08, 0.10, 0.14, 0.58), 1.2, true)


func _draw_cane(lean: float, grounded: bool, speed_ratio: float) -> void:
	var hand := Vector2(lean + facing * 12.0, -35.0)
	if _charge_visual > 0.03:
		hand = hand.lerp(Vector2(lean + facing * 14.0, -42.0), _charge_visual)
	var tap := 0.0
	if grounded and speed_ratio > 0.04:
		tap = absf(sin(_walk_cycle)) * 5.0
	var tip := Vector2(facing * (24.0 + speed_ratio * 4.0), -1.5 - tap)
	if not grounded:
		tip = Vector2(facing * 25.0, -12.0)
	if _charge_visual > 0.03:
		tip = tip.lerp(Vector2(facing * 24.0, -20.0), _charge_visual)

	draw_line(hand, tip, Color(0.55, 0.62, 0.72, 0.45), 4.4, true)
	draw_line(hand, tip, Color(0.97, 0.99, 1.0, 0.96), 2.1, true)
	draw_arc(hand + Vector2(-facing * 2.0, -2.0), 4.2,
		PI * 0.75, PI * 1.95, 14, Color(1.0, 1.0, 1.0, 0.92), 1.7, true)
	draw_circle(tip, 2.1, Color(1.0, 1.0, 1.0, 0.95))
	if grounded and speed_ratio > 0.04:
		var sweep := sin(_walk_cycle) * 0.22
		draw_arc(hand, hand.distance_to(tip), PI * 0.38 + sweep, PI * 0.62 + sweep, 24,
			Color(1.0, 1.0, 1.0, 0.10), 1.2, true)
	if grounded and tap < 0.8 and speed_ratio > 0.04:
		draw_arc(tip, 7.0, PI * 1.08, PI * 1.92, 18,
			Color(1.0, 1.0, 1.0, 0.28), 1.2, true)


func _draw_limb(start: Vector2, middle: Vector2, end: Vector2, color: Color, width: float) -> void:
	draw_polyline(PackedVector2Array([start, middle, end]), color, width, true)
	draw_circle(start, width * 0.48, color)
	draw_circle(middle, width * 0.46, color)
	draw_circle(end, width * 0.44, color)


func _draw_shoe(foot: Vector2, color: Color) -> void:
	draw_line(foot + Vector2(-facing * 3.0, 0.0), foot + Vector2(facing * 6.0, 0.0),
		color, 3.2, true)


func _draw_backpack_and_coat_tail(lean: float, speed_ratio: float, grounded: bool) -> void:
	var sway := sin(_time * 3.1) * 1.6 - facing * speed_ratio * 3.0
	var pack_center := Vector2(lean - facing * 10.0 + sway * 0.35, -36.0)
	var pack := PackedVector2Array([
		pack_center + Vector2(-facing * 6.0, -9.0),
		pack_center + Vector2(facing * 5.0, -10.0),
		pack_center + Vector2(facing * 6.0, 9.0),
		pack_center + Vector2(-facing * 5.0, 10.0),
	])
	draw_colored_polygon(pack, Color(0.10, 0.14, 0.20, 0.96))
	draw_polyline(PackedVector2Array([pack[0], pack[1], pack[2], pack[3], pack[0]]),
		Color(0.82, 0.89, 0.98, 0.72), 1.4, true)
	draw_line(pack_center + Vector2(-facing * 5.0, -2.0),
		pack_center + Vector2(facing * 5.0, -2.0),
		Color(0.72, 0.80, 0.92, 0.48), 1.2, true)
	# Fita do irmão presa na mochila: pequena, mas sempre visível.
	var ribbon_base := pack_center + Vector2(-facing * 5.0, -8.0)
	var ribbon := PackedVector2Array()
	for i in 6:
		var p := float(i) / 5.0
		ribbon.append(ribbon_base + Vector2(-facing * p * 13.0,
			p * 8.0 + sin(_time * 4.8 - p * 5.0) * (0.8 + p * 2.4)))
	draw_polyline(ribbon, Color(1.0, 1.0, 1.0, 0.86), 2.2, true)

	var tail_wave := sin(_time * 4.2) * (1.2 + speed_ratio * 2.2)
	var tail := PackedVector2Array([
		Vector2(lean - facing * 8.0, -28.0),
		Vector2(lean - facing * (14.0 + speed_ratio * 7.0), -16.0 + tail_wave),
		Vector2(lean - facing * 7.0, -20.0),
	])
	if not grounded:
		tail[1].y += clampf(velocity.y * 0.018, -4.0, 7.0)
	draw_colored_polygon(tail, Color(0.13, 0.18, 0.25, 0.94))
	draw_polyline(tail, Color(0.82, 0.89, 0.98, 0.58), 1.2, true)


func _draw_breath(lean: float) -> void:
	# Respiração visível no frio, mais forte quando Theo carrega o eco.
	var cycle := fmod(_time * 0.42, 1.0)
	if cycle > 0.42 and _charge_visual < 0.05:
		return
	var strength := maxf(1.0 - cycle / 0.42, _charge_visual)
	var mouth := Vector2(lean + facing * 12.0, -46.0)
	for i in 4:
		var p := float(i) / 3.0
		var pos := mouth + Vector2(facing * (5.0 + p * 15.0 * strength),
			-p * 4.0 + sin(_time * 2.0 + float(i)) * 1.2)
		draw_circle(pos, lerpf(1.6, 4.2, p), Color(0.92, 0.96, 1.0, 0.10 * strength * (1.0 - p)))
