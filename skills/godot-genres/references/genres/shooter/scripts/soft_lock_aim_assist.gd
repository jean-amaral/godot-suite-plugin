extends Node2D
class_name SoftLockAimAssist

## Expert 2D Aim Assist (Godot 4.7).
## Uses Dot Product to find targets within an aim cone and lerp_angle for smooth tracking.

@export var assist_strength: float = 4.0
@export var threshold: float = 0.90 # Cosine of half-angle cone

func _physics_process(delta: float) -> void:
	var target := _find_best_target()
	if target:
		_apply_soft_lock(target, delta)

func _find_best_target() -> Node2D:
	var best_target: Node2D = null
	var best_dot: float = -1.0

	var forward := Vector2.RIGHT.rotated(global_rotation)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not enemy is Node2D:
			continue
		var enemy_node := enemy as Node2D
		var dir := global_position.direction_to(enemy_node.global_position)
		var dot := forward.dot(dir)

		if dot > threshold and dot > best_dot:
			best_dot = dot
			best_target = enemy_node

	return best_target

func _apply_soft_lock(target: Node2D, delta: float) -> void:
	var aim_owner := get_parent() as Node2D
	if not aim_owner:
		return
	var target_angle := (target.global_position - aim_owner.global_position).angle()
	aim_owner.global_rotation = lerp_angle(aim_owner.global_rotation, target_angle, clampf(assist_strength * delta, 0.0, 1.0))

## [SKILL NOTICE]: Use 'dot product' to filter proximity to screen center, 
## and 'slerp' for smooth aim-assist pull. Avoid hard-snapping rotation.
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/inputs/controllers_gamepads_joysticks.html
# - https://docs.godotengine.org/en/stable/classes/class_camera3d.html
# - https://docs.godotengine.org/en/stable/tutorials/3d/using_transforms.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-input-handling/SKILL.md — stick look curves before soft-lock slerp
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-camera-systems/SKILL.md — assist rotates camera basis toward target
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-shooter/SKILL.md
# =============================================================================
