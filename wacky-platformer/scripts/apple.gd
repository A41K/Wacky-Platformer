extends Area2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var collected: bool = false
var apple_id: String = ""

func _ready() -> void:
	add_to_group("apple")
	apple_id = _make_apple_id()

	if SaveState.is_apple_collected(apple_id):
		collected = true
		set_deferred("monitoring", false)
		sprite.play("default")
		return

	body_entered.connect(_on_body_entered)
	sprite.play("default")

func _make_apple_id() -> String:
	var level: Node = owner if owner != null else get_tree().current_scene
	if level == null:
		return str(name)
	var level_name: String = level.scene_file_path.get_file().get_basename()
	return "%s:%s" % [level_name, level.get_path_to(self)]

func _on_body_entered(body: Node2D) -> void:
	if collected or not body.is_in_group("player"):
		return
	collected = true
	GameController.add_apple(apple_id)
	set_deferred("monitoring", false)
	sprite.play("Collected")
	await sprite.animation_finished
	queue_free()
