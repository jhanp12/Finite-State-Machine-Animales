extends State

@export var attack_animation_name: String = "AtaqueZorro"
@export var return_state: String = "Chase"

var is_attacking: bool = false

func enter(_previous_state: State) -> void:
	is_attacking = true
	owner.velocity = Vector3.ZERO  # Detener movimiento inicial
	owner.animation_player.play(attack_animation_name)
	owner.animation_player.animation_finished.connect(_on_animation_finished, CONNECT_ONE_SHOT)
	owner.area_hunt_collision.disabled = true  # Desactiva detección durante ataque

func physics_update(delta: float) -> void:
	if !is_instance_valid(owner.current_target):
		transition.emit("Explore")
		return
	
	# Movimiento suave hacia el objetivo mientras ataca
	var target_pos = owner.current_target.global_position
	var direction = (target_pos - owner.global_position).normalized()
	
	owner.velocity.x = direction.x * owner.attack_speed
	owner.velocity.z = direction.z * owner.attack_speed
	owner.velocity.y += owner.gravity * delta  # Aplica gravedad
	
	owner.look_at_direction(Vector2(direction.x, direction.z))
	owner.move_and_slide()
	
	# Verificar si el objetivo se alejó
	var distance = owner.global_position.distance_to(target_pos)
	if distance > owner.attack_range * 1.2:
		transition.emit("Chase")

func _on_animation_finished(anim_name: String):
	if anim_name == attack_animation_name:
		is_attacking = false
		if is_instance_valid(owner.current_target):
			transition.emit(return_state)
		else:
			transition.emit("Explore")

func exit() -> void:
	if owner.animation_player.is_connected("animation_finished", _on_animation_finished):
		owner.animation_player.animation_finished.disconnect(_on_animation_finished)
	owner.area_hunt_collision.disabled = false  # Reactiva detección
