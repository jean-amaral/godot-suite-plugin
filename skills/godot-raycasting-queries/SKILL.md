---
name: godot-raycasting-queries
description: "Expert blueprint for 2D/3D physics queries using RayCast2D/3D, ShapeCast2D/3D, and PhysicsDirectSpaceState2D/3D (including Godot 4.8+ zero-allocation *_into queries). Covers hit detection, volume overlap, 2D/3D mouse picking, and high-performance server-side intersection queries. Use when implementing projectiles, LOS, terrain grounding, or AI sensors. Keywords RayCast2D, RayCast3D, ShapeCast2D, ShapeCast3D, direct_space_state, intersect_ray, intersect_ray_into, intersect_shape_into, PhysicsIntersectRayResult2D, PhysicsIntersectRayResult3D, PhysicsRayQueryParameters2D, PhysicsRayQueryParameters3D, collision mask, mouse picking."
---

## Available Scripts

> **MANDATORY** for common paths — read before implementing (do not improvise query APIs from memory):
> - [direct_space_state_raycast.gd](scripts/direct_space_state_raycast.gd) — high-frequency `intersect_ray` without `RayCast2D` nodes.
> - [query_exclusion_optimization.gd](scripts/query_exclusion_optimization.gd) — RID exclude lists so casters never self-hit.
> - [shapecast_ground_detection.gd](scripts/shapecast_ground_detection.gd) — footing / volume casts when thin rays tunnel or miss.
>
> **Do NOT Load** every script below for one task. Open only the row that matches the decision table.

### [direct_space_state_raycast.gd](scripts/direct_space_state_raycast.gd)
Expert usage of `PhysicsDirectSpaceState2D` for bypassing node-based overhead in high-frequency 2D queries.

### [shapecast_ground_detection.gd](scripts/shapecast_ground_detection.gd)
Reliable 2D ground/footing detection using volume-based `ShapeCast2D` instead of thin rays.

### [multiple_hit_piercing_ray.gd](scripts/multiple_hit_piercing_ray.gd)
Implementing piercing 2D projectiles that detect and return multiple hits in a single line.

### [field_of_view_scanner.gd](scripts/field_of_view_scanner.gd)
2D AI sensor logic using a fan of raycasts to detect targets within a FOV cone.

### [raycast_reflection_logic.gd](scripts/raycast_reflection_logic.gd)
Calculating 2D bounces for lasers or bullets using collision normal reflection.

### [point_in_shape_query.gd](scripts/point_in_shape_query.gd)
Checking for overlapping 2D physics bodies at a single point (explosion epicenters).

### [rest_info_2d_stuck_fix.gd](scripts/rest_info_2d_stuck_fix.gd) / [rest_info_3d_stuck_fix.gd](scripts/rest_info_3d_stuck_fix.gd)
Using `get_rest_info` to detect stuck 2D or 3D objects and resolve overlaps immediately.

### [mouse_pick_2d_query.gd](scripts/mouse_pick_2d_query.gd) / [mouse_pick_3d_query.gd](scripts/mouse_pick_3d_query.gd)
2D mouse point queries (`PhysicsPointQueryParameters2D`) and 3D screen-to-world picking (`project_ray_origin`/`project_ray_normal` + `PhysicsRayQueryParameters3D`).

### [water_buoyancy_surface_calc.gd](scripts/water_buoyancy_surface_calc.gd)
Finding 2D water surface Y level for buoyancy systems using top-down raycasting.

### [query_exclusion_optimization.gd](scripts/query_exclusion_optimization.gd)
Optimizing performance by excluding specific RIDs (Resource IDs) from 2D intersection checks.

## NEVER Do in Physics Queries

- **NEVER access `direct_space_state` outside of `_physics_process()`** — The physics space can be locked or running on a separate thread; querying it in `_process()` is unsafe.
- **NEVER use `ShapeCast2D` when a thin `RayCast2D` is sufficient** — Shape queries are more expensive. Default to rays unless you need volumetric detection.
- **NEVER assume results only return `CharacterBody2D`/`RigidBody2D` nodes** — `TileMapLayer` and `StaticBody2D` return themselves as the `collider`.
- **NEVER assume `RayCast2D` nodes update instantly** — They update once per physics frame. If you move a node and query it immediately, you MUST call `force_raycast_update()`.
- **NEVER use overly complex concave polygon shapes for high-frequency queries** — Prefer primitive (`CircleShape2D`, `RectangleShape2D`, `CapsuleShape2D`) or convex collision shapes.
- **NEVER iterate results to find the first valid hit** — Use `collision_mask` and `collision_layer` to filter queries at the server level for maximum performance.
- **NEVER forget to exclude the caster** — A ray starting from the center of a character will hit the character itself. Use `query.exclude = [get_rid()]`.
- **NEVER use single-frame point checks for small, fast projectiles** — Fast bullets can tunnel through thin walls if the frame rate drops. Cast a ray from `previous_position` to `current_position` or use `cast_motion`.
- **NEVER query 1000+ rays individually in GDScript without budgeting** — Batch or stagger queries across frames for large AI populations.
- **NEVER ignore `result["rid"]`** — RIDs are the fastest way to identify and exclude objects in subsequent queries, bypassing node-path lookups.

## Query-Type Decision Table

Pick the cheapest API that answers the question. Always pair rays/shapes with RID exclude + masks ([query_exclusion_optimization.gd](scripts/query_exclusion_optimization.gd)).

| Need | Prefer | Cost | When | Script |
|------|--------|------|------|--------|
| Persistent sensor in the scene (ledge, wall detector) | `RayCast2D` node | Low–med | Few casts; OK waiting one physics frame (or `force_raycast_update()`) | Scene node + NEVER rules |
| Hitscan / LOS / one-shot mid-frame ray | `PhysicsDirectSpaceState2D.intersect_ray` | Low | High frequency, no permanent node | **MANDATORY** [direct_space_state_raycast.gd](scripts/direct_space_state_raycast.gd) |
| Footing, thick walls, melee volume | `ShapeCast2D` / `intersect_shape` | Med–high | Thin ray tunnels or misses volume | **MANDATORY** [shapecast_ground_detection.gd](scripts/shapecast_ground_detection.gd) |
| Explosion / occupancy at a point | `intersect_point` | Low–med | Epicenter overlap list | [point_in_shape_query.gd](scripts/point_in_shape_query.gd) |
| Stuck / penetration resolve (2D/3D) | `get_rest_info` | Med | Overlap recovery | [rest_info_2d_stuck_fix.gd](scripts/rest_info_2d_stuck_fix.gd) / [rest_info_3d_stuck_fix.gd](scripts/rest_info_3d_stuck_fix.gd) |
| Pierce / multi-hit along a line | Repeated `intersect_ray` + exclude RIDs | Med | Projectiles that keep going | [multiple_hit_piercing_ray.gd](scripts/multiple_hit_piercing_ray.gd) |
| Screen → 2D/3D world click | `intersect_point` (2D) / `project_ray_*` (3D) | Low | 2D & 3D picking | [mouse_pick_2d_query.gd](scripts/mouse_pick_2d_query.gd) / [mouse_pick_3d_query.gd](scripts/mouse_pick_3d_query.gd) |

---

## Godot 4.8+ Zero-Allocation `*_into` Queries (2D & 3D)

In hot loops (`_physics_process` hitscan, AI FOV fans, bullet sweeps, melee checks), avoid per-call `Dictionary`/`Array[Dictionary]` allocations by reusing a typed `RefCounted` result object with Godot 4.8's `*_into` APIs (all return `bool`):

| Method (2D & 3D) | Reusable Result Class | Key Members |
|---|---|---|
| `intersect_ray_into(params, result)` | `PhysicsIntersectRayResult2D` / `3D` | `position`, `normal`, `collider`, `collider_rid`, `collider_id`, `collider_shape` (`+ collider_face_index` in 3D) |
| `intersect_point_into(params, result)` | `PhysicsIntersectPointResult2D` / `3D` | `max_intersections`, `get_intersection_count()`, `get_collider(i)`, `get_collider_rid(i)`, `get_collider_id(i)`, `get_collider_shape(i)` |
| `intersect_shape_into(params, result)` | `PhysicsIntersectShapeResult2D` / `3D` | `max_intersections`, `get_intersection_count()`, `get_collider(i)`, `get_collider_rid(i)`, `get_collider_id(i)`, `get_collider_shape(i)` |
| `cast_motion_into(params, result)` | `PhysicsCastMotionResult2D` / `3D` | `safe_fraction`, `unsafe_fraction` |
| `collide_shape_into(params, result)` | `PhysicsCollideShapeResult2D` / `3D` | `max_collisions`, `get_collision_count()`, `get_point_on_queried_shape(i)`, `get_point_on_colliding_shape(i)` |
| `get_rest_info_into(params, result)` | `PhysicsGetRestInfoResult2D` / `3D` | `point`, `normal`, `collider_rid`, `collider_id`, `collider_shape`, `collider_velocity` |

```gdscript
# Cache BOTH parameters and result once — zero per-frame Dictionary allocations (Godot 4.8+)
var _ray_params: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.new()
var _ray_result: PhysicsIntersectRayResult2D = PhysicsIntersectRayResult2D.new()

func check_los_2d(from_pos: Vector2, to_pos: Vector2, mask: int, self_rid: RID) -> bool:
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	_ray_params.from = from_pos
	_ray_params.to = to_pos
	_ray_params.collision_mask = mask
	_ray_params.exclude = [self_rid]
	if space.intersect_ray_into(_ray_params, _ray_result):
		var hit_body: Object = _ray_result.collider
		return hit_body != null
	return false
```

---

## 2D Mouse Picking Example

```gdscript
func pick_object_at_mouse() -> Object:
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var mouse_pos: Vector2 = get_global_mouse_position()
	
	var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	query.position = mouse_pos
	query.collide_with_areas = true
	query.collide_with_bodies = true
	
	var results: Array[Dictionary] = space_state.intersect_point(query, 1)
	if not results.is_empty():
		return results[0]["collider"]
	return null
```

---

## Expert WHY (query timing & LOS)

- **Physics step only** — `direct_space_state` in `_physics_process`, not `_process`.
- **Self-hit** — `query.exclude = [get_rid()]` on rays from character center.
- **NavigationPolygon LOS** — physics ray ≠ carved navigation hole; `path.size() == 2` on `NavigationServer2D.map_get_path` checks unobstructed polygon line-of-sight (see deep dive).
- **Surface types** — `collider.get_meta(&"surface_type")` beats class/group checks for decals/footsteps.

## Deep dive (load on demand)

NavigationPolygon LOS validator, surface metadata, 2D picking baseline, tunneling notes — [references/query-elite-patterns.md](references/query-elite-patterns.md).

## Reference

> Progressive disclosure: open Official Documentation links only when researching a specific API;
> load Related Skills when routing work to a peer domain — do not preload the whole lattice.

### Official Documentation
- [Ray-casting](https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html) — Node `RayCast2D` vs `PhysicsDirectSpaceState2D` queries, result dictionaries, and `exclude` to avoid self-hits.
- [Physics introduction](https://docs.godotengine.org/en/stable/tutorials/physics/physics_introduction.html) — Collision layers/masks that filter every ray, shape, and point query at the physics server.
- [PhysicsDirectSpaceState2D](https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate2d.html) — `intersect_ray` / `intersect_shape` / `intersect_point` / `get_rest_info` / `cast_motion` contracts for mid-frame 2D space queries.
- [PhysicsRayQueryParameters2D](https://docs.godotengine.org/en/stable/classes/class_physicsrayqueryparameters2d.html) — Mask, exclude RIDs, `hit_from_inside`, and collide-with flags for reusable 2D ray parameter objects.
- [PhysicsShapeQueryParameters2D](https://docs.godotengine.org/en/stable/classes/class_physicsshapequeryparameters2d.html) — Shape RID + `Transform2D` setup for volume casts, rest info, and stuck-overlap resolution.
- [PhysicsPointQueryParameters2D](https://docs.godotengine.org/en/stable/classes/class_physicspointqueryparameters2d.html) — Point-in-shape overlap lists for explosion epicenters, mouse picking, and occupancy checks.
- [RayCast2D](https://docs.godotengine.org/en/stable/classes/class_raycast2d.html) — Scene-tree cast nodes, collision exceptions, and when `force_raycast_update()` is required after moving.
- [ShapeCast2D](https://docs.godotengine.org/en/stable/classes/class_shapecast2d.html) — Volume casts and `force_shapecast_update()` for footing/melee detection that thin rays miss.
- [Camera2D](https://docs.godotengine.org/en/stable/classes/class_camera2d.html) — Viewport/canvas coordinate transforms for 2D picking.
- [Mouse and input coordinates](https://docs.godotengine.org/en/stable/tutorials/inputs/mouse_and_input_coordinates.html) — Viewport mouse position vs canvas/world space (`get_global_mouse_position()`).

### Related Skills

#### Prerequisites
- [godot-project-foundations](../godot-project-foundations/SKILL.md) — Named physics layers and tick settings must exist before query masks and water/ground layer bits stay coherent.
- [godot-gdscript-mastery](../godot-gdscript-mastery/SKILL.md) — Typed query parameters, RID arrays, and `_physics_process`-only space access are language-level contracts this skill depends on.
- [godot-2d-physics](../godot-2d-physics/SKILL.md) — 2D body/area layer matrices and when to prefer `RayCast2D` nodes vs direct space state for sensors.

#### Complements
- [godot-characterbody-2d](../godot-characterbody-2d/SKILL.md) — Grounding, ledges, and coyote-time feel often consume `ShapeCast2D`/ray footing results from this domain.
- [godot-input-handling](../godot-input-handling/SKILL.md) — Physics-step click/aim sampling couples with 2D mouse-pick queries and hitscan timing.
- [godot-navigation-pathfinding](../godot-navigation-pathfinding/SKILL.md) — Physics LOS vs `NavigationPolygon` path-straightness checks; keep obstacle carve and collision worlds consistent.
- [godot-ai-navigation](../godot-ai-navigation/SKILL.md) — FOV fans and vision sensors feed AI perception stacks that still need correct query masks/exclusions.
- [godot-performance-optimization](../godot-performance-optimization/SKILL.md) — Budgeting hundreds of rays, reusing query params, and knowing when node casts become SceneTree overhead.
- [godot-debugging-profiling](../godot-debugging-profiling/SKILL.md) — Visualizing cast lines/shapes and diagnosing missed hits from mask, exclude, or update-timing mistakes.

#### Downstream / consumers
- [godot-combat-system](../godot-combat-system/SKILL.md) — Hitscan, piercing rays, and melee volumes resolve damage from query results produced here.
- [godot-genres](../godot-genres/SKILL.md) — 2D shooter hitscan weapons, bullet pierce, and aim assist consume exclusion/mask recipes and multi-hit pierce loops.
- [godot-gameplay-mechanics](../godot-gameplay-mechanics/SKILL.md) — View distance, FOV ray counts, pierce max-hits, and query tick rate change fairness and difficulty; simulate those knobs instead of guessing.

#### Master
- [godot-master](../godot-master/SKILL.md) — Library router and mirrored entry point for discovering raycasting/query patterns alongside sibling domains.
