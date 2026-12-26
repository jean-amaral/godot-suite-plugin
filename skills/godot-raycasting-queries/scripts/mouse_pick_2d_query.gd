# mouse_pick_2d_query.gd
# Picking 2D physics objects accurately via global mouse coordinates and point queries
extends Camera2D

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("mouse_left"):
		var hits: Array[Dictionary] = _perform_picking()
		if not hits.is_empty():
			print("Selected: ", hits[0]["collider"].name)

func _perform_picking() -> Array[Dictionary]:
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var mouse_world_pos: Vector2 = get_global_mouse_position()
	
	var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	query.position = mouse_world_pos
	query.collide_with_areas = true
	query.collide_with_bodies = true
	return space_state.intersect_point(query)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_camera2d.html
# - https://docs.godotengine.org/en/stable/tutorials/inputs/mouse_and_input_coordinates.html
# - https://docs.godotengine.org/en/stable/classes/class_physicspointqueryparameters2d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-input-handling/SKILL.md — click timing for 2D pick queries
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-2d-physics/SKILL.md — pickable 2D collision layers
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md
# =============================================================================
