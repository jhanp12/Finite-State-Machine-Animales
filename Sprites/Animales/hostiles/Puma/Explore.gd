extends State

@export var explore_duration_range: Vector2 = Vector2(20, 30)
@export var explore_animation_speed: float = 10.0
@export var target_update_interval: float = 5.0  # Actualizar destino cada 5 segundos
@export var navigation_target_radius: float = 10.0  # Radio de navegación
@onready var detector: RayCast3D = $"../../Detector"
@onready var nav_agent: NavigationAgent3D = $"../../NavigationAgent3D"
@onready var navigation_region: NavigationRegion3D = get_tree().get_first_node_in_group("navigation")
@export var explore_animation_row: int = 1  # Fila del spritesheet para Explore
var explore_frame_time: float = 0.0
var explore_current_frame: int = 0

var explore_timer: float = 0.0
var target_update_timer: float = 0.0
var current_target: Vector3

func enter(_previous_state: State) -> void:
	owner.area_hunt_collision.disabled = false
	explore_timer = randf_range(explore_duration_range.x, explore_duration_range.y)
	owner.set_sprite_animation("explore")
	set_new_navigation_target()

func physics_update(delta: float) -> void:
	# Aplicar gravedad
	if not owner.is_on_floor():
		owner.velocity.y += owner.gravity * delta

	# Actualizar navegación
	target_update_timer -= delta
	if target_update_timer <= 0 or nav_agent.is_navigation_finished():
		set_new_navigation_target()
		target_update_timer = target_update_interval

	# Obtener siguiente posición del camino
	var next_path_pos = nav_agent.get_next_path_position()
	var direction = (next_path_pos - owner.global_position).normalized()

	# Aplicar movimiento
	owner.velocity.x = direction.x * owner.speed
	owner.velocity.z = direction.z * owner.speed
	
	# Rotación y detección de obstáculos
	owner.look_at_direction(Vector2(direction.x, direction.z))
	handle_obstacle_avoidance(direction)

	owner.move_and_slide()

	# Detección de cadáveres después del movimiento
	if owner.detector.is_colliding():
		var collider = owner.detector.get_collider()
		var is_corpse = collider.is_in_group("LootableCorpse") && collider.get_collision_layer() == 4
		var has_health = collider.get_node_or_null("Health") != null
		var is_valid_corpse = is_corpse && (!has_health || (has_health && collider.get_node("Health").is_dead()))
		
		if is_valid_corpse:
			transition.emit("Eat")
			return  # Salir inmediatamente si detecta cadáver

	update_explore_animation(delta)

	# Transición de estado
	explore_timer -= delta
	if explore_timer <= 0:
		handle_state_transition()

func set_new_navigation_target():
	var nav_map = navigation_region.get_navigation_map()
	var random_point = NavigationServer3D.map_get_closest_point(
		nav_map,
		owner.global_position + Vector3(
			randf_range(-navigation_target_radius, navigation_target_radius),
			0,
			randf_range(-navigation_target_radius, navigation_target_radius)
		)
	)
	
	nav_agent.target_position = random_point

func handle_obstacle_avoidance(current_dir: Vector3):
	detector.force_raycast_update()
	if detector.is_colliding():
		var normal = detector.get_collision_normal()
		# Corregido: Implementar horizontal_normalized manualmente
		var horizontal_normal = Vector3(normal.x, 0, normal.z).normalized()
		var new_dir = current_dir.slide(horizontal_normal).normalized()
		nav_agent.target_position = owner.global_position + new_dir * navigation_target_radius
		
func handle_state_transition():
	# Verificar objetivo válido antes de transicionar
	if owner.current_target != null and is_instance_valid(owner.current_target):
		var distance = owner.global_position.distance_to(owner.current_target.global_position)
		if distance < owner.attack_range * 4:  # Rango de re-acción
			transition.emit("Chase")
		else:
			owner.current_target = null  # Limpiar objetivo lejano
			transition.emit("Idle")
	else:
		transition.emit("Idle")

func exit() -> void:
	owner.area_hunt_collision.disabled = true
	nav_agent.target_position = owner.global_position  # Detener navegación
	
func update_explore_animation(delta: float):
	explore_frame_time += delta
	if explore_frame_time >= 1.0 / explore_animation_speed:
		explore_frame_time = 0.0
		explore_current_frame = (explore_current_frame + 1) % 8  # 8 frames por fila
		owner.update_sprite_frame(explore_current_frame + (8 * explore_animation_row))
