extends MultiMeshInstance2D

@export var instance_count: int = 5000
@export var spawn_radius: float = 1000.0

func _ready() -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.instance_count = instance_count
	
	for i in range(instance_count):
		var pos: Vector2 = Vector2(
			randf_range(-spawn_radius, spawn_radius),
			randf_range(-spawn_radius, spawn_radius)
		)
		var rot: float = randf() * TAU
		var xform: Transform2D = Transform2D(rot, pos)
		multimesh.set_instance_transform_2d(i, xform)
