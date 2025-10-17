class_name CrouchingPlayerState
extends PlayerMovementState

@export var SPEED: float = 2.0
@export var ACCELERATION: float = 0.1
@export var DECELERATION: float = 0.25
@export_range(1, 6, 0.1) var CROUCH_SPEED: float = 4.0
@export var WEAPON_BOB_SPD: float = 2.0
@export var WEAPON_BOB_H: float = 1.5
@export var WEAPON_BOB_V: float = 0.7

@onready var CROUCH_SHAPECAST: ShapeCast3D = %ShapeCast3D

var RELEASED: bool = false

func enter(previous_state: State) -> void:
	ANIMATION.speed_scale = 1.0
	if previous_state.name != "SlidingPlayerState":
		ANIMATION.play("Crouch", -1.0, CROUCH_SPEED)
	else:
		ANIMATION.current_animation = "Crouch"
		ANIMATION.seek(1.0, true)

func exit() -> void:
	RELEASED = false

func update(delta: float) -> void:
	PLAYER.update_gravity(delta)
	PLAYER.update_input(SPEED, ACCELERATION, DECELERATION)
	PLAYER.update_velocity()
	
	WEAPON.sway_weapon(delta, false)
	WEAPON._weapon_bob(delta,  WEAPON_BOB_SPD, WEAPON_BOB_H, WEAPON_BOB_V)
	
	
	if Input.is_action_just_released("crouch"):
		uncrouch()
	elif not Input.is_action_pressed("crouch") and not RELEASED:
		RELEASED = true
		uncrouch()
	if Input.is_action_just_pressed("attack") && WEAPON.WEAPON_TYPE && !WEAPON.is_attacking:
		WEAPON._attack()  

	if Input.is_action_pressed("climb") and PLAYER.is_near_climbable:
		emit_signal("transition", "ClimbingPlayerState")

func uncrouch() -> void:
	if not CROUCH_SHAPECAST.is_colliding():
		ANIMATION.play("Crouch", -1.0, -CROUCH_SPEED, true)
		await ANIMATION.animation_finished
		if PLAYER.velocity.length() == 0:
			emit_signal("transition", "IdlePlayerState")
		else:
			emit_signal("transition", "WalkingPlayerState")
