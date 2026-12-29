class_name Player extends CharacterBody2D

@onready var left_head_nudge: RayCast2D = get_node_or_null("Left_HeadNudge") as RayCast2D
@onready var left_head_nudge2: RayCast2D = get_node_or_null("Left_HeadNudge2") as RayCast2D
@onready var right_head_nudge: RayCast2D = get_node_or_null("Right_HeadNudge") as RayCast2D
@onready var right_head_nudge2: RayCast2D = get_node_or_null("Right_HeadNudge2") as RayCast2D
@onready var left_ledge_hop: RayCast2D = get_node_or_null("Left_LedgeHop") as RayCast2D
@onready var left_ledge_hop2: RayCast2D = get_node_or_null("Left_LedgeHop2") as RayCast2D
@onready var right_ledge_hop: RayCast2D = get_node_or_null("Right_LedgeHop") as RayCast2D
@onready var right_ledge_hop2: RayCast2D = get_node_or_null("Right_LedgeHop2") as RayCast2D

const MAX_SPEED: float = 225.0
const GROUND_ACCEL: float = 1700.0
const GROUND_FRICTION: float = 1900.0
const AIR_ACCEL: float = 1200.0
const AIR_FRICTION: float = 450.0
const TURN_MULT: float = 1.6

var jump_height: float = -275.0
const GRAVITY_UP: float = 840.0
const GRAVITY_DOWN: float = 1150.0
const MAX_FALL_SPEED: float = 420.0
const JUMP_CUT_MULT: float = 2.4
const APEX_THRESHOLD: float = 45.0
const APEX_GRAVITY_MULT: float = 0.55
const COYOTE_TIME: float = 0.1
const JUMP_BUFFER_TIME: float = 0.12

const CLING_SPEED: float = 120.0
const CLING_ACCEL: float = 1000.0
const CLING_FRICTION: float = 1400.0
const CLING_REJOIN_TIME: float = 0.25
const CLING_JUMP_SPEED: float = 180.0

const ROOF_SPEED: float = 140.0
const ROOF_ACCEL: float = 1100.0
const ROOF_FRICTION: float = 1500.0
const ROOF_PULL_SPEED: float = 40.0
const ROOF_PULL_ACCEL: float = 1500.0
const ROOF_DROP_SPEED: float = 40.0

const WALL_CHECK_DISTANCE: float = 2.0
const WALL_JUMP_PUSH: float = 210.0
const WALL_JUMP_LOCK: float = 0.18
const WALL_COYOTE_TIME: float = 0.1

var spawn_position: Vector2
var is_wall_sticking: bool = false
var is_roof_sticking: bool = false
var wall_zone_count: int = 0
var roof_zone_count: int = 0
var wall_normal_x: float = 0.0

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var wall_coyote: float = 0.0
var wall_jump_lock: float = 0.0
var cling_cooldown: float = 0.0
var ledge_hop_used: bool = false

var _wall_probe: KinematicCollision2D = KinematicCollision2D.new()
var _up_action: StringName = &"up" if InputMap.has_action("up") else &"ui_up"
var _down_action: StringName = &"down" if InputMap.has_action("down") else &"ui_down"


func _ready() -> void:
	add_to_group("player")
	for ray: RayCast2D in [left_head_nudge, left_head_nudge2, right_head_nudge, right_head_nudge2,
			left_ledge_hop, left_ledge_hop2, right_ledge_hop, right_ledge_hop2]:
		if ray == null:
			push_warning("[Player] A head-nudge / ledge-hop RayCast2D is missing; check the node names.")
			break
	spawn_position = global_position
	global_position = GameController.get_respawn_point(spawn_position)


func respawn() -> void:
	global_position = GameController.get_respawn_point(spawn_position)
	velocity = Vector2.ZERO
	is_wall_sticking = false
	is_roof_sticking = false
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	wall_coyote = 0.0
	wall_jump_lock = 0.0
	cling_cooldown = 0.0
	ledge_hop_used = false


func _physics_process(delta: float) -> void:
	var x_input: float = Input.get_axis("left", "right")
	var y_input: float = Input.get_axis(_up_action, _down_action)
	var on_floor: bool = is_on_floor()

	coyote_timer = COYOTE_TIME if on_floor else maxf(coyote_timer - delta, 0.0)
	if on_floor:
		ledge_hop_used = false
	jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)
	wall_jump_lock = maxf(wall_jump_lock - delta, 0.0)
	cling_cooldown = maxf(cling_cooldown - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME

	var wall_dir: int = _detect_wall(x_input, on_floor)
	if wall_dir != 0:
		wall_normal_x = -float(wall_dir)
		wall_coyote = WALL_COYOTE_TIME
	else:
		wall_coyote = maxf(wall_coyote - delta, 0.0)

	var can_stick: bool = cling_cooldown <= 0.0 and (not on_floor or y_input < 0.0)
	is_wall_sticking = wall_zone_count > 0 and can_stick
	is_roof_sticking = roof_zone_count > 0 and can_stick and not is_wall_sticking

	if is_roof_sticking and y_input > 0.5:
		is_roof_sticking = false
		cling_cooldown = CLING_REJOIN_TIME

	if is_wall_sticking:
		_cling_move(delta, Vector2(x_input, y_input))
	elif is_roof_sticking:
		_roof_move(delta, x_input)
	else:
		_move_horizontal(delta, x_input, on_floor)
		_apply_gravity(delta)

	if jump_buffer_timer > 0.0:
		if is_roof_sticking:
			velocity.y = ROOF_DROP_SPEED
			velocity.x = x_input * CLING_JUMP_SPEED
			jump_buffer_timer = 0.0
			cling_cooldown = CLING_REJOIN_TIME
			is_roof_sticking = false
		elif on_floor or coyote_timer > 0.0:
			velocity.y = jump_height
			jump_buffer_timer = 0.0
			coyote_timer = 0.0
			cling_cooldown = CLING_REJOIN_TIME
		elif wall_coyote > 0.0:
			velocity.y = jump_height
			velocity.x = wall_normal_x * WALL_JUMP_PUSH
			wall_jump_lock = WALL_JUMP_LOCK
			jump_buffer_timer = 0.0
			wall_coyote = 0.0
			cling_cooldown = CLING_REJOIN_TIME
			is_wall_sticking = false
		elif is_wall_sticking:
			velocity.y = jump_height
			velocity.x = x_input * CLING_JUMP_SPEED
			jump_buffer_timer = 0.0
			cling_cooldown = CLING_REJOIN_TIME
			is_wall_sticking = false

	_head_nudge()
	_ledge_hop(x_input)

	move_and_slide()


func _cling_move(delta: float, input_dir: Vector2) -> void:
	var dir: Vector2 = input_dir.limit_length(1.0)
	var rate: float = CLING_ACCEL if dir != Vector2.ZERO else CLING_FRICTION
	velocity = velocity.move_toward(dir * CLING_SPEED, rate * delta)


func _roof_move(delta: float, x_input: float) -> void:
	var rate: float = ROOF_ACCEL if x_input != 0.0 else ROOF_FRICTION
	velocity.x = move_toward(velocity.x, x_input * ROOF_SPEED, rate * delta)
	velocity.y = move_toward(velocity.y, -ROOF_PULL_SPEED, ROOF_PULL_ACCEL * delta)


func _move_horizontal(delta: float, x_input: float, on_floor: bool) -> void:
	var rate: float
	if x_input != 0.0:
		rate = GROUND_ACCEL if on_floor else AIR_ACCEL
		if velocity.x != 0.0 and signf(x_input) != signf(velocity.x):
			rate *= TURN_MULT
	else:
		rate = GROUND_FRICTION if on_floor else AIR_FRICTION

	if wall_jump_lock > 0.0:
		rate *= lerpf(1.0, 0.08, wall_jump_lock / WALL_JUMP_LOCK)

	velocity.x = move_toward(velocity.x, x_input * MAX_SPEED, rate * delta)


func _apply_gravity(delta: float) -> void:
	var g: float = GRAVITY_DOWN
	if velocity.y < 0.0:
		g = GRAVITY_UP
		if not Input.is_action_pressed("jump"):
			g *= JUMP_CUT_MULT
	if absf(velocity.y) < APEX_THRESHOLD and Input.is_action_pressed("jump"):
		g *= APEX_GRAVITY_MULT
	velocity.y = minf(velocity.y + g * delta, MAX_FALL_SPEED)


func _detect_wall(x_input: float, on_floor: bool) -> int:
	if wall_zone_count <= 0 or on_floor:
		return 0
	var first: int = -1 if x_input < 0.0 else 1
	if _wall_on_side(first):
		return first
	if _wall_on_side(-first):
		return -first
	return 0


func _wall_on_side(dir: int) -> bool:
	if not test_move(global_transform, Vector2(dir * WALL_CHECK_DISTANCE, 0.0), _wall_probe):
		return false
	return absf(_wall_probe.get_normal().x) > 0.9


func _head_nudge() -> void:
	if velocity.y >= jump_height / 2.0:
		return
	var hits: Array[bool] = [
		_hit(left_head_nudge), _hit(left_head_nudge2),
		_hit(right_head_nudge), _hit(right_head_nudge2),
	]
	if hits.count(true) == 1:
		if hits[0]:
			global_position.x += 1.75
		if hits[2]:
			global_position.x -= 1.75


func _ledge_hop(x_input: float) -> void:
	if ledge_hop_used or is_wall_sticking or is_roof_sticking:
		return
	if velocity.y <= -30.0 or absf(velocity.x) <= 5.0:
		return
	if signf(x_input) != signf(velocity.x):
		return
	if velocity.x < 0.0 and _hit(left_ledge_hop) and not _hit(left_ledge_hop2):
		velocity.y = jump_height / 3.25
		ledge_hop_used = true
	elif velocity.x > 0.0 and _hit(right_ledge_hop) and not _hit(right_ledge_hop2):
		velocity.y = jump_height / 3.25
		ledge_hop_used = true


func _hit(ray: RayCast2D) -> bool:
	return ray != null and ray.is_colliding()
