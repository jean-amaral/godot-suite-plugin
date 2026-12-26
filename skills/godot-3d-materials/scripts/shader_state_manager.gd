# Shader Variant State Manager
extends MeshInstance3D

## Architectural pattern for per-instance shader states (Frozen, Burnt, Dissolved)
## using instance uniforms so draw-call batching stays intact without duplicating .tres.

func set_dissolve_strength(v: float) -> void:
	set_instance_shader_parameter(&"dissolve_amount", v)

func set_frozen_state(enabled: bool) -> void:
	set_instance_shader_parameter(&"is_frozen", 1.0 if enabled else 0.0)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_shadermaterial.html
# - https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html
# - https://docs.godotengine.org/en/stable/classes/class_geometryinstance3d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-shaders-basics/SKILL.md — shader parameter state machines
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-resource-data-patterns/SKILL.md — avoid per-entity material duplication
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-3d-materials/SKILL.md
# =============================================================================
