# occlusion_aware_camera_3d.gd
class_name OcclusionAwareCamera3D
extends Camera3D
## Prevents camera clipping via manual physics space raycasting.

@export var target: Node3D
@export var ideal_distance: float = 5.0
@export var wall_offset: float = 0.2

func _physics_process(_delta: float) -> void:
	if not target:
		return

	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var desired_pos: Vector3 = target.global_position + (Vector3.BACK * ideal_distance)

	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(target.global_position, desired_pos)
	if target is CollisionObject3D:
		query.exclude = [(target as CollisionObject3D).get_rid()]

	var result: Dictionary = space_state.intersect_ray(query)

	if not result.is_empty():
		var hit_pos: Vector3 = result.position
		var hit_normal: Vector3 = result.normal
		global_position = hit_pos + hit_normal * wall_offset
	else:
		global_position = desired_pos

	var dir: Vector3 = (target.global_position - global_position).normalized()
	if not dir.is_zero_approx():
		var up: Vector3 = Vector3.FORWARD if absf(dir.dot(Vector3.UP)) > 0.99 else Vector3.UP
		look_at(target.global_position, up)
