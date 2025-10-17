extends CharacterBody3D

@export var inventory_data: InventoryData 
@export var speed: float = 1.0
@export var gravity: float = -9.8
@export var jump_strength: float = 10.0
@export var stay_on_last_frame_duration: float = 60.0
@export var collision_shape_node_path: NodePath = NodePath(".")
@export var loot_drop_chance: float = 0.8
@export var sprite_node_path: NodePath = NodePath(".")
@export var death_loot_scene: PackedScene = preload("res://Interactable/lootable_corpse.tscn")
@export var attack_range: float = 1.5
@export var chase_speed: float = 2.0
@export var state_change_cooldown: float = 0.5
@export var attack_speed: float = 2.5

@onready var detector: RayCast3D = $Detector
@onready var navigation_agent_3d: NavigationAgent3D = $NavigationAgent3D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hitbox_pivot: Node3D = $HitBoxPivot
@onready var area_hunt_collision: CollisionShape3D = $AreaHunt/CollisionShape3D

var collision_shape: CollisionShape3D
var sprite_node: Sprite3DBillBoard
var current_target: Node3D = null
var last_state_change: float = 0.0

func _ready():
	navigation_agent_3d.debug_enabled = true
	detector.enabled = true
	inventory_data = inventory_data.duplicate(true)
	add_to_group("Nivel4")
	
	var health_node = get_node("Health")
	if health_node:
		health_node.died.connect(_on_death)
		health_node.damaged.connect(_on_damaged)
	initialize_collision_shape()
	initialize_sprite_node()
	
func _on_damaged(_entity: Node, _amount: int, _applied: int, _multiplier: float) -> void:
	if can_change_state():
		$StateMachine.force_transition_to("Explore")

func initialize_collision_shape():
	collision_shape = get_node(collision_shape_node_path) if collision_shape_node_path != NodePath(".") else $CollisionShape3D

func initialize_sprite_node():
	sprite_node = get_node(sprite_node_path) if sprite_node_path != NodePath(".") else $Sprite3DBillBoard

func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	move_and_slide()
	update_sprite_rotation()

func apply_gravity(delta: float):
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0

func update_sprite_rotation():
	var horizontal_velocity = Vector2(velocity.x, velocity.z)
	if horizontal_velocity.length_squared() > 0.01:
		look_at_direction(horizontal_velocity.normalized())

func look_at_direction(direction: Vector2):
	var angle = atan2(direction.x, direction.y)
	var degrees = rad_to_deg(angle)
	
	if sprite_node:
		sprite_node.rotation_degrees.y = degrees
	if detector:
		detector.rotation_degrees.y = degrees
	if hitbox_pivot:
		hitbox_pivot.rotation_degrees.y = degrees

func can_change_state() -> bool:
	return Time.get_ticks_msec() - last_state_change > state_change_cooldown * 1000

func set_sprite_animation(animation_name: String) -> void:
	if sprite_node:
		for i in range(sprite_node.animations_array.size()):
			if sprite_node.animations_array[i].name == animation_name:
				sprite_node.animation = i
				break

func update_sprite_frame(frame: int) -> void:
	if sprite_node:
		sprite_node.frame = float(frame)

func _on_area_hunt_body_entered(body: Node3D) -> void:
	if body == self:  # Ignorar detección de sí mismo
		return
		
	# Verificar si la entidad está viva
	var health_component = body.get_node_or_null("Health")
	var is_alive = health_component != null && health_component.is_alive()
	
	if (
		(body.is_in_group("Nivel3") 
		or body.is_in_group("Nivel2") 
		or body.is_in_group("Nivel5")
	) and is_alive and current_target == null and can_change_state()):
		last_state_change = Time.get_ticks_msec()
		current_target = body
		$StateMachine.force_transition_to("Chase")

func get_nav_target() -> Vector3:
	return navigation_agent_3d.get_next_path_position()

func update_navigation():
	if navigation_agent_3d.is_navigation_finished():
		var new_target = global_position + Vector3(
			randf_range(-10, 10),
			0,
			randf_range(-10, 10)
		)
		navigation_agent_3d.target_position = new_target

func _on_death(_entity: Node):
	var state_machine = get_node("StateMachine") as StateMachine
	if state_machine:
		state_machine.force_transition_to("StateDeath")
	if randf() < loot_drop_chance:
		var death_state = $StateMachine/StateDeath
		death_state.spawn_loot_container()
