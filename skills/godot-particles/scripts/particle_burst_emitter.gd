# skills/particles/scripts/particle_burst_emitter.gd
extends GPUParticles2D

## Particle Burst Emitter Expert Pattern
## One-shot 2D particle bursts with automatic cleanup.

class_name ParticleBurstEmitter

signal burst_completed

@export var auto_cleanup: bool = true

func emit_burst(count: int, at_position: Vector2 = Vector2.ZERO) -> void:
	global_position = at_position
	amount = count
	one_shot = true
	if auto_cleanup and not finished.is_connected(_on_finished):
		finished.connect(_on_finished, CONNECT_ONE_SHOT)
	restart()

func _on_finished() -> void:
	burst_completed.emit()
	queue_free()

func emit_burst_with_velocity(count: int, at_position: Vector2, direction_2d: Vector2, speed_range: Vector2) -> void:
	var process_mat: ParticleProcessMaterial = process_material as ParticleProcessMaterial
	if not process_mat:
		push_error("ParticleProcessMaterial required")
		return
	
	# Configure 2D velocity direction
	var dir_norm: Vector2 = direction_2d.normalized()
	process_mat.direction.x = dir_norm.x
	process_mat.direction.y = dir_norm.y
	process_mat.direction.z = 0.0
	process_mat.initial_velocity_min = speed_range.x
	process_mat.initial_velocity_max = speed_range.y
	
	emit_burst(count, at_position)

static func create_burst(
	particle_scene: PackedScene,
	count: int,
	at_position: Vector2,
	parent: Node
) -> ParticleBurstEmitter:
	var instance: ParticleBurstEmitter = particle_scene.instantiate() as ParticleBurstEmitter
	if not instance:
		push_error("Scene must be ParticleBurstEmitter")
		return null
	
	parent.add_child(instance)
	instance.emit_burst(count, at_position)
	return instance

## EXPERT USAGE:
## # Method 1: Extend this script on GPUParticles2D
## extends ParticleBurstEmitter
## 
## func _ready() -> void:
##     emit_burst(50, Vector2(100.0, 200.0))
## 
## # Method 2: Static creation
## ParticleBurstEmitter.create_burst(
##     preload("res://fx/explosion_2d.tscn"),
##     100,
##     hit_position,
##     get_tree().current_scene
## )
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/2d/particle_systems_2d.html
# - https://docs.godotengine.org/en/stable/classes/class_gpuparticles2d.html
# - https://docs.godotengine.org/en/stable/tutorials/2d/particle_process_material_2d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-combat-system/SKILL.md — one-shot hit/explosion bursts from damage events
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-signal-architecture/SKILL.md — finished-driven cleanup after bursts
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-particles/SKILL.md
# =============================================================================
