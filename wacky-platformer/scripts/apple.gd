extends Area2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var collected: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	add_to_group("apple")
	sprite.play("default")

func _on_body_entered(body: Node2D) -> void:
	if collected or not body.is_in_group("player"):
		return
	collected = true
	GameController.add_apple()
	set_deferred("monitoring", false)
	sprite.play("Collected")
	await sprite.animation_finished
	queue_free()
