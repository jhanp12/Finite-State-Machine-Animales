extends State

func enter(_previous_state: State) -> void:
	print("Entrando al estado Jump.")
	if owner.is_on_floor():
		owner.velocity.y = owner.jump_strength
	else:
		transition.emit("Idle")  # Transición inmediata si no está en el suelo

func physics_update(delta: float) -> void:
	# Aplicar gravedad
	if not owner.is_on_floor():
		owner.velocity.y += owner.gravity * delta
	
	# Mover al personaje
	owner.move_and_slide()

	# Verificar aterrizaje
	if owner.is_on_floor() and owner.velocity.y <= 0:
		print("El pollo ha aterrizado.")
		transition.emit("Idle")
