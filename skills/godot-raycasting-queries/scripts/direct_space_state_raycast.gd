# direct_space_state_raycast.gd
# Querying 2D physics state directly via PhysicsDirectSpaceState2D for maximum speed
extends CollisionObject2D

func fire_laser(origin: Vector2, end: Vector2) -> void:
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	
	# create() is a fast helper to initialize the 2D query parameters
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(origin, end)
	query.exclude = [get_rid()] # Expert: Use RID for faster self-exclusion
	
	var result: Dictionary = space_state.intersect_ray(query)
	
	if not result.is_empty():
		print("Hit at point: ", result["position"])
		print("Collider: ", result["collider"])
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html
# - https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate2d.html
# - https://docs.godotengine.org/en/stable/classes/class_physicsrayqueryparameters2d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-2d-physics/SKILL.md — 2D bodies/masks the ray can hit
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-combat-system/SKILL.md — hitscan from direct space rays
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md
# =============================================================================
