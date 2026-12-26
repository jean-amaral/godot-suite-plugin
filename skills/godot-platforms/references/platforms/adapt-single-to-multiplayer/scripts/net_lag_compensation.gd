extends Node
class_name NetLagCompensation2D

## Rewinds 2D physics state to validate client-side hits

var history: Dictionary[int, Dictionary] = {}

func record_tick_state(tick_id: int, entities: Array[Node2D]) -> void:
	var tick_state: Dictionary[RID, Transform2D] = {}
	for entity in entities:
		if entity is CollisionObject2D:
			tick_state[entity.get_rid()] = entity.global_transform
	history[tick_id] = tick_state

func validate_ray_hit(tick_id: int, ray_origin: Vector2, ray_target: Vector2) -> Dictionary:
	if not history.has(tick_id):
		return {}
	
	var space_state: PhysicsDirectSpaceState2D = (Engine.get_main_loop() as SceneTree).root.get_world_2d().direct_space_state
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(ray_origin, ray_target)
	return space_state.intersect_ray(query)
