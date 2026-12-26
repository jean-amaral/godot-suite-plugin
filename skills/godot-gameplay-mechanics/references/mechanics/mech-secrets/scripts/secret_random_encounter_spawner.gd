class_name SecretRandomEncounterSpawner
extends Node

## Expert 2D Rare Encounter Spawner.
## Weighted random system for spawning 'Secret Vendors' or rare 2D entities.

@export var rare_entity_scene: PackedScene
@export var spawn_chance: float = 0.01 # 1% chance

func attempt_spawn(spawn_parent: Node, spawn_pos: Vector2) -> void:
	if not rare_entity_scene:
		return
	if randf() <= spawn_chance:
		var instance := rare_entity_scene.instantiate() as Node2D
		if instance:
			spawn_parent.add_child(instance)
			instance.global_position = spawn_pos
