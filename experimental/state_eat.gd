extends State

@export var eat_duration_range: Vector2 = Vector2(3, 5)  # Duración de la comida
@export var animation_speed: float = 8.0  # Velocidad de animación

var eat_timer: float = 0.0
var frame_time: float = 0.0
var current_frame: int = 0
var eating_target: Node3D = null
var eating_complete: bool = false

func enter(_previous_state: State) -> void:
	eating_target = owner.current_target
	eating_complete = false
	owner.set_sprite_animation("eating")
	eat_timer = randf_range(eat_duration_range.x, eat_duration_range.y)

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
	

func _consume_food():
	eating_complete = true
	if eating_target.has_method("break_grass"):
		eating_target.break_grass()
	transition.emit("StateIdleIa")
