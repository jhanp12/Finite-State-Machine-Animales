extends CharacterBody3D

@export var inventory_data: InventoryData  # Inventario del pollo
@export var speed: float = 1.0
@export var gravity: float = -9.8
@export var jump_strength: float = 10.0 
@export var stay_on_last_frame_duration: float = 60.0 
@onready var detector: RayCast3D = $CollisionShape3D/Detector
@export var collision_shape_node_path: NodePath = NodePath(".")  
var collision_shape: CollisionShape3D
@export var loot_drop_chance: float = 0.8  # 80% de soltar loot
@onready var navigation_agent_3d: NavigationAgent3D = $NavigationAgent3D

# Nodo Sprite3DBillBoard
@export var sprite_node_path: NodePath = NodePath(".")
var sprite_node: Sprite3DBillBoard
@export var death_loot_scene: PackedScene = preload("res://Interactable/lootable_corpse.tscn")
@onready var state_death: StateDeath = $StateMachine/StateDeath

var uuid: String = ""
var current_target: Node3D = null

func _ready():
	navigation_agent_3d.debug_enabled = true
	detector.enabled = true
	uuid = str(get_instance_id())  # Identificador único por instancia
	inventory_data = inventory_data.duplicate(true)
	add_to_group("NPC")
	add_to_group("Nivel2")
	var health_node = get_node("Health")
	if health_node:
		health_node.died.connect(_on_death)
		
	if collision_shape_node_path == NodePath("."):
		collision_shape = $CollisionShape3D
	else:
		collision_shape = get_node(collision_shape_node_path)
	if sprite_node_path == NodePath("."):
		sprite_node = $Sprite3DBillBoard
	else:
		sprite_node = get_node(sprite_node_path)
		
func _on_death(_entity: Node):  
	var state_machine = get_node("StateMachine") as StateMachine
	if state_machine:
		state_machine.force_transition_to("StateDeath")
	if randf() < loot_drop_chance:
		var death_state = $StateMachine/StateDeath
		death_state.loot_container_scene = death_loot_scene 

func set_sprite_animation(animation_name: String) -> void: # control de animacion
	if sprite_node:
		# Cambiar a la animación correspondiente
		for i in range(sprite_node.animations_array.size()):
			if sprite_node.animations_array[i].name == animation_name:
				sprite_node.animation = i
				break

func update_sprite_frame(frame: int) -> void:
	if sprite_node:
		sprite_node.frame = float(frame)

func _physics_process(delta: float) -> void:
	# Aplicar gravedad
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0

	move_and_slide()  # Solo una llamada aquí

	var horizontal_velocity = Vector2(velocity.x, velocity.z)
	if horizontal_velocity.length_squared() > 0.01:
		look_at_direction(horizontal_velocity.normalized())

func look_at_direction(direction: Vector2) -> void:
	var angle = atan2(direction.x, direction.y)
	var degrees = angle * 180.0 / PI
	if sprite_node:
		sprite_node.rotation_degrees.y = degrees
	if detector:
		detector.rotation_degrees.y = degrees 
		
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
