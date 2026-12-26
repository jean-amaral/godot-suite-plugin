extends CharacterBody2D
class_name NetPredictionReconciliation2D

## Client-side 2D prediction with authoritative server reconciliation

var pending_inputs: Array[Dictionary] = []
var server_position: Vector2 = Vector2.ZERO

func reconcile_state(auth_pos: Vector2, auth_tick: int) -> void:
	global_position = auth_pos
	pending_inputs = pending_inputs.filter(func(input: Dictionary) -> bool: return input["tick"] > auth_tick)
	for input in pending_inputs:
		velocity = input["dir"] * 200.0
		move_and_slide()
