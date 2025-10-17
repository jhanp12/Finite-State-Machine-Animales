extends State

@export var explore_duration_range: Vector2 = Vector2(5, 10)
@export var direction_change_interval: float = 2.0
@export var explore_animation_speed: float = 10.0
@export var obstacle_check_distance: float = 2.0

@onready var detector: RayCast3D = $"../../CollisionShape3D/Detector"

var explore_frame_time: float = 0.0
var explore_current_frame: int = 0
var explore_current_row: int = 1
var explore_timer: float = 0.0
var direction_timer: float = 0.0
var direction: Vector3 = Vector3.ZERO

func enter(_previous_state: State) -> void:
	
	explore_timer = randf_range(explore_duration_range.x, explore_duration_range.y)
	direction_timer = 0.0
	owner.set_sprite_animation("explore") 
	explore_current_frame = 0
	explore_frame_time = 0.0

func physics_update(delta: float) -> void:
	if owner.current_target:
		transition.emit("StateEat")
		return

	# Cambiar dirección con detección de obstáculos
	direction_timer -= delta
	if direction_timer <= 0:
		var new_direction = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
		
		# Rotar el pollo y el RayCast primero
		owner.look_at_direction(Vector2(new_direction.x, new_direction.z))
		
		# Verificar colisión con el RayCast actual
		detector.force_raycast_update()
		if detector.is_colliding():
			var normal = detector.get_collision_normal()
			# Aplanar y normalizar la normal
			normal = Vector3(normal.x, 0, normal.z).normalized()
			# Calcular nueva dirección evitando obstáculo
			new_direction = new_direction.slide(normal).normalized()
			# Reorientar después del ajuste
			owner.look_at_direction(Vector2(new_direction.x, new_direction.z))
		
		direction = new_direction
		direction_timer = direction_change_interval

	# Aplicar movimiento
	owner.velocity.x = direction.x * owner.speed
	owner.velocity.z = direction.z * owner.speed
	owner.move_and_slide()

	# Transición de estado
	explore_timer -= delta
	if explore_timer <= 0:
		handle_state_transition()
			
	# Animación
	update_explore_animation(delta)

func handle_state_transition():
	var random_value = randf()
	if random_value < 0.3:
		transition.emit("StateEat")
	else:
		transition.emit("StateIdleIa")

func update_explore_animation(delta: float):
	explore_frame_time += delta
	if explore_frame_time >= 1.0 / explore_animation_speed:
		explore_frame_time = 0.0
		explore_current_frame = (explore_current_frame + 1) % 8
		owner.update_sprite_frame(explore_current_frame + 8 * explore_current_row)
