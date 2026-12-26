class_name NavMeshProfiler extends Node
## A benchmarking tool to validate NavigationPolygon complexity and 2D bake times.

func run_benchmark(nav_poly: NavigationPolygon, source_geometry: NavigationMeshSourceGeometryData2D) -> void:
	var start_time_usec: int = Time.get_ticks_usec()
	
	# Synchronous bake for linear benchmarking (main thread stall expected).
	NavigationServer2D.bake_from_source_geometry_data(nav_poly, source_geometry)
	
	var elapsed_ms: float = float(Time.get_ticks_usec() - start_time_usec) / 1000.0
	var poly_count: int = NavigationServer2D.get_process_info(NavigationServer2D.INFO_POLYGON_COUNT)
	var edge_count: int = NavigationServer2D.get_process_info(NavigationServer2D.INFO_EDGE_COUNT)
	
	print("Bake Time: %f ms | Polygons: %d | Edges: %d" % [elapsed_ms, poly_count, edge_count])
