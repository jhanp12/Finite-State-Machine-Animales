extends State

@export var walk_duration_range: Vector2 = Vector2(2, 4)
@export var animation_speed: float = 12.0
@export var walk_target_radius: float = 5.0
@onready var detector: RayCast3D = $"../../CollisionShape3D/Detector"

var walk_timer: float = 0.0
var current_frame: int = 0
var frame_time: float = 0.0

func enter(_previous_state: State) -> void:
	walk_timer = randf_range(walk_duration_range.x, walk_duration_range.y)
	owner.set_sprite_animation("walk")
	set_navigation_target()
	current_frame = 0
	frame_time = 0.0

func set_navigation_target():
	var new_target = owner.global_position + Vector3(
		randf_range(-walk_target_radius, walk_target_radius),
		0,
		randf_range(-walk_target_radius, walk_target_radius)
	)
	owner.navigation_agent_3d.target_position = new_target

func physics_update(delta: float) -> void:
	var next_pos = owner.navigation_agent_3d.get_next_path_position()
	var direction = (next_pos - owner.global_position).normalized()
	
	owner.velocity.x = direction.x * owner.speed
	owner.velocity.z = direction.z * owner.speed
	owner.look_at_direction(Vector2(direction.x, direction.z))
	
	# Animación
	frame_time += delta
	if frame_time >= 1.0 / animation_speed:
		frame_time = 0.0
		current_frame = (current_frame + 1) % 8
		owner.update_sprite_frame(current_frame)
	
	if owner.navigation_agent_3d.is_navigation_finished():
		transition.emit("StateIdleIa")
	
	walk_timer -= delta
	if walk_timer <= 0:
		transition.emit("StateIdleIa")
