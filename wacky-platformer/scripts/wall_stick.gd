extends Area2D

var _inside: Array[Player] = []


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	var p: Player = body as Player
	if p == null or p in _inside:
		return
	_inside.append(p)
	p.wall_zone_count += 1


func _on_body_exited(body: Node2D) -> void:
	var p: Player = body as Player
	if p == null or not (p in _inside):
		return
	_inside.erase(p)
	p.wall_zone_count = maxi(p.wall_zone_count - 1, 0)


func _exit_tree() -> void:
	for p: Player in _inside:
		if is_instance_valid(p):
			p.wall_zone_count = maxi(p.wall_zone_count - 1, 0)
	_inside.clear()
