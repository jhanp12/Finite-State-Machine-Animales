extends Control

signal drop_slot_data(slot_data: SlotData)
signal force_close

var grabbed_slot_data: SlotData
var external_inventory_owner

@onready var player_inventory = $PlayerInventory
@onready var grabbed_slot = $GrabbedSlot
@onready var external_inventory = $ExternalInventory
@onready var equip_inventory = $EquipInventory
@onready var weapon_inventory = $WeaponInventory
@onready var craft_inventory: PanelContainer = $CraftInventory
@onready var projectile_inventory: PanelContainer = $ProjectileInventory

func _physics_process(_delta: float) -> void:
	if grabbed_slot.visible:
		grabbed_slot.global_position = get_global_mouse_position() + Vector2(5, 5)

	if external_inventory_owner \
			and external_inventory_owner.global_position.distance_to(PlayerManager.get_global_position()) > 4:
		force_close.emit()
		
func set_player_inventory_data(inventory_data: InventoryData) -> void:
	if not inventory_data.inventory_interact.is_connected(Callable(self, "on_inventory_interact")):
		inventory_data.inventory_interact.connect(Callable(self, "on_inventory_interact"))
	player_inventory.set_inventory_data(inventory_data)

func set_equip_inventory_data(inventory_data: InventoryData) -> void:
	if not inventory_data.inventory_interact.is_connected(Callable(self, "on_inventory_interact")):
		inventory_data.inventory_interact.connect(Callable(self, "on_inventory_interact"))
	equip_inventory.set_inventory_data(inventory_data)

func set_craft_inventory_data(inventory_data: InventoryData) -> void:
	if not inventory_data.inventory_interact.is_connected(Callable(self, "on_inventory_interact")):
		inventory_data.inventory_interact.connect(Callable(self, "on_inventory_interact"))
	craft_inventory.set_inventory_data(inventory_data)

func set_weapon_inventory_data(inventory_data: InventoryData) -> void:
	if not inventory_data.inventory_interact.is_connected(Callable(self, "on_inventory_interact")):
		inventory_data.inventory_interact.connect(Callable(self, "on_inventory_interact"))
	weapon_inventory.set_inventory_data(inventory_data)

func set_projectile_inventory_data(inventory_data: InventoryData) -> void:
	if not inventory_data.inventory_interact.is_connected(Callable(self, "on_inventory_interact")):
		inventory_data.inventory_interact.connect(Callable(self, "on_inventory_interact"))
	projectile_inventory.set_inventory_data(inventory_data)

func set_external_inventory(_external_inventory_owner) -> void:
	external_inventory_owner = _external_inventory_owner
	var inventory_data = external_inventory_owner.inventory_data

	if not inventory_data.inventory_interact.is_connected(Callable(self, "on_inventory_interact")):
		inventory_data.inventory_interact.connect(Callable(self, "on_inventory_interact"))
	external_inventory.set_inventory_data(inventory_data)

	external_inventory.show()

func clear_external_inventory() -> void:
	if external_inventory_owner:
		var inventory_data = external_inventory_owner.inventory_data
		
		inventory_data.inventory_interact.disconnect(on_inventory_interact)
		external_inventory.clear_inventory_data(inventory_data)

		external_inventory.hide()
		external_inventory_owner = null

func on_inventory_interact(inventory_data: InventoryData, index: int, button: int) -> void:
	if inventory_data is InventoryDataCraft and index == inventory_data.get_result_slot_index():
		craft_item(inventory_data)
		return
	match [grabbed_slot_data, button]:
		[null, MOUSE_BUTTON_LEFT]:
			grabbed_slot_data = inventory_data.grab_slot_data(index)
		[_, MOUSE_BUTTON_LEFT]:
			grabbed_slot_data = inventory_data.drop_slot_data(grabbed_slot_data, index)
		[null, MOUSE_BUTTON_RIGHT]:
			inventory_data.use_slot_data(index)
		[_, MOUSE_BUTTON_RIGHT]:
			grabbed_slot_data = inventory_data.drop_single_slot_data(grabbed_slot_data, index)
			
	update_grabbed_slot()

func craft_item(craft_data: InventoryDataCraft) -> void:
	var result_slot_index = craft_data.get_result_slot_index()
	
	# Verificar y guardar el resultado ANTES de consumir ingredientes
	if craft_data.slot_datas[result_slot_index]:
		var result = craft_data.slot_datas[result_slot_index].duplicate()
		craft_data.consume_ingredients()  # Esto actualizará el slot después
		grabbed_slot_data = result
		update_grabbed_slot()
		# Limpiar el slot de resultado después de obtenerlo
		craft_data.slot_datas[result_slot_index] = null

func update_grabbed_slot() -> void:
	if grabbed_slot_data:
		grabbed_slot.show()
		grabbed_slot.set_slot_data(grabbed_slot_data)
	else:
		grabbed_slot.hide()

func _on_gui_input(event: InputEvent)-> void:
	if event is InputEventMouseButton \
			and event.is_pressed() \
			and grabbed_slot_data:
				
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				drop_slot_data.emit(grabbed_slot_data)
				grabbed_slot_data = null
			MOUSE_BUTTON_RIGHT:
				drop_slot_data.emit(grabbed_slot_data.create_single_slot_data())
				if grabbed_slot_data.quantity < 1:
					grabbed_slot_data = null
				
		update_grabbed_slot()

func _on_visibility_changed()-> void:
	if not visible and grabbed_slot_data:
		drop_slot_data.emit(grabbed_slot_data)
		grabbed_slot_data = null
		update_grabbed_slot()
