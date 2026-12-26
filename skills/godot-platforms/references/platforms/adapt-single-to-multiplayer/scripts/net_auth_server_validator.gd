extends Node
class_name NetAuthServerValidator2D

## Validates client-requested 2D movement against maximum speed limits

@export var max_speed: float = 300.0
@export var tolerance_factor: float = 1.15

func validate_move(player: Node2D, new_pos: Vector2, delta: float) -> bool:
	var distance: float = player.global_position.distance_to(new_pos)
	var max_allowed_distance: float = max_speed * delta * tolerance_factor
	return distance <= max_allowed_distance
