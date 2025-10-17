class_name SprintingPlayerState
extends PlayerMovementState

@export var SPEED: float = 7.0
@export var ACCELERATION: float = 0.1
@export var DECELERATION: float = 0.25
@export var TOP_ANIM_SPEED: float = 1.6
@export var WEAPON_BOB_SPD: float = 8.0
@export var WEAPON_BOB_H: float = 2.5
@export var WEAPON_BOB_V: float = 1.5

func enter(_previous_state: State) -> void:
	ANIMATION.play("Sprinting", 0.5, 1.0)

func update(delta: float) -> void:
	PLAYER.update_gravity(delta)
	PLAYER.update_input(SPEED, ACCELERATION, DECELERATION)
	PLAYER.update_velocity()
	
	WEAPON.sway_weapon(delta, false)
	WEAPON._weapon_bob(delta,  WEAPON_BOB_SPD, WEAPON_BOB_H, WEAPON_BOB_V)
	
	set_animation_speed(PLAYER.velocity.length())
	
	if Input.is_action_just_released("sprint") or PLAYER.velocity.length() == 0:
		emit_signal("transition", "WalkingPlayerState")
		
	if Input.is_action_just_pressed("crouch") and PLAYER.is_on_floor():
		emit_signal("transition", "SlidingPlayerState")
		
	if Input.is_action_just_pressed("jump") and PLAYER.is_on_floor():
		emit_signal("transition", "JumpingPlayerState")
		
	if PLAYER.velocity.y < -3.0 and !PLAYER.is_on_floor():
		emit_signal("transition", "FallingPlayerState")

	if Input.is_action_just_pressed("attack") && WEAPON.WEAPON_TYPE && !WEAPON.is_attacking:
		WEAPON._attack()  



func set_animation_speed(spd: float) -> void:
	var alpha = spd / SPEED
	ANIMATION.speed_scale = lerp(1.0, TOP_ANIM_SPEED, alpha)
