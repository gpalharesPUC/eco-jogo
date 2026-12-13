extends RefCounted
## Dados das 5 fases iniciais do ECO.
##
## Plataformas usam centro + tamanho, igual ao EchoSurface.
## A campanha foi desenhada para ensinar uma coisa por vez enquanto a
## visão de Theo diminui: 85% → 62% → 38% → 16% → 0%.


static func get_level(level_id: int) -> Dictionary:
	match clampi(level_id, 1, 5):
		1:
			return _level_1()
		2:
			return _level_2()
		3:
			return _level_3()
		4:
			return _level_4()
		_:
			return _level_5()


static func get_all_summaries() -> Array:
	var summaries: Array = []
	for level_id in range(1, 6):
		var data := get_level(level_id)
		summaries.append({
			"id": level_id,
			"title": data["title"],
			"subtitle": data["subtitle"],
			"vision": data["vision"],
			"lesson": data["lesson"],
		})
	return summaries


static func _platform(
	x: float, y: float, width: float, height: float,
	material_name: String, seed_value: int, decoration: float = 1.0
) -> Dictionary:
	return {
		"position": Vector2(x, y),
		"size": Vector2(width, height),
		"material": material_name,
		"seed": seed_value,
		"decoration": decoration,
	}


static func _checkpoint(x: float, point: Vector2, objective: String) -> Dictionary:
	return {"x": x, "point": point, "objective": objective}


static func _shard(id: String, position: Vector2, text: String) -> Dictionary:
	return {"id": id, "kind": "shard", "position": position, "text": text}


static func _level_1() -> Dictionary:
	return {
		"id": 1,
		"title": "O jardim ainda tem cor",
		"subtitle": "Fase 1 — aprender a ouvir",
		"lesson": "Eco rápido, pulo e mapa",
		"vision": 0.85,
		"width": 2700.0,
		"start": Vector2(150.0, 540.0),
		"goal": Vector2(2420.0, 475.0),
		"brother_final": false,
		"weather": "folhas",
		"theme": Color(0.98, 0.78, 0.52),
		"sky_top": Color(0.10, 0.16, 0.30),
		"sky_bottom": Color(0.36, 0.22, 0.24),
		"echo_range": 220.0,
		"echo_duration": 1.25,
		"echo_color": Color(1.0, 0.94, 0.82),
		"charged_range": 360.0,
		"charged_duration": 1.95,
		"cooldown": 1.6,
		"intro": "Depois do acidente, as cores começaram a ir embora.\nMas o jardim ainda responde.",
		"objective": "Atravesse o jardim e acorde o sino de pedra.",
		"platforms": [
			_platform(250, 585, 500, 90, "terra", 3),
			_platform(760, 535, 340, 70, "terra", 5),
			_platform(1120, 555, 300, 70, "madeira", 8, 0.75),
			_platform(1540, 555, 300, 70, "madeira", 13, 0.75),
			_platform(1900, 480, 320, 70, "pedra", 21, 0.9),
			_platform(2320, 520, 420, 90, "terra", 34),
			_platform(45, 425, 42, 230, "pedra", 11, 0.0),
			_platform(2555, 405, 42, 270, "pedra", 55, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "Ande com A/D. Pule com W."),
			_checkpoint(610, Vector2(655, 500), "Toque ESPAÇO: o eco desenha o caminho."),
			_checkpoint(990, Vector2(1035, 520), "A ponte quebrada faz silêncio no buraco."),
			_checkpoint(1430, Vector2(1485, 520), "Aperte M para ver o mapa da memória."),
			_checkpoint(1770, Vector2(1820, 445), "Perto do sino, emita um eco."),
			_checkpoint(2130, Vector2(2185, 475), "O portão ouviu você."),
		],
		"tutorials": [
			{"x": 330.0, "text": "A/D ou setas: andar   •   W/↑: pular"},
			{"x": 650.0, "text": "ESPAÇO: eco rápido   •   segure e solte: eco forte"},
			{"x": 1450.0, "text": "M ou Tab: mapa da memória"},
		],
		"doors": [
			{"id": "portao_jardim", "position": Vector2(2165, 390), "size": Vector2(54, 170), "material": "pedra"},
		],
		"interactables": [
			{"id": "sino_jardim", "kind": "switch", "position": Vector2(1965, 382), "material": "pedra", "target": "portao_jardim", "min_strength": 0.0, "label": "Sino de pedra"},
			_shard("l1_a", Vector2(760, 425), "A grama ainda tinha cheiro de chuva."),
			_shard("l1_b", Vector2(1540, 462), "Meu irmão ria antes de eu terminar a piada."),
			_shard("l1_c", Vector2(1900, 372), "O sino do jardim sempre soube meu nome."),
		],
		"moving_platforms": [],
		"sequence": [],
	}


static func _level_2() -> Dictionary:
	return {
		"id": 2,
		"title": "A rua fica longe",
		"subtitle": "Fase 2 — reconhecer materiais",
		"lesson": "Pedra, madeira e eco carregado",
		"vision": 0.62,
		"width": 3050.0,
		"start": Vector2(150.0, 540.0),
		"goal": Vector2(2740.0, 460.0),
		"brother_final": false,
		"weather": "poeira",
		"theme": Color(0.82, 0.88, 1.0),
		"sky_top": Color(0.05, 0.10, 0.24),
		"sky_bottom": Color(0.20, 0.20, 0.30),
		"echo_range": 255.0,
		"echo_duration": 1.45,
		"echo_color": Color.WHITE,
		"charged_range": 405.0,
		"charged_duration": 2.15,
		"cooldown": 1.8,
		"intro": "As placas viraram manchas.\nAgora cada material precisa ter uma voz.",
		"objective": "Ouça os materiais e acorde o sino com um eco forte.",
		"platforms": [
			_platform(250, 585, 500, 90, "terra", 41),
			_platform(730, 540, 320, 70, "pedra", 43, 0.55),
			_platform(1080, 500, 300, 70, "madeira", 47, 0.7),
			_platform(1430, 545, 320, 70, "terra", 53),
			_platform(1780, 500, 300, 70, "madeira", 59, 0.7),
			_platform(2130, 545, 320, 70, "pedra", 61, 0.55),
			_platform(2550, 505, 460, 90, "terra", 67),
			_platform(45, 425, 42, 230, "pedra", 71, 0.0),
			_platform(2825, 390, 42, 280, "pedra", 73, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "Pedra devolve um TAC seco."),
			_checkpoint(590, Vector2(635, 505), "Madeira soa oca. Terra soa abafada."),
			_checkpoint(950, Vector2(995, 465), "Segure ESPAÇO para carregar o eco."),
			_checkpoint(1300, Vector2(1350, 510), "O mapa guarda o que o eco tocou."),
			_checkpoint(1980, Vector2(2030, 510), "O sino pesado só acorda com eco forte."),
			_checkpoint(2350, Vector2(2400, 460), "A rua reconheceu seus passos."),
		],
		"tutorials": [
			{"x": 620.0, "text": "Ouça: pedra = TAC   •   madeira = oco   •   terra = baque"},
			{"x": 1980.0, "text": "Segure ESPAÇO até carregar e solte perto do sino"},
		],
		"doors": [
			{"id": "portao_rua", "position": Vector2(2405, 375), "size": Vector2(56, 170), "material": "metal"},
		],
		"interactables": [
			{"id": "sino_rua", "kind": "switch", "position": Vector2(2195, 448), "material": "metal", "target": "portao_rua", "min_strength": 0.45, "label": "Sino pesado"},
			_shard("l2_a", Vector2(730, 438), "Eu contava as pedras da calçada sem olhar."),
			_shard("l2_b", Vector2(1430, 448), "A ponte de madeira cantava baixo."),
			_shard("l2_c", Vector2(2130, 448), "Metal guarda o som por mais tempo."),
		],
		"moving_platforms": [],
		"sequence": [],
	}


static func _level_3() -> Dictionary:
	return {
		"id": 3,
		"title": "O bosque dos sinos",
		"subtitle": "Fase 3 — memória em sequência",
		"lesson": "Sequência sonora e plataforma móvel",
		"vision": 0.38,
		"width": 3350.0,
		"start": Vector2(150.0, 540.0),
		"goal": Vector2(3020.0, 465.0),
		"brother_final": false,
		"weather": "vagalumes",
		"theme": Color(0.72, 0.92, 1.0),
		"sky_top": Color(0.015, 0.07, 0.16),
		"sky_bottom": Color(0.05, 0.16, 0.18),
		"echo_range": 290.0,
		"echo_duration": 1.65,
		"echo_color": Color(0.86, 0.95, 1.0),
		"charged_range": 450.0,
		"charged_duration": 2.35,
		"cooldown": 1.9,
		"intro": "O bosque virou um túnel de sombras.\nOs sinos lembram a ordem por você.",
		"objective": "Repita a sequência: madeira → pedra → metal.",
		"platforms": [
			_platform(250, 585, 500, 90, "terra", 83),
			_platform(700, 540, 320, 70, "folhas", 89),
			_platform(1050, 500, 300, 70, "pedra", 97, 0.6),
			_platform(1400, 545, 320, 70, "madeira", 101, 0.7),
			_platform(1750, 500, 300, 70, "folhas", 103),
			_platform(2820, 500, 560, 70, "pedra", 107, 0.65),
			_platform(45, 425, 42, 230, "pedra", 109, 0.0),
			_platform(3145, 395, 42, 280, "pedra", 113, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "A visão virou um túnel. Escute mais longe."),
			_checkpoint(570, Vector2(620, 505), "Sequência: madeira, pedra, metal."),
			_checkpoint(920, Vector2(970, 465), "Sino de pedra aqui. Guarde a posição no mapa."),
			_checkpoint(1260, Vector2(1320, 510), "Sino de madeira: ele é o primeiro."),
			_checkpoint(1610, Vector2(1670, 465), "Sino de metal: ele é o último."),
			_checkpoint(1900, Vector2(1850, 465), "Acorde a plataforma com eco e suba nela."),
			_checkpoint(2580, Vector2(2640, 465), "O bosque deixou você passar."),
		],
		"tutorials": [
			{"x": 600.0, "text": "Ordem dos sinos: madeira → pedra → metal"},
			{"x": 1850.0, "text": "Eco perto do cristal acorda a plataforma móvel"},
		],
		"doors": [
			{"id": "portao_bosque", "position": Vector2(2685, 380), "size": Vector2(56, 170), "material": "pedra"},
		],
		"interactables": [
			{"id": "sino_pedra_3", "kind": "sequence", "position": Vector2(1080, 402), "material": "pedra", "sequence_index": 1, "label": "Sino de pedra"},
			{"id": "sino_madeira_3", "kind": "sequence", "position": Vector2(1430, 448), "material": "madeira", "sequence_index": 0, "label": "Sino de madeira"},
			{"id": "sino_metal_3", "kind": "sequence", "position": Vector2(1780, 402), "material": "metal", "sequence_index": 2, "label": "Sino de metal"},
			{"id": "cristal_plataforma_3", "kind": "switch", "position": Vector2(1885, 430), "material": "metal", "target": "plataforma_bosque", "min_strength": 0.0, "label": "Cristal da plataforma"},
			_shard("l3_a", Vector2(700, 438), "Os vaga-lumes pareciam letras soltas."),
			_shard("l3_b", Vector2(1400, 448), "Meu irmão assobiava três notas no bosque."),
			_shard("l3_c", Vector2(2820, 398), "A pedra fria guardava o caminho de volta."),
		],
		"moving_platforms": [
			{"id": "plataforma_bosque", "start": Vector2(2075, 500), "end": Vector2(2410, 450), "size": Vector2(220, 42), "material": "madeira", "speed": 72.0},
		],
		"sequence": [0, 1, 2],
		"sequence_door": "portao_bosque",
	}


static func _level_4() -> Dictionary:
	return {
		"id": 4,
		"title": "A água lembra",
		"subtitle": "Fase 4 — ecos falsos",
		"lesson": "Mapa da memória e retorno verdadeiro",
		"vision": 0.16,
		"width": 3450.0,
		"start": Vector2(150.0, 540.0),
		"goal": Vector2(3160.0, 475.0),
		"brother_final": false,
		"weather": "chuva",
		"theme": Color(0.62, 0.82, 1.0),
		"sky_top": Color(0.005, 0.03, 0.09),
		"sky_bottom": Color(0.02, 0.08, 0.13),
		"echo_range": 325.0,
		"echo_duration": 1.85,
		"echo_color": Color(0.78, 0.90, 1.0),
		"charged_range": 490.0,
		"charged_duration": 2.55,
		"cooldown": 2.0,
		"intro": "Quase nada resta nos olhos.\nA água devolve vozes que não são dele.",
		"objective": "Use o mapa e encontre a chamada verdadeira.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 127, 0.5),
			_platform(720, 545, 320, 70, "pedra", 131, 0.5),
			_platform(1080, 500, 300, 70, "madeira", 137, 0.65),
			_platform(1450, 550, 320, 70, "pedra", 139, 0.5),
			_platform(1820, 505, 300, 70, "folhas", 149, 0.8),
			_platform(2180, 550, 320, 70, "pedra", 151, 0.5),
			_platform(2550, 500, 300, 70, "madeira", 157, 0.65),
			_platform(2980, 520, 560, 90, "pedra", 163, 0.55),
			_platform(45, 425, 42, 230, "pedra", 167, 0.0),
			_platform(3295, 405, 42, 270, "pedra", 173, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "Só um centro fraco de visão permanece."),
			_checkpoint(590, Vector2(640, 510), "Abra o mapa: ele só mostra o que você ouviu."),
			_checkpoint(950, Vector2(1000, 465), "Uma voz chama daqui. Grave ou aguda?"),
			_checkpoint(1310, Vector2(1370, 515), "A chamada verdadeira é mais grave."),
			_checkpoint(1680, Vector2(1740, 470), "A chuva apaga a visão, não o eco."),
			_checkpoint(2040, Vector2(2100, 515), "A fita no mapa marca o retorno verdadeiro."),
			_checkpoint(2730, Vector2(2800, 475), "A água parou de mentir."),
		],
		"tutorials": [
			{"x": 620.0, "text": "M: mapa da memória   •   eco desenha o que falta"},
			{"x": 1000.0, "text": "Cuidado: nem toda voz é do seu irmão"},
		],
		"doors": [
			{"id": "portao_agua", "position": Vector2(2825, 390), "size": Vector2(56, 170), "material": "metal"},
		],
		"interactables": [
			{"id": "voz_falsa", "kind": "false_call", "position": Vector2(1115, 405), "material": "folhas", "label": "Voz aguda"},
			{"id": "voz_verdadeira", "kind": "real_call", "position": Vector2(2220, 455), "material": "madeira", "target": "portao_agua", "label": "Chamada verdadeira"},
			_shard("l4_a", Vector2(720, 448), "A chuva fazia a rua inteira sussurrar."),
			_shard("l4_b", Vector2(1820, 408), "Eu aprendi a reconhecer passos pela água."),
			_shard("l4_c", Vector2(2550, 402), "A voz dele sempre chegava mais grave."),
		],
		"moving_platforms": [],
		"sequence": [],
	}


static func _level_5() -> Dictionary:
	return {
		"id": 5,
		"title": "Noite sem olhos",
		"subtitle": "Fase 5 — só o eco",
		"lesson": "Cegueira total e prova final",
		"vision": 0.0,
		"width": 3600.0,
		"start": Vector2(150.0, 540.0),
		"goal": Vector2(3240.0, 465.0),
		"brother_final": true,
		"weather": "poeira",
		"theme": Color.WHITE,
		"sky_top": Color.BLACK,
		"sky_bottom": Color.BLACK,
		"echo_range": 365.0,
		"echo_duration": 2.10,
		"echo_color": Color.WHITE,
		"charged_range": 540.0,
		"charged_duration": 2.85,
		"cooldown": 2.0,
		"intro": "A última luz foi embora.\nTheo respira, escuta e continua.",
		"objective": "Sequência final: metal → pedra → madeira.",
		"platforms": [
			_platform(250, 585, 500, 90, "terra", 179),
			_platform(730, 540, 320, 70, "pedra", 181, 0.55),
			_platform(1090, 500, 300, 70, "pedra", 191, 0.55),
			_platform(1460, 550, 320, 70, "madeira", 193, 0.7),
			_platform(1830, 500, 300, 70, "folhas", 197, 0.85),
			_platform(2850, 500, 620, 70, "terra", 199),
			_platform(45, 425, 42, 230, "pedra", 211, 0.0),
			_platform(3195, 395, 42, 280, "pedra", 223, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "Sem olhos. Só o eco."),
			_checkpoint(590, Vector2(640, 505), "Sequência final: metal, pedra, madeira."),
			_checkpoint(950, Vector2(1000, 465), "Sino de pedra: segundo som."),
			_checkpoint(1310, Vector2(1370, 515), "Sino de madeira: último som."),
			_checkpoint(1680, Vector2(1740, 465), "Sino de metal: primeiro som."),
			_checkpoint(1980, Vector2(1880, 465), "Acorde a plataforma e atravesse a noite."),
			_checkpoint(2580, Vector2(2640, 465), "Ele está perto. Continue ouvindo."),
		],
		"tutorials": [
			{"x": 620.0, "text": "Ordem final: metal → pedra → madeira"},
			{"x": 1880.0, "text": "Eco no cristal acorda a plataforma"},
		],
		"doors": [
			{"id": "portao_noite", "position": Vector2(2725, 380), "size": Vector2(56, 170), "material": "pedra"},
		],
		"interactables": [
			{"id": "sino_pedra_5", "kind": "sequence", "position": Vector2(1120, 402), "material": "pedra", "sequence_index": 1, "label": "Sino de pedra"},
			{"id": "sino_madeira_5", "kind": "sequence", "position": Vector2(1490, 455), "material": "madeira", "sequence_index": 2, "label": "Sino de madeira"},
			{"id": "sino_metal_5", "kind": "sequence", "position": Vector2(1860, 402), "material": "metal", "sequence_index": 0, "label": "Sino de metal"},
			{"id": "cristal_plataforma_5", "kind": "switch", "position": Vector2(1925, 430), "material": "metal", "target": "plataforma_noite", "min_strength": 0.0, "label": "Cristal da plataforma"},
			_shard("l5_a", Vector2(730, 438), "O escuro não era vazio. Era espera."),
			_shard("l5_b", Vector2(1460, 455), "Minha bengala aprendeu o chão antes de mim."),
			_shard("l5_c", Vector2(2850, 398), "Se ele chamar, eu vou reconhecer."),
		],
		"moving_platforms": [
			{"id": "plataforma_noite", "start": Vector2(2135, 505), "end": Vector2(2475, 450), "size": Vector2(220, 42), "material": "madeira", "speed": 78.0},
		],
		"sequence": [0, 1, 2],
		"sequence_door": "portao_noite",
	}
