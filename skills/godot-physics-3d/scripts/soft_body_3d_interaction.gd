# soft_body_3d_interaction.gd
# Expert configuration for SoftBody3D (Flags, Cloaks, Foliage)
extends SoftBody3D

# EXPERT NOTE: Soft bodies are CPU heavy. Use them sparingly
# and tune 'Simulation Precision'. In Godot 4.7 Jolt Physics,
# SoftBody3D total_mass defaults to 1.0 kg and Area3D detects SoftBody3D overlaps.

func attach_to_point(path: NodePath, _bone: String = "") -> void:
	# Attaching a flag to a flagpole or character attachment node
	var pin_point: int = 0 # Vertex index
	set_point_pinned(pin_point, true, path)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/physics/soft_body.html
# - https://docs.godotengine.org/en/stable/tutorials/physics/using_jolt_physics.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — soft-body CPU cost and tick-rate tradeoffs
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-animation-tree-mastery/SKILL.md — pinned cloth on animated characters
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-physics-3d/SKILL.md
# =============================================================================
