extends TextureProgressBar

signal analysis_completed(entity)
signal analysis_cancelled

var current_entity: Node = null
var is_analyzing: bool = false
var tween: Tween = null

const BASE_COLOR: Color = Color(1, 1, 1, 1)
const PULSE_AMPLITUDE: float = 0.1
const PULSE_SPEED: float = 0.7  # Velocidad más lenta del pulso

func _ready():
	fill_mode = FILL_CLOCKWISE
	radial_center_offset = Vector2(0.5, 0.5)
	visible = false

func _process(_delta: float) -> void:
	if is_analyzing:
		# Pulso más lento ajustando PULSE_SPEED
		var pulse_factor = 1.0 + PULSE_AMPLITUDE * sin(Time.get_ticks_msec() / 1000.0 * PULSE_SPEED * PI * 2)
		modulate = BASE_COLOR * pulse_factor

func start_analysis(entity: Node, analysis_time: float) -> void:
	if is_analyzing:
		cancel_analysis()
	
	current_entity = entity
	visible = true
	modulate = BASE_COLOR  # Resetear color
	is_analyzing = true
	value = 0
	
	if tween:
		tween.kill()
	
	tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "value", 100.0, analysis_time)
	tween.tween_callback(_on_tween_finished)

func _on_tween_finished() -> void:
	if is_analyzing && is_instance_valid(current_entity):
		finish_analysis()

func finish_analysis() -> void:
	if is_analyzing:
		analysis_completed.emit(current_entity)
	reset_analysis()

func cancel_analysis() -> void:
	if is_analyzing:
		analysis_cancelled.emit()
		reset_analysis()

func reset_analysis() -> void:
	if tween:
		tween.kill()
		tween = null
	value = 0
	visible = false
	is_analyzing = false
	current_entity = null
	modulate = BASE_COLOR  # Asegurar color completo para próxima vez
