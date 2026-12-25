extends Node

var respawn_position: Vector2
var has_respawn_point: bool = false
var apples: int = 0:
	get:
		return SaveState.apples
	set(value):
		SaveState.apples = value
		
var banana: int = 0
var completed_levels: Dictionary = {}

signal apples_changed(count: int)
signal bananas_changed(count: int)
signal level_completed(level_id: String)

func set_respawn_point(position: Vector2) -> void:
	respawn_position = position
	has_respawn_point = true
	
func get_respawn_point(default_position: Vector2) -> Vector2:
	if has_respawn_point:
		return respawn_position
	return default_position

func clear_respawn_point() -> void:
	has_respawn_point = false

func level_name_of(node: Node) -> String:
	var top: Node = node
	while top.get_parent() != null and top.get_parent() != get_tree().root:
		top = top.get_parent()
	return top.scene_file_path.get_file().get_basename()

func apples_in_level(level_name: String) -> int:
	return SaveState.apples_in_level(level_name)

func add_apple(apple_id: String) -> void:
	if SaveState.is_apple_collected(apple_id):
		return
	SaveState.collect_apple(apple_id)
	apples_changed.emit(SaveState.apples_in_level(apple_id.get_slice(":", 0)))

func add_banana() -> void:
	banana += 1
	bananas_changed.emit(banana)

func complete_level(level_id: String) -> void:
	completed_levels[level_id] = true
	level_completed.emit(level_id)

func is_level_completed(level_id: String) -> bool:
	return completed_levels.get(level_id, false)
