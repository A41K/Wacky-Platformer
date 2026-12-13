class_name Player extends CharacterBody2D

@onready var CoyoteTimer: Timer = $CoyoteTimer
@onready var JumpBufferTimer: Timer = $JumpBufferTimer

const TOUCH_LEFT_MAX: float = 0.35
const TOUCH_RIGHT_MIN: float = 0.65

var coyote_time_activated: bool = false
var spawn_position: Vector2


func _ready() -> void:
	add_to_group("player")
	spawn_position = global_position
	global_position = GameController.get_respawn_point(spawn_position)

func respawn() -> void:
	global_position = GameController.get_respawn_point(spawn_position)
	velocity = Vector2.ZERO
	gravity = 20.0
	coyote_time_activated = false
	is_wall_sticking = false
	CoyoteTimer.stop()
	JumpBufferTimer.stop()

var jump_height: float = -275.0
var gravity: float = 16.0
const max_gravity: float = 14

var is_wall_sticking: bool = false
var ledge_hop_used: bool = false

const max_speed: float = 225
const acceleration: float = 12
const friction: float = 14

const WALL_SLIDE_SPEED: float = 25.0
const WALL_SLIDE_ACCEL: float = 900
const WALL_JUMP_PUSH: float = 200.0
const WALL_JUMP_LOCK: float = 0.15
const WALL_COYOTE_TIME: float = 0.1
const WALL_CLING_TIME: float = 0.25

var wall_zone_count: int = 0
var wall_normal_x: float = 0.0
var wall_coyote: float = 0.0
var wall_jump_lock: float = 0.0
var wall_cling_timer: float = 0.0

func _physics_process(delta: float) -> void:
	var x_input: float = Input.get_action_strength("right") - Input.get_action_strength("left")
	var velocity_weight: float = delta * (acceleration if x_input else friction)
	
	var touching_wall: bool = wall_zone_count > 0 and is_on_wall() and not is_on_floor()
	if touching_wall:
		wall_normal_x = get_wall_normal().x
		wall_coyote = WALL_COYOTE_TIME
	else:
		wall_coyote = max(wall_coyote - delta, 0.0)
	is_wall_sticking = touching_wall and velocity.y >= 0.0
	if not is_wall_sticking:
		wall_cling_timer = WALL_CLING_TIME
	else:
		wall_cling_timer = max(wall_cling_timer - delta, 0.0)
	
	if wall_jump_lock > 0.0:
		wall_jump_lock -= delta
	else:
		velocity.x = lerp(velocity.x, x_input * max_speed, velocity_weight)

	if is_on_floor():
		coyote_time_activated = false
		gravity = lerp(gravity, 12.0, 12.0 * delta)
	elif not is_wall_sticking:
		if CoyoteTimer.is_stopped() and !coyote_time_activated:
			CoyoteTimer.start()
			coyote_time_activated = true
		
		if Input.is_action_just_released("jump") or is_on_ceiling():
			velocity.y *= 0.5
		
		gravity = lerp(gravity, max_gravity, 12.0 * delta)
		
	if Input.is_action_just_pressed("jump"):
		if JumpBufferTimer.is_stopped():
			JumpBufferTimer.start()
			
	if !JumpBufferTimer.is_stopped():
		if wall_coyote > 0.0 and not is_on_floor():
			velocity.y = jump_height
			velocity.x = wall_normal_x * WALL_JUMP_PUSH
			wall_jump_lock = WALL_JUMP_LOCK
			wall_coyote = 0.0
			is_wall_sticking = false
			JumpBufferTimer.stop()
			CoyoteTimer.stop()
			coyote_time_activated = true
		elif !CoyoteTimer.is_stopped() or is_on_floor():
			velocity.y = jump_height
			JumpBufferTimer.stop()
			CoyoteTimer.stop()
			coyote_time_activated = true
		
	if velocity.y < jump_height/2.0:
		var head_collision: Array = [$Left_HeadNudge.is_colliding(), $Left_HeadNudge2.is_colliding(), $Right_HeadNudge.is_colliding(), $Right_HeadNudge2.is_colliding()]
		if head_collision.count(true) == 1:
			if head_collision[0]:
				global_position.x += 1.75
			if head_collision[2]:
				global_position.x -= 1.75
	
	if velocity.y > -30 and velocity.x < -5 and abs(velocity.x) > 3:
		if velocity.x < 0 and $Left_LedgeHop.is_colliding() and !$Left_LedgeHop2.is_colliding() and velocity.x < 0:
			velocity.y += jump_height / 3.25
		elif velocity.x > 0 and $Right_LedgeHop.is_colliding() and !$Right_LedgeHop2.is_colliding() and velocity.x > 0:
			velocity.y += jump_height / 3.25
	
	if is_wall_sticking:
		var target_speed: float = 5.0 if wall_cling_timer > 0.0 else WALL_SLIDE_SPEED
		velocity.y = move_toward(velocity.y, target_speed, WALL_SLIDE_ACCEL * delta)
	else:
		velocity.y += gravity
	
	move_and_slide()
