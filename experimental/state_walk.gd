extends State

@export var walk_duration_range: Vector2 = Vector2(2, 4)  # Duración del estado Walk
@export var animation_speed: float = 12.0  # Velocidad de la animación (frames por segundo)
@export var obstacle_check_distance: float = 2.0 
@onready var detector: RayCast3D = $"../../CollisionShape3D/Detector"

var walk_timer: float = 0.0
var direction: Vector3 = Vector3.ZERO
var frame_time: float = 0.0  # Temporizador interno para cambiar los frames
var current_frame: int = 0  # Frame actual de la animación

func enter(_previous_state: State) -> void:
	direction = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
	walk_timer = randf_range(walk_duration_range.x, walk_duration_range.y)
	
	# Configuración de animación
	owner.set_sprite_animation("walk")  # Cambiar a animación de caminar
	current_frame = 0
	frame_time = 0.0

func physics_update(delta: float) -> void:
	# Aplicar gravedad y movimiento
	if not owner.is_on_floor():
		owner.velocity.y += owner.gravity * delta
	owner.velocity.x = direction.x * owner.speed
	owner.velocity.z = direction.z * owner.speed
	detector.force_raycast_update()
	if detector.is_colliding():
		var normal = detector.get_collision_normal()
		normal = Vector3(normal.x, 0, normal.z).normalized()
		if normal.length() > 0:
			# Calcular nueva dirección evitando el obstáculo
			direction = direction.slide(normal).normalized()
			# Rotación aleatoria para evitar atascos
			direction = direction.rotated(Vector3.UP, randf_range(-PI/4, PI/4)).normalized()
			owner.look_at_direction(Vector2(direction.x, direction.z))

	# Actualizar la animación
	frame_time += delta
	if frame_time >= 1.0 / animation_speed:
		frame_time = 0.0
		current_frame = (current_frame + 1) % 64  # 8 filas x 8 columnas = 64 frames
		owner.update_sprite_frame(current_frame)

	# Reducir tiempo de caminar
	walk_timer -= delta
	if walk_timer <= 0:
		var random_value = randf()
		if random_value < 0.3:  # Probabilidad de explorar desde Walk
			transition.emit("StateExplore")
		elif random_value < 0.5:  # Probabilidad de saltar
			transition.emit("StateJump")
		else:
			transition.emit("StateIdleIa")
