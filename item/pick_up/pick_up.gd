extends RigidBody3D

@export var slot_data: SlotData

@onready var sprite_3d = $Sprite3D

func _ready() -> void:
	sprite_3d.texture = slot_data.item_data.texture
	
func _physics_process(delta: float) -> void:
	sprite_3d.rotate_y(delta)

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.has_method("get_inventory_data"):
		var inventory_data = body.get_inventory_data()
		if inventory_data and inventory_data.pick_up_slot_data(slot_data):
			queue_free()
