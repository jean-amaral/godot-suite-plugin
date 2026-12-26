# skills/genre-racing/scripts/arcade_vehicle_physics.gd
extends CharacterBody2D

## Top-Down 2D Arcade Drift & Grip Physics (Expert Pattern)
## Decomposes 2D velocity into forward/lateral components to control drift slip.

class_name ArcadeVehiclePhysics

@export var engine_accel: float = 800.0
@export var turn_speed: float = 3.5
@export var drift_lateral_grip: float = 2.0
@export var normal_lateral_grip: float = 8.0

var is_drifting: bool = false

func _physics_process(delta: float) -> void:
    var steer: float = Input.get_axis(&"left", &"right")
    var throttle: float = Input.get_axis(&"back", &"forward")
    is_drifting = Input.is_action_pressed(&"drift")

    rotation += steer * turn_speed * delta * clampf(velocity.length() / 200.0, 0.3, 1.4)

    var forward: Vector2 = transform.x
    var lateral: Vector2 = transform.y

    velocity += forward * throttle * engine_accel * delta

    # Attenuate lateral sliding depending on grip mode
    var forward_speed: float = velocity.dot(forward)
    var lateral_speed: float = velocity.dot(lateral)
    var grip: float = drift_lateral_grip if is_drifting else normal_lateral_grip
    lateral_speed = lerpf(lateral_speed, 0.0, clampf(grip * delta, 0.0, 1.0))

    velocity = (forward * forward_speed + lateral * lateral_speed) * 0.99
    move_and_slide()

## EXPERT USAGE:
## Attach to CharacterBody2D. Map 'drift', 'forward', 'back', 'left', 'right' actions.
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_characterbody2d.html
# - https://docs.godotengine.org/en/stable/tutorials/2d/2d_movement.html
# Related skills:
# - godot-characterbody-2d — 2D vehicle force/velocity decomposition
# - godot-input-handling — drift/steer action mapping
# Parent skill: godot-genres
# =============================================================================
