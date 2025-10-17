extends State

@export var flee_speed_multiplier: float = 2.5
@export var flee_duration: float = 3.0
@export var flee_animation_speed: float = 18.0
@export var flee_target_distance: float = 15.0  # Distancia mínima para huida

@onready var nav_agent: NavigationAgent3D = $"../../NavigationAgent3D"
@onready var navigation_region: NavigationRegion3D = get_tree().get_first_node_in_group("navigation")

var flee_timer: float = 0.0
var flee_current_frame: int = 0
var flee_frame_time: float = 0.0

func enter(_previous_state: State) -> void:
	print("Entrando al estado de Huida!")
	flee_timer = flee_duration
	owner.set_sprite_animation("flee")
	set_escape_target()
	flee_current_frame = 0
	flee_frame_time = 0.0

func set_escape_target():
	var escape_vector = (owner.global_position - PlayerManager.player.global_position).normalized() * flee_target_distance
	var nav_map = navigation_region.get_navigation_map()
	var target_point = NavigationServer3D.map_get_closest_point(
		nav_map,
		owner.global_position + escape_vector
	)
	nav_agent.target_position = target_point

func physics_update(delta: float) -> void:
	var next_pos = nav_agent.get_next_path_position()
	var direction = (next_pos - owner.global_position).normalized()
	
	owner.velocity.x = direction.x * owner.speed * flee_speed_multiplier
	owner.velocity.z = direction.z * owner.speed * flee_speed_multiplier
	owner.look_at_direction(Vector2(direction.x, direction.z))
	
	# Animación
	flee_frame_time += delta
	if flee_frame_time >= 1.0 / flee_animation_speed:
		flee_frame_time = 0.0
		flee_current_frame = (flee_current_frame + 1) % 8
		owner.update_sprite_frame(flee_current_frame + 8 * 2)  # Fila 2 para huida
	
	flee_timer -= delta
	if flee_timer <= 0 or nav_agent.is_navigation_finished():
		transition.emit("Idle")
