# Query Elite Patterns (2D — load on demand)

> **MANDATORY** for NavigationPolygon LOS, surface metadata hits, and advanced 2D picking beyond the decision table in `SKILL.md`.

## 2D mouse picking (baseline)

```gdscript
func pick_at_mouse() -> Object:
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var mouse_pos: Vector2 = get_global_mouse_position()
	var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	query.position = mouse_pos
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var results: Array[Dictionary] = space_state.intersect_point(query, 1)
	return results[0]["collider"] if not results.is_empty() else null
```

See [mouse_pick_2d_query.gd](../scripts/mouse_pick_2d_query.gd).

## NavigationPolygon line-of-sight

Physics rays hit collision shapes; carved `NavigationPolygon` holes need path-based LOS.

```gdscript
class_name NavPolygonRayValidator extends Node

@export var agent: NavigationAgent2D

func has_navpoly_line_of_sight(target_position: Vector2) -> bool:
	if not is_instance_valid(agent):
		return false
	var map: RID = agent.get_navigation_map()
	var path: PackedVector2Array = NavigationServer2D.map_get_path(
		map, agent.global_position, target_position, true, agent.navigation_layers
	)
	return path.size() == 2  # direct line = exactly start + end
```

> **WHY:** `path.size() == 2` means the funnel algorithm found no intermediate corners — unobstructed on the navigation polygon.

## Surface metadata (decoupled hit response)

```gdscript
if collider.has_meta(&"surface_type"):
	var surface: StringName = collider.get_meta(&"surface_type")
```

Prefer metadata over `is Enemy` / group name checks for footstep VFX, bullet impact particles, etc.

## Piercing / multi-hit

Repeated `intersect_ray` with a growing `exclude` RID list — [multiple_hit_piercing_ray.gd](../scripts/multiple_hit_piercing_ray.gd).

## Tunneling fast projectiles

Thin point checks miss between frames — cast a segment from `previous_position` to `current_position` or use `cast_motion` / `ShapeCast2D` stepping — [shapecast_ground_detection.gd](../scripts/shapecast_ground_detection.gd).

## Query timing contract

**NEVER** read `direct_space_state` in `_process()` — physics step only (`_physics_process`).

## RayCast2D node update lag

After moving or rotating a `RayCast2D` mid-frame, call `force_raycast_update()` before reading `is_colliding()`.
