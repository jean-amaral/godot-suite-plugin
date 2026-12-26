# server_navigation_setup.gd
# Low-level NavigationServer2D usage (bypassing nodes for performance)
extends Node2D

var map_rid: RID
var region_rid: RID

func _ready() -> void:
	# Create an isolated 2D map and activate it.
	# This bypasses the overhead of the World2D default map for custom simulation layers.
	map_rid = NavigationServer2D.map_create()
	NavigationServer2D.map_set_cell_size(map_rid, 1.0)
	NavigationServer2D.map_set_active(map_rid, true)

	# Create a region and assign it to our custom map.
	region_rid = NavigationServer2D.region_create()
	NavigationServer2D.region_set_map(region_rid, map_rid)
	
	# Apply a NavigationPolygon resource directly.
	# Note: In a real scenario, you'd bake this or load it from disk.
	var navpoly: NavigationPolygon = NavigationPolygon.new()
	NavigationServer2D.region_set_navigation_polygon(region_rid, navpoly)

func _exit_tree() -> void:
	# CRITICAL: Manual RIDs must be cleaned up to prevent memory leaks!
	if region_rid.is_valid():
		NavigationServer2D.free_rid(region_rid)
	if map_rid.is_valid():
		NavigationServer2D.free_rid(map_rid)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationservers.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationregions.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — RID maps bypass node overhead
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md
# =============================================================================
