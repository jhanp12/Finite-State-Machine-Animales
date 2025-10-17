extends ItemData
class_name ItemDataConsumable

@export var heal_value:int

func use(target) -> void:
	if heal_value != 0 && target.has_method("heal"):
		var health_component = target.health_component
		if health_component && health_component.current < health_component.max:
			target.heal(heal_value)
