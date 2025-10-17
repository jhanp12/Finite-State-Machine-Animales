extends State

func enter(_previous_state: State) -> void:
	if owner.is_on_floor():
		owner.velocity.y = owner.jump_strength
		owner.set_sprite_animation("jump")  # Asegurar animación de salto
	else:
		transition.emit("StateIdleIa")

func physics_update(delta: float) -> void:
	# Aplicar gravedad
	if not owner.is_on_floor():
		owner.velocity.y += owner.gravity * delta
	
	if owner.is_on_floor() and owner.velocity.y <= 0:
		transition.emit("StateIdleIa")
