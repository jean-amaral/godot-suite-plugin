class_name RevivalGlobalManager
extends Node

## Expert Global 2D Respawn Manager.
## Handles player death, screen transitions, and state restitution.

signal player_died
signal player_respawned

var active_checkpoint_pos: Vector2 = Vector2.ZERO
var respawn_delay: float = 2.0

func trigger_death() -> void:
	player_died.emit()
	await get_tree().create_timer(respawn_delay).timeout
	_perform_respawn()

func _perform_respawn() -> void:
	var player := get_tree().get_first_node_in_group("Player") as Node2D
	if player:
		player.global_position = active_checkpoint_pos
		if player.has_method("revive"):
			player.call("revive")
	player_respawned.emit()
