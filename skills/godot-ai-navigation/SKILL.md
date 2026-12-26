---
name: godot-ai-navigation
description: "2D/3D AI movement decision router for chase, patrol, crowd, and bake choices on top of NavigationAgent2D/3D and NavigationServer2D/3D. Use when deciding node agent vs RID server, bake vs obstacle, layer masks, or retarget policy in 2D or 3D. Keywords: AI navigation, chase retarget, patrol, crowd RVO, bake vs obstacle, NavigationAgent2D, NavigationAgent3D decision tree."
---

## Decision Trees (MANDATORY script triggers)

### 1. Node agent vs NavigationServer2D/3D RID
| Signal | Choice | Pathfinding script (MANDATORY read) |
| :--- | :--- | :--- |
| 2D/3D movement, < ~50 agents, editor-tweakable | `NavigationAgent2D` / `NavigationAgent3D` | [smart_navigation_agent.gd](../godot-navigation-pathfinding/scripts/smart_navigation_agent.gd) |
| Hundreds–thousands of simple movers (2D or 3D) | RID agents on `NavigationServer2D/3D` | [server_navigation_setup.gd](../godot-navigation-pathfinding/scripts/server_navigation_setup.gd) + [low_level_avoidance.gd](../godot-navigation-pathfinding/scripts/low_level_avoidance.gd) + [crowd_agent_2d.gd](../godot-navigation-pathfinding/scripts/crowd_agent_2d.gd) / [crowd_agent_3d.gd](../godot-navigation-pathfinding/scripts/crowd_agent_3d.gd) |
| Agents stuck / jittering | Stuck recovery before retarget spam | [agent_stuck_detection.gd](../godot-navigation-pathfinding/scripts/agent_stuck_detection.gd) |

### 2. Bake vs obstacle
| Signal | Choice | Pathfinding script (MANDATORY read) |
| :--- | :--- | :--- |
| Walkable geometry changed (proc gen, doors) | Async parse + bake | [async_dynamic_baking.gd](../godot-navigation-pathfinding/scripts/async_dynamic_baking.gd) |
| Permanent crater / hole (`NavigationPolygon` / `NavigationMesh`) | Projected obstruction carve + async bake | [nav_polygon_carver_2d.gd](../godot-navigation-pathfinding/scripts/nav_polygon_carver_2d.gd) / [nav_mesh_carver_3d.gd](../godot-navigation-pathfinding/scripts/nav_mesh_carver_3d.gd) |
| Moving platform / shifting region | Dynamic region manager | [dynamic_nav_manager.gd](../godot-navigation-pathfinding/scripts/dynamic_nav_manager.gd) |
| Projectile / rolling hazard pushing agents | RVO obstacle (no full rebake) | [moving_obstacle_server.gd](../godot-navigation-pathfinding/scripts/moving_obstacle_server.gd) |
| Prefer roads over mud/water | Region enter/travel costs | [terrain_cost_manager.gd](../godot-navigation-pathfinding/scripts/terrain_cost_manager.gd) |

### 3. Layers, links, crowds
| Signal | Choice | Pathfinding script (MANDATORY read) |
| :--- | :--- | :--- |
| Walk / fly / swim (or faction) filters | Navigation layers bitmasks | [layer_mask_navigation.gd](../godot-navigation-pathfinding/scripts/layer_mask_navigation.gd) |
| Jump / teleport / ladder edges | `NavigationLink2D` traversal via `link_reached` | [nav_link_traversal.gd](../godot-navigation-pathfinding/scripts/nav_link_traversal.gd) |
| Formation / anti-clump crowds | Leader-relative offsets | [group_avoidance_formations.gd](../godot-navigation-pathfinding/scripts/group_avoidance_formations.gd) |
| Hot-path query allocs | Reuse `NavigationPathQueryParameters2D`/`Result2D` objects | [memory_optimized_queries.gd](../godot-navigation-pathfinding/scripts/memory_optimized_queries.gd) |

**Do NOT Load** scripts outside the chosen row (e.g. skip RID/server scripts for a single designer-tuned agent; skip async bake when only RVO obstacles move).

### 4. Chase / patrol retarget policy (AI layer)
- **Chase**: Retarget on timer (~0.2s) or 2D distance threshold — **never** assign `target_position` every physics frame.
- **Patrol**: Advance waypoint only when `is_navigation_finished()` **and** `is_target_reachable()`; on unreachable, pick next or repath.
- **State ownership**: Patrol/chase/search transitions belong in [godot-state-machine-advanced](../godot-state-machine-advanced/SKILL.md); this skill only decides *how* to retarget once a state asks for a destination.

**Patrol state handoff (call site):** in the patrol state's `_physics_process`, when the agent finishes a waypoint, call `retarget_if_needed(next_waypoint)` — do not set `target_position` directly from the state machine root.

```gdscript
# PatrolState.gd — state machine owns transitions; this skill owns retarget policy
func _physics_process(_delta: float) -> void:
	if nav_agent.is_navigation_finished() and nav_agent.is_target_reachable():
		_ai_nav.retarget_if_needed(_waypoints[_index])
		_index = (_index + 1) % _waypoints.size()
```

```gdscript
# Threshold retarget — AI policy, not per-frame path spam
const RETARGET_DIST: float = 24.0
var _last_target: Vector2 = Vector2.INF

func retarget_if_needed(desired: Vector2) -> void:
	if desired.distance_to(_last_target) < RETARGET_DIST:
		return
	nav_agent.target_position = desired
	_last_target = desired
```

## NEVER Do in AI Navigation

- **NEVER set `target_position` before awaiting physics frame** — MUST `call_deferred()` then `await get_tree().physics_frame`.
- **NEVER use synchronous runtime bake** — Use `bake_from_source_geometry_data_async` via pathfinding [async_dynamic_baking.gd](../godot-navigation-pathfinding/scripts/async_dynamic_baking.gd).
- **NEVER poll chase targets every frame** — Path recalculation spam.
- **NEVER invent local duplicate nav scripts here** — Implement from `godot-navigation-pathfinding` only.
- **NEVER ignore `is_target_reachable()` / stuck recovery** — Unreachable or stalled agents need policy ([agent_stuck_detection.gd](../godot-navigation-pathfinding/scripts/agent_stuck_detection.gd)).
- **NEVER leave avoidance radius at 0** when `avoidance_enabled` — Agents pass through each other.
- **NEVER call `get_path()` every frame** — Reuse path query objects ([memory_optimized_queries.gd](../godot-navigation-pathfinding/scripts/memory_optimized_queries.gd)).

## Fallback (godot-navigation-pathfinding not installed)

If the sibling skill is unavailable, use this minimal stuck-recovery checklist — **do not** paste full bake/RID tutorials from memory:

1. Defer first `target_position` with `call_deferred` + `await get_tree().physics_frame`.
2. Retarget on timer (~0.2s) or distance threshold — never every frame.
3. On stall: if `!nav_agent.is_target_reachable()` or velocity ≈ 0 for N frames, skip waypoint or call `get_next_path_position()` recovery.
4. Avoidance: set `radius > 0` and assign `nav_agent.velocity` when `avoidance_enabled`.
5. Re-install [godot-navigation-pathfinding](../godot-navigation-pathfinding/SKILL.md) before shipping async bake or RID crowds.

## Expert insights (WHY — keep in body)

- **Deferred first target** — WHY: `NavigationAgent2D` maps/regions are not ready in `_ready()`. `call_deferred` + `await physics_frame` prevents first-path failure.
- **Retarget policy** — WHY: per-frame `target_position` rebakes paths and spikes CPU. Timer (~0.2 s) or distance threshold only.
- **Unreachable waypoints** — WHY: patrol loops stall forever without `is_target_reachable()` + skip/repath policy.
- **Avoidance radius 0** — WHY: enabled avoidance with zero radius disables separation; agents stack.

## Golden Path

1. Classify the AI need with the decision trees above.
2. **MANDATORY** open each linked pathfinding script for the chosen rows — **Do NOT Load** the rest of that skill's scripts.
3. Wire retarget/state policy here (timer/threshold + state machine), movement via `CharacterBody2D`.
4. **Do NOT Load** Official Docs intro recipes unless first-time region bake UI is required (use Reference links).

## Deep recipes (on demand)

| Topic | Reference / script |
|-------|-------------------|
| Chase / patrol / crowd 2D AI recipes | [ai-movement-recipes.md](references/ai-movement-recipes.md) |

## Reference

> Progressive disclosure: open Official Documentation links only when researching a specific API; load Related Skills when routing to a peer domain — do not preload the whole lattice.

### Official Documentation
- [Navigation overview](https://docs.godotengine.org/en/stable/tutorials/navigation/index.html) — Tutorial index for maps, regions, agents, polygons, links, obstacles, and performance before diving into class pages.
- [Navigation introduction (2D)](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_introduction_2d.html) — Minimal `NavigationRegion2D` + `NavigationAgent2D` setup, baking walkable polygons, and first-frame readiness.
- [Using NavigationAgents](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationagents.html) — `target_position`, `get_next_path_position`, avoidance radius, and `velocity_computed` safe-velocity flow for chase/patrol AI.
- [Using NavigationServers](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationservers.html) — RID maps/regions/agents for node-less crowds and custom server setups at scale.
- [Using navigation meshes](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationmeshes.html) — Parse/bake source geometry, async baking, and projected obstructions for dynamic carving.
- [Using NavigationRegions](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationregions.html) — Region ownership, enter/travel costs, and chunked/runtime region updates for terrain penalties.
- [Using NavigationObstacles](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationobstacles.html) — RVO push obstacles vs bake-time carving without full remesh every frame.
- [Using NavigationLinks](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationlinks.html) — Jump/teleport edges and `link_reached` traversal on agents.
- [Using navigation layers](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationlayers.html) — 32-bit layer bitmasks for walk/fly/swim (or faction) path filters.
- [Using navigation path query objects](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationpathqueryobjects.html) — Reuse `NavigationPathQueryParameters2D`/`Result2D` to avoid per-frame GC in crowds.
- [Optimizing navigation performance](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html) — Bake cost, agent/obstacle counts, and server query budgets for large AI populations.

### Related Skills

#### Prerequisites
- [godot-navigation-pathfinding](../godot-navigation-pathfinding/SKILL.md) — **MANDATORY** authoritative `NavigationServer2D` scripts (async bake, RID setup, query reuse, stuck detection); this skill has no local `scripts/`.
- [godot-characterbody-2d](../godot-characterbody-2d/SKILL.md) — Path corners become `CharacterBody2D` velocity via `move_and_slide`; agent scripts assume a body parent.
- [godot-2d-physics](../godot-2d-physics/SKILL.md) — Collision layers/shapes still block bodies; navigation polygons are not a physics substitute for walls and triggers.

#### Complements
- [godot-raycasting-queries](../godot-raycasting-queries/SKILL.md) — Line-of-sight, aim cones, and hit prediction sit beside pathfinding for chase/stealth AI.
- [godot-state-machine-advanced](../godot-state-machine-advanced/SKILL.md) — Patrol/chase/search states own when to retarget `NavigationAgent2D` and when to stop.
- [godot-tilemap-mastery](../godot-tilemap-mastery/SKILL.md) — `TileMapLayer`/`TileSet` geometry feeds `NavigationPolygon` baking in 2D levels.
- [godot-procedural-generation](../godot-procedural-generation/SKILL.md) — Runtime layouts require `parse_source_geometry_data` + `bake_from_source_geometry_data_async` after generation.
- [godot-signal-architecture](../godot-signal-architecture/SKILL.md) — `velocity_computed` / `navigation_finished` wiring stays clean when AI systems emit typed signals instead of polling.

#### Downstream / consumers
- [godot-genres](../godot-genres/SKILL.md) — RTS unit move commands, tower defense lane blockers, and stealth guard patrols consume `NavigationAgent2D`/`NavigationServer2D` patterns directly.
- [godot-combat-system](../godot-combat-system/SKILL.md) — Engage/kite/flank movement issues new targets and stuck recovery on top of paths.
- [godot-gameplay-mechanics](../godot-gameplay-mechanics/SKILL.md) — Simulate chase reachability, travel-time bands, and crowd pressure when tuning AI difficulty.

#### Master
- [godot-master](../godot-master/SKILL.md) — Library router and mirrored module entry for this Domain Skill.
