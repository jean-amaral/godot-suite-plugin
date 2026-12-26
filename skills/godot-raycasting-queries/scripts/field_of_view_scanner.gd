# field_of_view_scanner.gd
# 2D AI visibility scanner using fan-out intersection queries
extends CollisionObject2D

@export var view_distance: float = 300.0
@export var view_angle: float = 60.0
@export var ray_count: int = 12

func scan_fov() -> Array[Dictionary]:
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var forward: Vector2 = global_transform.x.normalized()
	var start_angle: float = -view_angle / 2.0
	var step: float = view_angle / float(maxi(ray_count - 1, 1))
	var targets: Array[Dictionary] = []
	
	for i: int in range(ray_count):
		var angle: float = deg_to_rad(start_angle + float(i) * step)
		var dir: Vector2 = forward.rotated(angle)
		
		var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
			global_position,
			global_position + dir * view_distance
		)
		query.exclude = [get_rid()]
		
		var hit: Dictionary = space_state.intersect_ray(query)
		if not hit.is_empty():
			targets.append(hit)
		
	return targets
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html
# - https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate2d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-ai-navigation/SKILL.md — FOV perception feeding AI
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md — LOS vs nav path checks
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md
# =============================================================================
