# multiple_hit_piercing_ray.gd
# Implementing 2D projectiles that pierce through multiple enemies
extends CollisionObject2D

func raycast_pierce(from: Vector2, to: Vector2, max_hits: int = 5) -> Array[Dictionary]:
	var hits: Array[Dictionary] = []
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var exclude: Array[RID] = [get_rid()]
	
	for _i: int in range(max_hits):
		var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from, to)
		query.exclude = exclude
		var result: Dictionary = space_state.intersect_ray(query)
		
		if not result.is_empty():
			hits.append(result)
			# Exclude the RID of the hit object to pierce it in the next iteration
			exclude.append(result["rid"])
		else:
			break
			
	return hits
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_physicsrayqueryparameters2d.html
# - https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate2d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-combat-system/SKILL.md — pierce damage per successive hit
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genres/SKILL.md — multi-enemy pierce projectiles
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md
# =============================================================================
