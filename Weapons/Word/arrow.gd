# Arrow.gd
class_name Arrow extends Area3D

var damage: int = 10
var speed: float = 30.0
var projectile_gravity: float = 9.8
var charge_percentage: float = 1.0
var velocity: Vector3 = Vector3.ZERO
var launched: bool = false

func _physics_process(delta: float) -> void:
	if launched:
		# Aplicar gravedad dinámica
		velocity.y -= projectile_gravity * delta * (2.0 - charge_percentage)
		global_translate(velocity * delta)
		
		# Rotación dinámica
		if velocity.length() > 0:
			var rotation_speed = 5.0 + (1.0 - charge_percentage) * 10.0
			look_at(global_position + velocity.normalized(), Vector3.UP)
			rotate_object_local(Vector3.RIGHT, PI/2 * delta * rotation_speed)

func launch(direction: Vector3, charge: float) -> void:
	velocity = direction.normalized() * speed * charge  
	launched = true
	
	# Tiempo de vida dinámico
	get_tree().create_timer(3.0 * charge_percentage).timeout.connect(_on_arrow_timeout)

func _on_arrow_timeout():
	if is_instance_valid(self):
		queue_free()

func _on_body_entered(body: Node) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()
