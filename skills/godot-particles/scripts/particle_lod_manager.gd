# particle_lod_manager.gd
# Managing 2D culling bounds and SDF collision for environmental VFX
extends GPUParticles2D

func setup_2d_culling_and_collision(bounds: Rect2, occluder: LightOccluder2D) -> void:
	# Configure visibility_rect so frustum culling accurately stops off-screen GPU simulation
	visibility_rect = bounds
	
	# Enable 2D SDF collision on the LightOccluder2D for rain/sparks bouncing off 2D geometry
	if occluder:
		occluder.sdf_collision = true
	
	var mat: ParticleProcessMaterial = process_material as ParticleProcessMaterial
	if mat:
		mat.collision_mode = ParticleProcessMaterial.COLLISION_RIGID
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/2d/particle_systems_2d.html
# - https://docs.godotengine.org/en/stable/classes/class_gpuparticles2d.html
# - https://docs.godotengine.org/en/stable/classes/class_lightoccluder2d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — visibility_rect frustum culling for 2D torches/fires
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-camera-systems/SKILL.md — camera bounds relative to visibility_rect
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-particles/SKILL.md
# =============================================================================
