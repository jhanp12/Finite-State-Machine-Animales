extends State

@export var attack_animation_name: String = "AtaqueZorro"
@export var attack_duration: float = 5.0

var is_attacking: bool = false
var attack_timer: float = 0.0

func enter(_previous_state: State) -> void:
	is_attacking = true
	attack_timer = attack_duration
	owner.area_hunt_collision.disabled = true
	start_attack_sequence()

func start_attack_sequence():
	owner.velocity = Vector3.ZERO
	owner.animation_player.play(attack_animation_name)
	owner.animation_player.animation_finished.connect(_on_animation_finished, CONNECT_ONE_SHOT)

func physics_update(delta: float) -> void:
	# Prioridad 1: Temporizador de ataque
	attack_timer -= delta
	if attack_timer <= 0:
		transition.emit("Idle")  # Cambiado a Idle
		return
	
	# Prioridad 2: Persistencia en el ataque
	if is_instance_valid(owner.current_target):
		var target_pos = owner.current_target.global_position
		var direction = (target_pos - owner.global_position).normalized()
		
		owner.velocity.x = direction.x * owner.attack_speed
		owner.velocity.z = direction.z * owner.attack_speed
		owner.look_at_direction(Vector2(direction.x, direction.z))
		
		owner.move_and_slide()

	# Prioridad 3: Detección de cadáveres (solo si queda tiempo)
	if owner.detector.is_colliding() && attack_timer > 2.0:  # Solo en primeros 3 segundos
		var collider = owner.detector.get_collider()
		if collider.is_in_group("LootableCorpse") && collider.get_collision_layer() == 4:
			transition.emit("Eat")
			return

func _on_animation_finished(anim_name: String):
	if anim_name == attack_animation_name && attack_timer > 0:
		start_attack_sequence()

func exit() -> void:
	if owner.animation_player.is_connected("animation_finished", _on_animation_finished):
		owner.animation_player.animation_finished.disconnect(_on_animation_finished)
	owner.area_hunt_collision.disabled = false
	is_attacking = false
	owner.current_target = null  # Limpiar objetivo
