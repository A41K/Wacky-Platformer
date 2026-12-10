extends Node

var respawn_position: Vector2
var has_respawn_point: bool = false
var apples: int = 0
var banana: int = 0

signal apples_changed(count: int)
signal bananas_changed(count: int)

func set_respawn_point(position: Vector2) -> void:
	respawn_position = position
	has_respawn_point = true
	
func get_respawn_point(default_position: Vector2) -> Vector2:
	if has_respawn_point:
		return respawn_position
	return default_position

func clear_respawn_point() -> void:
	has_respawn_point = false

func add_apple() -> void:
	apples += 1
	apples_changed.emit(apples)

func add_banana() -> void:
	banana += 1
	bananas_changed.emit(banana)
