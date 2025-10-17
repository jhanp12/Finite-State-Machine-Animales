@tool
class_name WeaponController extends Node3D

@onready var animation_weapon: AnimationPlayer = $"../../../../AnimationWeapon"

signal weapon_fired

var can_attack: bool = true
var attack_cooldown_timer: Timer
var is_charging: bool = false
var charge_time: float = 0.0
var max_charge: float = 0.0
var is_idle: bool = true
var charge_state: String = "idle"

@export var projectile_inventory_data: InventoryDataProjectile

@export var WEAPON_TYPE : Weapons:
	set(value):
		WEAPON_TYPE = value
		if Engine.is_editor_hint():
			load_weapon()
			
@export var sway_noise: NoiseTexture2D
@export var sway_speed: float = 1.2
@export var reset: bool = false:
	set(value):
		reset = value
		if Engine.is_editor_hint():
			load_weapon()
			
@onready var weapon_mesh: MeshInstance3D = $WeaponMesh

var mouse_movement : Vector2
var random_sway_x
var random_sway_y
var random_sway_amount : float
var time: float = 0.0
var idle_sway_adjustment
var idle_sway_rotation_strength
var weapon_bob_amount : Vector2 = Vector2(0,0)
var is_attacking: bool = false

func _process(delta: float) -> void:
	if WEAPON_TYPE and is_idle and !is_attacking and !is_charging:
		play_idle_animation()
		
func _ready() -> void:
	attack_cooldown_timer = Timer.new()
	attack_cooldown_timer.one_shot = true
	add_child(attack_cooldown_timer)
	attack_cooldown_timer.timeout.connect(_on_attack_cooldown_timeout)
	
	if WEAPON_TYPE:
		max_charge = WEAPON_TYPE.max_charge_time

func _input(event: InputEvent) -> void:
	if WEAPON_TYPE and event is InputEventMouseMotion:
		mouse_movement = event.relative
	else:
		mouse_movement = Vector2.ZERO
	
	# Manejo mejorado de input
	if event.is_action_pressed("attack") and can_attack and WEAPON_TYPE and !is_attacking and charge_state == "idle":
		if WEAPON_TYPE.is_ranged:
			start_charging()
		else:
			_melee_attack()
	
	if event.is_action_released("attack") and is_charging and charge_state != "cancelled":
		_ranged_attack()
	
	if event.is_action_pressed("cancel") and is_charging:
		stop_charge()
		
func _physics_process(delta: float) -> void:
	mouse_movement = mouse_movement.lerp(Vector2.ZERO, delta * 10.0)
	
	if is_charging:
		charge_time += delta

func load_weapon() -> void:
	if WEAPON_TYPE:
		weapon_mesh.mesh = WEAPON_TYPE.mesh
		position = WEAPON_TYPE.position
		rotation_degrees = WEAPON_TYPE.rotation
		scale = WEAPON_TYPE.scale
		idle_sway_adjustment = WEAPON_TYPE.idle_sway_adjustment
		idle_sway_rotation_strength = WEAPON_TYPE.idle_sway_rotation_strength
		random_sway_amount = WEAPON_TYPE.random_sway_amount
		weapon_mesh.visible = true
		
		var hit_box = $HitBox3D
		if hit_box:
			hit_box.amount = WEAPON_TYPE.damage
	else:
		weapon_mesh.visible = false

func sway_weapon(delta, isIdle: bool) -> void:
	if not WEAPON_TYPE:
		return  
		
	mouse_movement = mouse_movement.clamp(WEAPON_TYPE.sway_min, WEAPON_TYPE.sway_max)
	if isIdle:
		var sway_random: float = get_sway_noise()
		var sway_random_adjusted: float = sway_random * idle_sway_adjustment
		
		time += delta * (sway_speed + sway_random)
		random_sway_x = sin(time * 1.5 + sway_random_adjusted) / random_sway_amount
		random_sway_y = sin(time - sway_random_adjusted) / random_sway_amount
	
		position.x = lerp(position.x, WEAPON_TYPE.position.x - (mouse_movement.x * WEAPON_TYPE.sway_amount_position + random_sway_x) * delta, WEAPON_TYPE.sway_speed_position)
		position.y = lerp(position.y, WEAPON_TYPE.position.y + (mouse_movement.y * WEAPON_TYPE.sway_amount_rotation + random_sway_y) * delta, WEAPON_TYPE.sway_speed_position)
	
		rotation_degrees.y = lerp(rotation_degrees.y, WEAPON_TYPE.rotation.y + (mouse_movement.x * WEAPON_TYPE.sway_amount_rotation + (random_sway_y * idle_sway_rotation_strength)) * delta, WEAPON_TYPE.sway_speed_rotation)
		rotation_degrees.x = lerp(rotation_degrees.x, WEAPON_TYPE.rotation.x - (mouse_movement.y * WEAPON_TYPE.sway_amount_rotation + (random_sway_x * idle_sway_rotation_strength)) * delta, WEAPON_TYPE.sway_speed_rotation)
	else:
		position.x = lerp(position.x, WEAPON_TYPE.position.x - (mouse_movement.x * WEAPON_TYPE.sway_amount_position + weapon_bob_amount.x) * delta, WEAPON_TYPE.sway_speed_position)
		position.y = lerp(position.y, WEAPON_TYPE.position.y + (mouse_movement.y * WEAPON_TYPE.sway_amount_position + weapon_bob_amount.y) * delta, WEAPON_TYPE.sway_speed_position)
		
		rotation_degrees.y = lerp(rotation_degrees.y, WEAPON_TYPE.rotation.y + (mouse_movement.x * WEAPON_TYPE.sway_amount_rotation) * delta, WEAPON_TYPE.sway_speed_rotation)
		rotation_degrees.x = lerp(rotation_degrees.x, WEAPON_TYPE.rotation.x - (mouse_movement.y * WEAPON_TYPE.sway_amount_rotation) * delta, WEAPON_TYPE.sway_speed_rotation)

func _weapon_bob(delta, bob_speed: float, hbob_amount:float, vbob_amount) -> void:
	if not WEAPON_TYPE:
		return
		
	time += delta
	weapon_bob_amount.x = sin(time * bob_speed) * hbob_amount
	weapon_bob_amount.y = abs(cos(time * bob_speed) * vbob_amount)

func get_sway_noise() -> float:
	var player_position: Vector3 = Vector3(0,0,0)
	if not Engine.is_editor_hint():
		player_position = Global.player.global_position
	if sway_noise == null or sway_noise.noise == null:
		return 0.0  
	var noise_location: float = sway_noise.noise.get_noise_2d(player_position.x, player_position.y)
	return noise_location
	
func play_idle_animation():
	if WEAPON_TYPE.idle_animation != "" and !animation_weapon.is_playing():
		animation_weapon.play(WEAPON_TYPE.idle_animation)

func equip_weapon():
	if WEAPON_TYPE.equip_animation != "":
		animation_weapon.play(WEAPON_TYPE.equip_animation)
	is_idle = false

func holster_weapon():
	if WEAPON_TYPE.hide_animation != "":
		animation_weapon.play(WEAPON_TYPE.hide_animation)
	is_idle = true
	
func _cleanup_charge_connections():
	if animation_weapon.is_connected("animation_finished", _on_charge_animation_finished):
		animation_weapon.disconnect("animation_finished", _on_charge_animation_finished)
		
func start_charging():
	if !can_attack or is_attacking:
		return
	
	_cleanup_charge_connections()  # Limpiar conexiones previas
	
	is_charging = true
	charge_state = "charging"
	charge_time = 0.0
	
	if WEAPON_TYPE.charge_animation != "":
		animation_weapon.play(WEAPON_TYPE.charge_animation)
		animation_weapon.animation_finished.connect(_on_charge_animation_finished, CONNECT_ONE_SHOT)
	else:
		charge_state = "holding"
		animation_weapon.play(WEAPON_TYPE.hold_animation)

		
func _on_charge_animation_finished(anim_name: String):
	_cleanup_charge_connections()
	
	if is_charging && anim_name == WEAPON_TYPE.charge_animation:
		charge_state = "holding"
		if WEAPON_TYPE.hold_animation != "":
			animation_weapon.play(WEAPON_TYPE.hold_animation)
		else:
			animation_weapon.stop(false)
			animation_weapon.seek(animation_weapon.current_animation_length, true)
		
func _ranged_attack():
	if charge_state == "cancelled" or !is_charging or !WEAPON_TYPE:
		return
	# Calcular tiempo de carga real
	var final_charge_time = charge_time
	if charge_state == "charging":
		if WEAPON_TYPE.charge_animation != "" && animation_weapon.has_animation(WEAPON_TYPE.charge_animation):
			var charge_anim: Animation = animation_weapon.get_animation(WEAPON_TYPE.charge_animation)
			final_charge_time = max_charge * (animation_weapon.current_animation_position / charge_anim.length)
		else:
			final_charge_time = max_charge  # Fallback si no hay animación
	# Limpiar conexiones
	_cleanup_charge_connections()
	# Detener animaciones
	animation_weapon.stop()
	# Calcular parámetros finales
	var charge_percentage = clamp(final_charge_time / max_charge, 0.1, 1.0)
	var charged_damage = WEAPON_TYPE.damage * (1 + final_charge_time * WEAPON_TYPE.hold_strength_multiplier)
	# Disparar
	fire_projectile(charged_damage, charge_percentage)
	# Manejar animación
	if WEAPON_TYPE.release_animation != "" && animation_weapon.has_animation(WEAPON_TYPE.release_animation):
		# Manejo seguro de señales
		if animation_weapon.is_connected("animation_finished", _on_shoot_animation_finished):
			animation_weapon.disconnect("animation_finished", _on_shoot_animation_finished)
		
		animation_weapon.play(WEAPON_TYPE.release_animation)
		animation_weapon.animation_finished.connect(_on_shoot_animation_finished, CONNECT_ONE_SHOT)
	else:
		_finalize_ranged_attack()
	is_charging = false
	charge_state = "idle"
	charge_time = 0.0
	
func _on_shoot_animation_finished(anim_name: String):
	if anim_name == WEAPON_TYPE.release_animation:
		_finalize_ranged_attack()

func _finalize_ranged_attack():
	can_attack = false
	attack_cooldown_timer.start(WEAPON_TYPE.attack_cooldown)
	weapon_fired.emit()
	is_idle = true
	
	# Volver a animación idle
	if WEAPON_TYPE.idle_animation != "":
		animation_weapon.play(WEAPON_TYPE.idle_animation)
	
func _melee_attack():
	is_attacking = true
	if WEAPON_TYPE.attack_animation != "":
		animation_weapon.play(WEAPON_TYPE.attack_animation)
	weapon_fired.emit()
	can_attack = false
	attack_cooldown_timer.start(WEAPON_TYPE.attack_cooldown)

func fire_projectile(base_damage: int, charge_percentage: float):
	if !projectile_inventory_data:
		return
	
	# Obtener slot de proyectiles (verificar si el array tiene elementos)
	if projectile_inventory_data.slot_datas.size() == 0:
		print("No hay slots en el inventario de proyectiles")
		return
	
	var projectile_slot = projectile_inventory_data.slot_datas[0]
	
	# Verificar si el slot es válido y tiene proyectiles
	if !projectile_slot or projectile_slot.quantity <= 0:
		print("No hay proyectiles equipados")
		return
	
	# Obtener datos del proyectil con verificación de tipo segura
	var projectile_data: ItemDataProjectile
	if projectile_slot.item_data is ItemDataProjectile:
		projectile_data = projectile_slot.item_data
	else:
		print("Error: El item no es un proyectil válido")
		return
	
	if !projectile_data.projectile_scene:
		return
	
	# Crear instancia del proyectil
	var arrow = projectile_data.projectile_scene.instantiate()
	get_tree().root.add_child(arrow)
	
	# Configurar propiedades del proyectil
	arrow.damage = projectile_data.damage
	arrow.speed = projectile_data.speed
	arrow.projectile_gravity = projectile_data.projectile_gravity
	
	# Calcular dirección
	var camera = get_viewport().get_camera_3d()
	var direction = camera.global_transform.basis.z.normalized() * -1
	
	# Posicionar y lanzar
	arrow.global_transform = $MuzzlePosition.global_transform
	arrow.launch(direction, charge_percentage)
	
	# Consumir proyectil y actualizar inventario
	projectile_slot.quantity -= 1
	
	if projectile_slot.quantity <= 0:
		# Manejar correctamente el slot vacío
		projectile_inventory_data.slot_datas[0] = null
	
	# Forzar actualización del inventario
	projectile_inventory_data.inventory_update.emit(projectile_inventory_data)
	weapon_fired.emit()

func _on_attack_cooldown_timeout():
	can_attack = true
	is_attacking = false
	
func reset_attack() -> void:
	can_attack = true
	is_attacking = false
	is_charging = false
	if animation_weapon.is_playing():
		animation_weapon.stop()
		
func stop_charge():
	if charge_state in ["charging", "holding"]:
		charge_state = "cancelled"
		is_charging = false
		_cleanup_charge_connections()
		
		if WEAPON_TYPE.charge_animation != "":
			animation_weapon.play_backwards(WEAPON_TYPE.charge_animation)
			await animation_weapon.animation_finished
		
		charge_time = 0.0
		play_idle_animation()
		can_attack = true
