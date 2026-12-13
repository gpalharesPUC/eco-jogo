extends Node
## Estado global da campanha: fase atual, desbloqueios e fragmentos.
## Salva em user://eco_save.cfg, sem depender de conta ou internet.

const SAVE_PATH := "user://eco_save.cfg"
const TOTAL_LEVELS := 21

var current_level := 1
var unlocked_level := 1
var completed_levels: Dictionary = {}
var shards_by_level: Dictionary = {}
var tutorial_seen := false
var has_save_file := false


func _ready() -> void:
	# No navegador o desenho por código pesa muito mais: limita a 30 FPS
	# e física a 30 Hz pra ficar fluido em vez de engasgar a 5 FPS.
	if OS.has_feature("web"):
		Engine.max_fps = 30
		Engine.physics_ticks_per_second = 30
		# Renderiza em resolução interna menor e amplia: o desenho por
		# código é o gargalo no navegador, e assim sobra fôlego.
		get_window().content_scale_factor = 0.55
	load_progress()


func load_progress() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)
	if error != OK:
		return
	has_save_file = true
	current_level = clampi(int(config.get_value("campaign", "current_level", 1)), 1, TOTAL_LEVELS)
	unlocked_level = clampi(int(config.get_value("campaign", "unlocked_level", 1)), 1, TOTAL_LEVELS)
	completed_levels = config.get_value("campaign", "completed_levels", {})
	shards_by_level = config.get_value("campaign", "shards_by_level", {})
	tutorial_seen = bool(config.get_value("campaign", "tutorial_seen", false))


func save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("campaign", "current_level", current_level)
	config.set_value("campaign", "unlocked_level", unlocked_level)
	config.set_value("campaign", "completed_levels", completed_levels)
	config.set_value("campaign", "shards_by_level", shards_by_level)
	config.set_value("campaign", "tutorial_seen", tutorial_seen)
	config.save(SAVE_PATH)


func has_progress() -> bool:
	return unlocked_level > 1 or not completed_levels.is_empty() or not shards_by_level.is_empty()


func needs_tutorial() -> bool:
	return not tutorial_seen and not has_progress()


func mark_tutorial_seen() -> void:
	tutorial_seen = true
	has_save_file = true
	save_progress()


func start_level(level_id: int) -> void:
	current_level = clampi(level_id, 1, TOTAL_LEVELS)
	save_progress()
	get_tree().change_scene_to_file("res://scenes/campaign_level.tscn")


func complete_level(level_id: int, shards: int) -> void:
	completed_levels[str(level_id)] = true
	var previous_shards := int(shards_by_level.get(str(level_id), 0))
	shards_by_level[str(level_id)] = maxi(previous_shards, shards)
	unlocked_level = maxi(unlocked_level, mini(level_id + 1, TOTAL_LEVELS))
	current_level = mini(level_id + 1, TOTAL_LEVELS)
	save_progress()


func is_unlocked(level_id: int) -> bool:
	return level_id <= unlocked_level


func is_completed(level_id: int) -> bool:
	return bool(completed_levels.get(str(level_id), false))


func reset_progress() -> void:
	current_level = 1
	unlocked_level = 1
	completed_levels.clear()
	shards_by_level.clear()
	tutorial_seen = false
	save_progress()
