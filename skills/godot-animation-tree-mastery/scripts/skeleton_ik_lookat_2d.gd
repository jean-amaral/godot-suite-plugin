# skills/animation-tree-mastery/scripts/skeleton_ik_lookat.gd
extends Node2D

## Procedural 2D Bone / Weapon Tracking Pattern
## Rotates a 2D bone or weapon towards a target Node2D.

@export var target_node: Node2D
@export var bone_node: Bone2D
@export var rotation_speed: float = 10.0

func _physics_process(delta: float) -> void:
	if not target_node or not bone_node:
		return
	
	var target_angle: float = (target_node.global_position - bone_node.global_position).angle()
	bone_node.global_rotation = rotate_toward(bone_node.global_rotation, target_angle, rotation_speed * delta)
