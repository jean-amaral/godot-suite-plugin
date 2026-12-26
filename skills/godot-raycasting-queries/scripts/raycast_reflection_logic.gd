# raycast_reflection_logic.gd
# Calculating 2D laser/bullet bounces using collision normals
extends CollisionObject2D

func calculate_bounce_path(start: Vector2, dir: Vector2, max_bounces: int = 4) -> Array[Vector2]:
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var path: Array[Vector2] = [start]
	var current_pos: Vector2 = start
	var current_dir: Vector2 = dir.normalized()
	
	for _i: int in range(max_bounces):
		var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
			current_pos,
			current_pos + current_dir * 500.0
		)
		query.exclude = [get_rid()]
		var result: Dictionary = space_state.intersect_ray(query)
		
		if not result.is_empty():
			current_pos = result["position"]
			path.append(current_pos)
			# Reflect the direction based on the 2D hit normal
			current_dir = current_dir.bounce(result["normal"])
			# Offset from surface to prevent hit_from_inside on next step
			current_pos += current_dir * 0.5
		else:
			path.append(current_pos + current_dir * 500.0)
			break
	return path
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html
# - https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate2d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genres/SKILL.md — ricochet/laser bounce weapons
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-combat-system/SKILL.md — bounce hit resolution
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md
# =============================================================================
