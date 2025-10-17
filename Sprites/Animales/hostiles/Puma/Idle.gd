# StateIdle.gd
extends State

@export var explore_weight: float = 0.7
@export var idle_duration_range: Vector2 = Vector2(2, 5)
var idle_timer: float = 0.0

func enter(_previous_state: State) -> void:
	owner.velocity = Vector3.ZERO
	idle_timer = randf_range(idle_duration_range.x, idle_duration_range.y)
	owner.set_sprite_animation("idle")

func physics_update(delta: float) -> void:
	idle_timer -= delta
	if idle_timer <= 0:
		var random_value = randf()
		if random_value < 0.2:
			transition.emit("Walk")
		elif random_value < 0.9:  # Redistribución de probabilidades
			transition.emit("Explore")
		else:
			transition.emit("Rest")
