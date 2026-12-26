# rts_path_query_pool.gd
extends Node2D
class_name RTSPathQueryPool

# Object-Pooled Navigation Path Queries
# Reuses query objects to prevent constant heap allocation during mass move orders.

var _query_params := NavigationPathQueryParameters2D.new()
var _query_result := NavigationPathQueryResult2D.new()

func get_optimized_path(start: Vector2, target: Vector2, layers: int = 1) -> PackedVector2Array:
    # Pattern: Configure pre-allocated query objects instead of creating new ones.
    _query_params.map = get_world_2d().get_navigation_map()
    _query_params.start_position = start
    _query_params.target_position = target
    _query_params.navigation_layers = layers
    _query_params.path_postprocessing = NavigationPathQueryParameters2D.PATH_POSTPROCESSING_CORRIDORFUNNEL

    NavigationServer2D.query_path(_query_params, _query_result)

    return _query_result.path
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationpathqueryobjects.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationservers.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md — pooled path queries for mass orders
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-rts/SKILL.md
# =============================================================================
