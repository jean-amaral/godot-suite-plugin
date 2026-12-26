# low_level_avoidance.gd
# Direct 2D RVO (Reciprocal Velocity Obstacles) registration bypassing nodes
extends Node2D

var agent_rid: RID

func _ready() -> void:
	agent_rid = NavigationServer2D.agent_create()
	NavigationServer2D.agent_set_map(agent_rid, get_world_2d().get_navigation_map())
	
	# Set agent avoidance properties
	NavigationServer2D.agent_set_avoidance_enabled(agent_rid, true)
	NavigationServer2D.agent_set_radius(agent_rid, 16.0)
	NavigationServer2D.agent_set_max_speed(agent_rid, 160.0)
	
	# Register the callback for safe velocity computation
	NavigationServer2D.agent_set_avoidance_callback(agent_rid, _on_safe_velocity_computed)

func _physics_process(_delta: float) -> void:
	var desired_vel: Vector2 = calculate_desired_velocity()
	NavigationServer2D.agent_set_position(agent_rid, global_position)
	# Update server with intended velocity
	NavigationServer2D.agent_set_velocity(agent_rid, desired_vel)

func _on_safe_velocity_computed(_safe_velocity: Vector2) -> void:
	# Apply computed safe velocity during physics tick
	# (e.g. velocity = _safe_velocity; move_and_slide())
	pass

func calculate_desired_velocity() -> Vector2:
	return Vector2.ZERO # Implementation specific

func _exit_tree() -> void:
	if agent_rid.is_valid():
		NavigationServer2D.free_rid(agent_rid)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationservers.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationagents.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genres/SKILL.md — server RVO for large unit counts
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — avoidance callbacks without agent nodes
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md
# =============================================================================
