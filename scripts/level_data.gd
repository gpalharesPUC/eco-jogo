extends RefCounted
## Dados das 21 fases do ECO.
##
## Plataformas usam centro + tamanho, igual ao EchoSurface.
## A campanha foi desenhada para ensinar uma coisa por vez enquanto a
## visão de Theo diminui: 85% → 62% → 38% → 16% → 0%.


static func get_level(level_id: int) -> Dictionary:
	match clampi(level_id, 1, 21):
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
		10:
			return _level_10()
		11:
			return _level_11()
		12:
			return _level_12()
		13:
			return _level_13()
		14:
			return _level_14()
		15:
			return _level_15()
		16:
			return _level_16()
		17:
			return _level_17()
		18:
			return _level_18()
		19:
			return _level_19()
		20:
			return _level_20()
		_:
			return _level_21()


static func get_all_summaries() -> Array:
	var summaries: Array = []
	for level_id in range(1, 22):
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
		"echo_range": 320.0,
		"echo_duration": 1.80,
		"echo_color": Color(1.0, 0.94, 0.82),
		"charged_range": 520.0,
		"charged_duration": 2.50,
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
		"echo_range": 370.0,
		"echo_duration": 2.00,
		"echo_color": Color.WHITE,
		"charged_range": 585.0,
		"charged_duration": 2.70,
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
		"echo_range": 420.0,
		"echo_duration": 2.20,
		"echo_color": Color(0.86, 0.95, 1.0),
		"charged_range": 650.0,
		"charged_duration": 2.90,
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
		"echo_range": 470.0,
		"echo_duration": 2.40,
		"echo_color": Color(0.78, 0.90, 1.0),
		"charged_range": 710.0,
		"charged_duration": 3.10,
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
		"echo_range": 530.0,
		"echo_duration": 2.65,
		"echo_color": Color.WHITE,
		"charged_range": 785.0,
		"charged_duration": 3.40,
		"cooldown": 2.0,
		"intro": "A última luz foi embora.\nTheo respira, escuta e continua.",
		"objective": "Sequência da noite: metal → pedra → madeira.",
		"platforms": [
			_platform(250, 585, 500, 90, "terra", 179),
			_platform(730, 540, 320, 70, "pedra", 181, 0.55),
			_platform(1090, 500, 300, 70, "pedra", 191, 0.55),
			_platform(1460, 550, 320, 70, "madeira", 193, 0.7),
			_platform(1830, 500, 300, 70, "folhas", 197, 0.85),
			_platform(2950, 500, 820, 70, "terra", 199),
			_platform(45, 425, 42, 230, "pedra", 211, 0.0),
			_platform(3555, 395, 42, 280, "pedra", 223, 0.0),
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
		"echo_range": 550.0, "echo_duration": 2.75, "echo_color": Color(0.82, 0.92, 1.0),
		"charged_range": 810.0, "charged_duration": 3.50, "cooldown": 1.9,
		"intro": "Depois da noite, o mundo ficou maior.\nQuatro sinos guardam o corredor.",
		"objective": "Sequência: madeira → metal → folhas → pedra.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 229, 0.5), _platform(730, 545, 300, 70, "madeira", 233, 0.65),
			_platform(1080, 500, 300, 70, "metal", 239, 0.35), _platform(1430, 550, 300, 70, "folhas", 241, 0.8),
			_platform(1780, 500, 300, 70, "pedra", 251, 0.5), _platform(2130, 550, 300, 70, "madeira", 257, 0.65),
			_platform(2480, 500, 300, 70, "metal", 263, 0.35), _platform(3350, 500, 760, 70, "pedra", 269, 0.5),
			_platform(45, 425, 42, 230, "pedra", 271, 0.0), _platform(3905, 395, 42, 280, "pedra", 277, 0.0),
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
		"echo_range": 575.0, "echo_duration": 2.85, "echo_color": Color(0.72, 1.0, 0.90),
		"charged_range": 840.0, "charged_duration": 3.60, "cooldown": 1.9,
		"intro": "Algumas pedras só existem enquanto são ouvidas.\nEmita eco e atravesse antes do silêncio.",
		"objective": "Acorde as plataformas de eco e toque pedra → madeira → metal.",
		"platforms": [
			_platform(250, 585, 500, 90, "terra", 281), _platform(760, 545, 300, 70, "pedra", 283, 0.5),
			_platform(1500, 500, 340, 70, "madeira", 293, 0.65), _platform(2050, 550, 320, 70, "folhas", 307, 0.8),
			_platform(2780, 500, 340, 70, "metal", 311, 0.35), _platform(3500, 500, 800, 70, "pedra", 313, 0.5),
			_platform(45, 425, 42, 230, "pedra", 317, 0.0), _platform(4055, 395, 42, 280, "pedra", 331, 0.0),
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
			{"id": "temp_7_a", "position": Vector2(1130, 525), "size": Vector2(210, 34), "material": "metal", "active_time": 4.2},
			{"id": "temp_7_d", "position": Vector2(1780, 525), "size": Vector2(200, 34), "material": "metal", "active_time": 4.2},
			{"id": "temp_7_b", "position": Vector2(2400, 525), "size": Vector2(200, 34), "material": "metal", "active_time": 4.0},
			{"id": "temp_7_c", "position": Vector2(3150, 525), "size": Vector2(200, 34), "material": "metal", "active_time": 4.0},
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
		"echo_range": 595.0, "echo_duration": 2.95, "echo_color": Color(0.88, 0.94, 1.0),
		"charged_range": 875.0, "charged_duration": 3.70, "cooldown": 1.9,
		"intro": "O vento tenta apagar o caminho.\nO cachecol mostra para onde o ar empurra.",
		"objective": "Atravesse o vento e encontre a chamada verdadeira.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 337, 0.5), _platform(780, 540, 320, 70, "madeira", 347, 0.65),
			_platform(1200, 500, 320, 70, "folhas", 349, 0.8), _platform(1900, 550, 340, 70, "pedra", 353, 0.5),
			_platform(2320, 500, 320, 70, "metal", 359, 0.35), _platform(3050, 500, 340, 70, "madeira", 367, 0.65),
			_platform(3650, 500, 800, 70, "pedra", 373, 0.5),
			_platform(45, 425, 42, 230, "pedra", 379, 0.0), _platform(4205, 395, 42, 280, "pedra", 383, 0.0),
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
		"echo_range": 615.0, "echo_duration": 3.05, "echo_color": Color(0.94, 0.86, 1.0),
		"charged_range": 915.0, "charged_duration": 3.80, "cooldown": 1.9,
		"intro": "A torre não aparece. Ela se desenha no mapa,\num eco de cada vez.",
		"objective": "Suba e toque metal → folhas → madeira → pedra.",
		"platforms": [
			_platform(250, 605, 500, 90, "pedra", 389, 0.5), _platform(740, 560, 300, 70, "madeira", 397, 0.65),
			_platform(1100, 505, 300, 70, "metal", 401, 0.35), _platform(1460, 450, 300, 70, "folhas", 409, 0.8),
			_platform(1820, 505, 300, 70, "madeira", 419, 0.65), _platform(2180, 450, 300, 70, "pedra", 421, 0.5),
			_platform(2900, 450, 340, 70, "metal", 431, 0.35), _platform(3650, 420, 900, 70, "pedra", 433, 0.5),
			_platform(45, 445, 42, 230, "pedra", 439, 0.0), _platform(4355, 300, 42, 280, "pedra", 443, 0.0),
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
		"lesson": "Prova completa e pista do Guardião", "vision": 0.0, "width": 4700.0,
		"start": Vector2(150, 540), "goal": Vector2(4400, 450), "brother_final": false,
		"weather": "vagalumes", "theme": Color(1.0, 0.92, 0.72),
		"sky_top": Color.BLACK, "sky_bottom": Color(0.05, 0.035, 0.01),
		"echo_range": 645.0, "echo_duration": 3.15, "echo_color": Color(1.0, 0.94, 0.78),
		"charged_range": 950.0, "charged_duration": 3.95, "cooldown": 1.9,
		"intro": "Tudo que Theo aprendeu cabe neste lugar.\nA voz chama, mas algo guarda o caminho.",
		"objective": "Pedra → metal → madeira → folhas. Depois siga a voz verdadeira.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 449, 0.5), _platform(760, 540, 300, 70, "pedra", 457, 0.5),
			_platform(1120, 495, 300, 70, "metal", 461, 0.35), _platform(1480, 545, 300, 70, "madeira", 463, 0.65),
			_platform(1840, 495, 300, 70, "folhas", 467, 0.8), _platform(2550, 500, 340, 70, "pedra", 479, 0.5),
			_platform(3250, 500, 340, 70, "metal", 487, 0.35), _platform(4050, 485, 900, 70, "terra", 491),
			_platform(45, 425, 42, 230, "pedra", 499, 0.0), _platform(4655, 380, 42, 280, "pedra", 503, 0.0),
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

static func _advanced_level(data: Dictionary) -> Dictionary:
	var level := {
		"vision": 0.0,
		"start": Vector2(150.0, 540.0),
		"brother_final": false,
		"sky_top": Color.BLACK,
		"sky_bottom": Color(0.01, 0.02, 0.05),
		"echo_range": 665.0,
		"echo_duration": 3.25,
		"echo_color": Color(0.94, 0.96, 1.0),
		"charged_range": 985.0,
		"charged_duration": 4.05,
		"cooldown": 1.85,
		"moving_platforms": [],
		"temporary_platforms": [],
		"wind_zones": [],
		"enemies": [],
		"silence_zones": [],
		"sequence": [],
	}
	for key in data.keys():
		level[key] = data[key]
	if not level.has("goal"):
		level["goal"] = Vector2(float(level["width"]) - 360.0, 465.0)
	return level


static func _level_11() -> Dictionary:
	return _advanced_level({
		"id": 11, "title": "Escadaria de volta", "subtitle": "Fase 11 — frente, sobe, volta",
		"lesson": "Rota em zigue-zague e primeira Sombra", "width": 4300.0,
		"weather": "poeira", "theme": Color(0.78, 0.88, 1.0),
		"intro": "O caminho não anda só para frente.\nÀs vezes é preciso subir, voltar e ouvir de novo.",
		"objective": "Sequência: metal → madeira → pedra → folhas.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 601, 0.5),
			_platform(740, 540, 300, 70, "madeira", 607, 0.65),
			_platform(1100, 485, 300, 70, "metal", 613, 0.35),
			_platform(1460, 430, 300, 70, "folhas", 617, 0.8),
			_platform(1820, 485, 300, 70, "pedra", 619, 0.5),
			_platform(2180, 540, 300, 70, "madeira", 631, 0.65),
			_platform(2540, 485, 300, 70, "metal", 641, 0.35),
			_platform(2900, 430, 300, 70, "folhas", 643, 0.8),
			_platform(3260, 485, 300, 70, "pedra", 647, 0.5),
			_platform(3850, 500, 760, 70, "terra", 653, 0.6),
			_platform(45, 425, 42, 230, "pedra", 901, 0.0),
			_platform(4215, 395, 42, 280, "pedra", 907, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "Frente, sobe, volta: o mapa guarda a rota."),
			_checkpoint(620, Vector2(670, 505), "Metal primeiro, lá em cima."),
			_checkpoint(1700, Vector2(1760, 450), "Pedra é o terceiro som."),
			_checkpoint(2800, Vector2(2860, 395), "Folhas fecha a escadaria."),
			_checkpoint(3500, Vector2(3560, 465), "A Sombra patrulha. Eco forte atordoa."),
		],
		"tutorials": [{"x": 650.0, "text": "Ordem: metal → madeira → pedra → folhas"}, {"x": 3500.0, "text": "Sombra: eco carregado atordoa"}],
		"doors": [{"id": "portao_escadaria", "position": Vector2(3685, 380), "size": Vector2(56, 170), "material": "pedra"}],
		"interactables": [
			{"id": "sino_metal_11", "kind": "sequence", "position": Vector2(1130, 387), "material": "metal", "sequence_index": 0, "label": "Sino de metal"},
			{"id": "sino_madeira_11", "kind": "sequence", "position": Vector2(2210, 442), "material": "madeira", "sequence_index": 1, "label": "Sino de madeira"},
			{"id": "sino_pedra_11", "kind": "sequence", "position": Vector2(1850, 387), "material": "pedra", "sequence_index": 2, "label": "Sino de pedra"},
			{"id": "sino_folhas_11", "kind": "sequence", "position": Vector2(2930, 332), "material": "folhas", "sequence_index": 3, "label": "Sino de folhas"},
			_shard("l11_a", Vector2(740, 438), "Subir também era voltar."),
			_shard("l11_b", Vector2(2180, 438), "A escada rangia em quatro notas."),
			_shard("l11_c", Vector2(3850, 398), "Uma sombra aprendia meu nome."),
		],
		"moving_platforms": [],
		"temporary_platforms": [],
		"wind_zones": [],
		"enemies": [{"from": Vector2(3720, 465), "to": Vector2(3980, 465), "speed": 72.0}],
		"silence_zones": [],
		"sequence": [0, 1, 2, 3], "sequence_door": "portao_escadaria",
	})


static func _level_12() -> Dictionary:
	return _advanced_level({
		"id": 12, "title": "Rio invertido", "subtitle": "Fase 12 — contra a corrente",
		"lesson": "Vento, eco temporário e retorno", "width": 4500.0,
		"weather": "chuva", "theme": Color(0.62, 0.86, 1.0),
		"intro": "O rio corre para trás.\nTheo precisa atravessar, voltar por cima e atravessar de novo.",
		"objective": "Madeira → folhas → metal → pedra. Cuidado com o vento.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 659, 0.5),
			_platform(760, 540, 300, 70, "madeira", 661, 0.65),
			_platform(1500, 500, 320, 70, "folhas", 673, 0.8),
			_platform(1900, 450, 300, 70, "metal", 677, 0.35),
			_platform(2260, 500, 300, 70, "pedra", 683, 0.5),
			_platform(3000, 500, 320, 70, "madeira", 691, 0.65),
			_platform(3400, 450, 300, 70, "folhas", 701, 0.8),
			_platform(4050, 500, 760, 70, "pedra", 709, 0.5),
			_platform(45, 425, 42, 230, "pedra", 901, 0.0),
			_platform(4415, 395, 42, 280, "pedra", 907, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "O vento empurra contra a corrente."),
			_checkpoint(640, Vector2(690, 505), "Madeira primeiro."),
			_checkpoint(1380, Vector2(1440, 465), "Folhas depois da plataforma temporária."),
			_checkpoint(2140, Vector2(2200, 465), "Pedra fecha, mas fica atrás do metal."),
			_checkpoint(3250, Vector2(3310, 415), "Volte por cima e siga para a saída."),
		],
		"tutorials": [{"x": 680.0, "text": "Ordem: madeira → folhas → metal → pedra"}],
		"doors": [{"id": "portao_rio", "position": Vector2(3885, 380), "size": Vector2(56, 170), "material": "metal"}],
		"interactables": [
			{"id": "sino_madeira_12", "kind": "sequence", "position": Vector2(790, 442), "material": "madeira", "sequence_index": 0, "label": "Sino de madeira"},
			{"id": "sino_folhas_12", "kind": "sequence", "position": Vector2(1530, 402), "material": "folhas", "sequence_index": 1, "label": "Sino de folhas"},
			{"id": "sino_metal_12", "kind": "sequence", "position": Vector2(1930, 352), "material": "metal", "sequence_index": 2, "label": "Sino de metal"},
			{"id": "sino_pedra_12", "kind": "sequence", "position": Vector2(2290, 402), "material": "pedra", "sequence_index": 3, "label": "Sino de pedra"},
			{"id": "cristal_12", "kind": "switch", "position": Vector2(3400, 380), "material": "metal", "target": "plataforma_rio", "min_strength": 0.0, "label": "Cristal do rio"},
			_shard("l12_a", Vector2(760, 438), "O rio devolvia meus passos."),
			_shard("l12_b", Vector2(2260, 398), "Contra o vento, devagar também anda."),
			_shard("l12_c", Vector2(4050, 398), "A corrente cansou antes de mim."),
		],
		"moving_platforms": [{"id": "plataforma_rio", "start": Vector2(2620, 505), "end": Vector2(2860, 460), "size": Vector2(205, 42), "material": "madeira", "speed": 88.0}],
		"temporary_platforms": [{"id": "temp_12", "position": Vector2(1130, 525), "size": Vector2(220, 34), "material": "metal", "active_time": 3.2}],
		"wind_zones": [{"position": Vector2(1150, 430), "size": Vector2(900, 360), "force": Vector2(-105, 0)}, {"position": Vector2(3300, 430), "size": Vector2(700, 360), "force": Vector2(82, 0)}],
		"enemies": [{"from": Vector2(3920, 465), "to": Vector2(4180, 465), "speed": 80.0}],
		"silence_zones": [],
		"sequence": [0, 1, 2, 3], "sequence_door": "portao_rio",
	})


static func _level_13() -> Dictionary:
	return _advanced_level({
		"id": 13, "title": "Arquivo de vozes", "subtitle": "Fase 13 — silêncio roxo",
		"lesson": "Zona de silêncio e vozes falsas", "width": 4600.0,
		"weather": "poeira", "theme": Color(0.82, 0.72, 1.0),
		"intro": "Prateleiras de vozes guardadas.\nNa névoa roxa, o eco fica curto.",
		"objective": "Pedra → metal → folhas → madeira. Ignore a voz aguda.",
		"platforms": [
			_platform(250, 585, 500, 90, "terra", 719, 0.6),
			_platform(760, 540, 300, 70, "pedra", 727, 0.5),
			_platform(1120, 490, 300, 70, "metal", 733, 0.35),
			_platform(1480, 540, 300, 70, "folhas", 739, 0.8),
			_platform(1840, 490, 300, 70, "madeira", 743, 0.65),
			_platform(2200, 540, 300, 70, "pedra", 751, 0.5),
			_platform(2920, 500, 320, 70, "metal", 757, 0.35),
			_platform(3680, 500, 320, 70, "madeira", 761, 0.65),
			_platform(4150, 500, 760, 70, "pedra", 769, 0.5),
			_platform(45, 425, 42, 230, "pedra", 901, 0.0),
			_platform(4515, 395, 42, 280, "pedra", 907, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "O arquivo guarda vozes que não são dele."),
			_checkpoint(640, Vector2(690, 505), "Pedra primeiro."),
			_checkpoint(1720, Vector2(1780, 455), "A névoa roxa engole o eco."),
			_checkpoint(2800, Vector2(2860, 465), "A voz verdadeira é grave."),
			_checkpoint(3550, Vector2(3610, 465), "Último corredor do arquivo."),
		],
		"tutorials": [{"x": 680.0, "text": "Névoa roxa: eco curto"}, {"x": 2860.0, "text": "Voz aguda é armadilha"}],
		"doors": [{"id": "portao_arquivo", "position": Vector2(3985, 380), "size": Vector2(56, 170), "material": "metal"}],
		"interactables": [
			{"id": "sino_pedra_13", "kind": "sequence", "position": Vector2(790, 442), "material": "pedra", "sequence_index": 0, "label": "Sino de pedra"},
			{"id": "sino_metal_13", "kind": "sequence", "position": Vector2(1150, 392), "material": "metal", "sequence_index": 1, "label": "Sino de metal"},
			{"id": "sino_folhas_13", "kind": "sequence", "position": Vector2(1510, 442), "material": "folhas", "sequence_index": 2, "label": "Sino de folhas"},
			{"id": "sino_madeira_13", "kind": "sequence", "position": Vector2(1870, 392), "material": "madeira", "sequence_index": 3, "label": "Sino de madeira"},
			{"id": "voz_falsa_13", "kind": "false_call", "position": Vector2(2240, 442), "material": "folhas", "label": "Voz aguda"},
			{"id": "voz_verdadeira_13", "kind": "real_call", "position": Vector2(2950, 402), "material": "madeira", "target": "portao_arquivo", "label": "Chamada verdadeira"},
			_shard("l13_a", Vector2(760, 438), "Cada voz tinha uma gaveta."),
			_shard("l13_b", Vector2(1840, 388), "O silêncio roxo pesava nos ouvidos."),
			_shard("l13_c", Vector2(4150, 398), "A voz dele não estava arquivada."),
		],
		"moving_platforms": [],
		"temporary_platforms": [{"id": "temp_13", "position": Vector2(2560, 525), "size": Vector2(220, 34), "material": "metal", "active_time": 3.1}, {"id": "temp_13_b", "position": Vector2(3300, 525), "size": Vector2(210, 34), "material": "metal", "active_time": 3.0}],
		"wind_zones": [],
		"enemies": [{"from": Vector2(3720, 465), "to": Vector2(3920, 465), "speed": 84.0}],
		"silence_zones": [{"position": Vector2(1900, 430), "size": Vector2(760, 380), "factor": 0.55}],
		"sequence": [0, 1, 2, 3], "sequence_door": "portao_arquivo",
	})


static func _level_14() -> Dictionary:
	return _advanced_level({
		"id": 14, "title": "Ponte que retorna", "subtitle": "Fase 14 — vai e volta",
		"lesson": "Plataformas móveis em cadeia", "width": 4700.0,
		"weather": "vagalumes", "theme": Color(0.66, 1.0, 0.88),
		"intro": "A ponte vai, volta e vai de novo.\nQuem tem pressa cai; quem escuta atravessa.",
		"objective": "Folhas → pedra → madeira → metal.",
		"platforms": [
			_platform(250, 585, 500, 90, "madeira", 773, 0.65),
			_platform(760, 540, 300, 70, "folhas", 787, 0.8),
			_platform(1500, 500, 320, 70, "pedra", 797, 0.5),
			_platform(2240, 500, 320, 70, "madeira", 809, 0.65),
			_platform(2980, 500, 320, 70, "metal", 811, 0.35),
			_platform(3720, 500, 320, 70, "folhas", 821, 0.8),
			_platform(4250, 500, 760, 70, "pedra", 823, 0.5),
			_platform(45, 425, 42, 230, "pedra", 901, 0.0),
			_platform(4615, 395, 42, 280, "pedra", 907, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "A ponte retorna. Espere o ritmo."),
			_checkpoint(640, Vector2(690, 505), "Folhas primeiro."),
			_checkpoint(1380, Vector2(1440, 465), "Pedra depois da primeira ponte."),
			_checkpoint(2860, Vector2(2920, 465), "Metal fecha a travessia."),
			_checkpoint(4050, Vector2(4110, 465), "Duas sombras guardam a saída."),
		],
		"tutorials": [{"x": 680.0, "text": "Ordem: folhas → pedra → madeira → metal"}],
		"doors": [{"id": "portao_ponte", "position": Vector2(4085, 380), "size": Vector2(56, 170), "material": "pedra"}],
		"interactables": [
			{"id": "sino_folhas_14", "kind": "sequence", "position": Vector2(790, 442), "material": "folhas", "sequence_index": 0, "label": "Sino de folhas"},
			{"id": "sino_pedra_14", "kind": "sequence", "position": Vector2(1530, 402), "material": "pedra", "sequence_index": 1, "label": "Sino de pedra"},
			{"id": "sino_madeira_14", "kind": "sequence", "position": Vector2(2270, 402), "material": "madeira", "sequence_index": 2, "label": "Sino de madeira"},
			{"id": "sino_metal_14", "kind": "sequence", "position": Vector2(3010, 402), "material": "metal", "sequence_index": 3, "label": "Sino de metal"},
			{"id": "cristal_14_a", "kind": "switch", "position": Vector2(900, 470), "material": "metal", "target": "ponte_a", "min_strength": 0.0, "label": "Cristal da ponte"},
			{"id": "cristal_14_b", "kind": "switch", "position": Vector2(1640, 430), "material": "metal", "target": "ponte_b", "min_strength": 0.0, "label": "Cristal da ponte"},
			{"id": "cristal_14_c", "kind": "switch", "position": Vector2(2380, 430), "material": "metal", "target": "ponte_c", "min_strength": 0.0, "label": "Cristal da ponte"},
			{"id": "cristal_14_d", "kind": "switch", "position": Vector2(3120, 430), "material": "metal", "target": "ponte_d", "min_strength": 0.0, "label": "Cristal da ponte"},
			_shard("l14_a", Vector2(760, 438), "A ponte tinha coração de relógio."),
			_shard("l14_b", Vector2(2240, 398), "Voltar também era avançar."),
			_shard("l14_c", Vector2(4250, 398), "O outro lado cheirava a folhas."),
		],
		"moving_platforms": [{"id": "ponte_a", "start": Vector2(1120, 520), "end": Vector2(1360, 475), "size": Vector2(205, 42), "material": "madeira", "speed": 78.0}, {"id": "ponte_b", "start": Vector2(1860, 520), "end": Vector2(2100, 475), "size": Vector2(205, 42), "material": "madeira", "speed": 84.0}, {"id": "ponte_c", "start": Vector2(2600, 520), "end": Vector2(2840, 475), "size": Vector2(205, 42), "material": "madeira", "speed": 90.0}, {"id": "ponte_d", "start": Vector2(3340, 520), "end": Vector2(3580, 475), "size": Vector2(205, 42), "material": "madeira", "speed": 96.0}],
		"temporary_platforms": [],
		"wind_zones": [],
		"enemies": [{"from": Vector2(4100, 465), "to": Vector2(4300, 465), "speed": 86.0}, {"from": Vector2(3740, 465), "to": Vector2(3900, 465), "speed": 80.0}],
		"silence_zones": [],
		"sequence": [0, 1, 2, 3], "sequence_door": "portao_ponte",
	})


static func _level_15() -> Dictionary:
	return _advanced_level({
		"id": 15, "title": "Jardim vertical", "subtitle": "Fase 15 — subir ouvindo",
		"lesson": "Cinco sinos em rota vertical", "width": 4600.0,
		"weather": "folhas", "theme": Color(0.72, 1.0, 0.76),
		"intro": "Um jardim plantado numa parede.\nTheo sobe, desce e sobe de novo pelos sons.",
		"objective": "Cinco sinos: madeira → metal → pedra → folhas → madeira.",
		"platforms": [
			_platform(250, 605, 500, 90, "terra", 827, 0.6),
			_platform(720, 560, 280, 70, "madeira", 829, 0.65),
			_platform(1040, 505, 280, 70, "metal", 839, 0.35),
			_platform(1360, 450, 280, 70, "pedra", 853, 0.5),
			_platform(1680, 505, 280, 70, "folhas", 857, 0.8),
			_platform(2000, 450, 280, 70, "madeira", 859, 0.65),
			_platform(2320, 395, 280, 70, "metal", 863, 0.35),
			_platform(2640, 450, 280, 70, "pedra", 877, 0.5),
			_platform(2960, 505, 280, 70, "folhas", 881, 0.8),
			_platform(3640, 470, 320, 70, "madeira", 883, 0.65),
			_platform(4150, 500, 760, 70, "terra", 887, 0.6),
			_platform(45, 425, 42, 230, "pedra", 901, 0.0),
			_platform(4515, 395, 42, 280, "pedra", 907, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 560), "O jardim cresce para cima."),
			_checkpoint(600, Vector2(650, 525), "Madeira primeiro."),
			_checkpoint(1540, Vector2(1600, 470), "Folhas é o quarto som."),
			_checkpoint(2200, Vector2(2260, 360), "O topo guarda o último sino."),
			_checkpoint(3500, Vector2(3560, 435), "Desça ouvindo as sombras."),
		],
		"tutorials": [{"x": 650.0, "text": "Cinco sinos: madeira metal pedra folhas madeira"}],
		"doors": [{"id": "portao_jardim_vertical", "position": Vector2(3985, 380), "size": Vector2(56, 170), "material": "pedra"}],
		"interactables": [
			{"id": "sino_madeira_15a", "kind": "sequence", "position": Vector2(750, 462), "material": "madeira", "sequence_index": 0, "label": "Sino de madeira"},
			{"id": "sino_metal_15", "kind": "sequence", "position": Vector2(1070, 407), "material": "metal", "sequence_index": 1, "label": "Sino de metal"},
			{"id": "sino_pedra_15", "kind": "sequence", "position": Vector2(1390, 352), "material": "pedra", "sequence_index": 2, "label": "Sino de pedra"},
			{"id": "sino_folhas_15", "kind": "sequence", "position": Vector2(1710, 407), "material": "folhas", "sequence_index": 3, "label": "Sino de folhas"},
			{"id": "sino_madeira_15b", "kind": "sequence", "position": Vector2(2030, 352), "material": "madeira", "sequence_index": 4, "label": "Sino de madeira"},
			{"id": "cristal_15", "kind": "switch", "position": Vector2(2960, 430), "material": "metal", "target": "plataforma_jardim", "min_strength": 0.0, "label": "Cristal do jardim"},
			_shard("l15_a", Vector2(720, 458), "As folhas caíam para cima."),
			_shard("l15_b", Vector2(2000, 348), "No topo, o vento tinha cheiro verde."),
			_shard("l15_c", Vector2(4150, 398), "Descer também pedia coragem."),
		],
		"moving_platforms": [{"id": "plataforma_jardim", "start": Vector2(3220, 500), "end": Vector2(3480, 455), "size": Vector2(205, 42), "material": "madeira", "speed": 88.0}],
		"temporary_platforms": [{"id": "temp_15", "position": Vector2(2820, 545), "size": Vector2(190, 34), "material": "metal", "active_time": 3.0}],
		"wind_zones": [{"position": Vector2(2400, 360), "size": Vector2(700, 420), "force": Vector2(-70, 0)}],
		"enemies": [{"from": Vector2(4020, 465), "to": Vector2(4280, 465), "speed": 88.0}],
		"silence_zones": [],
		"sequence": [0, 1, 2, 3, 4], "sequence_door": "portao_jardim_vertical",
	})


static func _level_16() -> Dictionary:
	return _advanced_level({
		"id": 16, "title": "Trem do eco", "subtitle": "Fase 16 — vagões no escuro",
		"lesson": "Vento, silêncio e plataformas rápidas", "width": 4800.0,
		"weather": "poeira", "theme": Color(0.92, 0.84, 0.68),
		"intro": "Um trem sem luz atravessa a noite.\nCada vagão é uma plataforma que não espera.",
		"objective": "Metal → pedra → madeira → folhas → metal.",
		"platforms": [
			_platform(250, 585, 500, 90, "metal", 891, 0.35),
			_platform(780, 540, 320, 70, "metal", 897, 0.35),
			_platform(1540, 500, 320, 70, "pedra", 907, 0.5),
			_platform(2300, 500, 320, 70, "madeira", 911, 0.65),
			_platform(3060, 500, 320, 70, "folhas", 919, 0.8),
			_platform(3820, 500, 320, 70, "metal", 929, 0.35),
			_platform(4350, 500, 760, 70, "pedra", 937, 0.5),
			_platform(45, 425, 42, 230, "pedra", 901, 0.0),
			_platform(4715, 395, 42, 280, "pedra", 907, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "O trem não para. Escute o ritmo."),
			_checkpoint(660, Vector2(710, 505), "Metal primeiro."),
			_checkpoint(2180, Vector2(2240, 465), "Madeira no terceiro vagão."),
			_checkpoint(3700, Vector2(3760, 465), "Metal fecha a viagem."),
			_checkpoint(4150, Vector2(4210, 465), "Última estação."),
		],
		"tutorials": [{"x": 700.0, "text": "Vagões móveis: entre no ritmo"}],
		"doors": [{"id": "portao_trem", "position": Vector2(4185, 380), "size": Vector2(56, 170), "material": "metal"}],
		"interactables": [
			{"id": "sino_metal_16a", "kind": "sequence", "position": Vector2(820, 442), "material": "metal", "sequence_index": 0, "label": "Sino de metal"},
			{"id": "sino_pedra_16", "kind": "sequence", "position": Vector2(1580, 402), "material": "pedra", "sequence_index": 1, "label": "Sino de pedra"},
			{"id": "sino_madeira_16", "kind": "sequence", "position": Vector2(2340, 402), "material": "madeira", "sequence_index": 2, "label": "Sino de madeira"},
			{"id": "sino_folhas_16", "kind": "sequence", "position": Vector2(3100, 402), "material": "folhas", "sequence_index": 3, "label": "Sino de folhas"},
			{"id": "sino_metal_16b", "kind": "sequence", "position": Vector2(3860, 402), "material": "metal", "sequence_index": 4, "label": "Sino de metal"},
			{"id": "cristal_16_a", "kind": "switch", "position": Vector2(940, 470), "material": "metal", "target": "vagao_a", "min_strength": 0.0, "label": "Cristal do vagão"},
			{"id": "cristal_16_b", "kind": "switch", "position": Vector2(1700, 430), "material": "metal", "target": "vagao_b", "min_strength": 0.0, "label": "Cristal do vagão"},
			{"id": "cristal_16_c", "kind": "switch", "position": Vector2(2460, 430), "material": "metal", "target": "vagao_c", "min_strength": 0.0, "label": "Cristal do vagão"},
			{"id": "cristal_16_d", "kind": "switch", "position": Vector2(3220, 430), "material": "metal", "target": "vagao_d", "min_strength": 0.0, "label": "Cristal do vagão"},
			_shard("l16_a", Vector2(780, 438), "O trem apitava sem boca."),
			_shard("l16_b", Vector2(2300, 398), "Cada vagão tinha um eco."),
			_shard("l16_c", Vector2(4350, 398), "A estação final era silêncio."),
		],
		"moving_platforms": [{"id": "vagao_a", "start": Vector2(1160, 520), "end": Vector2(1400, 475), "size": Vector2(205, 42), "material": "metal", "speed": 96.0}, {"id": "vagao_b", "start": Vector2(1920, 520), "end": Vector2(2160, 475), "size": Vector2(205, 42), "material": "metal", "speed": 102.0}, {"id": "vagao_c", "start": Vector2(2680, 520), "end": Vector2(2920, 475), "size": Vector2(205, 42), "material": "metal", "speed": 108.0}, {"id": "vagao_d", "start": Vector2(3440, 520), "end": Vector2(3680, 475), "size": Vector2(205, 42), "material": "metal", "speed": 114.0}],
		"temporary_platforms": [],
		"wind_zones": [{"position": Vector2(2400, 430), "size": Vector2(1200, 360), "force": Vector2(-88, 0)}],
		"enemies": [{"from": Vector2(4200, 465), "to": Vector2(4480, 465), "speed": 92.0}],
		"silence_zones": [{"position": Vector2(3060, 430), "size": Vector2(620, 380), "factor": 0.6}],
		"sequence": [0, 1, 2, 3, 4], "sequence_door": "portao_trem",
	})


static func _level_17() -> Dictionary:
	return _advanced_level({
		"id": 17, "title": "Labirinto de sinos", "subtitle": "Fase 17 — memória ou nada",
		"lesson": "Cinco sinos fora de ordem no mapa", "width": 4900.0,
		"weather": "vagalumes", "theme": Color(0.86, 0.78, 1.0),
		"intro": "Os sinos foram espalhados de propósito.\nSem mapa, o labirinto vence.",
		"objective": "Pedra → folhas → metal → madeira → pedra.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 941, 0.5),
			_platform(760, 530, 300, 70, "folhas", 947, 0.8),
			_platform(1120, 470, 300, 70, "metal", 953, 0.35),
			_platform(1480, 530, 300, 70, "madeira", 967, 0.65),
			_platform(1840, 470, 300, 70, "pedra", 971, 0.5),
			_platform(2200, 530, 300, 70, "folhas", 977, 0.8),
			_platform(2560, 470, 300, 70, "metal", 983, 0.35),
			_platform(2920, 530, 300, 70, "madeira", 991, 0.65),
			_platform(3640, 500, 320, 70, "pedra", 997, 0.5),
			_platform(4450, 500, 760, 70, "terra", 1009, 0.6),
			_platform(45, 425, 42, 230, "pedra", 901, 0.0),
			_platform(4815, 395, 42, 280, "pedra", 907, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "Use o mapa. O labirinto embaralha os sons."),
			_checkpoint(640, Vector2(690, 495), "Folhas é o segundo, mas aparece primeiro."),
			_checkpoint(1720, Vector2(1780, 435), "Pedra abre e fecha a sequência."),
			_checkpoint(2800, Vector2(2860, 495), "Madeira é o quarto som."),
			_checkpoint(3500, Vector2(3560, 465), "A saída está depois do eco temporário."),
		],
		"tutorials": [{"x": 680.0, "text": "H ouve a ordem; M mostra onde cada sino está"}],
		"doors": [{"id": "portao_labirinto", "position": Vector2(4285, 380), "size": Vector2(56, 170), "material": "pedra"}],
		"interactables": [
			{"id": "sino_folhas_17", "kind": "sequence", "position": Vector2(790, 432), "material": "folhas", "sequence_index": 1, "label": "Sino de folhas"},
			{"id": "sino_metal_17", "kind": "sequence", "position": Vector2(1150, 372), "material": "metal", "sequence_index": 2, "label": "Sino de metal"},
			{"id": "sino_madeira_17", "kind": "sequence", "position": Vector2(1510, 432), "material": "madeira", "sequence_index": 3, "label": "Sino de madeira"},
			{"id": "sino_pedra_17a", "kind": "sequence", "position": Vector2(1870, 372), "material": "pedra", "sequence_index": 0, "label": "Sino de pedra"},
			{"id": "sino_pedra_17b", "kind": "sequence", "position": Vector2(3670, 402), "material": "pedra", "sequence_index": 4, "label": "Sino de pedra"},
			_shard("l17_a", Vector2(760, 428), "O labirinto tinha cheiro de sino."),
			_shard("l17_b", Vector2(2200, 428), "Meu mapa era minha memória."),
			_shard("l17_c", Vector2(4450, 398), "Saí ouvindo para trás."),
		],
		"moving_platforms": [],
		"temporary_platforms": [{"id": "temp_17_a", "position": Vector2(3280, 525), "size": Vector2(210, 34), "material": "metal", "active_time": 3.0}, {"id": "temp_17_b", "position": Vector2(3980, 525), "size": Vector2(210, 34), "material": "metal", "active_time": 2.9}],
		"wind_zones": [],
		"enemies": [{"from": Vector2(3660, 465), "to": Vector2(3900, 465), "speed": 90.0}, {"from": Vector2(4300, 465), "to": Vector2(4580, 465), "speed": 94.0}],
		"silence_zones": [{"position": Vector2(2560, 430), "size": Vector2(680, 380), "factor": 0.55}],
		"sequence": [0, 1, 2, 3, 4], "sequence_door": "portao_labirinto",
	})


static func _level_18() -> Dictionary:
	return _advanced_level({
		"id": 18, "title": "Cidade afogada", "subtitle": "Fase 18 — água e vento",
		"lesson": "Tudo junto: voz, vento, silêncio e sombras", "width": 5000.0,
		"weather": "chuva", "theme": Color(0.58, 0.82, 1.0),
		"intro": "A cidade dorme debaixo da água.\nAs vozes sobem falsas; a verdadeira vem grave.",
		"objective": "Madeira → pedra → metal → folhas. Siga a voz grave.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 1013, 0.5),
			_platform(780, 540, 320, 70, "madeira", 1019, 0.65),
			_platform(1520, 500, 320, 70, "pedra", 1021, 0.5),
			_platform(1900, 450, 300, 70, "metal", 1031, 0.35),
			_platform(2280, 500, 300, 70, "folhas", 1033, 0.8),
			_platform(3020, 500, 320, 70, "madeira", 1039, 0.65),
			_platform(3760, 500, 320, 70, "metal", 1049, 0.35),
			_platform(4550, 500, 760, 70, "pedra", 1051, 0.5),
			_platform(45, 425, 42, 230, "pedra", 901, 0.0),
			_platform(4915, 395, 42, 280, "pedra", 907, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "Água, vento e vozes falsas."),
			_checkpoint(660, Vector2(710, 505), "Madeira primeiro."),
			_checkpoint(2160, Vector2(2220, 465), "Folhas fecha os sinos."),
			_checkpoint(2900, Vector2(2960, 465), "A chamada verdadeira abre a saída."),
			_checkpoint(4200, Vector2(4260, 465), "A cidade afogada ficou para trás."),
		],
		"tutorials": [{"x": 700.0, "text": "Voz aguda mente; voz grave guia"}],
		"doors": [{"id": "portao_cidade", "position": Vector2(4385, 380), "size": Vector2(56, 170), "material": "metal"}],
		"interactables": [
			{"id": "sino_madeira_18", "kind": "sequence", "position": Vector2(820, 442), "material": "madeira", "sequence_index": 0, "label": "Sino de madeira"},
			{"id": "sino_pedra_18", "kind": "sequence", "position": Vector2(1560, 402), "material": "pedra", "sequence_index": 1, "label": "Sino de pedra"},
			{"id": "sino_metal_18", "kind": "sequence", "position": Vector2(1930, 352), "material": "metal", "sequence_index": 2, "label": "Sino de metal"},
			{"id": "sino_folhas_18", "kind": "sequence", "position": Vector2(2310, 402), "material": "folhas", "sequence_index": 3, "label": "Sino de folhas"},
			{"id": "voz_falsa_18", "kind": "false_call", "position": Vector2(3060, 402), "material": "folhas", "label": "Voz aguda"},
			{"id": "voz_verdadeira_18", "kind": "real_call", "position": Vector2(3800, 402), "material": "madeira", "target": "portao_cidade", "label": "Chamada verdadeira"},
			_shard("l18_a", Vector2(780, 438), "A cidade respirava bolhas."),
			_shard("l18_b", Vector2(2280, 398), "A água repetia tudo errado."),
			_shard("l18_c", Vector2(4550, 398), "A voz grave atravessou a enchente."),
		],
		"moving_platforms": [{"id": "plataforma_cidade", "start": Vector2(3380, 520), "end": Vector2(3620, 470), "size": Vector2(205, 42), "material": "madeira", "speed": 96.0}],
		"temporary_platforms": [{"id": "temp_18", "position": Vector2(1150, 525), "size": Vector2(220, 34), "material": "metal", "active_time": 3.0}, {"id": "temp_18_b", "position": Vector2(2660, 525), "size": Vector2(210, 34), "material": "metal", "active_time": 2.9}],
		"wind_zones": [{"position": Vector2(1900, 430), "size": Vector2(1000, 360), "force": Vector2(-96, 0)}],
		"enemies": [{"from": Vector2(4400, 465), "to": Vector2(4680, 465), "speed": 96.0}],
		"silence_zones": [{"position": Vector2(3020, 430), "size": Vector2(620, 380), "factor": 0.58}],
		"sequence": [0, 1, 2, 3], "sequence_door": "portao_cidade",
	})


static func _level_19() -> Dictionary:
	return _advanced_level({
		"id": 19, "title": "Muralha do silêncio", "subtitle": "Fase 19 — eco curto",
		"lesson": "Duas zonas de silêncio e três sombras", "width": 5100.0,
		"weather": "poeira", "theme": Color(0.78, 0.68, 1.0),
		"intro": "A muralha foi feita para calar ecos.\nTheo atravessa quase sem enxergar nem ouvindo.",
		"objective": "Metal → madeira → folhas → pedra → metal.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 1061, 0.5),
			_platform(780, 540, 320, 70, "metal", 1063, 0.35),
			_platform(1160, 490, 300, 70, "madeira", 1069, 0.65),
			_platform(1540, 540, 300, 70, "folhas", 1087, 0.8),
			_platform(1920, 490, 300, 70, "pedra", 1091, 0.5),
			_platform(2300, 540, 300, 70, "metal", 1093, 0.35),
			_platform(3040, 500, 320, 70, "madeira", 1097, 0.65),
			_platform(3780, 500, 320, 70, "pedra", 1103, 0.5),
			_platform(4650, 500, 760, 70, "terra", 1109, 0.6),
			_platform(45, 425, 42, 230, "pedra", 901, 0.0),
			_platform(5015, 395, 42, 280, "pedra", 907, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "Na muralha, o eco fica curto."),
			_checkpoint(660, Vector2(710, 505), "Metal primeiro."),
			_checkpoint(1800, Vector2(1860, 455), "Pedra é o quarto som."),
			_checkpoint(2920, Vector2(2980, 465), "Segunda zona de silêncio."),
			_checkpoint(4300, Vector2(4360, 465), "A muralha rachou."),
		],
		"tutorials": [{"x": 700.0, "text": "Névoa roxa forte: carregue o eco"}],
		"doors": [{"id": "portao_muralha", "position": Vector2(4485, 380), "size": Vector2(56, 170), "material": "pedra"}],
		"interactables": [
			{"id": "sino_metal_19a", "kind": "sequence", "position": Vector2(820, 442), "material": "metal", "sequence_index": 0, "label": "Sino de metal"},
			{"id": "sino_madeira_19", "kind": "sequence", "position": Vector2(1190, 392), "material": "madeira", "sequence_index": 1, "label": "Sino de madeira"},
			{"id": "sino_folhas_19", "kind": "sequence", "position": Vector2(1570, 442), "material": "folhas", "sequence_index": 2, "label": "Sino de folhas"},
			{"id": "sino_pedra_19", "kind": "sequence", "position": Vector2(1950, 392), "material": "pedra", "sequence_index": 3, "label": "Sino de pedra"},
			{"id": "sino_metal_19b", "kind": "sequence", "position": Vector2(2330, 442), "material": "metal", "sequence_index": 4, "label": "Sino de metal"},
			{"id": "cristal_19_a", "kind": "switch", "position": Vector2(3040, 430), "material": "metal", "target": "plataforma_muralha_a", "min_strength": 0.0, "label": "Cristal da muralha"},
			{"id": "cristal_19_b", "kind": "switch", "position": Vector2(3780, 430), "material": "metal", "target": "plataforma_muralha_b", "min_strength": 0.0, "label": "Cristal da muralha"},
			_shard("l19_a", Vector2(780, 438), "A muralha tinha medo de som."),
			_shard("l19_b", Vector2(2300, 438), "Meu eco voltava menor."),
			_shard("l19_c", Vector2(4650, 398), "Do outro lado, o ar cantava."),
		],
		"moving_platforms": [{"id": "plataforma_muralha_a", "start": Vector2(3380, 520), "end": Vector2(3620, 470), "size": Vector2(205, 42), "material": "madeira", "speed": 98.0}, {"id": "plataforma_muralha_b", "start": Vector2(4120, 520), "end": Vector2(4360, 470), "size": Vector2(205, 42), "material": "madeira", "speed": 104.0}],
		"temporary_platforms": [{"id": "temp_19", "position": Vector2(2680, 525), "size": Vector2(210, 34), "material": "metal", "active_time": 2.9}],
		"wind_zones": [],
		"enemies": [{"from": Vector2(3060, 465), "to": Vector2(3260, 465), "speed": 92.0}, {"from": Vector2(3800, 465), "to": Vector2(4000, 465), "speed": 96.0}, {"from": Vector2(4500, 465), "to": Vector2(4780, 465), "speed": 100.0}],
		"silence_zones": [{"position": Vector2(1500, 430), "size": Vector2(1100, 400), "factor": 0.45}, {"position": Vector2(3600, 430), "size": Vector2(900, 400), "factor": 0.5}],
		"sequence": [0, 1, 2, 3, 4], "sequence_door": "portao_muralha",
	})


static func _level_20() -> Dictionary:
	return _advanced_level({
		"id": 20, "title": "Portão do Guardião", "subtitle": "Fase 20 — antes do boss",
		"lesson": "Prova completa antes do Guardião", "width": 5300.0,
		"weather": "vagalumes", "theme": Color(1.0, 0.88, 0.66),
		"intro": "Depois deste portão, o silêncio tem dono.\nTheo respira fundo e continua.",
		"objective": "Pedra → madeira → metal → folhas → pedra. Depois, o Guardião.",
		"platforms": [
			_platform(250, 585, 500, 90, "pedra", 1117, 0.5),
			_platform(780, 540, 320, 70, "pedra", 1123, 0.5),
			_platform(1160, 490, 300, 70, "madeira", 1129, 0.65),
			_platform(1540, 540, 300, 70, "metal", 1151, 0.35),
			_platform(1920, 490, 300, 70, "folhas", 1153, 0.8),
			_platform(2300, 540, 300, 70, "pedra", 1163, 0.5),
			_platform(3040, 500, 320, 70, "metal", 1171, 0.35),
			_platform(3780, 500, 320, 70, "madeira", 1181, 0.65),
			_platform(4850, 500, 760, 70, "terra", 1187, 0.6),
			_platform(45, 425, 42, 230, "pedra", 901, 0.0),
			_platform(5215, 395, 42, 280, "pedra", 907, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "Última fase antes do Guardião."),
			_checkpoint(660, Vector2(710, 505), "Pedra abre a sequência."),
			_checkpoint(2180, Vector2(2240, 505), "Pedra fecha os cinco sinos."),
			_checkpoint(2920, Vector2(2980, 465), "Vento, silêncio e sombras juntos."),
			_checkpoint(4500, Vector2(4560, 465), "O portão do Guardião está aberto."),
		],
		"tutorials": [{"x": 700.0, "text": "Cinco sinos antes do boss"}],
		"doors": [{"id": "portao_guardiao_a", "position": Vector2(2625, 380), "size": Vector2(56, 170), "material": "pedra"}, {"id": "portao_guardiao_b", "position": Vector2(4685, 380), "size": Vector2(56, 170), "material": "metal"}],
		"interactables": [
			{"id": "sino_pedra_20a", "kind": "sequence", "position": Vector2(820, 442), "material": "pedra", "sequence_index": 0, "label": "Sino de pedra"},
			{"id": "sino_madeira_20", "kind": "sequence", "position": Vector2(1190, 392), "material": "madeira", "sequence_index": 1, "label": "Sino de madeira"},
			{"id": "sino_metal_20", "kind": "sequence", "position": Vector2(1570, 442), "material": "metal", "sequence_index": 2, "label": "Sino de metal"},
			{"id": "sino_folhas_20", "kind": "sequence", "position": Vector2(1950, 392), "material": "folhas", "sequence_index": 3, "label": "Sino de folhas"},
			{"id": "sino_pedra_20b", "kind": "sequence", "position": Vector2(2330, 442), "material": "pedra", "sequence_index": 4, "label": "Sino de pedra"},
			{"id": "sino_pesado_20", "kind": "switch", "position": Vector2(4400, 430), "material": "metal", "target": "portao_guardiao_b", "min_strength": 0.5, "label": "Sino pesado"},
			{"id": "cristal_20", "kind": "switch", "position": Vector2(3780, 430), "material": "metal", "target": "plataforma_guardiao", "min_strength": 0.0, "label": "Cristal final"},
			_shard("l20_a", Vector2(780, 438), "O portão respirava devagar."),
			_shard("l20_b", Vector2(2300, 438), "Eu já sabia o caminho de volta."),
			_shard("l20_c", Vector2(4850, 398), "Atrás do portão, meu irmão chamava."),
		],
		"moving_platforms": [{"id": "plataforma_guardiao", "start": Vector2(4120, 520), "end": Vector2(4360, 470), "size": Vector2(205, 42), "material": "madeira", "speed": 106.0}],
		"temporary_platforms": [{"id": "temp_20_a", "position": Vector2(2680, 525), "size": Vector2(210, 34), "material": "metal", "active_time": 2.9}, {"id": "temp_20_b", "position": Vector2(3420, 525), "size": Vector2(210, 34), "material": "metal", "active_time": 2.8}],
		"wind_zones": [{"position": Vector2(3200, 430), "size": Vector2(900, 360), "force": Vector2(-92, 0)}],
		"enemies": [{"from": Vector2(3060, 465), "to": Vector2(3260, 465), "speed": 96.0}, {"from": Vector2(3800, 465), "to": Vector2(4000, 465), "speed": 100.0}, {"from": Vector2(4700, 465), "to": Vector2(4980, 465), "speed": 104.0}],
		"silence_zones": [{"position": Vector2(3400, 430), "size": Vector2(760, 400), "factor": 0.52}],
		"sequence": [0, 1, 2, 3, 4], "sequence_door": "portao_guardiao_a",
	})


static func _level_21() -> Dictionary:
	return _advanced_level({
		"id": 21, "title": "Guardião do Silêncio", "subtitle": "Fase 21 — BOSS",
		"lesson": "Boss: sinos, núcleo exposto e eco carregado", "width": 2850.0,
		"start": Vector2(150.0, 540.0), "goal": Vector2(2580.0, 465.0),
		"weather": "poeira", "theme": Color(1.0, 0.82, 0.52),
		"sky_bottom": Color(0.05, 0.02, 0.01),
		"echo_range": 695.0, "echo_duration": 3.35, "charged_range": 1015.0,
		"intro": "O Guardião do Silêncio guarda o irmão de Theo.\nToque os 3 sinos, exponha o núcleo e acerte com eco carregado.",
		"objective": "BOSS: toque os 3 sinos da arena.",
		"platforms": [
			_platform(700, 585, 1400, 90, "pedra", 1201, 0.5),
			_platform(650, 455, 340, 70, "madeira", 1213, 0.65),
			_platform(1150, 405, 340, 70, "metal", 1217, 0.35),
			_platform(1650, 455, 340, 70, "folhas", 1223, 0.8),
			_platform(2150, 585, 760, 90, "terra", 1229),
			_platform(45, 425, 42, 230, "pedra", 1231, 0.0),
			_platform(2665, 395, 42, 280, "pedra", 1237, 0.0),
		],
		"checkpoints": [
			_checkpoint(0, Vector2(150, 540), "BOSS: toque os 3 sinos para expor o núcleo."),
			_checkpoint(500, Vector2(560, 540), "Pule as ondas no chão."),
			_checkpoint(1300, Vector2(1360, 540), "Fragmentos caem onde Theo está. Mexa-se."),
		],
		"tutorials": [{"x": 420.0, "text": "3 sinos → núcleo exposto → eco carregado no núcleo"}],
		"doors": [],
		"interactables": [
			{"id": "boss_sino_madeira", "kind": "boss_bell", "position": Vector2(650, 357), "material": "madeira", "label": "Sino do Guardião"},
			{"id": "boss_sino_metal", "kind": "boss_bell", "position": Vector2(1150, 307), "material": "metal", "label": "Sino do Guardião"},
			{"id": "boss_sino_folhas", "kind": "boss_bell", "position": Vector2(1650, 357), "material": "folhas", "label": "Sino do Guardião"},
			_shard("l21_a", Vector2(650, 357), "O Guardião tinha medo de sinos."),
			_shard("l21_b", Vector2(1150, 307), "O núcleo brilhava como um coração."),
			_shard("l21_c", Vector2(1650, 357), "Atrás dele, meu irmão chamava."),
		],
		"moving_platforms": [],
		"temporary_platforms": [
			{"id": "temp_boss_a", "position": Vector2(900, 525), "size": Vector2(200, 34), "material": "metal", "active_time": 3.2},
			{"id": "temp_boss_b", "position": Vector2(1400, 525), "size": Vector2(200, 34), "material": "metal", "active_time": 3.2},
			{"id": "temp_boss_c", "position": Vector2(1880, 525), "size": Vector2(200, 34), "material": "metal", "active_time": 3.2},
		],
		"wind_zones": [{"position": Vector2(1500, 430), "size": Vector2(900, 380), "force": Vector2(-58, 0)}],
		"enemies": [],
		"silence_zones": [],
		"sequence": [],
		"boss": {"position": Vector2(2180, 540), "hp": 6},
	})
