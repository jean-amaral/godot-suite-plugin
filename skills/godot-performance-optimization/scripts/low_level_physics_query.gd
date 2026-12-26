# low_level_physics_query.gd
# Direct PhysicsServer queries for high performance
extends Node2D

# EXPERT NOTE: Direct space queries via DirectSpaceState 
# are faster than RayCast nodes when doing hundreds of checks 
# per frame (e.g. for AI vision or custom particles).

func _physics_process(_delta: float) -> void:
	var space_state := get_world_2d().direct_space_state
	var forward := Vector2.RIGHT.rotated(global_rotation)
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + forward * 100.0)
	# query.exclude = [body.get_rid()] # Pass CollisionObject2D RIDs to ignore self
	
	var result = space_state.intersect_ray(query)
	if result:
		# Handle hit
		pass
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/performance/using_servers.html
# - https://docs.godotengine.org/en/stable/tutorials/physics/physics_introduction.html
# - https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md — space-state query patterns and masks
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-2d-physics/SKILL.md — 2D PhysicsDirectSpaceState usage
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md
# =============================================================================
