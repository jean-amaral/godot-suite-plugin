# memory_optimized_queries.gd
# Reusing 2D Query objects to avoid memory fragmentation/allocation spikes
extends Node2D

# Instantiate objects ONCE and reuse them for all agents.
# This prevents thousands of allocations per frame in large crowd scenes.
var query_params: NavigationPathQueryParameters2D = NavigationPathQueryParameters2D.new()
var query_result: NavigationPathQueryResult2D = NavigationPathQueryResult2D.new()

func get_path_optimized(start: Vector2, target: Vector2, map: RID) -> PackedVector2Array:
	query_params.map = map
	query_params.start_position = start
	query_params.target_position = target
	
	# Execute the query reusing the same result object.
	NavigationServer2D.query_path(query_params, query_result)
	return query_result.get_path()
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationpathqueryobjects.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — reuse query objects under crowd load
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md
# =============================================================================
