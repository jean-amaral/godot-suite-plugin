# point_in_shape_query.gd
# Checking for overlapping 2D physics bodies at a pinpoint epicenter
extends Node2D

func check_point_overlap(epicenter: Vector2, mask: int = 1) -> Array[Dictionary]:
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	query.position = epicenter
	query.collision_mask = mask
	
	# Checks whether the 2D point is inside any solid shape
	return space_state.intersect_point(query)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_physicspointqueryparameters2d.html
# - https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate2d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-combat-system/SKILL.md — explosion epicenter overlap
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-2d-physics/SKILL.md — 2D point query layer configuration
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md
# =============================================================================
