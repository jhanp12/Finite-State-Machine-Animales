extends InventoryData
class_name InventoryDataCraft

@export var recipes: Array[CraftRecipe] = []

func get_ingredient_slots() -> Array[SlotData]:
	return slot_datas.slice(0, slot_datas.size() - 1)

func get_result_slot_index() -> int:
	return slot_datas.size() - 1

func drop_slot_data(grabbed_slot_data: SlotData, index: int) -> SlotData:
	var result = super.drop_slot_data(grabbed_slot_data, index)
	# Verificar recetas después de cualquier operación
	call_deferred("check_recipes")
	return result

func check_recipes() -> void:
	var has_match = false
	
	# Resetear resultado si no hay recetas
	if recipes.is_empty():
		slot_datas[get_result_slot_index()] = null
		inventory_update.emit(self)
		return
	
	# Verificar todas las recetas
	for recipe in recipes:
		if !recipe || !recipe.result || !recipe.result.item_data:  # Validar receta corrupta
			continue
			
		if recipe.matches(get_ingredient_slots()):
			update_result_slot(recipe.result)
			has_match = true
			break
	
	if !has_match:
		slot_datas[get_result_slot_index()] = null
	inventory_update.emit(self)  # Forzar actualización siempre

func update_result_slot(result: SlotData) -> void:
	var result_slot = get_result_slot_index()
	slot_datas[result_slot] = result.duplicate()
	inventory_update.emit(self)

func consume_ingredients() -> void:
	var active_recipe: CraftRecipe = null
	
	# Buscar primera receta válida
	for recipe in recipes:
		if recipe && recipe.matches(get_ingredient_slots()):
			active_recipe = recipe
			break
	
	if active_recipe && slot_datas[get_result_slot_index()]:
		# Consumir solo los ingredientes de la receta activa
		for i in range(active_recipe.ingredients.size()):
			var required = active_recipe.ingredients[i]
			if required && required.item_data && slot_datas[i]:
				slot_datas[i].quantity = max(0, slot_datas[i].quantity - required.quantity)
				if slot_datas[i].quantity <= 0:
					slot_datas[i] = null
		
		check_recipes()  # Actualizar estado inmediatamente

func on_slot_clicked(index: int, button: int) -> void:
	super(index, button) 
	check_recipes()
	inventory_update.emit(self)
