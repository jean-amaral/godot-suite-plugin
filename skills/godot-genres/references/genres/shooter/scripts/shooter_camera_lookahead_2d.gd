extends Camera2D
class_name ShooterCameraLookahead2D

## Expert 2D Shooter Camera (Godot 4.7).
## Smooth mouse/aim lookahead offset without fighting player root transforms.

@export var lookahead_distance: float = 96.0
@export var smooth_speed: float = 10.0

func _process(delta: float) -> void:
	var target_node := get_parent() as Node2D
	if not target_node:
		return
	var to_mouse := (get_global_mouse_position() - target_node.global_position)
	var desired_offset := to_mouse.limit_length(lookahead_distance)
	offset = offset.lerp(desired_offset, clampf(smooth_speed * delta, 0.0, 1.0))

## [SKILL NOTICE]: Use 'h_offset' on the Camera2D child of a Marker2D 
## for shoulder swapping. This keeps the collision ray centered on the player.
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/3d/spring_arm.html
# - https://docs.godotengine.org/en/stable/classes/class_springarm3d.html
# - https://docs.godotengine.org/en/stable/classes/class_camera3d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-camera-systems/SKILL.md — SpringArm boom, exclusions, shoulder swap
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-input-handling/SKILL.md — look input driving arm rotation
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-shooter/SKILL.md
# =============================================================================
