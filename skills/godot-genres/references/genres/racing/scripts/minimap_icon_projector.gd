# minimap_icon_projector.gd
extends Control
class_name MinimapIconProjector

# Minimap Projection (2D World-to-UI)
# Maps 2D global positions to a 2D UI minimap rectangle.

@export var map_rect: Rect2
@export var track_bounds: Rect2
@export var target_node: Node2D

func _process(_delta: float) -> void:
    if not target_node:
        return

    var pos_2d := target_node.global_position

    # Pattern: Normalize 2D world position within track bounds then scale to UI rect.
    var nx := inverse_lerp(track_bounds.position.x, track_bounds.end.x, pos_2d.x)
    var ny := inverse_lerp(track_bounds.position.y, track_bounds.end.y, pos_2d.y)

    position.x = map_rect.position.x + (nx * map_rect.size.x)
    position.y = map_rect.position.y + (ny * map_rect.size.y)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/rendering/viewports.html
# - https://docs.godotengine.org/en/stable/tutorials/3d/using_transforms.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-ui-containers/SKILL.md — minimap Control layout
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-camera-systems/SKILL.md — world-to-UI projection framing
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-racing/SKILL.md
# =============================================================================
