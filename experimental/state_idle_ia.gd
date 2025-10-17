extends State

@export var idle_duration_range: Vector2 = Vector2(2, 5)  # Tiempo mínimo y máximo en Idle
var idle_timer: float = 0.0

func enter(_previous_state: State) -> void:
	owner.velocity = Vector3.ZERO
	idle_timer = randf_range(idle_duration_range.x, idle_duration_range.y)
	owner.set_sprite_animation("idle")  # Cambiar a animación de caminar
	

func physics_update(delta: float) -> void:
	idle_timer -= delta
	if idle_timer <= 0:
		var random_value = randf()
		if random_value < 0.5:  # 50% Walk
			transition.emit("StateWalk")
		elif random_value < 0.7:  # 20% Explore (50-70%)
			transition.emit("StateExplore")
		elif random_value < 0.8:  # 10% Jump (70-80%)
			transition.emit("StateJump")
		else:  # 20% Rest
			transition.emit("StateRest")
