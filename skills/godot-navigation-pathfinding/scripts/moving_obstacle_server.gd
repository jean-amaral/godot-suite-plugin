# moving_obstacle_server.gd
# Low-level dynamic 2D obstacle registration (e.g. for projectiles or moving hazards)
extends Node2D

var obstacle_rid: RID

func _ready() -> void:
	obstacle_rid = NavigationServer2D.obstacle_create()
	NavigationServer2D.obstacle_set_map(obstacle_rid, get_world_2d().get_navigation_map())
	
	# Radius > 0 makes it a dynamic "pusher" for RVO agents
	NavigationServer2D.obstacle_set_radius(obstacle_rid, 32.0)
	NavigationServer2D.obstacle_set_avoidance_enabled(obstacle_rid, true)

func _physics_process(_delta: float) -> void:
	# Keep the RVO simulation updated with our 2D position
	NavigationServer2D.obstacle_set_position(obstacle_rid, global_position)

func _exit_tree() -> void:
	if obstacle_rid.is_valid():
		NavigationServer2D.free_rid(obstacle_rid)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationobstacles.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationservers.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-combat-system/SKILL.md — projectiles/hazards as RVO pushers
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genres/SKILL.md — moving blockers without full remesh
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md
# =============================================================================
