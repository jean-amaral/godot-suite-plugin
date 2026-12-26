# water_buoyancy_surface_calc.gd
# Vertical 2D raycasting to find water surface Y level
extends Node2D

func get_water_surface_y_at(x_pos: float, search_top_y: float = -500.0, search_bottom_y: float = 500.0) -> float:
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	
	# Cast from above downward in 2D (where +Y is down) to find the water surface
	var start: Vector2 = Vector2(x_pos, search_top_y)
	var end: Vector2 = Vector2(x_pos, search_bottom_y)
	
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(start, end)
	query.collision_mask = 16 # Water layer mask
	query.collide_with_areas = true # 2D water is frequently an Area2D
	query.hit_from_inside = true # Detect if start point is already submerged
	
	var res: Dictionary = space_state.intersect_ray(query)
	if not res.is_empty():
		return res["position"].y
	return INF # No water found
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_physicsrayqueryparameters2d.html
# - https://docs.godotengine.org/en/stable/tutorials/physics/physics_introduction.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-2d-physics/SKILL.md — water Area2D layer/mask conventions
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-project-foundations/SKILL.md — named layer for water mask bit
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md
# =============================================================================
