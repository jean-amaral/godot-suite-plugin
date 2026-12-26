class_name EasterSquashStretchJuice
extends Node

## Expert 2D squash and stretch 'juice' for interactive objects (Eggs).
## Uses a single Tween to generate organic 2D physical responses.

@export var target_node: Node2D

func apply_impact_juice(intensity: float = 0.2) -> void:
	if not target_node:
		return

	var tween: Tween = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

	# Squash: Flatten Y, Widen X
	tween.tween_property(target_node, "scale", Vector2(1.0 + intensity, 1.0 - intensity), 0.1)
	# Snap back to normal
	tween.tween_property(target_node, "scale", Vector2.ONE, 0.4)
