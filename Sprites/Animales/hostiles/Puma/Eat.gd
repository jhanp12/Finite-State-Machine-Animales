extends State

@export var eat_duration_range: Vector2 = Vector2(3, 5)
@export var animation_speed: float = 8.0

var eat_timer: float = 0.0
var frame_time: float = 0.0
var current_frame: int = 0
var consumed_corpses: Array = []

func enter(_previous_state: State) -> void:
	owner.current_target = null  # Cancela cualquier objetivo de ataque
	owner.velocity = Vector3.ZERO
	owner.set_sprite_animation("eating")
	eat_timer = randf_range(eat_duration_range.x, eat_duration_range.y)
	current_frame = 0
	frame_time = 0.0

func physics_update(delta: float) -> void:
	if not owner.detector.is_colliding():
		transition.emit("Idle")
		return
	
	var collider = owner.detector.get_collider()
	if collider.is_in_group("LootableCorpse") && !consumed_corpses.has(collider):
		transition.emit("Idle")
		return
	
	# Animación de comer
	frame_time += delta
	if frame_time >= 1.0 / animation_speed:
		frame_time = 0.0
		current_frame = (current_frame + 1) % 24
		owner.update_sprite_frame(current_frame)
	
	# Temporizador de estado
	eat_timer -= delta
	if eat_timer <= 0:
		var random_value = randf()
		if random_value < 0.7:
			transition.emit("Idle")
		elif random_value < 0.85:
			transition.emit("Walk")
		else:
			transition.emit("Rest")
	if eat_timer <= 0:
		consumed_corpses.append(collider)
		collider.queue_free()  # Opcional: eliminar el cadáver del juego
		transition.emit("Idle")
func exit() -> void:
	pass
