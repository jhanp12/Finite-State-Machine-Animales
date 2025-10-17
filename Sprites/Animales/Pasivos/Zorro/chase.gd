extends State

@export var chase_animation_speed: float = 15.0
@export var chase_animation_row: int = 3
@export var abandon_range: float = 8.0  # Rango para dejar de perseguir

var current_prey: Node3D
var chase_frame_time: float = 0.0
var chase_current_frame: int = 0

func enter(_previous_state: State) -> void:
	print("Iniciando persecución!")
	current_prey = owner.current_target
	owner.area_hunt_collision.disabled = true  # Desactiva detección mientras persigue
	owner.set_sprite_animation("chase")
	chase_frame_time = 0.0
	chase_current_frame = 0

func physics_update(delta: float) -> void:
	if !is_instance_valid(current_prey):
		owner.current_target = null
		transition.emit("Explore")
		return
	
	var distance = owner.global_position.distance_to(current_prey.global_position)
	
	# Transición a Attack si está en rango
	if distance <= owner.attack_range:
		transition.emit("Attack")
		return
	
	# Abandonar persecución si está muy lejos
	if distance > abandon_range:
		owner.current_target = null
		transition.emit("Explore")
		return
	
	# Movimiento hacia la presa
	owner.navigation_agent_3d.target_position = current_prey.global_position
	var next_pos = owner.navigation_agent_3d.get_next_path_position()
	var direction = (next_pos - owner.global_position).normalized()
	
	owner.velocity.x = direction.x * owner.chase_speed
	owner.velocity.z = direction.z * owner.chase_speed
	owner.look_at_direction(Vector2(direction.x, direction.z))
	
	# Animación
	chase_frame_time += delta
	if chase_frame_time >= 1.0 / chase_animation_speed:
		chase_frame_time = 0.0
		chase_current_frame = (chase_current_frame + 1) % 8
		owner.update_sprite_frame(chase_current_frame + (8 * chase_animation_row))
	
	owner.move_and_slide()

func exit() -> void:
	owner.area_hunt_collision.disabled = false  # Reactiva detección al salir
