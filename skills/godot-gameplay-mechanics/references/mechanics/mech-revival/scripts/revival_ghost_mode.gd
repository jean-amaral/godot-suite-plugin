class_name RevivalGhostMode
extends Node

## Expert 2D Ghost/Spirit Mode logic.
## Swaps collision masks and modulates visuals upon death.

func enter_ghost_mode(player: CharacterBody2D) -> void:
	# Disable 'standard' collision, enable 'ghost' layer (e.g. Layer 5)
	player.collision_layer = 1 << 4
	player.collision_mask = (1 << 0) | (1 << 4) # Walls + Ghosts only
	player.modulate.a = 0.5
