# rest_info_2d_stuck_fix.gd
# Using get_rest_info for instant 2D overlap/stuck detection
extends CollisionObject2D

# EXPERT NOTE: Area2D has a frame delay. get_rest_info is instant within _physics_process.

func detect_stuck_normal() -> Vector2:
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	
	# Query using the object's own first shape via shape_owner_get_shape(owner_id, shape_id)
	var shape: Shape2D = shape_owner_get_shape(0, 0)
	if not shape:
		return Vector2.ZERO
	query.shape_rid = shape.get_rid()
	query.transform = global_transform
	query.exclude = [get_rid()]
	
	# get_rest_info returns exact contact point and normal if overlapping
	var res: Dictionary = space_state.get_rest_info(query)
	if not res.is_empty():
		# Object is stuck. 'normal' points away from collision.
		return res["normal"]
	return Vector2.ZERO
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_physicsshapequeryparameters2d.html
# - https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate2d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-2d-physics/SKILL.md — stuck body resolution with rest info
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-debugging-profiling/SKILL.md — diagnosing overlap normals
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md
# =============================================================================
