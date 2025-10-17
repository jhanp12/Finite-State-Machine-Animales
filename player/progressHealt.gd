extends TextureProgressBar

@export_category("Health Settings")
@export var health_node: Health
@export var animate_speed: float = 0.3
@export var damage_flash_color: Color = Color(1, 0, 0, 0.3)
@export var heal_flash_color: Color = Color(0, 1, 0, 0.3)
@export var death_color: Color = Color(0.5, 0, 0, 1)

@export_category("Critical Effects")
@export var crack_frames: SpriteFrames  # SpriteFrames creado en el editor
@export var crack_animation_speed: float = 10.0

@export_category("UI Elements")
@export var value_label: Label
@export var damage_flash: ColorRect

var _current_health: int
var _max_health: int
var _active_tween: Tween
var _scale_tween: Tween
var _vibration_tween: Tween
var _original_scale: Vector2
var _original_position: Vector2
var _crack_animator: AnimatedSprite2D
# Configuración de frames según vida
var _damage_thresholds = [100, 85, 75, 65, 45, 35, 25]
var _current_crack_frame = 0

func _ready() -> void:
	if !health_node:
		printerr("Health node no asignado en ", name)
		set_process(false)
		return
	
	_original_scale = scale
	_original_position = position
	_initialize_health()
	_connect_signals()
	_setup_crack_animation()

func _setup_crack_animation() -> void:
	_crack_animator = AnimatedSprite2D.new()
	_crack_animator.sprite_frames = crack_frames
	_crack_animator.animation = "crack_anim"
	_crack_animator.centered = true
	_crack_animator.modulate.a = 0.0  # Inicialmente invisible
	_crack_animator.position = size / 2
	_crack_animator.stop()  # No reproducir automáticamente
	add_child(_crack_animator)

func _update_crack_frame() -> void:
	var health_percent = (_current_health / float(_max_health)) * 100
	
	# Determinar el frame basado en el daño acumulado
	var new_frame = 0
	for i in range(_damage_thresholds.size()):
		if health_percent <= _damage_thresholds[i]:
			new_frame = i
		else:
			break
	
	if new_frame != _current_crack_frame:
		_current_crack_frame = new_frame
		_crack_animator.frame = new_frame
		_crack_animator.modulate.a = 1.0 if new_frame > 0 else 0.0

func _initialize_health() -> void:
	_max_health = health_node.max
	_current_health = health_node.current
	max_value = _max_health
	value = _current_health
	_update_label()

func _connect_signals() -> void:
	health_node.damaged.connect(_on_damaged)
	health_node.healed.connect(_on_healed)
	health_node.died.connect(_on_death)
	health_node.revived.connect(_on_revive)

func _on_damaged(_entity: Node, _amount: int, applied: int, _multiplier: float) -> void:
	_handle_health_change(applied, false)
	_play_flash_effect(damage_flash_color)
	_play_scale_effect(Vector2(1.1, 1.0))
	_play_vertical_impact_effect()
	
func _on_healed(_entity: Node, _amount: int, applied: int, _multiplier: float) -> void:
	_handle_health_change(applied, true)
	_play_flash_effect(heal_flash_color)
	_play_heal_effect()  
	_update_crack_frame()

func _play_heal_effect() -> void:
	var original_scale = Vector2(3.0, 3.0)
	var target_scale = original_scale * Vector2(1.03, 0.97)  # Efecto inverso al daño
	var vertical_move = size.y * 0.01  # Movimiento más suave
	
	var tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# Animación de pulsación hacia arriba
	tween.parallel().tween_property(self, "scale", target_scale, 0.15)
	tween.parallel().tween_property(self, "position:y", _original_position.y - vertical_move, 0.15)
	
	# Efecto de burbujeo al recuperar vida
	tween.parallel().tween_property(self, "scale", original_scale * 1.02, 0.3)
	tween.parallel().tween_property(self, "position:y", _original_position.y + vertical_move, 0.3)
	
	tween.tween_property(self, "scale", original_scale, 0.2).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "position:y", _original_position.y, 0.2)

func _play_vertical_impact_effect() -> void:
	var original_scale = Vector2(3.0, 3.0)  # Tu escala base
	var target_scale = original_scale * Vector2(0.97, 1.03)  # Modificación sutil
	
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	# Efecto de escala vertical suave
	tween.parallel().tween_property(self, "scale", target_scale, 0.1)
	
	# Movimiento vertical mínimo (2% de la altura)
	var vertical_move = size.y * 0.02
	tween.parallel().tween_property(self, "position:y", position.y - vertical_move, 0.1)
	
	# Recuperación con elasticidad suave
	tween.tween_property(self, "scale", original_scale, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.parallel().tween_property(self, "position:y", position.y, 0.4)


func _handle_health_change(_amount: int, _is_heal: bool) -> void:
	_max_health = health_node.max
	_current_health = health_node.current
	
	if _active_tween && _active_tween.is_valid():
		_active_tween.kill()
	
	_active_tween = create_tween().set_trans(Tween.TRANS_SINE).bind_node(self)
	_active_tween.tween_property(self, "value", _current_health, animate_speed)
	_update_label()
	_check_vibration()
	_update_crack_frame()
	
func _update_label() -> void:
	if value_label:
		value_label.text = "%d" % _current_health

func _play_flash_effect(color: Color) -> void:
	if !damage_flash:
		return
	
	var flash_tween = create_tween().set_parallel(true).bind_node(self)
	damage_flash.color = color
	flash_tween.tween_property(damage_flash, "color:a", 0.0, animate_speed).from(0.5)

func _play_scale_effect(scale_factor: Vector2) -> void:
	if _scale_tween && _scale_tween.is_valid():
		_scale_tween.kill()
	
	_scale_tween = create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).bind_node(self)
	var target_scale = _original_scale * scale_factor
	_scale_tween.tween_property(self, "scale", _original_scale, animate_speed * 2).from(target_scale)

func _check_vibration() -> void:
	_update_crack_frame()

	if _current_health <= 30 && _current_health > 0:
		_start_vibration()
	else:
		_stop_vibration()


func _start_vibration() -> void:
	if _vibration_tween && _vibration_tween.is_valid():
		return
	
	_vibration_tween = create_tween().set_loops(0)
	for i in 4:
		var offset = Vector2(
			randf_range(-2, 2),  # Menos movimiento horizontal
			randf_range(-5, 0)   # Énfasis en movimiento hacia arriba
		)
		_vibration_tween.tween_property(self, "position", _original_position + offset, 0.05)
	_vibration_tween.tween_property(self, "position", _original_position, 0.1)

func _stop_vibration() -> void:
	if _vibration_tween:
		_vibration_tween.kill()
		_vibration_tween = null
	position = _original_position

func _show_crack_animation() -> void:
	var tween = create_tween().bind_node(self)
	tween.kill()
	tween = create_tween().bind_node(self)
	tween.tween_property(_crack_animator, "modulate:a", 0.8, 0.3)
	_crack_animator.play()

func _hide_crack_animation() -> void:
	var tween = create_tween().bind_node(self)
	tween.kill()
	tween = create_tween().bind_node(self)
	tween.tween_property(_crack_animator, "modulate:a", 0.0, 0.3)
	tween.tween_callback(_crack_animator.stop)

func _on_death(_entity: Node) -> void:
	modulate = death_color
	if value_label:
		value_label.modulate = Color(1, 0, 0)
	_stop_vibration()
	_hide_crack_animation()

func _on_revive(_entity: Node) -> void:
	modulate = Color.WHITE
	if value_label:
		value_label.modulate = Color.WHITE
	_handle_health_change(0, true)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED && _crack_animator:
		_crack_animator.position = size / 2
		var frame_texture = crack_frames.get_frame_texture("crack_anim", 0)
		if frame_texture:
			_crack_animator.scale = size / frame_texture.get_size()

func _exit_tree() -> void:
	if _crack_animator:
		_crack_animator.queue_free()
