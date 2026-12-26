extends CharacterBody2D
class_name RootMotionController2D

## Apply 2D animation root motion as velocity — feet stay locked to authored clips.
## Keyframe `root_motion_delta` or a dedicated root Marker2D in AnimationPlayer/AnimationTree.

@export var root_motion_node: Node2D
var _previous_root_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	if root_motion_node:
		_previous_root_pos = root_motion_node.position


func _physics_process(delta: float) -> void:
	if root_motion_node == null:
		move_and_slide()
		return
	var motion_2d: Vector2 = root_motion_node.position - _previous_root_pos
	root_motion_node.position = Vector2.ZERO
	_previous_root_pos = Vector2.ZERO
	velocity = motion_2d / delta if delta > 0.0 else Vector2.ZERO
	move_and_slide()
# ---
# GDSkills research links (agents)
# Docs:
# - https://docs.godotengine.org/en/stable/classes/class_animationtree.html — AnimationTree 2D locomotion
# Related:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-2d-animation/SKILL.md — clip-driven locomotion
# ---
