extends Node

const SAVE_PATH: String = "user://save_state.cfg"

var completed_levels: Dictionary = {}
var collected_apples: Dictionary = {}
var apples: int = 0

func _ready() -> void:
	load_state()

func complete_level(level_id: String) -> void:
	if completed_levels.has(level_id):
		return
	completed_levels[level_id] = true
	save_state()

func is_level_completed(level_id: String) -> bool:
	return completed_levels.has(level_id)

func is_apple_collected(apple_id: String) -> bool:
	return collected_apples.has(apple_id)

func apples_in_level(level_name: String) -> int:
	var count: int = 0
	for id: String in collected_apples:
		if id.get_slice(":", 0) == level_name:
			count += 1
	return count

func collect_apple(apple_id: String) -> void:
	if collected_apples.has(apple_id):
		return
	collected_apples[apple_id] = true
	apples += 1
	save_state()

func save_state() -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("progress", "completed_levels", completed_levels)
	config.set_value("progress", "collected_apples", collected_apples)
	config.set_value("progress", "apples", apples)
	var err: Error = config.save(SAVE_PATH)
	if err != OK:
		push_warning("[SaveState] Save failed: %s" % error_string(err))

func load_state() -> void:
	var config: ConfigFile = ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return

	var saved_levels: Variant = config.get_value("progress", "completed_levels", {})
	if saved_levels is Dictionary:
		completed_levels = saved_levels.duplicate()

	var saved_apples: Variant = config.get_value("progress", "collected_apples", {})
	if saved_apples is Dictionary:
		collected_apples = saved_apples.duplicate()

	apples = int(config.get_value("progress", "apples", 0))

func reset_progress() -> void:
	completed_levels.clear()
	collected_apples.clear()
	apples = 0
	save_state()
