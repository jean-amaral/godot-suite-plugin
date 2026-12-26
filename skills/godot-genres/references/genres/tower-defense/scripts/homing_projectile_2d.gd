extends Area2D
class_name HomingProjectile2D

## Expert 2D Homing Projectile
## Smooth rotation towards 2D target node.

@export var speed: float = 300.0
@export var turn_speed: float = 8.0
var target: Node2D = null

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return
	
	var desired_angle: float = (target.global_position - global_position).angle()
	global_rotation = rotate_toward(global_rotation, desired_angle, turn_speed * delta)
	position += Vector2.RIGHT.rotated(global_rotation) * speed * delta
