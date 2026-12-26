# skills/genre-sports/scripts/sports_ball_physics.gd
extends RigidBody2D

## Sports Ball Physics (Expert Pattern)
## Implements Magnus Effect (curve) and air drag for realistic ball flight.

class_name SportsBallPhysics

@export var drag_coefficient: float = 0.01
@export var magnus_strength: float = 0.5
@export var air_density: float = 1.2

func _ready() -> void:
    # Ensure continuous collision detection for fast balls
    custom_integrator = true
    continuous_cd = RigidBody2D.CCD_MODE_CAST_RAY
    contact_monitor = true
    max_contacts_reported = 3

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
    var vel: Vector2 = state.linear_velocity
    var speed: float = vel.length()

    if speed < 0.1:
        return

    # Drag Force: Fd = -0.5 * p * v^2 * Cd (simplified)
    var drag_force: Vector2 = -vel.normalized() * (0.5 * air_density * speed * speed * drag_coefficient)
    state.apply_central_force(drag_force)

    # 2D Magnus Effect: perpendicular deflection proportional to scalar spin * linear velocity
    var ang_vel: float = state.angular_velocity
    if absf(ang_vel) > 0.5:
        var perp := Vector2(-vel.y, vel.x)
        var magnus_force: Vector2 = perp * ang_vel * magnus_strength
        state.apply_central_force(magnus_force)

## EXPERT USAGE:
## Attach to a RigidBody2D. Set Linear/Angular Damp to 0 in inspector 
## (since we apply custom drag). Shoot ball with 'apply_impulse'.

# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/physics/rigid_body.html
# - https://docs.godotengine.org/en/stable/classes/class_rigidbody3d.html
# - https://docs.godotengine.org/en/stable/classes/class_physicsdirectbodystate3d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-physics-3d/SKILL.md — RigidBody continuous CD and custom integrators
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-monte-carlo-balancer/SKILL.md — ballistic curve/stat bands when tuning shots
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-sports/SKILL.md
# =============================================================================
