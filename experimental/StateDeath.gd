class_name StateDeath 
extends State

@export var death_animation_row: int = 4
@export var death_animation_frames: int = 8
@export var death_animation_speed: float = 10.0
@export var loot_container_scene: PackedScene

var current_frame: int = 0

func enter(_previous_state: State) -> void:
	owner.set_sprite_animation("death")
	owner.velocity = Vector3.ZERO
	disable_damage()
	owner.speed = 0
	owner.gravity = 0
	current_frame = 0
	play_death_animation()
	spawn_loot_container() 
	
func play_death_animation() -> void:
	var tween = create_tween()
	for i in range(death_animation_frames):
		tween.tween_callback(update_frame.bind(i))
		tween.tween_interval(1.0 / death_animation_speed)
	
	tween.tween_callback(update_frame.bind(death_animation_frames - 1))
	tween.tween_interval(owner.stay_on_last_frame_duration)
	tween.tween_callback(finalize_death)

func spawn_loot_container():
	var loot = owner.death_loot_scene.instantiate()
	loot.global_transform = owner.global_transform
	loot.inventory_data = owner.inventory_data.duplicate()
	loot.add_to_group("external_inventory")
	
	var destroy_timer = Timer.new()
	destroy_timer.wait_time = 60.0
	destroy_timer.one_shot = true
	destroy_timer.autostart = true
	destroy_timer.timeout.connect(loot.queue_free)
	loot.add_child(destroy_timer)
	
	get_tree().current_scene.add_child(loot)

func update_frame(frame_index: int) -> void:
	var frame = frame_index + (death_animation_row * 8)
	owner.update_sprite_frame(frame)

func finalize_death() -> void:
	disable_damage()
	owner.collision_layer = 0
	owner.collision_mask = 0
	
	if owner.has_node("StateMachine"):
		owner.get_node("StateMachine").queue_free()
	
	owner.queue_free()
	
func disable_damage() -> void:
	var hurtbox = owner.get_node("HurtBox3D") as Area3D
	if hurtbox:
		hurtbox.set_deferred("monitoring", false)
		hurtbox.set_deferred("monitorable", false)
	
	var health_component = owner.get_node("Health")
	if health_component:
		health_component.set_deferred("damageable", false)

func physics_update(_delta: float) -> void:
	# Deshabilitar completamente la física
	pass
