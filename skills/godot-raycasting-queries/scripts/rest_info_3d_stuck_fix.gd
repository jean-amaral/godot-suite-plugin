# rest_info_3d_stuck_fix.gd
# Using get_rest_info for instant overlap/stuck detection
extends CollisionObject3D

# EXPERT NOTE: Area3D has a frame delay. get_rest_info is instant.

func detect_stuck_state() -> Vector3:
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	
	var owners: PackedInt32Array = get_shape_owners()
	if owners.is_empty():
		return Vector3.ZERO
	var shape: Shape3D = shape_owner_get_shape(owners[0], 0)
	if shape == null:
		return Vector3.ZERO
	
	query.shape_rid = shape.get_rid()
	query.transform = global_transform
	query.exclude = [get_rid()]
	
	# get_rest_info returns exact contact position and normal if overlapping
	var res: Dictionary = space_state.get_rest_info(query)
	if not res.is_empty():
		# Object is stuck. 'normal' points away from collision.
		return res.normal as Vector3
	return Vector3.ZERO
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_physicsshapequeryparameters3d.html
# - https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate3d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-physics-3d/SKILL.md — stuck body resolution with rest info
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-debugging-profiling/SKILL.md — diagnosing overlap normals
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md
# =============================================================================
