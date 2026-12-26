class_name SecretVisibilityDetector
extends Node2D

## Expert 2D Dot-Product Hidden Wall Detection.
## Triggers a reveal if the player is facing directly toward a secret wall within range.

@export var player: Node2D
@export var max_distance: float = 160.0
@export var sensitivity: float = 0.92 # Higher = more direct facing required

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return

	var to_secret: Vector2 = global_position - player.global_position
	if to_secret.length_squared() > max_distance * max_distance:
		return

	var player_forward: Vector2 = Vector2.RIGHT.rotated(player.global_rotation)
	var look_dot: float = player_forward.dot(to_secret.normalized())

	if look_dot > sensitivity:
		_on_player_looking()

func _on_player_looking() -> void:
	# Trigger CanvasItem modulate fade or shader transition
	pass
