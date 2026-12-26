extends Node
class_name MultiplayerSync2D

## Reusable 2D networked transform synchronizer

@export var sync_rate_hz: float = 20.0
@export var interpolation_speed: float = 15.0

var _target_position: Vector2
var _target_rotation: float

func _physics_process(delta: float) -> void:
	var parent: Node2D = get_parent() as Node2D
	if not parent:
		return
	
	if not is_multiplayer_authority():
		parent.global_position = parent.global_position.lerp(_target_position, interpolation_speed * delta)
		parent.global_rotation = lerp_angle(parent.global_rotation, _target_rotation, interpolation_speed * delta)

@rpc("unreliable", "call_remote")
func update_remote_state(pos: Vector2, rot: float) -> void:
	_target_position = pos
	_target_rotation = rot
