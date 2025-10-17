extends State

@export var walk_duration_range: Vector2 = Vector2(2, 4)
@export var animation_speed: float = 12.0
@export var walk_target_radius: float = 5.0  # Radio menor para caminata

@onready var nav_agent: NavigationAgent3D = $"../../NavigationAgent3D"
@onready var navigation_region: NavigationRegion3D = get_tree().get_first_node_in_group("navigation")

var walk_timer: float = 0.0
var current_frame: int = 0
var frame_time: float = 0.0

func enter(_previous_state: State) -> void:
	print("Entrando al estado Walk.")
	walk_timer = randf_range(walk_duration_range.x, walk_duration_range.y)
	owner.set_sprite_animation("walk")
	set_navigation_target()
	current_frame = 0
	frame_time = 0.0

func set_navigation_target():
	var nav_map = navigation_region.get_navigation_map()
	var random_point = NavigationServer3D.map_get_closest_point(
		nav_map,
		owner.global_position + Vector3(
			randf_range(-walk_target_radius, walk_target_radius),
			0,
			randf_range(-walk_target_radius, walk_target_radius)
		)
	)
	nav_agent.target_position = random_point

func physics_update(delta: float) -> void:
	var next_pos = nav_agent.get_next_path_position()
	var direction = (next_pos - owner.global_position).normalized()
	
	owner.velocity.x = direction.x * owner.speed
	owner.velocity.z = direction.z * owner.speed
	owner.look_at_direction(Vector2(direction.x, direction.z))
	
	# Animación
	frame_time += delta
	if frame_time >= 1.0 / animation_speed:
		frame_time = 0.0
		current_frame = (current_frame + 1) % 8
		owner.update_sprite_frame(current_frame + 8 * 0)  # Fila 0 para walk
	
	if nav_agent.is_navigation_finished():
		transition.emit("Idle")
	
	walk_timer -= delta
	if walk_timer <= 0:
		transition.emit("Idle")
