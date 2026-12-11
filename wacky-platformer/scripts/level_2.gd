extends Area2D

@export var level_id: String = "level_2"

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		SaveState.complete_level(level_id)
		GameController.clear_respawn_point()
		get_tree().change_scene_to_file("res://scenes/level_select.tscn")
