class_name EasterWobblePhysicsBody
extends RigidBody2D

## Expert 2D wobbly physics for 'Egg-like' interaction.
## Applies a slight offset to the 2D center of mass to create organic rolling instability.

func _ready() -> void:
	center_of_mass_mode = RigidBody2D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector2(randf_range(-4.0, 4.0), 8.0)
