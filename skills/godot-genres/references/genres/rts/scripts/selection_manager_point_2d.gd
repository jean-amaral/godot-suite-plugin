# rts_selection_manager.gd
extends Node2D
class_name RTSSelectionManager

# Fast Physics-Server Point Query for 2D Unit Selection
# Bypasses SceneTree overhead by querying PhysicsDirectSpaceState2D directly.

func select_unit_at_mouse(camera: Camera2D, screen_pos: Vector2) -> Object:
    var space_state := get_world_2d().direct_space_state
    var world_pos: Vector2 = (camera.get_canvas_transform().affine_inverse() * screen_pos) if camera else screen_pos

    var query := PhysicsPointQueryParameters2D.new()
    query.position = world_pos
    query.collide_with_areas = false
    query.collide_with_bodies = true

    var results := space_state.intersect_point(query, 1)
    return results[0].get("collider") if not results.is_empty() else null
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html
# - https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate3d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md — PhysicsServer direct picks under load
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-input-handling/SKILL.md — mouse position to camera ray
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-rts/SKILL.md
# =============================================================================
