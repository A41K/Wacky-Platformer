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

const WALL_CHECK_DISTANCE: float = 2.0
const WALL_CLING_SPEED: float = 6.0 
const WALL_SLIDE_SPEED: float = 40.0 
const WALL_CLING_TIME: float = 0.2 
const WALL_RAMP_TIME: float = 0.8 
const WALL_GRAB_DECEL: float = 2000.0 
const WALL_PRESS_SPEED: float = 40.0 
const WALL_PRESS_ACCEL: float = 1200.0
const WALL_HOLD_GRACE: float = 0.12 
const WALL_JUMP_PUSH: float = 210.0
const WALL_JUMP_LOCK: float = 0.18 
const WALL_COYOTE_TIME: float = 0.1

var spawn_position: Vector2
var is_wall_sticking: bool = false
var wall_zone_count: int = 0 
var wall_normal_x: float = 0.0

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var wall_coyote: float = 0.0
var wall_hold: float = 0.0
var wall_time: float = 0.0
var wall_jump_lock: float = 0.0

var _wall_probe: KinematicCollision2D = KinematicCollision2D.new()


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
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	wall_coyote = 0.0
	wall_hold = 0.0
	wall_time = 0.0
	wall_jump_lock = 0.0


func _physics_process(delta: float) -> void:
	var x_input: float = Input.get_axis("left", "right")
	var on_floor: bool = is_on_floor()

	coyote_timer = COYOTE_TIME if on_floor else maxf(coyote_timer - delta, 0.0)
	jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)
	wall_jump_lock = maxf(wall_jump_lock - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME

	var wall_dir: int = _detect_wall(x_input, on_floor)
	if wall_dir != 0:
		wall_normal_x = -float(wall_dir)
		wall_coyote = WALL_COYOTE_TIME
	else:
		wall_coyote = maxf(wall_coyote - delta, 0.0)

	var pressing_wall: bool = wall_dir != 0 and signf(x_input) == float(wall_dir)
	wall_hold = WALL_HOLD_GRACE if pressing_wall else maxf(wall_hold - delta, 0.0)
	is_wall_sticking = wall_dir != 0 and not on_floor and velocity.y >= 0.0 and wall_hold > 0.0

	if is_wall_sticking:
		_wall_slide(delta, wall_dir)
	else:
		wall_time = 0.0
		_move_horizontal(delta, x_input, on_floor)
		_apply_gravity(delta)

	if jump_buffer_timer > 0.0:
		if on_floor or coyote_timer > 0.0:
			velocity.y = jump_height
			jump_buffer_timer = 0.0
			coyote_timer = 0.0
		elif wall_coyote > 0.0:
			velocity.y = jump_height
			velocity.x = wall_normal_x * WALL_JUMP_PUSH
			wall_jump_lock = WALL_JUMP_LOCK
			jump_buffer_timer = 0.0
			wall_coyote = 0.0
			wall_hold = 0.0
			is_wall_sticking = false

	_head_nudge()
	_ledge_hop(x_input)

	move_and_slide()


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


func _wall_slide(delta: float, wall_dir: int) -> void:
	wall_time += delta
	var ramp: float = smoothstep(0.0, WALL_RAMP_TIME, wall_time - WALL_CLING_TIME)
	var target_fall: float = lerpf(WALL_CLING_SPEED, WALL_SLIDE_SPEED, ramp)
	velocity.y = move_toward(velocity.y, target_fall, WALL_GRAB_DECEL * delta)
	velocity.x = move_toward(velocity.x, float(wall_dir) * WALL_PRESS_SPEED, WALL_PRESS_ACCEL * delta)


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
	if velocity.y <= -30.0 or absf(velocity.x) <= 5.0:
		return
	if signf(x_input) != signf(velocity.x):
		return
	if velocity.x < 0.0 and _hit(left_ledge_hop) and not _hit(left_ledge_hop2):
		velocity.y = jump_height / 3.25
	elif velocity.x > 0.0 and _hit(right_ledge_hop) and not _hit(right_ledge_hop2):
		velocity.y = jump_height / 3.25


func _hit(ray: RayCast2D) -> bool:
	return ray != null and ray.is_colliding()
