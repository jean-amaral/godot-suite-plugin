class_name NavPolygonCarver2D extends Node2D
## Dynamically carves holes into the NavigationPolygon for permanent 2D environmental changes.

@export var nav_region: NavigationRegion2D

var _source_geometry: NavigationMeshSourceGeometryData2D = NavigationMeshSourceGeometryData2D.new()
var _is_baking: bool = false

func carve_projectile_impact(impact_pos: Vector2, radius: float) -> void:
	if _is_baking or not nav_region or not nav_region.navigation_polygon:
		return
	_is_baking = true
	_source_geometry.clear()
	
	# Parse existing 2D geometry and add a carved obstruction.
	NavigationServer2D.parse_source_geometry_data(nav_region.navigation_polygon, _source_geometry, nav_region)
	
	var outline: PackedVector2Array = PackedVector2Array([
		impact_pos + Vector2(-radius, -radius),
		impact_pos + Vector2(radius, -radius),
		impact_pos + Vector2(radius, radius),
		impact_pos + Vector2(-radius, radius)
	])
	
	_source_geometry.add_projected_obstruction(outline, true)
	
	# Bake asynchronously to prevent frame stuttering.
	NavigationServer2D.bake_from_source_geometry_data_async(
		nav_region.navigation_polygon, 
		_source_geometry, 
		_on_bake_finished
	)

func _on_bake_finished() -> void:
	NavigationServer2D.region_set_navigation_polygon(nav_region.get_rid(), nav_region.navigation_polygon)
	_is_baking = false
