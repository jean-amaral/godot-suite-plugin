extends Node2D
class_name NetSnapshotInterpolation2D

## Smooth snapshot interpolation buffer for 2D network entities

var snapshots: Array[Dictionary] = []

func add_snapshot(timestamp: float, pos: Vector2) -> void:
	snapshots.append({"time": timestamp, "pos": pos})
	if snapshots.size() > 20:
		snapshots.pop_front()

func _process(_delta: float) -> void:
	if snapshots.size() >= 2:
		var target_pos: Vector2 = snapshots[-1]["pos"]
		global_position = global_position.lerp(target_pos, 0.2)
