# slipstream_handler.gd
extends Area2D
class_name SlipstreamHandler

# Slipstream/Drafting Mechanics
# Provides a velocity boost when following a lead car within a specific cone.

@export var boost_multiplier := 1.2
@export var max_angle_deg := 15.0

func _on_area_entered(area: Area2D) -> void:
    var parent := get_parent() as Node2D
    var lead_car := area.get_parent() as Node2D
    if lead_car and parent:
        var to_lead := (lead_car.global_position - parent.global_position).normalized()
        var lead_forward := Vector2.RIGHT.rotated(lead_car.global_rotation)
        var dot := to_lead.dot(lead_forward)
        
        # Pattern: Verify dot product to ensure we are actually behind the car.
        if dot > cos(deg_to_rad(max_angle_deg)):
            _apply_draft_boost(parent)

func _apply_draft_boost(car: Node2D) -> void:
    if "velocity" in car:
        car.velocity *= boost_multiplier
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_area3d.html
# - https://docs.godotengine.org/en/stable/tutorials/3d/using_transforms.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-physics-3d/SKILL.md — draft volume Area2D masks
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-monte-carlo-balancer/SKILL.md — slipstream boost balance
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-racing/SKILL.md
# =============================================================================
