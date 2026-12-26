# mouse_capture_manager.gd
# Handling mouse confinement and custom crosshair aim for 2D twin-stick/shooter games
extends Node2D

@export var sensitivity: float = 1.0
@export var max_aim_radius: float = 240.0
var _captured: bool = false
var aim_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	_toggle_capture(true)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_toggle_capture(not _captured)
		
	if _captured and event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		aim_offset = (aim_offset + motion.relative * sensitivity).limit_length(max_aim_radius)
		_apply_aim_offset(aim_offset)

func _toggle_capture(enable: bool) -> void:
	_captured = enable
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN if enable else Input.MOUSE_MODE_VISIBLE

func _apply_aim_offset(_offset: Vector2) -> void:
	pass
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_input.html
# - https://docs.godotengine.org/en/stable/tutorials/inputs/mouse_and_input_coordinates.html
# - https://docs.godotengine.org/en/stable/tutorials/inputs/handling_quit_requests.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genres/SKILL.md — 2D shooter crosshair and twin-stick aim
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-camera-systems/SKILL.md — apply aim look-ahead offset to Camera2D
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-input-handling/SKILL.md
# =============================================================================
