extends SceneTree

func _initialize() -> void:
	_run()

func _measure(label: String) -> void:
	await process_frame
	await process_frame
	print("PROFILE ", label, " draw_calls=", int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), " fps=", Engine.get_frames_per_second())

func _run() -> void:
	await process_frame
	root.get_node("GameState").set("current_level", 1)
	var level: Node = load("res://scenes/campaign_level.tscn").instantiate()
	root.add_child(level)
	await create_timer(0.7).timeout
	level.call("_close_intro")
	(level.get("echo_system") as Node).call("emit_free_pulse", 0.8)
	await _measure("all")
	(level.get("_backdrop") as Node2D).visible = false
	await _measure("no_backdrop")
	(level.get("_foreground") as Node2D).visible = false
	await _measure("no_foreground")
	for node in get_nodes_in_group("echo_surfaces"):
		(node as CanvasItem).visible = false
	await _measure("no_surfaces")
	(level.get("player") as CanvasItem).visible = false
	await _measure("no_player")
	(level.get("echo_system") as CanvasItem).visible = false
	await _measure("no_echo")
	for node in get_nodes_in_group("echo_interactables"):
		(node as CanvasItem).visible = false
	await _measure("no_interactables")
	for child in level.get_children():
		print("CHILD ", child.name, " ", child.get_class())
		if child is CanvasLayer:
			(child as CanvasLayer).visible = false
			await _measure("hide_layer_" + String(child.name))
		elif child is CanvasItem:
			(child as CanvasItem).visible = false
			await _measure("hide_" + String(child.name))
	quit(0)
