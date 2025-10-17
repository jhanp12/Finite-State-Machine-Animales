extends PanelContainer

signal slot_clicked(index: int, button: int)
var slot_index: int
@onready var texture_rect = $MarginContainer/TextureRect
@onready var quantity_label = $QuantityLabel
var slot_data: SlotData  # Variable para almacenar los datos del slot

func set_slot_data(new_slot_data: SlotData) -> void:
	slot_data = new_slot_data  # Almacenar referencia
	var item_data = slot_data.item_data
	texture_rect.texture = item_data.texture
	tooltip_text = "%s\n%s" % [item_data.name, item_data.description]
	
	if slot_data.quantity > 1:
		quantity_label.text = "x%s" % slot_data.quantity
		quantity_label.show()
	else:
		quantity_label.hide()

func clear_slot() -> void:
	slot_data = null
	texture_rect.texture = null
	quantity_label.hide()

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton\
			and (event.button_index == MOUSE_BUTTON_LEFT\
			or event.button_index == MOUSE_BUTTON_RIGHT)\
			and event.is_pressed():
		emit_signal("slot_clicked", slot_index, event.button_index)

func set_slot_index(index: int) -> void:
	slot_index = index

# Nuevas funciones para manejar el drag and drop
func _can_drop_data(_position, _data) -> bool:
	var craft_inventory = get_parent().get_parent().inventory_data
	if craft_inventory is InventoryDataCraft:
		if slot_index == craft_inventory.get_result_slot_index():
			return false  # Bloquear drops en resultado
	return true

func _get_drag_data(_position):
	var craft_inventory = get_parent().get_parent().inventory_data
	if craft_inventory is InventoryDataCraft:
		if slot_index == craft_inventory.get_result_slot_index() and slot_data:
			return slot_data  # Permitir tomar resultado
	return slot_data

func _drop_data(_position, _data) -> void:
	# Solo para slots que no son de resultado
	if slot_index != 2:
		emit_signal("slot_clicked", slot_index, MOUSE_BUTTON_LEFT)
