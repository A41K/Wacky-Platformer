extends StaticBody2D

func _ready() -> void:
	GameController.apples_changed.connect(_on_apples_changed)
	_check_on_load.call_deferred()

func _all_apples_collected() -> bool:
	var apples: Array[Node] = get_tree().get_nodes_in_group("apple")
	if apples.is_empty():
		return false
	return apples.all(func(apple: Node) -> bool: return apple.collected)

func _check_on_load() -> void:
	if _all_apples_collected():
		GameController.apples_changed.disconnect(_on_apples_changed)
		queue_free()

func _on_apples_changed(_count: int) -> void:
	if _all_apples_collected():
		_open()

func _open() -> void:
	GameController.apples_changed.disconnect(_on_apples_changed)
	collision_layer = 0
	collision_mask = 0
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)
