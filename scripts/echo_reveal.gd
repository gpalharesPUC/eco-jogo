extends RefCounted
## Cálculo compartilhado de revelação por eco.
##
## Cada pulso guarda origem, alcance, duração, cor, força e velocidade.
## Um ponto só aparece quando a frente da onda chega até ele; depois disso,
## ele permanece visível pelo tempo do eco e apaga suavemente.


static func make_pulse(
	origin: Vector2,
	max_range: float,
	duration: float,
	color: Color,
	strength: float,
	speed: float
) -> Dictionary:
	return {
		"origin": origin,
		"range": max_range,
		"duration": duration,
		"color": color,
		"strength": strength,
		"speed": speed,
		"start_time": Time.get_ticks_msec() / 1000.0,
	}


static func clean_pulses(pulses: Array) -> Array:
	var now := Time.get_ticks_msec() / 1000.0
	var alive: Array = []
	for pulse in pulses:
		var elapsed := now - float(pulse["start_time"])
		var travel_time := float(pulse["range"]) / maxf(float(pulse["speed"]), 1.0)
		if elapsed <= travel_time + float(pulse["duration"]) + 0.05:
			alive.append(pulse)
	return alive


## Retorna a revelação mais forte naquele ponto:
## alpha = intensidade visual; color = cor do pulso; front = brilho da
## frente da onda; strength = força original do eco.
static func strongest_at(pulses: Array, global_point: Vector2) -> Dictionary:
	var now := Time.get_ticks_msec() / 1000.0
	var best_alpha := 0.0
	var best_color := Color.WHITE
	var best_front := 0.0
	var best_strength := 0.0

	for pulse in pulses:
		var origin: Vector2 = pulse["origin"]
		var max_range := float(pulse["range"])
		var duration := float(pulse["duration"])
		var speed := maxf(float(pulse["speed"]), 1.0)
		var distance := origin.distance_to(global_point)
		if distance > max_range:
			continue

		var elapsed := now - float(pulse["start_time"])
		var wave_radius := speed * elapsed
		if distance > wave_radius:
			continue

		var age_after_hit := elapsed - distance / speed
		if age_after_hit < 0.0 or age_after_hit > duration:
			continue

		var remaining := 1.0 - age_after_hit / maxf(duration, 0.001)
		var alpha := pow(clampf(remaining, 0.0, 1.0), 1.28)
		# A borda da onda acende um pouco mais, como um sonar desenhando.
		var front := clampf(1.0 - absf(wave_radius - distance) / 34.0, 0.0, 1.0)
		alpha = clampf(alpha + front * 0.22, 0.0, 1.0)

		if alpha > best_alpha:
			best_alpha = alpha
			best_color = pulse["color"]
			best_front = front
			best_strength = float(pulse["strength"])

	return {
		"alpha": best_alpha,
		"color": best_color,
		"front": best_front,
		"strength": best_strength,
	}
