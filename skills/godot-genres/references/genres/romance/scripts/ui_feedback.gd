# ui_feedback.gd
extends Node2D

@export var heart_scene: PackedScene

func play_heart_burst(pos: Vector2) -> void:
    if not heart_scene:
        return
    var heart := heart_scene.instantiate() as Node2D
    add_child(heart)
    heart.global_position = pos
    var tween := create_tween().set_parallel()
    tween.tween_property(heart, "scale", Vector2(1.5, 1.5), 0.5)
    tween.tween_property(heart, "modulate:a", 0.0, 0.5)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-romance/SKILL.md
# =============================================================================
