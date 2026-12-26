class_name WaveWeightedSpawner
extends Marker2D

## 2D wave spawner with weighted random enemy selection.
## Ensures wave variety by controlling spawn probabilities.

@export var enemy_scenes: Array[PackedScene] = []
## Parallel array to enemy_scenes. Higher values = higher probability.
@export var spawn_weights: PackedFloat32Array = []
@export var spawn_radius: float = 32.0

var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()

## Spawns a randomly selected 2D enemy based on weights.
func spawn_enemy() -> Node2D:
	if enemy_scenes.is_empty() or spawn_weights.size() != enemy_scenes.size():
		push_error("WaveWeightedSpawner: enemy_scenes and spawn_weights must match in size.")
		return null

	var index: int = _rng.rand_weighted(spawn_weights)
	var enemy := enemy_scenes[index].instantiate() as Node2D
	if not enemy:
		return null

	add_child(enemy)
	enemy.global_position = _get_random_pos()
	return enemy

func _get_random_pos() -> Vector2:
	var angle: float = randf() * TAU
	var distance: float = randf() * spawn_radius
	return global_position + Vector2.from_angle(angle) * distance
