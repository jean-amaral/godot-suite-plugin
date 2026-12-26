extends MultiMeshInstance2D

## High performance MultiMeshInstance2D batching for 2D particles/vegetation

func initialize_particles_2d(count: int) -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.instance_count = count
	for i in count:
		var pos: Vector2 = Vector2(randf() * 800.0, randf() * 600.0)
		multimesh.set_instance_transform_2d(i, Transform2D(0.0, pos))
