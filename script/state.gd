class_name State
extends Node

## Señal para transiciones entre estados. Debe emitirse en clases hijas.
## @emit: Cuando se requiera cambiar de estado
# warning-ignore:unused_signal
signal transition(new_state_name: StringName)

# Método protegido para uso en clases derivadas
func _emit_transition(state_name: StringName) -> void:
	transition.emit(state_name)
	
# En clases hijas:
func _on_event():
	_emit_transition("NextState")

# Métodos base (para override)
func enter(_previous_state: State) -> void:
	pass
	
func exit() -> void:
	pass
	
func update(_delta: float) -> void:
	pass
	
func physics_update(_delta: float) -> void:
	pass
