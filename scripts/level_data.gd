extends RefCounted
## Dados das 10 fases do ECO.
##
## Plataformas usam centro + tamanho, igual ao EchoSurface.
## A campanha foi desenhada para ensinar uma coisa por vez enquanto a
## visão de Theo diminui: 85% → 62% → 38% → 16% → 0%.


static func get_level(level_id: int) -> Dictionary:
	match clampi(level_id, 1, 10):
		1:
			return _level_1()
		2:
			return _level_2()
		3:
			return _level_3()
		4:
			return _level_4()
		5:
			return _level_5()
		6:
			return _level_6()
		7:
			return _level_7()
		8:
			return _level_8()
		9:
			return _level_9()
		_:
			return _level_10()


static func get_all_summaries() -> Array:
	var summaries: Array = []
	for level_id in range(1, 11):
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
		"lesson": "Cegueira total e prova da noite",
		"vision": 0.0,
		"width": 3600.0,
		"start": Vector2(150.0, 540.0),
		"goal": Vector2(3240.0, 465.0),
		"brother_final": false,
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
		"objective": "Sequência da noite: metal → pedra → madeira.",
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
			_checkpoint(590, Vector2(640, 505), "Sequência da noite: metal, pedra, madeira."),
			_checkpoint(950, Vector2(1000, 465), "Sino de pedra: segundo som."),
			_checkpoint(1310, Vector2(1370, 515), "Sino de madeira: último som."),
			_checkpoint(1680, Vector2(1740, 465), "Sino de metal: primeiro som."),
			_checkpoint(1980, Vector2(1880, 465), "Acorde a plataforma e atravesse a noite."),
			_checkpoint(2580, Vector2(2640, 465), "Ele está perto. Continue ouvindo."),
		],
		"tutorials": [
			{"x": 620.0, "text": "Ordem da noite: metal → pedra → madeira"},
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


static func _level_6() -> Dictionary:
	return {
		"id": 6, "title": "Corredor dos quatro sinos", "subtitle": "Fase 6 — memória longa",
		"lesson": "Sequência de quatro sons e dois portões", "vision": 0.0, "width": 3950.0,
		"start": Vector2(150, 540), "goal": Vector2(3650, 465), "brother_final": false,
		"weather": "poeira", "theme": Color(0.72, 0.86, 1.0),
		"sky_top": Color.BLACK, "sky_bottom": Color(0.01, 0.02, 0.05),
		"echo_range": 380.0, "echo_duration": 2.2, "echo_color": Color(0.82, 0.92, 1.0),
		"charged_range": 560.0, "charged_duration": 2.95, "cooldown": 1.9,
		"intro": "Depois da noite, o mundo ficou maior.\nQuatro sinos guardam o corredor.",
		"objective": "Sequência: madeira → metal → folhas → pedra.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 229, 0.5), _platform(730, 545, 300, 70, "madeira", 233, 0.65),
			_platform(1080, 500, 300, 70, "metal", 239, 0.35), _platform(1430, 550, 300, 70, "folhas", 241, 0.8),
			_platform(1780, 500, 300, 70, "pedra", 251, 0.5), _platform(2130, 550, 300, 70, "madeira", 257, 0.65),
			_platform(2480, 500, 300, 70, "metal", 263, 0.35), _platform(3350, 500, 760, 70, "pedra", 269, 0.5),
			_platform(45, 425, 42, 230, "pedra", 271, 0.0), _platform(3565, 395, 42, 280, "pedra", 277, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "Quatro sinos. Guarde cada posição no mapa."),
			_checkpoint(590, Vector2(640, 505), "Madeira é o primeiro som."),
			_checkpoint(950, Vector2(1000, 465), "Metal é o segundo."),
			_checkpoint(1300, Vector2(1350, 515), "Folhas é o terceiro."),
			_checkpoint(1650, Vector2(1700, 465), "Pedra fecha a sequência."),
			_checkpoint(2350, Vector2(2400, 465), "Depois dos sinos, acorde a plataforma."),
			_checkpoint(3020, Vector2(3080, 465), "Um sino pesado guarda a saída."),
		],
		"tutorials": [{"x": 620.0, "text": "Ordem: madeira → metal → folhas → pedra"}, {"x": 2400.0, "text": "Eco no cristal acorda a plataforma"}],
		"doors": [
			{"id": "portao_corredor", "position": Vector2(2625, 380), "size": Vector2(56, 170), "material": "pedra"},
			{"id": "portao_corredor_2", "position": Vector2(3425, 380), "size": Vector2(56, 170), "material": "metal"},
		],
		"interactables": [
			{"id": "sino_madeira_6", "kind": "sequence", "position": Vector2(760, 448), "material": "madeira", "sequence_index": 0, "label": "Sino de madeira"},
			{"id": "sino_metal_6", "kind": "sequence", "position": Vector2(1110, 402), "material": "metal", "sequence_index": 1, "label": "Sino de metal"},
			{"id": "sino_folhas_6", "kind": "sequence", "position": Vector2(1460, 452), "material": "folhas", "sequence_index": 2, "label": "Sino de folhas"},
			{"id": "sino_pedra_6", "kind": "sequence", "position": Vector2(1810, 402), "material": "pedra", "sequence_index": 3, "label": "Sino de pedra"},
			{"id": "cristal_6", "kind": "switch", "position": Vector2(2480, 430), "material": "metal", "target": "plataforma_corredor", "min_strength": 0.0, "label": "Cristal da plataforma"},
			{"id": "sino_pesado_6", "kind": "switch", "position": Vector2(3180, 430), "material": "metal", "target": "portao_corredor_2", "min_strength": 0.5, "label": "Sino pesado"},
			_shard("l6_a", Vector2(730, 438), "Quatro sons cabiam na minha cabeça."),
			_shard("l6_b", Vector2(1780, 398), "O corredor cheirava a chuva antiga."),
			_shard("l6_c", Vector2(3350, 398), "Cada portão tinha uma respiração."),
		],
		"moving_platforms": [{"id": "plataforma_corredor", "start": Vector2(2780, 505), "end": Vector2(3030, 455), "size": Vector2(210, 42), "material": "madeira", "speed": 82.0}],
		"temporary_platforms": [], "wind_zones": [],
		"sequence": [0, 1, 2, 3], "sequence_door": "portao_corredor",
	}


static func _level_7() -> Dictionary:
	return {
		"id": 7, "title": "Plataformas que respiram", "subtitle": "Fase 7 — eco temporário",
		"lesson": "Plataformas sólidas só enquanto o eco vive", "vision": 0.0, "width": 4100.0,
		"start": Vector2(150, 540), "goal": Vector2(3800, 465), "brother_final": false,
		"weather": "vagalumes", "theme": Color(0.62, 1.0, 0.86),
		"sky_top": Color.BLACK, "sky_bottom": Color(0.0, 0.04, 0.035),
		"echo_range": 395.0, "echo_duration": 2.3, "echo_color": Color(0.72, 1.0, 0.90),
		"charged_range": 580.0, "charged_duration": 3.05, "cooldown": 1.9,
		"intro": "Algumas pedras só existem enquanto são ouvidas.\nEmita eco e atravesse antes do silêncio.",
		"objective": "Acorde as plataformas de eco e toque pedra → madeira → metal.",
		"platforms": [
			_platform(250, 585, 500, 90, "terra", 281), _platform(760, 545, 300, 70, "pedra", 283, 0.5),
			_platform(1500, 500, 340, 70, "madeira", 293, 0.65), _platform(2050, 550, 320, 70, "folhas", 307, 0.8),
			_platform(2780, 500, 340, 70, "metal", 311, 0.35), _platform(3500, 500, 800, 70, "pedra", 313, 0.5),
			_platform(45, 425, 42, 230, "pedra", 317, 0.0), _platform(3715, 395, 42, 280, "pedra", 331, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "O eco pode sustentar uma plataforma por pouco tempo."),
			_checkpoint(620, Vector2(670, 510), "Emita eco perto da plataforma cristalina."),
			_checkpoint(1320, Vector2(1380, 465), "Ela pisca antes de sumir."),
			_checkpoint(1900, Vector2(1960, 515), "Sequência: pedra, madeira, metal."),
			_checkpoint(2600, Vector2(2660, 465), "Duas plataformas temporárias seguidas."),
			_checkpoint(3180, Vector2(3240, 465), "O portão ouviu os três sinos."),
		],
		"tutorials": [{"x": 650.0, "text": "Eco acorda plataforma temporária"}, {"x": 1960.0, "text": "Ordem: pedra → madeira → metal"}],
		"doors": [{"id": "portao_respira", "position": Vector2(3385, 380), "size": Vector2(56, 170), "material": "metal"}],
		"interactables": [
			{"id": "sino_pedra_7", "kind": "sequence", "position": Vector2(820, 448), "material": "pedra", "sequence_index": 0, "label": "Sino de pedra"},
			{"id": "sino_madeira_7", "kind": "sequence", "position": Vector2(1560, 402), "material": "madeira", "sequence_index": 1, "label": "Sino de madeira"},
			{"id": "sino_metal_7", "kind": "sequence", "position": Vector2(2820, 402), "material": "metal", "sequence_index": 2, "label": "Sino de metal"},
			_shard("l7_a", Vector2(760, 438), "A pedra sumia se eu parasse de escutar."),
			_shard("l7_b", Vector2(2050, 448), "Meu irmão dizia: confia e pula."),
			_shard("l7_c", Vector2(3500, 398), "O silêncio também tinha peso."),
		],
		"moving_platforms": [],
		"temporary_platforms": [
			{"id": "temp_7_a", "position": Vector2(1130, 525), "size": Vector2(210, 34), "material": "metal", "active_time": 3.4},
			{"id": "temp_7_b", "position": Vector2(2400, 525), "size": Vector2(200, 34), "material": "metal", "active_time": 3.1},
			{"id": "temp_7_c", "position": Vector2(3150, 525), "size": Vector2(200, 34), "material": "metal", "active_time": 3.0},
		],
		"wind_zones": [], "sequence": [0, 1, 2], "sequence_door": "portao_respira",
	}


static func _level_8() -> Dictionary:
	return {
		"id": 8, "title": "Vento contra", "subtitle": "Fase 8 — ar que empurra",
		"lesson": "Vento, voz falsa e plataforma temporária", "vision": 0.0, "width": 4250.0,
		"start": Vector2(150, 540), "goal": Vector2(3950, 465), "brother_final": false,
		"weather": "folhas", "theme": Color(0.86, 0.92, 1.0),
		"sky_top": Color.BLACK, "sky_bottom": Color(0.02, 0.03, 0.07),
		"echo_range": 410.0, "echo_duration": 2.4, "echo_color": Color(0.88, 0.94, 1.0),
		"charged_range": 605.0, "charged_duration": 3.15, "cooldown": 1.9,
		"intro": "O vento tenta apagar o caminho.\nO cachecol mostra para onde o ar empurra.",
		"objective": "Atravesse o vento e encontre a chamada verdadeira.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 337, 0.5), _platform(780, 540, 320, 70, "madeira", 347, 0.65),
			_platform(1200, 500, 320, 70, "folhas", 349, 0.8), _platform(1900, 550, 340, 70, "pedra", 353, 0.5),
			_platform(2320, 500, 320, 70, "metal", 359, 0.35), _platform(3050, 500, 340, 70, "madeira", 367, 0.65),
			_platform(3650, 500, 800, 70, "pedra", 373, 0.5),
			_platform(45, 425, 42, 230, "pedra", 379, 0.0), _platform(3865, 395, 42, 280, "pedra", 383, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "Escute o vento antes de pular."),
			_checkpoint(650, Vector2(700, 505), "Vento contra: corra e pule com decisão."),
			_checkpoint(1080, Vector2(1140, 465), "Uma voz aguda tenta te desviar."),
			_checkpoint(1760, Vector2(1820, 515), "A plataforma temporária precisa de eco."),
			_checkpoint(2200, Vector2(2260, 465), "A chamada verdadeira é grave."),
			_checkpoint(2900, Vector2(2960, 465), "Agora o vento ajuda. Não acelere demais."),
			_checkpoint(3350, Vector2(3410, 465), "O ar finalmente descansou."),
		],
		"tutorials": [{"x": 700.0, "text": "Riscos no ar mostram a direção do vento"}, {"x": 2260.0, "text": "Voz verdadeira: grave e marcada no mapa"}],
		"doors": [{"id": "portao_vento", "position": Vector2(3535, 380), "size": Vector2(56, 170), "material": "metal"}],
		"interactables": [
			{"id": "voz_falsa_8", "kind": "false_call", "position": Vector2(1240, 402), "material": "folhas", "label": "Voz aguda"},
			{"id": "voz_verdadeira_8", "kind": "real_call", "position": Vector2(2380, 402), "material": "madeira", "target": "portao_vento", "label": "Chamada verdadeira"},
			{"id": "cristal_8", "kind": "switch", "position": Vector2(3050, 430), "material": "metal", "target": "plataforma_vento", "min_strength": 0.0, "label": "Cristal da plataforma"},
			_shard("l8_a", Vector2(780, 438), "O vento roubava meu cachecol."),
			_shard("l8_b", Vector2(1900, 448), "Aprendi a andar inclinado contra o ar."),
			_shard("l8_c", Vector2(3650, 398), "A voz dele atravessava o vento."),
		],
		"moving_platforms": [{"id": "plataforma_vento", "start": Vector2(2700, 505), "end": Vector2(2920, 455), "size": Vector2(205, 42), "material": "madeira", "speed": 88.0}],
		"temporary_platforms": [{"id": "temp_8", "position": Vector2(1600, 525), "size": Vector2(220, 34), "material": "metal", "active_time": 3.2}],
		"wind_zones": [
			{"position": Vector2(1000, 430), "size": Vector2(760, 360), "force": Vector2(-118, 0)},
			{"position": Vector2(3150, 430), "size": Vector2(620, 360), "force": Vector2(96, 0)},
		],
		"sequence": [],
	}


static func _level_9() -> Dictionary:
	return {
		"id": 9, "title": "Torre do mapa", "subtitle": "Fase 9 — subida no escuro",
		"lesson": "Rota vertical, quatro sinos e duas plataformas móveis", "vision": 0.0, "width": 4400.0,
		"start": Vector2(150, 560), "goal": Vector2(4100, 360), "brother_final": false,
		"weather": "poeira", "theme": Color(0.92, 0.82, 1.0),
		"sky_top": Color.BLACK, "sky_bottom": Color(0.04, 0.01, 0.07),
		"echo_range": 425.0, "echo_duration": 2.5, "echo_color": Color(0.94, 0.86, 1.0),
		"charged_range": 630.0, "charged_duration": 3.25, "cooldown": 1.9,
		"intro": "A torre não aparece. Ela se desenha no mapa,\num eco de cada vez.",
		"objective": "Suba e toque metal → folhas → madeira → pedra.",
		"platforms": [
			_platform(250, 605, 500, 90, "pedra", 389, 0.5), _platform(740, 560, 300, 70, "madeira", 397, 0.65),
			_platform(1100, 505, 300, 70, "metal", 401, 0.35), _platform(1460, 450, 300, 70, "folhas", 409, 0.8),
			_platform(1820, 505, 300, 70, "madeira", 419, 0.65), _platform(2180, 450, 300, 70, "pedra", 421, 0.5),
			_platform(2900, 450, 340, 70, "metal", 431, 0.35), _platform(3650, 420, 900, 70, "pedra", 433, 0.5),
			_platform(45, 445, 42, 230, "pedra", 439, 0.0), _platform(4015, 300, 42, 280, "pedra", 443, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 560), "A torre sobe. O mapa guarda a altura."),
			_checkpoint(610, Vector2(660, 525), "Metal é o primeiro sino."),
			_checkpoint(970, Vector2(1030, 470), "Folhas é o segundo."),
			_checkpoint(1330, Vector2(1390, 415), "Madeira é o terceiro."),
			_checkpoint(2050, Vector2(2110, 415), "Pedra fecha a subida."),
			_checkpoint(2380, Vector2(2440, 415), "Duas plataformas móveis e um eco temporário."),
			_checkpoint(3300, Vector2(3360, 385), "O topo está perto."),
		],
		"tutorials": [{"x": 660.0, "text": "Ordem: metal → folhas → madeira → pedra"}, {"x": 2440.0, "text": "Use o mapa para lembrar a altura"}],
		"doors": [{"id": "portao_torre", "position": Vector2(3535, 305), "size": Vector2(56, 170), "material": "pedra"}],
		"interactables": [
			{"id": "sino_metal_9", "kind": "sequence", "position": Vector2(760, 462), "material": "metal", "sequence_index": 0, "label": "Sino de metal"},
			{"id": "sino_folhas_9", "kind": "sequence", "position": Vector2(1480, 352), "material": "folhas", "sequence_index": 1, "label": "Sino de folhas"},
			{"id": "sino_madeira_9", "kind": "sequence", "position": Vector2(1840, 407), "material": "madeira", "sequence_index": 2, "label": "Sino de madeira"},
			{"id": "sino_pedra_9", "kind": "sequence", "position": Vector2(2200, 352), "material": "pedra", "sequence_index": 3, "label": "Sino de pedra"},
			{"id": "cristal_9", "kind": "switch", "position": Vector2(2380, 380), "material": "metal", "target": "plataforma_torre_a", "min_strength": 0.0, "label": "Cristal da torre"},
			{"id": "cristal_9_b", "kind": "switch", "position": Vector2(2980, 380), "material": "metal", "target": "plataforma_torre_b", "min_strength": 0.0, "label": "Cristal do topo"},
			_shard("l9_a", Vector2(740, 458), "Subir sem ver era confiar no mapa."),
			_shard("l9_b", Vector2(1820, 403), "Cada andar tinha um cheiro."),
			_shard("l9_c", Vector2(3650, 318), "Do topo, o mundo parecia menor."),
		],
		"moving_platforms": [
			{"id": "plataforma_torre_a", "start": Vector2(2520, 475), "end": Vector2(2720, 430), "size": Vector2(200, 42), "material": "madeira", "speed": 84.0},
			{"id": "plataforma_torre_b", "start": Vector2(3180, 455), "end": Vector2(3380, 420), "size": Vector2(200, 42), "material": "metal", "speed": 90.0},
		],
		"temporary_platforms": [{"id": "temp_9", "position": Vector2(2820, 500), "size": Vector2(190, 34), "material": "metal", "active_time": 3.0}],
		"wind_zones": [], "sequence": [0, 1, 2, 3], "sequence_door": "portao_torre",
	}


static func _level_10() -> Dictionary:
	return {
		"id": 10, "title": "Catedral do Eco", "subtitle": "Fase 10 — o irmão chama",
		"lesson": "Prova completa: sinos, vento, eco temporário e voz verdadeira", "vision": 0.0, "width": 4700.0,
		"start": Vector2(150, 540), "goal": Vector2(4400, 450), "brother_final": true,
		"weather": "vagalumes", "theme": Color(1.0, 0.92, 0.72),
		"sky_top": Color.BLACK, "sky_bottom": Color(0.05, 0.035, 0.01),
		"echo_range": 445.0, "echo_duration": 2.6, "echo_color": Color(1.0, 0.94, 0.78),
		"charged_range": 655.0, "charged_duration": 3.4, "cooldown": 1.9,
		"intro": "Tudo que Theo aprendeu cabe neste lugar.\nNo fim, uma voz conhecida chama.",
		"objective": "Pedra → metal → madeira → folhas. Depois siga a voz verdadeira.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 449, 0.5), _platform(760, 540, 300, 70, "pedra", 457, 0.5),
			_platform(1120, 495, 300, 70, "metal", 461, 0.35), _platform(1480, 545, 300, 70, "madeira", 463, 0.65),
			_platform(1840, 495, 300, 70, "folhas", 467, 0.8), _platform(2550, 500, 340, 70, "pedra", 479, 0.5),
			_platform(3250, 500, 340, 70, "metal", 487, 0.35), _platform(4050, 485, 900, 70, "terra", 491),
			_platform(45, 425, 42, 230, "pedra", 499, 0.0), _platform(4365, 380, 42, 280, "pedra", 503, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "A catedral escuta de volta."),
			_checkpoint(630, Vector2(680, 505), "Pedra abre a última sequência."),
			_checkpoint(990, Vector2(1050, 460), "Metal é o segundo som."),
			_checkpoint(1350, Vector2(1410, 510), "Madeira é o terceiro."),
			_checkpoint(1710, Vector2(1770, 460), "Folhas fecha os sinos."),
			_checkpoint(2050, Vector2(2110, 465), "Plataformas temporárias e vento."),
			_checkpoint(2850, Vector2(2910, 465), "Não siga a voz aguda."),
			_checkpoint(3550, Vector2(3610, 450), "A voz verdadeira está perto."),
		],
		"tutorials": [{"x": 680.0, "text": "Ordem: pedra → metal → madeira → folhas"}, {"x": 2910.0, "text": "Voz aguda é armadilha; voz grave é caminho"}],
		"doors": [
			{"id": "portao_catedral", "position": Vector2(2385, 380), "size": Vector2(56, 170), "material": "pedra"},
			{"id": "portao_catedral_2", "position": Vector2(3935, 365), "size": Vector2(56, 170), "material": "metal"},
		],
		"interactables": [
			{"id": "sino_pedra_10", "kind": "sequence", "position": Vector2(790, 442), "material": "pedra", "sequence_index": 0, "label": "Sino de pedra"},
			{"id": "sino_metal_10", "kind": "sequence", "position": Vector2(1150, 397), "material": "metal", "sequence_index": 1, "label": "Sino de metal"},
			{"id": "sino_madeira_10", "kind": "sequence", "position": Vector2(1510, 447), "material": "madeira", "sequence_index": 2, "label": "Sino de madeira"},
			{"id": "sino_folhas_10", "kind": "sequence", "position": Vector2(1870, 397), "material": "folhas", "sequence_index": 3, "label": "Sino de folhas"},
			{"id": "voz_falsa_10", "kind": "false_call", "position": Vector2(2580, 402), "material": "folhas", "label": "Voz aguda"},
			{"id": "voz_verdadeira_10", "kind": "real_call", "position": Vector2(3300, 402), "material": "madeira", "target": "portao_catedral_2", "label": "Chamada verdadeira"},
			{"id": "cristal_10", "kind": "switch", "position": Vector2(3650, 430), "material": "metal", "target": "plataforma_catedral", "min_strength": 0.0, "label": "Cristal final"},
			_shard("l10_a", Vector2(760, 438), "A catedral guardava todos os sons."),
			_shard("l10_b", Vector2(2550, 398), "Eu já não tinha medo do escuro."),
			_shard("l10_c", Vector2(4050, 383), "Theo. Eu reconheci antes de ouvir."),
		],
		"moving_platforms": [{"id": "plataforma_catedral", "start": Vector2(3720, 505), "end": Vector2(3890, 460), "size": Vector2(200, 42), "material": "metal", "speed": 92.0}],
		"temporary_platforms": [
			{"id": "temp_10_a", "position": Vector2(2180, 525), "size": Vector2(200, 34), "material": "metal", "active_time": 3.1},
			{"id": "temp_10_b", "position": Vector2(2920, 525), "size": Vector2(200, 34), "material": "metal", "active_time": 3.0},
			{"id": "temp_10_c", "position": Vector2(3500, 525), "size": Vector2(190, 34), "material": "metal", "active_time": 2.9},
		],
		"wind_zones": [
			{"position": Vector2(2250, 430), "size": Vector2(700, 360), "force": Vector2(-92, 0)},
			{"position": Vector2(3550, 430), "size": Vector2(560, 360), "force": Vector2(78, 0)},
		],
		"sequence": [0, 1, 2, 3], "sequence_door": "portao_catedral",
	}
