# agent_stuck_detection.gd
# Advanced stuck detection for robust 2D AI movement
extends Node2D

var last_position: Vector2 = Vector2.ZERO
var stuck_time: float = 0.0
@export var stuck_threshold: float = 2.0
@export var stuck_timeout: float = 1.0

func _check_stuck(current_pos: Vector2, delta: float) -> bool:
	if current_pos.distance_to(last_position) < stuck_threshold:
		stuck_time += delta
	else:
		stuck_time = 0.0
	
	last_position = current_pos
	
	if stuck_time > stuck_timeout:
		# AI is likely blocked or stuck in geometry
		return true
	return false

func handle_recovery(agent: NavigationAgent2D) -> void:
	# Recovery logic: Nudge target position slightly or recalculate path
	var random_bump: Vector2 = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized() * 16.0
	agent.target_position += random_bump
	stuck_time = 0.0
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationagents.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_debug_tools.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-state-machine-advanced/SKILL.md — recovery transitions on stall
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-combat-system/SKILL.md — unstick engage/flank movement
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md
# =============================================================================
