class_name CorpseRunDropper
extends Node

## Spawns a 2D physical object ("Grave") at the death location containing % of lost currency.
## Designed for 2D Souls-like / Metroidvania games.

@export var grave_scene: PackedScene
@export var currency_loss_percentage: float = 1.0 # 1.0 = 100% loss

func on_player_death(player_position: Vector2, current_currency: int) -> int:
	if not grave_scene:
		push_warning("CorpseRunDropper: No grave_scene assigned.")
		return current_currency

	var lost_amount: int = int(current_currency * currency_loss_percentage)
	var remaining: int = current_currency - lost_amount

	_spawn_grave(player_position, lost_amount)
	return remaining

func _spawn_grave(pos: Vector2, amount: int) -> void:
	if amount <= 0:
		return

	var grave: Node2D = grave_scene.instantiate() as Node2D
	if not grave or not grave.has_method("setup"):
		push_error("CorpseRunDropper: Grave scene '%s' does not have a 'setup(amount)' method!" % grave_scene.resource_path)
		if grave:
			grave.queue_free()
		return

	get_tree().current_scene.add_child(grave)
	grave.global_position = pos
	grave.call("setup", amount)
