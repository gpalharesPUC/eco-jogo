extends Node
## Laboratório de sons do ECO.
##
## Nenhum arquivo de áudio externo é necessário: todos os sons são gerados
## por código em tempo de execução e guardados em cache. Isso mantém o
## projeto leve e permite mudar timbre, altura e intensidade nas próximas
## fases sem depender de uma biblioteca de sons.

const SAMPLE_RATE := 22050

var _cache: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("procedural_audio")
	_rng.seed = 11032026


func _exit_tree() -> void:
	_cache.clear()


## Clique curto que o Theo emite com a boca. Quanto maior a força, mais
## grave e encorpado ele fica.
func get_click(strength: float = 0.0) -> AudioStreamWAV:
	var key := "click_%d" % int(round(clampf(strength, 0.0, 1.0) * 4.0))
	if _cache.has(key):
		return _cache[key]

	var duration := lerpf(0.13, 0.22, strength)
	var samples := _empty_samples(duration)
	var phase := 0.0
	var previous_noise := 0.0
	for i in samples.size():
		var t := float(i) / SAMPLE_RATE
		var p := t / duration
		var frequency := lerpf(1850.0, 760.0, p) * lerpf(1.0, 0.72, strength)
		phase += TAU * frequency / SAMPLE_RATE
		var noise := _rng.randf_range(-1.0, 1.0)
		var bright_noise := noise - previous_noise * 0.72
		previous_noise = noise
		var envelope := _percussion_envelope(p, 0.018)
		var body := sin(phase) * 0.42 + sin(phase * 2.03) * 0.13
		samples[i] = (body + bright_noise * 0.34) * envelope * lerpf(0.48, 0.82, strength)

	var stream := _samples_to_wav(samples)
	_cache[key] = stream
	return stream


## Retorno do eco. O material muda o timbre:
## pedra = TAC seco; madeira = batida oca; terra = baque abafado;
## folhas = chiado curto; metal = ressonância fina (reservado p/ Fase 2/3).
func get_echo_return(material_name: String) -> AudioStreamWAV:
	var key := "return_" + material_name
	if _cache.has(key):
		return _cache[key]

	var duration := 0.24
	match material_name:
		"terra":
			duration = 0.30
		"madeira":
			duration = 0.34
		"folhas":
			duration = 0.38
		"metal":
			duration = 0.55

	var samples := _empty_samples(duration)
	var phase_a := 0.0
	var phase_b := 0.0
	var low_noise := 0.0
	var previous_noise := 0.0
	for i in samples.size():
		var t := float(i) / SAMPLE_RATE
		var p := t / duration
		var noise := _rng.randf_range(-1.0, 1.0)
		low_noise = lerpf(low_noise, noise, 0.08)
		var bright_noise := noise - previous_noise * 0.78
		previous_noise = noise
		var value := 0.0

		match material_name:
			"madeira":
				var frequency := lerpf(455.0, 255.0, p)
				phase_a += TAU * frequency / SAMPLE_RATE
				phase_b += TAU * frequency * 2.76 / SAMPLE_RATE
				value = sin(phase_a) * 0.58 + sin(phase_b) * 0.16 + bright_noise * 0.10
				value *= _percussion_envelope(p, 0.012)
			"terra":
				var frequency := lerpf(205.0, 92.0, p)
				phase_a += TAU * frequency / SAMPLE_RATE
				value = sin(phase_a) * 0.55 + low_noise * 0.48
				value *= _percussion_envelope(p, 0.035)
			"folhas":
				var flutter := 0.55 + 0.45 * sin(TAU * 31.0 * t)
				value = bright_noise * 0.34 * flutter + low_noise * 0.10
				value *= sin(PI * clampf(p, 0.0, 1.0))
			"metal":
				var frequency := lerpf(1560.0, 1180.0, p)
				phase_a += TAU * frequency / SAMPLE_RATE
				phase_b += TAU * frequency * 2.41 / SAMPLE_RATE
				value = sin(phase_a) * 0.34 + sin(phase_b) * 0.20 + bright_noise * 0.05
				value *= _percussion_envelope(p, 0.008)
			_: # pedra
				var frequency := lerpf(1320.0, 610.0, p)
				phase_a += TAU * frequency / SAMPLE_RATE
				phase_b += TAU * frequency * 1.91 / SAMPLE_RATE
				value = sin(phase_a) * 0.42 + sin(phase_b) * 0.14 + bright_noise * 0.42
				value *= _percussion_envelope(p, 0.010)

		samples[i] = value * 0.72

	var stream := _samples_to_wav(samples)
	_cache[key] = stream
	return stream


func get_footstep() -> AudioStreamWAV:
	return _get_simple_noise_tone("footstep", 0.16, 150.0, 78.0, 0.34, 0.42)


func get_cane_tap() -> AudioStreamWAV:
	return _get_simple_noise_tone("cane", 0.11, 980.0, 520.0, 0.18, 0.30)


func get_jump() -> AudioStreamWAV:
	if _cache.has("jump"):
		return _cache["jump"]
	var duration := 0.28
	var samples := _empty_samples(duration)
	var phase := 0.0
	var low_noise := 0.0
	for i in samples.size():
		var t := float(i) / SAMPLE_RATE
		var p := t / duration
		var frequency := lerpf(260.0, 520.0, p)
		phase += TAU * frequency / SAMPLE_RATE
		low_noise = lerpf(low_noise, _rng.randf_range(-1.0, 1.0), 0.16)
		var envelope := sin(PI * p)
		samples[i] = (sin(phase) * 0.10 + low_noise * 0.20) * envelope
	var stream := _samples_to_wav(samples)
	_cache["jump"] = stream
	return stream


func get_land(strength: float = 0.5) -> AudioStreamWAV:
	var key := "land_%d" % int(round(clampf(strength, 0.0, 1.0) * 3.0))
	if _cache.has(key):
		return _cache[key]
	var duration := lerpf(0.18, 0.34, strength)
	var samples := _empty_samples(duration)
	var phase := 0.0
	var low_noise := 0.0
	for i in samples.size():
		var t := float(i) / SAMPLE_RATE
		var p := t / duration
		var frequency := lerpf(170.0, 62.0, p)
		phase += TAU * frequency / SAMPLE_RATE
		low_noise = lerpf(low_noise, _rng.randf_range(-1.0, 1.0), 0.10)
		samples[i] = (sin(phase) * 0.58 + low_noise * 0.36) * _percussion_envelope(p, 0.025)
		samples[i] *= lerpf(0.45, 0.9, strength)
	var stream := _samples_to_wav(samples)
	_cache[key] = stream
	return stream


## Chamada distante do irmão. É uma voz sintetizada por formantes:
## duas sílabas ("Thé—o"), respiração, queda de altura e reverberação.
## Não tenta imitar uma gravação; funciona como uma lembrança sonora.
func get_brother_call() -> AudioStreamWAV:
	if _cache.has("brother_call"):
		return _cache["brother_call"]

	var duration := 1.65
	var dry := _empty_samples(duration)
	var phase := 0.0
	for i in dry.size():
		var t := float(i) / SAMPLE_RATE
		var pitch := 430.0
		var envelope := 0.0
		var formant_a := 520.0
		var formant_b := 1850.0

		# Primeira sílaba: mais aberta e aguda.
		if t >= 0.08 and t < 0.58:
			var p := (t - 0.08) / 0.50
			pitch = lerpf(545.0, 455.0, p)
			envelope = _syllable_envelope(p)
			formant_a = 610.0
			formant_b = 1980.0
		# Segunda sílaba: vogal arredondada, mais baixa e longa.
		elif t >= 0.66 and t < 1.28:
			var p := (t - 0.66) / 0.62
			pitch = lerpf(425.0, 305.0, p)
			envelope = _syllable_envelope(p)
			formant_a = 430.0
			formant_b = 920.0

		if envelope > 0.001:
			# Pequeno vibrato humano, sem exagero.
			var vibrato := 1.0 + sin(TAU * 5.2 * t) * 0.006
			phase += TAU * pitch * vibrato / SAMPLE_RATE
			var voice := 0.0
			for harmonic in range(1, 13):
				var harmonic_frequency := pitch * float(harmonic)
				var weight_a := exp(-pow((harmonic_frequency - formant_a) / 360.0, 2.0))
				var weight_b := exp(-pow((harmonic_frequency - formant_b) / 520.0, 2.0)) * 0.62
				var weight := (weight_a + weight_b + 0.08) / float(harmonic)
				voice += sin(phase * float(harmonic)) * weight
			var breath := _rng.randf_range(-1.0, 1.0) * 0.035
			dry[i] = (voice * 0.62 + breath) * envelope

	# Reverberação simples de caverna/ruína: repetições cada vez mais fracas.
	var wet := dry.duplicate()
	var delays: Array[float] = [0.16, 0.31, 0.52]
	var gains: Array[float] = [0.28, 0.17, 0.09]
	for d in delays.size():
		var delay_samples := int(delays[d] * SAMPLE_RATE)
		for i in range(delay_samples, wet.size()):
			wet[i] += dry[i - delay_samples] * gains[d]

	var stream := _samples_to_wav(wet)
	_cache["brother_call"] = stream
	return stream


## Ambiente em loop: vento distante, ar úmido e gotas ocasionais.
## Fica bem baixo para o silêncio continuar fazendo parte do jogo.
func get_ambience() -> AudioStreamWAV:
	if _cache.has("ambience"):
		return _cache["ambience"]

	var duration := 8.0
	var samples := _empty_samples(duration)
	var brown_noise := 0.0
	var drip_phase := 0.0
	var drip_times: Array[float] = [1.35, 3.9, 6.45]
	for i in samples.size():
		var t := float(i) / SAMPLE_RATE
		brown_noise = clampf(brown_noise + _rng.randf_range(-0.025, 0.025), -0.55, 0.55)
		brown_noise *= 0.9985
		var wind := 0.55 + 0.45 * sin(TAU * t / duration + sin(TAU * t / 2.7) * 0.7)
		var value := brown_noise * 0.16 * wind

		for drip_time in drip_times:
			var local_t: float = t - drip_time
			if local_t >= 0.0 and local_t < 0.32:
				var frequency := lerpf(1180.0, 620.0, local_t / 0.32)
				drip_phase += TAU * frequency / SAMPLE_RATE
				value += sin(drip_phase) * 0.055 * _percussion_envelope(local_t / 0.32, 0.02)

		# Crossfade nas pontas para o loop não estalar.
		var edge := minf(t / 0.35, (duration - t) / 0.35)
		samples[i] = value * clampf(edge, 0.0, 1.0)

	var stream := _samples_to_wav(samples)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = samples.size()
	_cache["ambience"] = stream
	return stream


func _get_simple_noise_tone(
	key: String,
	duration: float,
	frequency_start: float,
	frequency_end: float,
	noise_amount: float,
	tone_amount: float
) -> AudioStreamWAV:
	if _cache.has(key):
		return _cache[key]
	var samples := _empty_samples(duration)
	var phase := 0.0
	var low_noise := 0.0
	var previous_noise := 0.0
	for i in samples.size():
		var t := float(i) / SAMPLE_RATE
		var p := t / duration
		var frequency := lerpf(frequency_start, frequency_end, p)
		phase += TAU * frequency / SAMPLE_RATE
		var noise := _rng.randf_range(-1.0, 1.0)
		low_noise = lerpf(low_noise, noise, 0.12)
		var bright_noise := noise - previous_noise * 0.65
		previous_noise = noise
		var mixed_noise := low_noise * 0.65 + bright_noise * 0.35
		samples[i] = (sin(phase) * tone_amount + mixed_noise * noise_amount)
		samples[i] *= _percussion_envelope(p, 0.018)
	var stream := _samples_to_wav(samples)
	_cache[key] = stream
	return stream


func _empty_samples(duration: float) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	samples.resize(maxi(1, int(duration * SAMPLE_RATE)))
	return samples


func _samples_to_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		var value := int(round(clampf(samples[i], -0.96, 0.96) * 32767.0))
		data.encode_s16(i * 2, value)

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	return stream


func _percussion_envelope(progress: float, attack: float) -> float:
	if progress < attack:
		return clampf(progress / maxf(attack, 0.001), 0.0, 1.0)
	var decay := clampf((progress - attack) / maxf(1.0 - attack, 0.001), 0.0, 1.0)
	return pow(1.0 - decay, 1.65)


func _syllable_envelope(progress: float) -> float:
	var attack := clampf(progress / 0.16, 0.0, 1.0)
	var release := clampf((1.0 - progress) / 0.34, 0.0, 1.0)
	return attack * attack * (3.0 - 2.0 * attack) * release


## Sino de puzzle. Cada material tem altura própria; step sobe na sequência.
func get_bell(material_name: String, step: int = 0) -> AudioStreamWAV:
	var key := "bell_%s_%d" % [material_name, step]
	if _cache.has(key):
		return _cache[key]
	var base_frequency := 620.0
	match material_name:
		"madeira":
			base_frequency = 392.0
		"metal":
			base_frequency = 880.0
		"folhas":
			base_frequency = 523.0
		_:
			base_frequency = 659.0
	base_frequency *= pow(2.0, float(step) / 12.0)
	var duration := 1.15
	var samples := _empty_samples(duration)
	var phases := [0.0, 0.0, 0.0, 0.0]
	var ratios := [1.0, 2.02, 2.74, 3.76]
	var gains := [0.52, 0.28, 0.16, 0.08]
	for i in samples.size():
		var t := float(i) / SAMPLE_RATE
		var p := t / duration
		var value := 0.0
		for harmonic in ratios.size():
			phases[harmonic] += TAU * base_frequency * ratios[harmonic] / SAMPLE_RATE
			value += sin(phases[harmonic]) * gains[harmonic] * exp(-3.4 * p * (1.0 + float(harmonic) * 0.35))
		var strike := _rng.randf_range(-1.0, 1.0) * exp(-90.0 * t) * 0.22
		samples[i] = (value + strike) * _percussion_envelope(p, 0.004) * 0.78
	var stream := _samples_to_wav(samples)
	_cache[key] = stream
	return stream


func get_success() -> AudioStreamWAV:
	return _get_melody("success", [523.25, 659.25, 783.99], 0.16, 0.42)


func get_error() -> AudioStreamWAV:
	return _get_melody("error", [220.0, 196.0], 0.20, 0.36)


func get_shard() -> AudioStreamWAV:
	return _get_melody("shard", [987.77, 1318.51], 0.13, 0.34)


func get_door() -> AudioStreamWAV:
	var key := "door"
	if _cache.has(key):
		return _cache[key]
	var duration := 1.25
	var samples := _empty_samples(duration)
	var phase := 0.0
	var low_noise := 0.0
	for i in samples.size():
		var t := float(i) / SAMPLE_RATE
		var p := t / duration
		var frequency := lerpf(72.0, 46.0, p)
		phase += TAU * frequency / SAMPLE_RATE
		low_noise = lerpf(low_noise, _rng.randf_range(-1.0, 1.0), 0.035)
		var grind := low_noise * 0.52 * sin(PI * clampf(p, 0.0, 1.0))
		var rumble := sin(phase) * 0.42 * sin(PI * clampf(p, 0.0, 1.0))
		samples[i] = grind + rumble
	var stream := _samples_to_wav(samples)
	_cache[key] = stream
	return stream


func get_boss_roar() -> AudioStreamWAV:
	var key := "boss_roar"
	if _cache.has(key):
		return _cache[key]
	var duration := 1.5
	var samples := _empty_samples(duration)
	var phase := 0.0
	var low_noise := 0.0
	for i in samples.size():
		var t := float(i) / SAMPLE_RATE
		var p := t / duration
		var frequency := lerpf(92.0, 48.0, p) + sin(t * 23.0) * 9.0
		phase += TAU * frequency / SAMPLE_RATE
		low_noise = lerpf(low_noise, _rng.randf_range(-1.0, 1.0), 0.025)
		var envelope := sin(PI * clampf(p, 0.0, 1.0))
		samples[i] = (sin(phase) * 0.62 + sin(phase * 2.7) * 0.20 + low_noise * 0.42) * envelope * 0.86
	var stream := _samples_to_wav(samples)
	_cache[key] = stream
	return stream


func get_boss_hit() -> AudioStreamWAV:
	return _get_melody("boss_hit", [196.0, 392.0, 784.0], 0.12, 0.52)


func _get_melody(key: String, frequencies: Array, note_duration: float, gain: float) -> AudioStreamWAV:
	if _cache.has(key):
		return _cache[key]
	var duration := note_duration * float(frequencies.size()) + 0.35
	var samples := _empty_samples(duration)
	for note_index in frequencies.size():
		var start := int(float(note_index) * note_duration * SAMPLE_RATE)
		var phase := 0.0
		var note_samples := int((note_duration + 0.35) * SAMPLE_RATE)
		for offset in note_samples:
			var index := start + offset
			if index >= samples.size():
				break
			var t := float(offset) / SAMPLE_RATE
			phase += TAU * float(frequencies[note_index]) / SAMPLE_RATE
			var envelope := exp(-5.2 * t) * minf(t / 0.012, 1.0)
			samples[index] += (sin(phase) * 0.72 + sin(phase * 2.0) * 0.18) * envelope * gain
	var stream := _samples_to_wav(samples)
	_cache[key] = stream
	return stream


## Pré-gera sons comuns durante o menu/introdução para evitar engasgos
## quando o primeiro eco, sino ou porta acontecer durante o gameplay.
func prewarm_common_sounds() -> void:
	get_click(0.0)
	get_click(1.0)
	for material_name in ["pedra", "madeira", "terra", "folhas", "metal"]:
		get_echo_return(material_name)
		get_bell(material_name, 0)
	get_footstep()
	get_cane_tap()
	get_jump()
	get_land(0.5)
	get_success()
	get_error()
	get_shard()
	get_door()
	get_boss_roar()
	get_boss_hit()
	get_brother_call()
	get_ambience()
