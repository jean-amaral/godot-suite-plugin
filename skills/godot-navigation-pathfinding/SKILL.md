---
name: godot-navigation-pathfinding
description: "Expert blueprint for 2D/3D AI pathfinding (tower defense, RTS, stealth) using NavigationAgent2D/3D, NavigationServer2D/3D, avoidance, and dynamic NavigationPolygon/NavigationMesh generation. Use when implementing enemy AI, NPC movement, or obstacle avoidance in 2D or 3D. Keywords NavigationAgent2D, NavigationAgent3D, NavigationRegion2D, NavigationRegion3D, pathfinding, NavigationServer2D, NavigationServer3D, avoidance, baking, NavigationObstacle2D, NavigationObstacle3D."
---
## NEVER Do in Navigation & Pathfinding

- **NEVER set `target_position` before awaiting physics frame** — `NavigationServer2D/3D` is not synchronized in `_ready()` on the first frame. MUST `call_deferred()` then `await get_tree().physics_frame`.
- **NEVER use synchronous `bake_navigation_polygon(false)` / `bake_navigation_mesh(false)` at runtime** — Synchronous baking freezes the main thread. Use `bake_navigation_polygon(true)` / `bake_navigation_mesh(true)` or `NavigationServer2D/3D.bake_from_source_geometry_data_async()` for stutter-free updates.
- **NEVER forget to check `is_navigation_finished()`** — Calling `get_next_path_position()` after reaching the target returns a stale path or causes jitter.
- **NEVER use `avoidance_enabled` without setting `radius` and assigning `nav_agent.velocity`** — Default radius is small; set `nav_agent.radius` to match the `CollisionShape2D` and assign `nav_agent.velocity = desired_velocity` every physics frame so `velocity_computed` emits safe velocities.
- **NEVER poll `target_position` every frame for chase AI** — Setting target 60x/sec causes path recalculation spam. Use a timer (~0.2s intervals) or distance threshold for updates.
- **NEVER assume a path exists** — If the target is unreachable (blocked by walls), check `is_target_reachable()` or compare `get_final_position()` distance before committing.
- **NEVER use heavy node-based navigation for thousands of simple entities** — Use `NavigationServer2D` RIDs directly to bypass `Node` overhead.
- **NEVER allocate new query objects every frame** — Use `NavigationServer2D.query_path()` with reused `NavigationPathQueryParameters2D` and `NavigationPathQueryResult2D` instances to prevent heap allocation and GC pressure.
- **NEVER leave `enter_cost` at 0 or `travel_cost` at 1 for hazard/slow areas** — Tune region costs so AI prefers logical routes (roads over swamp/water) instead of shortest geometric distance.
- **NEVER ignore `agent_set_avoidance_callback`** — Always use the callback for safe velocity computation to avoid synchronization issues and jittery movement.

## Decision Tree → Scripts

> **MANDATORY** for the chosen path. **Do NOT Load** editor-intro / Official Docs bootstrap recipes from this skill body (use Reference links when you need first-time region setup).

| Need | Script |
|------|--------|
| Runtime / procedural bake without hitch | **MANDATORY** [async_dynamic_baking.gd](scripts/async_dynamic_baking.gd) |
| Agent stuck / jitter recovery | **MANDATORY** [agent_stuck_detection.gd](scripts/agent_stuck_detection.gd) |
| High-count RVO without nodes | **MANDATORY** [low_level_avoidance.gd](scripts/low_level_avoidance.gd) |
| Moving platforms / dynamic regions | [dynamic_nav_manager.gd](scripts/dynamic_nav_manager.gd) |
| RID-only maps/regions | [server_navigation_setup.gd](scripts/server_navigation_setup.gd) |
| Reused path query objects | [memory_optimized_queries.gd](scripts/memory_optimized_queries.gd) |
| Terrain enter/travel costs | [terrain_cost_manager.gd](scripts/terrain_cost_manager.gd) |
| Projectiles as RVO obstacles | [moving_obstacle_server.gd](scripts/moving_obstacle_server.gd) |
| Links (jump/teleport/ladder) | [nav_link_traversal.gd](scripts/nav_link_traversal.gd) |
| Walk / fly / swim layers | [layer_mask_navigation.gd](scripts/layer_mask_navigation.gd) |
| Crowd formation offsets | [group_avoidance_formations.gd](scripts/group_avoidance_formations.gd) |
| Server RVO crowd agent (2D / 3D) | [crowd_agent_2d.gd](scripts/crowd_agent_2d.gd), [crowd_agent_3d.gd](scripts/crowd_agent_3d.gd) |
| Dynamic navpolygon / navmesh carve | [nav_polygon_carver_2d.gd](scripts/nav_polygon_carver_2d.gd), [nav_mesh_carver_3d.gd](scripts/nav_mesh_carver_3d.gd) |
| Bake-time benchmark | [navmesh_profiler.gd](scripts/navmesh_profiler.gd) |
| Smart agent wrapper | [smart_navigation_agent.gd](scripts/smart_navigation_agent.gd) |

## Chase / Retarget Rule (never contradict NEVER)

Do **not** assign `target_position` every physics frame. Retarget on a timer (~0.2s) or when the chased body moves beyond a 2D distance threshold:

```gdscript
# Threshold retarget — not per-frame path spam
const RETARGET_DIST: float = 24.0
var _last_target: Vector2 = Vector2.INF

func _physics_process(_delta: float) -> void:
	var desired: Vector2 = prey.global_position
	if desired.distance_to(_last_target) >= RETARGET_DIST:
		nav_agent.target_position = desired
		_last_target = desired
	if nav_agent.is_navigation_finished():
		return
	var next: Vector2 = nav_agent.get_next_path_position()
	velocity = (next - global_position).normalized() * speed
	move_and_slide()
```

## Available Scripts

### [async_dynamic_baking.gd](scripts/async_dynamic_baking.gd)
`bake_from_source_geometry_data_async` — parse 2D source geometry on main thread, bake off-thread.

### [agent_stuck_detection.gd](scripts/agent_stuck_detection.gd)
Distance-over-time stall detection and recovery in 2D.

### [low_level_avoidance.gd](scripts/low_level_avoidance.gd)
Server-side 2D RVO agents + avoidance callbacks.

### [dynamic_nav_manager.gd](scripts/dynamic_nav_manager.gd)
Runtime `NavigationPolygon` updates for destructible/moving 2D environments.

### [server_navigation_setup.gd](scripts/server_navigation_setup.gd)
Node-less maps/regions via `NavigationServer2D` RIDs.

### [memory_optimized_queries.gd](scripts/memory_optimized_queries.gd)
Reuse `NavigationPathQueryParameters2D` and `NavigationPathQueryResult2D` objects.

### [terrain_cost_manager.gd](scripts/terrain_cost_manager.gd)
`enter_cost` / `travel_cost` for preferred 2D routes.

### [moving_obstacle_server.gd](scripts/moving_obstacle_server.gd)
Dynamic RVO obstacles via `NavigationServer2D` without full rebake.

### [nav_link_traversal.gd](scripts/nav_link_traversal.gd)
`NavigationLink2D` jump/teleport traversal via the `link_reached` signal.

### [layer_mask_navigation.gd](scripts/layer_mask_navigation.gd)
Multi-domain navigation layers (walk/fly/swim) on `NavigationAgent2D` and regions.

### [group_avoidance_formations.gd](scripts/group_avoidance_formations.gd)
Leader-relative 2D formation offsets to reduce clumping.

### [crowd_agent_2d.gd](scripts/crowd_agent_2d.gd) / [crowd_agent_3d.gd](scripts/crowd_agent_3d.gd)
Node-less `CharacterBody2D` / `CharacterBody3D` crowd agents driven directly by `NavigationServer2D` / `NavigationServer3D`.

### [nav_polygon_carver_2d.gd](scripts/nav_polygon_carver_2d.gd) / [nav_mesh_carver_3d.gd](scripts/nav_mesh_carver_3d.gd)
Carve dynamic impact/destruction holes into a `NavigationPolygon` or `NavigationMesh` asynchronously.

### [navmesh_profiler.gd](scripts/navmesh_profiler.gd)
Benchmark `NavigationPolygon` bake time and polygon/edge counts.

### [smart_navigation_agent.gd](scripts/smart_navigation_agent.gd)
Production `NavigationAgent2D` wrapper with arrival slowdown, RVO safe velocity, and raycast obstacle look-ahead.

## Expert Pointers

- Prefer Official Docs intros for first `NavigationRegion2D` bake UI; this skill owns async bake, server RVO, costs, and stuck recovery.
- Thousands of simple agents → RID server path ([server_navigation_setup.gd](scripts/server_navigation_setup.gd) + [low_level_avoidance.gd](scripts/low_level_avoidance.gd)), not one `NavigationAgent2D` node each.
- Crowd RVO / carve / bake benchmark samples → [crowd_agent_2d.gd](scripts/crowd_agent_2d.gd), [nav_polygon_carver_2d.gd](scripts/nav_polygon_carver_2d.gd), [navmesh_profiler.gd](scripts/navmesh_profiler.gd).

## Deep dives (on demand)

- 2D chase, patrol, avoidance signals → [agent-movement-patterns.md](references/agent-movement-patterns.md)
- Server RVO crowds, projected 2D carving, bake benchmarks → [expert-nav-architectures.md](references/expert-nav-architectures.md)

## Reference

> Progressive disclosure: open Official Documentation links only when researching a specific API;
> load Related Skills when routing work to a peer domain — do not preload the whole lattice.

### Official Documentation
- [Navigation introduction (2D)](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_introduction_2d.html) — Minimal `NavigationRegion2D` + `NavigationAgent2D` setup, baking walkable polygons, and first-frame readiness.
- [Using NavigationAgents](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationagents.html) — `target_position`, `get_next_path_position`, avoidance radius, and `velocity_computed` safe-velocity flow.
- [Using NavigationServers](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationservers.html) — RID maps/regions/agents for node-less crowds and custom server setups.
- [Using navigation meshes](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationmeshes.html) — Parse/bake source geometry, async baking, and projected obstructions for dynamic carving.
- [Using NavigationRegions](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationregions.html) — Region ownership, enter/travel costs, and chunked/runtime region updates.
- [Using NavigationObstacles](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationobstacles.html) — RVO push obstacles vs bake-time carving without full remesh every frame.
- [Using NavigationLinks](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationlinks.html) — Jump/teleport edges and `link_reached` traversal on agents.
- [Using navigation layers](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationlayers.html) — 32-bit layer bitmasks for walk/fly/swim (or faction) path filters.
- [Using navigation path query objects](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationpathqueryobjects.html) — Reuse `NavigationPathQueryParameters2D`/`NavigationPathQueryResult2D` to avoid per-frame GC in crowds.
- [Optimizing navigation performance](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html) — Bake cost, agent/obstacle counts, and server query budgets for large AI populations.

### Related Skills

#### Prerequisites
- [godot-characterbody-2d](../godot-characterbody-2d/SKILL.md) — Path corners become `CharacterBody2D` velocity via `move_and_slide`; agent scripts assume a body parent.
- [godot-2d-physics](../godot-2d-physics/SKILL.md) — Collision layers/shapes still block bodies; navigation polygons are not a physics substitute for walls and triggers.

#### Complements
- [godot-raycasting-queries](../godot-raycasting-queries/SKILL.md) — Line-of-sight, aim cones, and hit prediction sit beside pathfinding for chase/stealth AI.
- [godot-state-machine-advanced](../godot-state-machine-advanced/SKILL.md) — Patrol/chase/search states own when to retarget `NavigationAgent2D` and when to stop.
- [godot-tilemap-mastery](../godot-tilemap-mastery/SKILL.md) — `TileMapLayer`/`TileSet` geometry feeds `NavigationPolygon` baking in 2D levels.
- [godot-procedural-generation](../godot-procedural-generation/SKILL.md) — Runtime layouts require `parse_source_geometry_data` + `bake_from_source_geometry_data_async` after generation.
- [godot-performance-optimization](../godot-performance-optimization/SKILL.md) — Crowds push toward server RIDs, query reuse, and avoidance tuning called out in this skill.

#### Downstream / consumers
- [godot-genres](../godot-genres/SKILL.md) — RTS unit move commands, tower defense lane blockers, and stealth guard patrols consume `NavigationAgent2D`/`NavigationServer2D` patterns directly.
- [godot-combat-system](../godot-combat-system/SKILL.md) — Engage/kite/flank movement issues new targets and stuck recovery on top of paths.
- [godot-gameplay-mechanics](../godot-gameplay-mechanics/SKILL.md) — Simulate chase reachability, travel-time bands, and crowd pressure when tuning AI difficulty.

#### Master
- [godot-master](../godot-master/SKILL.md) — Library router and mirrored module entry for this Domain Skill.
