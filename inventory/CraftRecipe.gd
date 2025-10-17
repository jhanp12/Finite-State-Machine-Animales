extends Resource
class_name CraftRecipe

@export var ingredients: Array[SlotData]  # Slots en ORDEN específico
@export var result: SlotData

func matches(input_slots: Array[SlotData]) -> bool:
	# Validar estructura de la receta
	if !self || !result || !result.item_data || ingredients.is_empty():
		return false
	
	# Crear copia temporal de los slots de entrada
	var temp_slots = input_slots.duplicate(true)
	
	# Verificar cada ingrediente en posición exacta
	for i in range(ingredients.size()):
		var required = ingredients[i]
		if !required || !required.item_data:
			continue
			
		if i >= temp_slots.size() || !temp_slots[i] || temp_slots[i].item_data != required.item_data:
			return false
			
		if temp_slots[i].quantity < required.quantity:
			return false
			
	return true
	# Seguro
