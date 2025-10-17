class_name WalkingPlayerState extends PlayerMovementState


@export var SPEED: float = 5.0
@export var ACCELERATION: float = 0.1
@export var DECELERATION: float = 0.25
@export var TOP_ANIM_SPEED: float = 2.2
@export var WEAPON_BOB_SPD: float = 6.0
@export var WEAPON_BOB_H: float = 2.0
@export var WEAPON_BOB_V: float = 1.0

func enter(_previous_state: State) -> void:
	if ANIMATION.is_playing() and ANIMATION.current_animation == "JumpEnd":
		await ANIMATION.animation_finished
		ANIMATION.play("Walking", -1.0, 1.0)
	else:
		ANIMATION.play("Walking", -1.0, 1.0)

func exit() -> void:
	ANIMATION.speed_scale = 1.0

func update(delta: float) -> void:
	PLAYER.update_gravity(delta)
	PLAYER.update_input(SPEED, ACCELERATION, DECELERATION)
	PLAYER.update_velocity()
	
	WEAPON.sway_weapon(delta, false)
	WEAPON._weapon_bob(delta,  WEAPON_BOB_SPD, WEAPON_BOB_H, WEAPON_BOB_V)
	
	set_animation_speed(PLAYER.velocity.length())
	
	if Input.is_action_just_pressed("sprint") and PLAYER.is_on_floor():
		emit_signal("transition", "SprintingPlayerState")
		
	if Input.is_action_just_pressed("crouch") and PLAYER.is_on_floor():
		emit_signal("transition", "CrouchingPlayerState")

	if PLAYER.velocity.length() == 0.0:
		emit_signal("transition", "IdlePlayerState")
		
	if Input.is_action_just_pressed("jump") and PLAYER.is_on_floor():
		emit_signal("transition", "JumpingPlayerState")
		
	if PLAYER.velocity.y < -3.0 and !PLAYER.is_on_floor():
		emit_signal("transition", "FallingPlayerState")

	if Input.is_action_just_pressed("attack") && WEAPON.can_attack && WEAPON.WEAPON_TYPE:
		WEAPON._melee_attack() if WEAPON.WEAPON_TYPE.is_melee else WEAPON.start_charging()

	if Input.is_action_pressed("climb") and PLAYER.is_near_climbable:
		emit_signal("transition", "ClimbingPlayerState")


func set_animation_speed(spd: float) -> void:
	var alpha = spd / SPEED
	ANIMATION.speed_scale = lerp(1.0, TOP_ANIM_SPEED, alpha)
