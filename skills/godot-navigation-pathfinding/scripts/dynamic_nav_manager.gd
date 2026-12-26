# skills/navigation-pathfinding/scripts/dynamic_nav_manager.gd
extends NavigationRegion2D

## Dynamic Navigation Expert Pattern (2D)
## Manages runtime NavigationPolygon re-baking for destructible 2D environments.

@export var agent: NavigationAgent2D

func _ready() -> void:
	# 1. Initial Bake (runs on background thread by default when on_thread = true)
	bake_navigation_polygon(true)

func update_nav_at_pos(pos: Vector2, _size: Vector2) -> void:
	# 2. Localized Re-bake logic
	# Professional games avoid re-baking the entire map at once.
	# Use chunked NavigationRegion2D nodes for large maps.
	print("Re-baking NavigationPolygon at: ", pos)
	bake_navigation_polygon(true)

func _on_obstacle_destroyed() -> void:
	update_nav_at_pos(global_position, Vector2.ONE * 64.0)

## EXPERT NOTE:
## Use 'NavigationLink2D' nodes to connect isolated islands.
## Detect link traversal via the 'NavigationAgent2D.link_reached' signal
## to trigger custom jump/teleport animations.
## NEVER update the NavigationPolygon every frame. Use a 'Dirty Flag' system to
## batch multiple updates into a single 'bake_navigation_polygon' call.
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationregions.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationmeshes.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-tilemap-mastery/SKILL.md — source geometry for region rebakes
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-procedural-generation/SKILL.md — dirty-flag rebake after layout changes
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md
# =============================================================================
