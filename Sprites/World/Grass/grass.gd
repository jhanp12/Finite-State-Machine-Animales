extends Node3D
class_name Grass

const PICK_UP_SCENE = preload("res://item/pick_up/pick_up.tscn")

@onready var health: Health = $Health
@onready var sprite_3d: Sprite3D = $Sprite3D
@onready var hurt_box: HurtBox3D = $HurtBox3D
@onready var static_body: StaticBody3D = $StaticBody3D
@onready var animated_sprite: AnimatedSprite3D = $AnimatedSprite3D
@onready var collision_shape: CollisionShape3D = $StaticBody3D/CollisionShape3D

@export var slot_data: SlotData
@export var respawn_time_min: float = 300.0  # 5 minutos en segundos
@export var respawn_time_max: float = 420.0  # 7 minutos en segundos
@export var drop_probability: float = 0.8    # 80% de probabilidad

func _ready():
	animated_sprite.visible = false
	animated_sprite.animation_finished.connect(_on_break_animation_finished)
	health.died.connect(_on_grass_died)
	hurt_box.health = health

func _on_grass_died(_entity: Node):
	break_grass()

func break_grass():
	static_body.set_deferred("disabled", true)
	sprite_3d.visible = false
	animated_sprite.visible = true
	animated_sprite.sprite_frames.set_animation_loop("GrassBreak", false)
	animated_sprite.frame = 0
	animated_sprite.play("GrassBreak")

	_try_generate_item()  # Cambiamos el nombre para reflejar la probabilidad
	await _start_respawn_timer()

func _try_generate_item():
	# Verificamos la probabilidad antes de generar el ítem
	if randf() <= drop_probability:
		var pick_up_instance = PICK_UP_SCENE.instantiate()
		pick_up_instance.slot_data = slot_data.duplicate()
		get_tree().current_scene.add_child(pick_up_instance)
		
		pick_up_instance.global_position = global_position + Vector3.UP * 0.5
		pick_up_instance.global_rotation = global_rotation
		pick_up_instance.scale = Vector3.ONE * 1

func _start_respawn_timer():
	var random_respawn_time = randf_range(respawn_time_min, respawn_time_max)
	await get_tree().create_timer(random_respawn_time).timeout
	respawn_grass()

func _on_break_animation_finished():
	animated_sprite.stop()
	animated_sprite.frame = animated_sprite.sprite_frames.get_frame_count("GrassBreak") - 1

func respawn_grass():
	static_body.set_deferred("disabled", false)
	sprite_3d.visible = true
	animated_sprite.stop()
	animated_sprite.visible = false
	health.current = health.max
	
	if has_node("AnimationPlayer"):
		$AnimationPlayer.play("respawn")
