# skills/animation-tree-mastery/scripts/skeleton_ik_lookat.gd
extends Node3D

## Procedural 3D Look-At & IK Modifier Pattern (Godot 4.6/4.7+)
## Drives LookAtModifier3D and IKModifier3D (TwoBoneIK3D / FABRIK3D)
## alongside AnimationTree without fighting bone tracks.
## Note: Legacy SkeletonIK3D is deprecated in favor of SkeletonModifier3D subclasses.

@export var anim_tree: AnimationTree
@export var look_at_modifier: LookAtModifier3D
@export var limb_ik_modifier: IKModifier3D
@export var target_marker: Node3D
@export var blend_speed: float = 8.0

var _target_influence: float = 0.0

func set_look_target_active(active: bool) -> void:
	_target_influence = 1.0 if active else 0.0

func _physics_process(delta: float) -> void:
	if look_at_modifier == null:
		return

	if target_marker != null:
		look_at_modifier.target_node = look_at_modifier.get_path_to(target_marker)

	# Smoothly blend SkeletonModifier3D influence after AnimationMixer evaluation
	look_at_modifier.influence = lerpf(
		look_at_modifier.influence,
		_target_influence,
		1.0 - exp(-blend_speed * delta)
	)

	if limb_ik_modifier != null:
		limb_ik_modifier.influence = look_at_modifier.influence
