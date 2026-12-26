# wave_spawner.gd
# [GDSKILLS] godot-game-loop-waves
# EXPORT_REFERENCE: wave_spawner.gd

extends Marker2D

@export var spawn_radius: float = 0.0

func get_spawn_position() -> Vector2:
	if spawn_radius <= 0.0:
		return global_position

	var offset := Vector2(
		randf_range(-spawn_radius, spawn_radius),
		randf_range(-spawn_radius, spawn_radius)
	)
	return global_position + offset
