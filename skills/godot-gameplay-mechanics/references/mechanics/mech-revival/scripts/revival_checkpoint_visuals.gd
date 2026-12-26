class_name RevivalCheckpointVisuals
extends Node2D

## Expert 2D Checkpoint Visual Feedback.
## Displays 'Active' vs 'Inactive' states using CanvasItemMaterial or modulate on a Sprite2D.

@export var active_material: CanvasItemMaterial
@export var inactive_material: CanvasItemMaterial
@onready var sprite: Sprite2D = $Sprite2D

func set_active(is_active: bool) -> void:
	if sprite:
		sprite.material = active_material if is_active else inactive_material
