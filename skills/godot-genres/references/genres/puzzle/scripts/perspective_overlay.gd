# perspective_overlay.gd
extends Node2D
class_name PerspectiveOverlay

# 2D World to Screen Viewport Projection
# Maps 2D world points onto CanvasLayer UI coordinates and culls off-screen markers.

@export var camera: Camera2D
@export var ui_element: Control

func update_ui_position(world_point: Vector2) -> void:
    if not camera or not ui_element:
        return

    var viewport := get_viewport()
    if not viewport:
        return

    var screen_pos: Vector2 = viewport.get_canvas_transform() * world_point
    var view_rect := viewport.get_visible_rect()
    if view_rect.has_point(screen_pos):
        ui_element.position = screen_pos
        ui_element.show()
    else:
        ui_element.hide()
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_camera2d.html
# - https://docs.godotengine.org/en/stable/tutorials/2d/2d_transforms.html
# Related skills:
# - godot-camera-systems — 2D world-to-screen projection for HUD overlays
# - godot-ui-containers — place overlay controls without fighting anchors
# Parent skill: godot-genres
# =============================================================================
