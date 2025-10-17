class_name Weapons extends Resource


@export var name: StringName
@export var damage: int = 10 # Mover aquí el daño desde Visual Settings
@export_category("Weapon Orientation")
@export var position : Vector3
@export var rotation : Vector3
@export var scale : Vector3

@export_category("Weapon Sway")
@export var sway_min : Vector2 = Vector2(-20.0,-20.0)
@export var sway_max : Vector2 = Vector2(20.0,20.0)
@export_range(0,0.2,0.01) var sway_speed_position : float = 0.07
@export_range(0,0.2,0.01) var sway_speed_rotation : float = 0.1
@export_range(0,0.25,0.01) var sway_amount_position : float = 0.1
@export_range(0,50,0.1) var sway_amount_rotation : float = 30.0
@export var idle_sway_adjustment : float = 10.0
@export var idle_sway_rotation_strength : float = 300.0
@export_range(0.1,10.0,0.1) var random_sway_amount : float = 5.0

@export_category("Visual Settings")
@export var mesh : Mesh

# Weapons.gd
@export_category("Animation Settings")
@export var idle_animation: String = "Idle"        # Animación cuando no se usa
@export var attack_animation: String = "Ataque mele"    # Solo para melee
@export var charge_animation: String = "Draw"     # Tensar el arco
@export var hold_animation: String = "Hold"  
@export var release_animation: String = "Shoot"   # Disparar
@export var equip_animation: String = "Draw"      # Animación al sacar el arco
@export var hide_animation: String = "Holster"    # Animación al guardar el arco

@export_category("Attack Settings")
@export var is_melee: bool = false
@export var attack_cooldown: float = 0.8 # Tiempo entre ataques
@export_range(0.0, 1.0) var attack_active_frame: float = 0.2 # % de la animación
@export_range(0.0, 1.0) var attack_recovery_frame: float = 0.5 # % de la animación
@export var allow_movement_during_attack: bool = false
@export var knockback_force: float = 2.0 # Fuerza de empuje a enemigos
@export var hitbox_size: Vector3 = Vector3(0.5, 0.5, 1.0) # Para armas melee
@export var hitbox_offset: Vector3 = Vector3(0, 0, 1.0) # Posición del hitbox

@export_category("Movement Settings")
@export var movement_speed_multiplier: float = 1.0

@export_category("Advanced Settings")
@export var max_combo_hits: int = 3 # Máximo de golpes en combo

@export_category("Ranged Settings")
@export var is_ranged: bool = false
@export var projectile_scene: PackedScene
@export var projectile_speed: float = 30.0
@export var projectile_gravity: float = 9.8
@export var hold_strength_multiplier: float = 1.5 # Para cargar el disparo
@export var max_charge_time: float = 1.5
