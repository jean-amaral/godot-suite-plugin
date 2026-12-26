# PhysicsServer2D High-Performance Swarm
extends Node2D

## For thousands of objects, bypassing the SceneTree is mandatory.
## This script manages raw physics bodies via the PhysicsServer2D.

var bodies: Array[RID] = []
var shape: RID

func _ready() -> void:
	shape = PhysicsServer2D.circle_shape_create()
	PhysicsServer2D.shape_set_data(shape, 10.0) # Radius 10

	for i: int in range(1000):
		var body: RID = PhysicsServer2D.body_create()
		PhysicsServer2D.body_set_space(body, get_world_2d().space)
		PhysicsServer2D.body_add_shape(body, shape)
		
		# Set initial position
		var xform: Transform2D = Transform2D(0.0, Vector2(randf() * 1000.0, randf() * 1000.0))
		PhysicsServer2D.body_set_state(body, PhysicsServer2D.BODY_STATE_TRANSFORM, xform)
		
		bodies.append(body)

func _exit_tree() -> void:
	# Manual memory management is required for Server objects
	for body: RID in bodies:
		PhysicsServer2D.free_rid(body)
	PhysicsServer2D.free_rid(shape)

# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_physicsserver2d.html
# - https://docs.godotengine.org/en/stable/tutorials/physics/physics_introduction.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — SceneTree-free swarm physics
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genres/SKILL.md — bullet-hell density budgets
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-2d-physics/SKILL.md
# =============================================================================
