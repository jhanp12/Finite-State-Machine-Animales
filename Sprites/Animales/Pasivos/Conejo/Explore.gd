extends State

@export var explore_duration_range: Vector2 = Vector2(20, 30)
@export var explore_animation_speed: float = 10.0
@export var target_update_interval: float = 5.0
@export var navigation_target_radius: float = 10.0

var explore_frame_time: float = 0.0
var explore_current_frame: int = 0
var explore_timer: float = 0.0
var target_update_timer: float = 0.0

func enter(_previous_state: State) -> void:
	explore_timer = randf_range(explore_duration_range.x, explore_duration_range.y)
	owner.set_sprite_animation("explore")
	set_new_navigation_target()

func physics_update(delta: float) -> void:
	# Actualizar navegación
	target_update_timer -= delta
	if target_update_timer <= 0 or owner.navigation_agent_3d.is_navigation_finished():
		set_new_navigation_target()
		target_update_timer = target_update_interval

	var next_path_pos = owner.navigation_agent_3d.get_next_path_position()
	var direction = (next_path_pos - owner.global_position).normalized()

	owner.velocity.x = direction.x * owner.speed
	owner.velocity.z = direction.z * owner.speed
	owner.look_at_direction(Vector2(direction.x, direction.z))

	update_explore_animation(delta)
	explore_timer -= delta
	if explore_timer <= 0:
		handle_state_transition()

func set_new_navigation_target():
	var new_target = owner.global_position + Vector3(
		randf_range(-navigation_target_radius, navigation_target_radius),
		0,
		randf_range(-navigation_target_radius, navigation_target_radius)
	)
	owner.navigation_agent_3d.target_position = new_target

func handle_state_transition():
	if owner.current_target:
		transition.emit("StateEat")
	else:
		transition.emit("StateIdleIa")

func update_explore_animation(delta: float):
	explore_frame_time += delta
	if explore_frame_time >= 1.0 / explore_animation_speed:
		explore_frame_time = 0.0
		explore_current_frame = (explore_current_frame + 1) % 8
		owner.update_sprite_frame(explore_current_frame + 8 * 1)  # Fila 1 para explore
