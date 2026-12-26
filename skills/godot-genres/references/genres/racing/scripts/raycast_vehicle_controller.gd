extends RigidBody2D
class_name RaycastVehicleController

## Expert Raycast Vehicle (Godot 4.7).
## Manual suspension and friction for crisp arcade feel.

@export var spring_stiffness: float = 30.0
@export var spring_damping: float = 2.0
@export var spring_rest_length: float = 0.5
@export var tire_grip: float = 2.0

@onready var wheels: Array[RayCast2D] = [$W1, $W2]

func _physics_process(_delta: float) -> void:
	for wheel in wheels:
		if wheel.is_colliding():
			var depth: float = spring_rest_length - wheel.get_collision_point().distance_to(wheel.global_position)
			var spring_force: float = depth * spring_stiffness

			# Apply upward force at wheel offset in 2D
			apply_force(Vector2.UP * spring_force, wheel.global_position - global_position)

			# Lateral friction (grip) perpendicular to body orientation
			var lateral_axis: Vector2 = global_transform.x
			var lateral_vel: float = lateral_axis.dot(linear_velocity)
			apply_force(-lateral_axis * lateral_vel * tire_grip, wheel.global_position - global_position)

## [SKILL NOTICE]: Avoid 'CharacterBody2D' for arcade feel. Manually 
## calculate suspension via RayCast2D and apply forces to a RigidBody2D.
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/physics/rigid_body.html
# - https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-physics-3d/SKILL.md — RigidBody2D custom suspension forces
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md — wheel ray recipes
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-racing/SKILL.md
# =============================================================================
