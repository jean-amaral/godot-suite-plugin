class_name RevivalStateResetGuard
extends Node

## Expert 2D Physics & State Reset Guard.
## Essential for preventing post-respawn jitter or residual death momentum.

func clean_player_state(player: CharacterBody2D) -> void:
	player.velocity = Vector2.ZERO
	if player.has_node("StateMachine"):
		var sm: Node = player.get_node("StateMachine")
		if sm.has_method("transition_to"):
			sm.call("transition_to", "Idle")
