extends InventoryData
class_name InventoryDataProjectile

func drop_slot_data(grabbed_slot_data: SlotData, index: int) -> SlotData:
	if not grabbed_slot_data or not grabbed_slot_data.item_data is ItemDataProjectile:
		return grabbed_slot_data
	
	var previous_item = slot_datas[index]
	var result = super.drop_slot_data(grabbed_slot_data, index)
	
	if slot_datas[index] != previous_item:
		inventory_update.emit(self)
	
	return result

func drop_single_slot_data(grabbed_slot_data: SlotData, index: int) -> SlotData:
	if not grabbed_slot_data.item_data is ItemDataProjectile:
		return grabbed_slot_data
	
	return super.drop_single_slot_data(grabbed_slot_data, index)
