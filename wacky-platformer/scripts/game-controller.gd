extends Node

var respawn_position: Vector2
var has_respawn_point: bool = false

func set_respawn_point(position: Vector2) -> void:
	respawn_position = position
	has_respawn_point = true
	
func get_respawn_point(default_position: Vector2) -> Vector2:
	if has_respawn_point:
		return respawn_position
	return default_position

func clear_respawn_point() -> void:
	has_respawn_point = false
