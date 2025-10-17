class_name StateMachine
extends Node

@export var CURRENT_STATE: State
var states: Dictionary = {}
var is_active: bool = true 

func _ready() -> void:
	for child in get_children():
		if child is State:
			print("Registrando estado: ", child.name) # Debug
			states[child.name] = child
			child.transition.connect(on_child_transition)
		else:
			push_warning("State machine contains incompatible child node: " + str(child.name))
	
	# Debug: listar estados disponibles
	for state_name in states.keys():
		print("Available state: ", state_name)
	
	if CURRENT_STATE == null or not states.has(CURRENT_STATE.name):
		push_error("Invalid initial state")
		return
	
	await owner.ready
	CURRENT_STATE.enter(null)
	
func _process(delta: float) -> void:
	if CURRENT_STATE:
		CURRENT_STATE.update(delta)
		Global.debug.add_property("Current State", CURRENT_STATE.name, 1)

func _physics_process(delta: float) -> void:
	if CURRENT_STATE:
		CURRENT_STATE.physics_update(delta)

func on_child_transition(new_state_name: StringName) -> void:
	var new_state = states.get(new_state_name)
	if new_state != null:
		if new_state != CURRENT_STATE:
			CURRENT_STATE.exit()
			new_state.enter(CURRENT_STATE)
			CURRENT_STATE = new_state
	else:
		push_warning("State '" + str(new_state_name) + "' does not exist in the state machine")

func force_transition_to(new_state_name: StringName) -> void:
	if not is_active:
		return
	
	var new_state = states.get(new_state_name)
	
	if new_state && new_state != CURRENT_STATE:
		print("Transicionando a: ", new_state_name)
		CURRENT_STATE.exit()
		new_state.enter(CURRENT_STATE)
		CURRENT_STATE = new_state
		
		if new_state_name == "StateDeath":
			disable_state_machine()
	else:
		push_warning("Estado no encontrado: %s. Estados disponibles: %s" % [
			new_state_name, 
			states.keys()
		])
func disable_state_machine():
	is_active = false
	set_process(false)
	set_physics_process(false)
