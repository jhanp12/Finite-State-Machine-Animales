extends Node

const PickUp = preload("res://item/pick_up/pick_up.tscn")

@onready var player = $Player
@onready var inventory_interface = $UI/InventoryInterface
@onready var hot_bar_inventory = $UI/HotBarInventory
@onready var analysis_progress_bar: TextureProgressBar = $Player/UserInterface/AnalysisProgressBar


func _ready() -> void:
	NavigationServer3D.set_debug_enabled(true)
	player.toggle_inventory.connect(toggle_inventory_interface)
	inventory_interface.set_player_inventory_data(player.inventory_data)
	inventory_interface.set_equip_inventory_data(player.equip_inventory_data)
	inventory_interface.set_weapon_inventory_data(player.weapon_inventory_data)
	inventory_interface.set_projectile_inventory_data(player.projectile_inventory_data)
	inventory_interface.set_craft_inventory_data(player.craft_inventory_data)
	inventory_interface.force_close.connect(toggle_inventory_interface)
	hot_bar_inventory.set_inventory_data(player.inventory_data)
	
	for node in get_tree().get_nodes_in_group("external_inventory"):
		node.toggle_inventory.connect(toggle_inventory_interface)
	# Conectar nuevas instancias automáticamente
	get_tree().node_added.connect(_on_node_added)
	if analysis_progress_bar:
		analysis_progress_bar.analysis_completed.connect(_on_analysis_completed)
		
func _on_analysis_completed(entity):
	entity._on_analysis_completed() # Llama al método del cuerpo en lugar de eliminarlo

func _on_analysis_cancelled():
	pass 
	
func _on_node_added(node: Node):
	if node.is_in_group("external_inventory") && node is StaticBody3D:
		node.toggle_inventory.connect(toggle_inventory_interface)

func toggle_inventory_interface(external_inventory_owner=null)-> void:
	inventory_interface.visible = not inventory_interface.visible
	
	if inventory_interface.visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		hot_bar_inventory.hide()
		
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		hot_bar_inventory.show()

	if external_inventory_owner and inventory_interface.visible:
		inventory_interface.set_external_inventory(external_inventory_owner)
	else:
		inventory_interface.clear_external_inventory()


func _on_inventory_interface_drop_slot_data(slot_data) -> void:
	var pick_up = PickUp.instantiate()
	pick_up.slot_data = slot_data
	pick_up.position = player.get_drop_position()
	add_child(pick_up)
