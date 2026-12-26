extends Node2D
class_name NetDeltaCompressionSync2D

## Compresses 2D position by snapping to fixed decimal increments

var last_synced_pos: Vector2 = Vector2.ZERO

func get_compressed_delta() -> Vector2i:
	var diff: Vector2 = global_position - last_synced_pos
	return Vector2i(roundi(diff.x * 10.0), roundi(diff.y * 10.0))

func apply_compressed_delta(delta_pos: Vector2i) -> void:
	var offset: Vector2 = Vector2(delta_pos.x * 0.1, delta_pos.y * 0.1)
	global_position += offset
	last_synced_pos = global_position
