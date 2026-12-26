class_name RevivalCheckpointValidator
extends Area2D

## Expert 2D Checkpoint Validator.
## Ensures players can't downgrade their progress index when backtracking.

signal checkpoint_validated(checkpoint_pos: Vector2, checkpoint_id: String, progress_index: int)

@export var checkpoint_id: String = ""
@export var progress_index: int = 0

var _highest_progress: int = 0

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("Player") and progress_index >= _highest_progress:
		_highest_progress = progress_index
		checkpoint_validated.emit(global_position, checkpoint_id, progress_index)
