# async_dynamic_baking.gd
# Multi-threaded dynamic NavigationPolygon baking for procedural 2D geometry
extends Node2D

var nav_poly: NavigationPolygon
var source_geometry: NavigationMeshSourceGeometryData2D

func trigger_async_bake() -> void:
	nav_poly = NavigationPolygon.new()
	source_geometry = NavigationMeshSourceGeometryData2D.new()
	
	# 1. Parse SceneTree on the MAIN thread (essential for thread safety).
	# This identifies 2D geometry to be baked.
	NavigationServer2D.parse_source_geometry_data(
		nav_poly, 
		source_geometry, 
		self, 
		_on_geometry_parsed
	)

func _on_geometry_parsed() -> void:
	# 2. Bake async on a background thread to prevent UI lockups/stutters.
	NavigationServer2D.bake_from_source_geometry_data_async(
		nav_poly, 
		source_geometry, 
		_on_baking_finished
	)

func _on_baking_finished() -> void:
	# 3. Update the NavigationRegion2D or Server RID with the new polygon.
	print("NavigationPolygon baked successfully in background!")
	# NavigationServer2D.region_set_navigation_polygon(region_rid, nav_poly)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationmeshes.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-procedural-generation/SKILL.md — bake after runtime geometry spawn
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — async bake avoids main-thread stalls
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md
# =============================================================================
