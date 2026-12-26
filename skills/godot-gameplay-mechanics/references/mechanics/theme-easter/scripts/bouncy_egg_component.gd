class_name BouncyEggComponent
extends RigidBody2D

## A 2D RigidBody2D that wobbles like an egg and squashes on impact.
## Requires a CollisionShape2D child and a visual Sprite2D child for scaling.

@export var visual_node: Node2D
@export var wobble_strength: float = 0.5
@export var squash_factor: float = 0.2

var _original_scale: Vector2 = Vector2.ONE

func _ready() -> void:
	if visual_node:
		_original_scale = visual_node.scale
	# Offset center of mass to make it bottom-heavy (classic egg wobble)
	center_of_mass_mode = RigidBody2D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector2(0.0, 8.0)

	body_entered.connect(_on_impact)
	contact_monitor = true
	max_contacts_reported = 1

func _on_impact(_body: Node) -> void:
	var target: Node2D = visual_node if visual_node else self
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_ELASTIC)
	tween.set_ease(Tween.EASE_OUT)

	# Scale down Y (squash), Scale up X (stretch)
	var squash_scale := _original_scale * Vector2(1.0 + squash_factor, 1.0 - squash_factor)
	tween.tween_property(target, "scale", squash_scale, 0.1)
	tween.tween_property(target, "scale", _original_scale, 0.4)
