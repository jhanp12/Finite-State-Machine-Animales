class_name Player extends CharacterBody3D

signal toggle_inventory()

@export var inventory_data: InventoryData
@export var equip_inventory_data: InventoryDataEquip
@export var weapon_inventory_data: InventoryDataWeapon
@export var projectile_inventory_data: InventoryDataProjectile
@export var craft_inventory_data: InventoryDataCraft

@export var SPEED_DEFAULT: float = 5.0
@export var SPEED_SPRINTING: float = 7.0
@export var SPEED_CROUCH: float = 2.0
@export var ACCELERATION: float = 0.1
@export var DECELERATION: float = 0.25
@export var JUMP_VELOCITY: float = 4
@export var MOUSE_SENSITIVITY: float = 0.2
@export var TILT_LOWER_LIMIT: float = deg_to_rad(-90.0)
@export var TILT_UPPER_LIMIT: float = deg_to_rad(90.0)
@export var CAMERA_CONTROLLER: Node3D
@export var ANIMATIONPLAYER: AnimationPlayer
@export var CROUCH_SHAPECAST: Node3D
@export var WEAPON_CONTROLLER: WeaponController
 # RayCast Climb
@onready var climb_detector: RayCast3D = $ClimbDetector
@onready var edge_detector: RayCast3D = $EdgeDetector
@export var EDGE_CLIMB_FORCE: float = 1.5  # Fuerza al subir bordes
@export var LATERAL_MOVE_LIMIT: float = 0.7  # Límite de movimiento lateral cerca de bordes

@onready var camera = $CameraController/Camera3D
@onready var interact_ray = $CameraController/Camera3D/InteractRay
@onready var interact_prompt: Label = $UserInterface/InteractPrompt


var health: int = 5
var _speed: float
var _mouse_input: bool = false
var _rotation_input: float
var _tilt_input: float
var _mouse_rotation: Vector3
var _player_rotation: Vector3
var _camera_rotation: Vector3
var _current_rotation: float
var gravity = 12.0
var is_near_climbable: bool = false
@export var health_component: Health  # Asigna el nodo Health en el inspector
#analizis
var current_interaction_target: LootableCorpse = null 
@onready var analysis_progress_bar: TextureProgressBar = $UserInterface/AnalysisProgressBar
var is_interacting: bool = false

func _ready():
	WEAPON_CONTROLLER.projectile_inventory_data = projectile_inventory_data
	add_to_group("Nivel5")
	Global.player = self 
	var health_node = get_node("Health")
	if health_node:
		health_node.died.connect(_on_death) # <-- Añade .bind()
	PlayerManager.player = self
	Global.player = self
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_speed = SPEED_DEFAULT
	CROUCH_SHAPECAST.add_exception($".")
	weapon_inventory_data.inventory_update.connect(_update_equipped_weapon)
	_update_equipped_weapon(weapon_inventory_data)
	if climb_detector:
		climb_detector.enabled = true

func _on_death(_entity: Node):  
	print("Jugador muerto")
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	_mouse_input = event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
	if _mouse_input:
		_rotation_input = -event.relative.x * MOUSE_SENSITIVITY
		_tilt_input = -event.relative.y * MOUSE_SENSITIVITY
	
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().quit()
	
	if Input.is_action_just_pressed("inv"):
		toggle_inventory.emit()
	
	if Input.is_action_just_pressed("interact"):
		interact()

func _input(event: InputEvent):
	if event.is_action_pressed("interact"):
		var target = interact_ray.get_collider()
		if target is LootableCorpse and !target.is_analyzed:
			is_interacting = true
	
	if event.is_action_released("interact"):
		is_interacting = false
		analysis_progress_bar.reset_analysis()
		
	if event.is_action_pressed("exit"):
		get_tree().quit()

func _physics_process(delta):
	# Verificar climb_detector
	if climb_detector != null:
		is_near_climbable = climb_detector.is_colliding() and climb_detector.get_collision_normal().y < 0.1
	else:
		is_near_climbable = false
	
	# Lógica del arma
	if WEAPON_CONTROLLER.WEAPON_TYPE:
		var is_moving = velocity.length() > 0.1
		var is_idle = not is_moving
		
		WEAPON_CONTROLLER.sway_weapon(delta, is_idle)
		if is_moving:
			WEAPON_CONTROLLER._weapon_bob(delta, 15.0, 0.05, 0.1)
	
	# Sistema de interacción (corregido)
	var target = interact_ray.get_collider()
	
	# Label de interacción
	if target and target.has_method("player_interact"):
		interact_prompt.show_prompt()
	else:
		interact_prompt.hide_prompt()
	
	# Verificación de análisis en progreso
	if is_interacting:
		if !(target is LootableCorpse) or (target.is_analyzed if target else true):
			analysis_progress_bar.reset_analysis()
	
	_update_camera(delta)

func _update_camera(delta: float) -> void:
	_current_rotation = _rotation_input
	_mouse_rotation.x = clamp(_mouse_rotation.x + _tilt_input * delta, TILT_LOWER_LIMIT, TILT_UPPER_LIMIT)
	_mouse_rotation.y += _rotation_input * delta

	_player_rotation = Vector3(0.0, _mouse_rotation.y, 0.0)
	_camera_rotation = Vector3(_mouse_rotation.x, 0.0, 0.0)

	CAMERA_CONTROLLER.transform.basis = Basis.from_euler(_camera_rotation)
	global_transform.basis = Basis.from_euler(_player_rotation)
	CAMERA_CONTROLLER.rotation.z = 0.0

	_rotation_input = 0.0
	_tilt_input = 0.0

func _update_equipped_weapon(inventory_data: InventoryData) -> void:
	for i in range(inventory_data.slot_datas.size()):
		var slot_data = inventory_data.slot_datas[i]
		if slot_data and slot_data.item_data is ItemDataWeapon:
			var weapon_data = slot_data.item_data as ItemDataWeapon
			if WEAPON_CONTROLLER.WEAPON_TYPE != weapon_data.weapon_resource:
				WEAPON_CONTROLLER.WEAPON_TYPE = weapon_data.weapon_resource
				WEAPON_CONTROLLER.load_weapon()
			return
	
	WEAPON_CONTROLLER.WEAPON_TYPE = null
	WEAPON_CONTROLLER.load_weapon()
	WEAPON_CONTROLLER.reset_attack()  # Usar la nueva función
	
	WEAPON_CONTROLLER.WEAPON_TYPE = null
	WEAPON_CONTROLLER.load_weapon()
	if WEAPON_CONTROLLER.is_attacking:
		WEAPON_CONTROLLER.reset_attack()
		
func update_gravity(delta) -> void:
	velocity.y -= gravity * delta

func update_input(speed: float, acceleration: float, deceleration: float) -> void:
	var input_dir = Input.get_vector("left", "right", "forward", "back")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = lerp(velocity.x, direction.x * speed, acceleration)
		velocity.z = lerp(velocity.z, direction.z * speed, acceleration)
	else:
		velocity.x = move_toward(velocity.x, 0, deceleration)
		velocity.z = move_toward(velocity.z, 0, deceleration)

func update_velocity() -> void:
	move_and_slide()

func get_inventory_data() -> InventoryData:
	return inventory_data

func interact() -> void:
	if interact_ray.is_colliding():
		var collider = interact_ray.get_collider()
		if collider != null and collider.has_method("player_interact"):
			collider.player_interact()

func get_drop_position() -> Vector3:
	return camera.global_position + (-camera.global_transform.basis.z)

func heal(heal_value: int) -> void:
	health_component.heal(heal_value)
	# Actualizar la UI
	if health_component.is_alive() && health_component.health_changed.is_connected(_update_health_ui):
		health_component.health_changed.emit()

func is_climbing_possible() -> bool:
	if !climb_detector || !climb_detector.is_colliding():
		return false
	return climb_detector.get_collision_normal().y < 0.2

func align_with_wall():
	if !climb_detector.is_colliding(): return
	
	var wall_normal = climb_detector.get_collision_normal()
	var look_direction = -wall_normal
	look_direction.y = 0
	rotation.y = look_direction.signed_angle_to(Vector3.FORWARD, Vector3.UP)
func try_climb_up() -> bool:
	if edge_detector.is_colliding():
		return false
		
	# Mover hacia arriba y adelante
	var climb_up_vector = -climb_detector.get_collision_normal() * 1.5
	climb_up_vector.y = 1.0
	
	global_translate(climb_up_vector)
	return true
	
func is_near_edge() -> bool:
	return !climb_detector.is_colliding() && velocity.length() > 0

func _update_health_ui():
	# Lógica para actualizar la UI de salud
	pass

func start_analysis(target: LootableCorpse, analysis_time: float):
	analysis_progress_bar.start_analysis(target, analysis_time)
	analysis_progress_bar.visible = true

func _on_analysis_completed(entity: Node):
	if entity == current_interaction_target:
		entity._on_analysis_completed()
		current_interaction_target = null

func _on_analysis_cancelled():
	current_interaction_target = null
