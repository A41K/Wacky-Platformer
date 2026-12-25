extends Label

func _ready() -> void:
	var level_name: String = GameController.level_name_of(self)
	text = "%d" % GameController.apples_in_level(level_name)
	GameController.apples_changed.connect(_on_apples_changed)

func _on_apples_changed(count: int) -> void:
	text = "%d" % count
