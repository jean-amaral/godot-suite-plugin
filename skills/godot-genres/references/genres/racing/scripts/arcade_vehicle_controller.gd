# arcade_vehicle_controller.gd
extends CharacterBody2D
class_name ArcadeVehicleController

# Top-Down 2D Arcade Vehicle Controller
# Predictable steering and forward-vector acceleration on CharacterBody2D.

@export var engine_force: float = 600.0
@export var steering_limit: float = 3.2
@export var drag: float = 0.98

func _physics_process(delta: float) -> void:
    var input_dir := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")

    # 2D Steering proportional to current speed
    rotation += input_dir.x * steering_limit * delta * clampf(velocity.length() / 150.0, 0.25, 1.5)

    # Top-Down Engine Acceleration (+X forward)
    var forward_dir := Vector2.RIGHT.rotated(global_rotation)
    velocity += forward_dir * (-input_dir.y) * engine_force * delta

    # Friction / Drag
    velocity *= drag

    move_and_slide()
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_characterbody2d.html
# - https://docs.godotengine.org/en/stable/tutorials/2d/2d_movement.html
# Related skills:
# - godot-characterbody-2d — CharacterBody2D velocity and slide mechanics
# - godot-input-handling — analog steering action mapping
# Parent skill: godot-genres
# =============================================================================
