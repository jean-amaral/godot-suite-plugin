# skills/particles/code/vfx_shader_manager.gd
extends Node

## VFX Shader Manager Expert Pattern
## Manages custom 2D ParticleShaders and visibility-driven culling.

@export var fx_root: Node2D
@export var gpu_particles: GPUParticles2D

func _ready() -> void:
	# 1. Custom Particle Shader Assignment
	# Expert logic: Bypassing the standard ParticleProcessMaterial for 
	# custom GLSL logic (e.g., Flocking, Curl Noise, Swirling).
	_setup_custom_behavior()

func _setup_custom_behavior() -> void:
	var shader_material: ShaderMaterial = ShaderMaterial.new()
	shader_material.shader = load("res://shaders/vfx/vortex_particles.gdshader")
	gpu_particles.process_material = shader_material
	
	# 2. Emission Masks
	# Use a black/white texture to mask particle spawn locations.
	var mat: ShaderMaterial = gpu_particles.process_material as ShaderMaterial
	if mat:
		mat.set_shader_parameter("emission_mask", load("res://assets/vfx/mask.png"))

func toggle_optimization(is_visible_on_screen: bool) -> void:
	# 3. Visibility-Driven Culling
	# Professional VFX NEVER run when off-screen.
	gpu_particles.emitting = is_visible_on_screen
	set_process(is_visible_on_screen)

## EXPERT NOTE:
## For 'particles', implement 'GPU-Calculated Orbit' logic inside the 
## Shader to move 100,000+ 2D particles with ZERO CPU cost.
## NEVER use CPUParticles2D for systems with >500 particles unless 
## targeting low-end mobile/web or requiring sub-frame fract_delta trails.
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/particle_shader.html
# - https://docs.godotengine.org/en/stable/tutorials/2d/particle_systems_2d.html
# - https://docs.godotengine.org/en/stable/classes/class_gpuparticles2d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-shaders-basics/SKILL.md — ShaderMaterial assignment on GPUParticles2D process_material
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — visibility-driven emitting/process culling
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-particles/SKILL.md
# =============================================================================
