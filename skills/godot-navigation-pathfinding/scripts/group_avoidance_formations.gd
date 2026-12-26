# group_avoidance_formations.gd
# Coordinating 2D RVO group behavior (logic overview)
extends Node

# Expert Strategy:
# Avoid giving every agent the same target. This causes "clumping".
# Instead, calculate an offset target for each agent in a 2D formation.

func update_group_targets(leader_pos: Vector2, agents: Array[RID]) -> void:
	for i: int in range(agents.size()):
		var offset: Vector2 = calculate_formation_offset(i)
		var _personal_target: Vector2 = leader_pos + offset
		# NavigationServer2D.agent_set_velocity(agents[i], ...)

func calculate_formation_offset(index: int) -> Vector2:
	# Grid or Wedge formation logic in 2D
	var row: int = index / 4
	var col: int = index % 4
	return Vector2((col - 1.5) * 32.0, row * 32.0)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationagents.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genres/SKILL.md — formation offsets prevent clumping in RTS/tactics
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-gameplay-mechanics/SKILL.md — crowd spacing affects engagement timing
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md
# =============================================================================
