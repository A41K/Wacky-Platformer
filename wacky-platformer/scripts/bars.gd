extends StaticBody2D

func _ready() -> void:
	GameController.apples_changed.connect(_on_apples_changed)

func _on_apples_changed(_count: int) -> void:
	var all_collected: bool = get_tree().get_nodes_in_group("apple").all(
		func(apple: Node) -> bool: return apple.collected
	)
	if all_collected:
		_open()

func _open() -> void:
	GameController.apples_changed.disconnect(_on_apples_changed)
	collision_layer = 0
	collision_mask = 0
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)
