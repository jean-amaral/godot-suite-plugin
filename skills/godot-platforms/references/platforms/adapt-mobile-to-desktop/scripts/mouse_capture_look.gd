extends Node2D
class_name MouseLook2D

## Expert 2D Mouse Aiming / Cursor Tracking
## Rotates a 2D entity or weapon towards the desktop mouse cursor.

@export var rotation_speed: float = 15.0

func _process(delta: float) -> void:
	var mouse_pos: Vector2 = get_global_mouse_position()
	var desired_angle: float = (mouse_pos - global_position).angle()
	global_rotation = rotate_toward(global_rotation, desired_angle, rotation_speed * delta)
