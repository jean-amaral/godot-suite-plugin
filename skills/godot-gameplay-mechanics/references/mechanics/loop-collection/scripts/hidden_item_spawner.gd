class_name HiddenItemSpawner
extends Node2D

## Automates the placement of 2D collectible items in a level.
## Useful for "100 Eggs" hunts where manual placement is tedious.

# The item scene to spawn (must be a CollectibleItem or similar Node2D)
@export var item_scene: PackedScene

# List of Marker2D/Node2D nodes to use as spawn points.
@export var spawn_points: Array[Node2D] = []

# Chance (0.0 to 1.0) to spawn an item at each point.
@export_range(0.0, 1.0) var spawn_chance: float = 0.5

# Total limit of items to spawn. 0 = No limit.
@export var max_spawn_count: int = 0


func _ready() -> void:
	spawn_items()


func spawn_items() -> void:
	if not item_scene:
		push_warning("HiddenItemSpawner: No item_scene assigned.")
		return

	var available_points: Array[Node2D] = spawn_points.duplicate()

	# If no manual points, try to find 2D collision shapes to use as volumes
	if available_points.is_empty():
		for child in get_children():
			if child is CollisionShape2D:
				available_points.append(child)

	if available_points.is_empty():
		push_warning("HiddenItemSpawner: No spawn points or CollisionShape2D nodes found!")
		return

	available_points.shuffle()

	var spawned_count: int = 0
	for point_node in available_points:
		if max_spawn_count > 0 and spawned_count >= max_spawn_count:
			break

		if randf() > spawn_chance:
			continue

		var pos: Vector2 = point_node.global_position
		if point_node is CollisionShape2D:
			pos = _get_random_point_in_shape(point_node as CollisionShape2D)

		_spawn_at(pos)
		spawned_count += 1


func _get_random_point_in_shape(shape_node: CollisionShape2D) -> Vector2:
	var shape: Shape2D = shape_node.shape
	if not shape:
		return shape_node.global_position

	var local_point: Vector2 = Vector2.ZERO

	if shape is RectangleShape2D:
		var s: Vector2 = (shape as RectangleShape2D).size
		local_point = Vector2(
			randf_range(-s.x * 0.5, s.x * 0.5),
			randf_range(-s.y * 0.5, s.y * 0.5)
		)
	elif shape is CircleShape2D:
		var r: float = (shape as CircleShape2D).radius * sqrt(randf())
		local_point = Vector2.from_angle(randf() * TAU) * r

	return shape_node.to_global(local_point)


func _spawn_at(pos: Vector2) -> void:
	var item: Node2D = item_scene.instantiate() as Node2D
	if item:
		add_child(item)
		item.global_position = pos
