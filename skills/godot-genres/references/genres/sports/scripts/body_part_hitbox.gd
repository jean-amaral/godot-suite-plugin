class_name BodyPartHitbox extends Area2D

enum Part { HEAD, TORSO, LEGS }
@export var part_type: Part

func _on_ball_entered(ball: RigidBody2D) -> void:
    match part_type:
        Part.HEAD:
            apply_header_force(ball)
        Part.TORSO:
            apply_chest_trap(ball)
        Part.LEGS:
            apply_kick_force(ball)

func apply_header_force(ball: RigidBody2D) -> void:
    ball.apply_central_impulse(Vector2(150.0, -300.0))

func apply_chest_trap(ball: RigidBody2D) -> void:
    ball.linear_velocity *= 0.25

func apply_kick_force(ball: RigidBody2D) -> void:
    ball.apply_central_impulse(Vector2(450.0, -180.0))
