extends PanelContainer

const Slot = preload("res://inventory/slot.tscn")
@onready var item_grid: GridContainer = $MarginContainer/ItemGrid

func set_inventory_data(inventory_data: InventoryData) -> void:
	if not inventory_data.inventory_update.is_connected(Callable(self, "populate_item_grid")):
		inventory_data.inventory_update.connect(Callable(self, "populate_item_grid"))
	populate_item_grid(inventory_data)

func clear_inventory_data(inventory_data: InventoryData) -> void:
	inventory_data.inventory_update.disconnect(populate_item_grid)
	
func populate_item_grid(inventory_data: InventoryData) -> void:
	# Limpiar slots antiguos
	for child in item_grid.get_children():
		child.queue_free()
	
	# Crear slots según el tamaño configurado
	for i in range(inventory_data.slot_datas.size()):
		var slot = Slot.instantiate()
		slot.set_slot_index(i)
		item_grid.add_child(slot)
		
	for child in item_grid.get_children():
		child.queue_free()

	for i in range(inventory_data.slot_datas.size()):
		var slot_data = inventory_data.slot_datas[i]
		var slot = Slot.instantiate()
		slot.set_slot_index(i)
		item_grid.add_child(slot)
		
		if slot.has_signal("slot_clicked"):
			slot.slot_clicked.connect(inventory_data.on_slot_clicked)
		
		if slot_data:
			slot.set_slot_data(slot_data)
