extends Resource
class_name InventoryData

const MAX_STACK_SIZE: int = 99

signal inventory_update(inventory_data: InventoryData)
signal inventory_interact(inventory_data: InventoryData, index: int, button: int)

@export var slot_datas: Array[SlotData]

func _validate_property(property: Dictionary) -> void:
	if property.name == "recipes" && Engine.is_editor_hint():
		property.usage = PROPERTY_USAGE_DEFAULT  # Forzar actualización en editor

func grab_slot_data(index: int) -> SlotData:
	var slot_data = slot_datas[index]
	if slot_data:
		slot_datas[index] = null
		inventory_update.emit(self)
		return slot_data
	else:
		return null

func drop_slot_data(grabbed_slot_data: SlotData, index: int) -> SlotData:
	var slot_data = slot_datas[index]

	var return_slot_data: SlotData = null
	if slot_data and slot_data.can_merge_with(grabbed_slot_data):
		slot_data.fully_merge_with(grabbed_slot_data)
		if grabbed_slot_data.quantity > 0:
			return_slot_data = grabbed_slot_data
	elif slot_data and slot_data.item_data == grabbed_slot_data.item_data:
		var mergeable_quantity = MAX_STACK_SIZE - slot_data.quantity
		if mergeable_quantity > 0:
			var transfer_quantity = min(mergeable_quantity, grabbed_slot_data.quantity)
			slot_data.quantity += transfer_quantity
			grabbed_slot_data.quantity -= transfer_quantity
			if grabbed_slot_data.quantity > 0:
				return_slot_data = grabbed_slot_data
	else:
		slot_datas[index] = grabbed_slot_data
		return_slot_data = slot_data

	inventory_update.emit(self)
	return return_slot_data

func drop_single_slot_data(grabbed_slot_data: SlotData, index: int) -> SlotData:
	var slot_data = slot_datas[index]
	
	# Si el slot de destino tiene un ítem DIFERENTE, no hacer nada
	if slot_data and slot_data.item_data != grabbed_slot_data.item_data:
		return grabbed_slot_data  # Devuelve el stack original sin cambios
	
	# Si el slot está vacío o es del mismo tipo
	if not slot_data:
		slot_datas[index] = grabbed_slot_data.create_single_slot_data()
	elif slot_data.can_merge_with(grabbed_slot_data):
		slot_data.fully_merge_with(grabbed_slot_data.create_single_slot_data())
	else:
		# Solo incrementar si hay espacio y es mismo tipo (ya validado arriba)
		slot_datas[index].quantity += 1
		grabbed_slot_data.quantity -= 1
		
	inventory_update.emit(self)
	
	return grabbed_slot_data if grabbed_slot_data.quantity > 0 else null

func use_slot_data(index: int) -> void:
	var slot_data = slot_datas[index]
	
	if not slot_data:
		return
		
	if slot_data.item_data is ItemDataConsumable:
		# Solo consumir si la vida no está llena
		var player_health = PlayerManager.player.health_component
		if player_health && player_health.current < player_health.max:
			slot_data.quantity -= 1
			PlayerManager.use_slot_data(slot_data)
			if slot_data.quantity < 1:
				slot_datas[index] = null
			
			inventory_update.emit(self)
		else:
			print("La vida ya está llena")

func pick_up_slot_data(slot_data: SlotData) -> bool:
	# Intentar apilar en slots existentes
	for i in range(slot_datas.size()):
		if slot_datas[i] and slot_datas[i].can_merge_with(slot_data):
			slot_datas[i].fully_merge_with(slot_data)
			# Si el artículo se ha apilado completamente, devolvemos true
			if slot_data.quantity == 0:
				inventory_update.emit(self)
				return true
	
	# Intentar apilar en slots con el mismo tipo de artículo
	for i in range(slot_datas.size()):
		if slot_datas[i] and slot_datas[i].item_data == slot_data.item_data:
			var mergeable_quantity = MAX_STACK_SIZE - slot_datas[i].quantity
			if mergeable_quantity > 0:
				var transfer_quantity = min(mergeable_quantity, slot_data.quantity)
				slot_datas[i].quantity += transfer_quantity
				slot_data.quantity -= transfer_quantity
				if slot_data.quantity == 0:
					inventory_update.emit(self)
					return true
	
	# Buscar un slot vacío
	for i in range(slot_datas.size()):
		if not slot_datas[i]:
			slot_datas[i] = slot_data
			inventory_update.emit(self)
			return true
	
	# Si no se pudo apilar ni encontrar un espacio vacío, devolvemos false
	return false

func on_slot_clicked(index: int, button: int) -> void:
	inventory_interact.emit(self, index, button)
	
	# Solo para clases hijas que necesiten verificar recetas
	if self is InventoryDataCraft:
		(self as InventoryDataCraft).check_recipes()
