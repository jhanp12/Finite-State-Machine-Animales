extends State

@export var rest_duration_range: Vector2 = Vector2(3, 6)  # Tiempo mínimo y máximo de reposo
@export var animation_speed: float = 10.0  # Velocidad de la animación (frames por segundo)

var rest_timer: float = 0.0
var frame_time: float = 0.0  # Temporizador interno para cambiar los frames
var current_frame: int = 0  # Frame actual de la animación

func enter(_previous_state: State) -> void:
	print("Entrando al estado Rest.")
	owner.velocity = Vector3.ZERO  # Detener todo movimiento
	
	# Configurar animación de reposo
	owner.set_sprite_animation("rest")  # Cambiar a animación de descanso
	current_frame = 0
	frame_time = 0.0
	
	# Establecer un temporizador aleatorio para la duración del estado
	rest_timer = randf_range(rest_duration_range.x, rest_duration_range.y)

func physics_update(delta: float) -> void:
	# Aplicar gravedad
	if not owner.is_on_floor():
		owner.velocity.y += owner.gravity * delta
	owner.move_and_slide()

	# Actualizar la animación
	frame_time += delta
	if frame_time >= 1.0 / animation_speed:
		frame_time = 0.0
		current_frame = (current_frame + 1) % 48  # 6 filas x 8 columnas = 48 frames
		owner.update_sprite_frame(current_frame)

	# Reducir el temporizador y decidir transición
	rest_timer -= delta
	if rest_timer <= 0:
		print("El pollo ha terminado de descansar.")
		var random_value = randf()
		if random_value < 0.02:  
			transition.emit("Rest")  # Reposar nuevamente
		else:
			transition.emit("Idle")  # Volver al estado Idle
