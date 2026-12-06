extends Label

func _ready() -> void:
	text = ": %d" % GameController.apples
	GameController.apples_changed.connect(_on_apples_changed)

func _on_apples_changed(count: int) -> void:
	text = ": %d" % count
