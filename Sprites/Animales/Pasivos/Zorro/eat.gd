extends State

@export var eat_duration_range: Vector2 = Vector2(3, 5)  # Duración de la comida
@export var animation_speed: float = 8.0  # Velocidad de animación

var eat_timer: float = 0.0
var frame_time: float = 0.0
var current_frame: int = 0

func enter(_previous_state: State) -> void:
	print("El pollo está comiendo.")
	owner.velocity = Vector3.ZERO  # Detener movimiento
	owner.set_sprite_animation("eating")  # Nueva animación
	eat_timer = randf_range(eat_duration_range.x, eat_duration_range.y)
	current_frame = 0
	frame_time = 0.0

func physics_update(delta: float) -> void:
	# Aplicar gravedad
	if not owner.is_on_floor():
		owner.velocity.y += owner.gravity * delta
	
	# Actualizar animación
	frame_time += delta
	if frame_time >= 1.0 / animation_speed:
		frame_time = 0.0
		current_frame = (current_frame + 1) % 24  # Ejemplo: 3 filas x 8 columnas = 24 frames
		owner.update_sprite_frame(current_frame)
	
	# Temporizador para transición
	eat_timer -= delta
	if eat_timer <= 0:
		var random_value = randf()
		if random_value < 0.7:  # 70% de volver a Idle
			transition.emit("Idle")
		elif random_value < 0.85:  # 15% de caminar
			transition.emit("Walk")
		else:  # 15% de reposar
			transition.emit("Rest")
