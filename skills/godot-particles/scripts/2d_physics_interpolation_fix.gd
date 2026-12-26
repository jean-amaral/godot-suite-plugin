# 2d_physics_interpolation_fix.gd
# Solving stuttering particles in 2D physics-based movement [56]
extends Node2D

func optimize_2d_trail_interpolation(particle_node: CPUParticles2D) -> void:
	# EXPERT NOTE: In Godot 4.4+/4.7, CanvasItem.physics_interpolation_mode supports
	# 2D physics interpolation, and CPUParticles2D with fract_delta = true provides
	# sub-frame fractional time integration for high-speed 2D movement.
	if particle_node:
		particle_node.fract_delta = true # Smoother fractional time integration [57]
		particle_node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_cpuparticles2d.html
# - https://docs.godotengine.org/en/stable/tutorials/2d/particle_systems_2d.html
# - https://docs.godotengine.org/en/stable/classes/class_gpuparticles2d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-2d-physics/SKILL.md — physics-parented trails with 2D physics interpolation
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-characterbody-2d/SKILL.md — player/projectile-attached 2D particle trails
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-particles/SKILL.md
# =============================================================================
