# ▷ LootableCorpse.gd
class_name LootableCorpse
extends StaticBody3D

signal toggle_inventory(external_inventory_owner)
@export var inventory_data: InventoryData
@export var analysis_time: float = 3.0  # Tiempo personalizable
var is_analyzed: bool = false

func player_interact() -> void:
	if !is_analyzed:
		Global.player.start_analysis(self, analysis_time)  # Pasa el tiempo al jugador
	else:
		toggle_inventory.emit(self)

func _on_analysis_completed():
	is_analyzed = true
	toggle_inventory.emit(self)  # Abre el inventario
