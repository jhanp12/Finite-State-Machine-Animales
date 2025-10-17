class_name IdlePlayerState extends PlayerMovementState

@onready var SPEED: float = 5.0
@onready var ACCELERATION: float = 0.1
@onready var DECELERATION: float = 0.25

func enter(_previous_state) -> void:
	if ANIMATION.is_playing() and ANIMATION.current_animation == "JumpEnd":
		await ANIMATION.animation_finished
		ANIMATION.pause()
	else:
		ANIMATION.pause()

func update(delta):
	PLAYER.update_gravity(delta)
	PLAYER.update_input(SPEED, ACCELERATION, DECELERATION)
	PLAYER.update_velocity()
	
	WEAPON.sway_weapon(delta, true)

	if Input.is_action_just_pressed("crouch") and PLAYER.is_on_floor():
		emit_signal("transition", "CrouchingPlayerState")

	if PLAYER.velocity.length() > 0.0 and PLAYER.is_on_floor():
		emit_signal("transition", "WalkingPlayerState")

	if Input.is_action_just_pressed("jump") and PLAYER.is_on_floor():
		emit_signal("transition", "JumpingPlayerState")

	if PLAYER.velocity.y < -3.0 and !PLAYER.is_on_floor():
		emit_signal("transition", "FallingPlayerState")
		
	if Input.is_action_pressed("climb") and PLAYER.is_near_climbable:
		emit_signal("transition", "ClimbingPlayerState")
		
	if Input.is_action_just_pressed("attack") && WEAPON.can_attack && WEAPON.WEAPON_TYPE:
		WEAPON._melee_attack() if WEAPON.WEAPON_TYPE.is_melee else WEAPON.start_charging()
