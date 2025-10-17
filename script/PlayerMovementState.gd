class_name PlayerMovementState
extends State

var PLAYER: Player
var ANIMATION: AnimationPlayer
var WEAPON: WeaponController

func _ready() -> void:
	await owner.ready
	PLAYER = owner as Player
	ANIMATION = PLAYER.ANIMATIONPLAYER
	WEAPON = PLAYER.WEAPON_CONTROLLER
	
func enter(_previous_state: State) -> void:
	# Aquí puedes utilizar el estado anterior si es necesario
	pass
	
func update(_delta: float) -> void:
	pass
