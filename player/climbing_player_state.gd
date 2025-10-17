class_name ClimbingPlayerState extends PlayerMovementState

@export var CLIMB_SPEED: float = 3.0
@export var CLIMB_ACCELERATION: float = 0.2

func enter(_previous_state: State) -> void:
	PLAYER.gravity = 0
	PLAYER.align_with_wall()

func exit() -> void:
	PLAYER.gravity = 12.0

func update(delta: float) -> void:
	handle_climb_input(delta)
	PLAYER.update_velocity()
	
	if Input.is_action_just_pressed("climb") and PLAYER.is_near_edge():
		if PLAYER.try_climb_up():
			emit_signal("transition", "IdlePlayerState")
			return
	
	if !is_climbing():
		transition_to_fallback_state()

func handle_climb_input(_delta):
	var input_dir = Input.get_vector("left", "right", "back", "forward")
	
	# Corrección final de direcciones
	var wall_normal = PLAYER.climb_detector.get_collision_normal()
	var wall_right = Vector3.UP.cross(wall_normal).normalized()  # Producto cruzado invertido
	
	# Dirección corregida (input.x positivo = derecha real)
	var move_direction = (wall_right * input_dir.x) + (Vector3.UP * input_dir.y)
	move_direction = move_direction.normalized()
	
	PLAYER.velocity = PLAYER.velocity.lerp(move_direction * CLIMB_SPEED, CLIMB_ACCELERATION)

func is_climbing() -> bool:
	return PLAYER.is_climbing_possible() and Input.is_action_pressed("climb")

func transition_to_fallback_state():
	if PLAYER.is_on_floor():
		emit_signal("transition", "IdlePlayerState")
	else:
		emit_signal("transition", "FallingPlayerState")
