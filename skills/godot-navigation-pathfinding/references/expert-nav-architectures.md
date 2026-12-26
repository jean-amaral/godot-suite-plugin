# Expert 2D navigation architectures

> Server-side RVO crowds, dynamic `NavigationPolygon` carving, and bake benchmarks. Prefer bundled `scripts/` when they cover the same pattern.

## Expert Navigation Architectures

### 1. Crowd Collision (Server-Side 2D Avoidance)
For massive crowds, bypass node-based overhead by communicating directly with `NavigationServer2D`. Configure native server-side agents with RVO (Reciprocal Velocity Obstacle) parameters like `neighbor_distance` and `max_neighbors` (see [crowd_agent_2d.gd](../scripts/crowd_agent_2d.gd)).

### 2. Dynamic NavigationPolygon Carving
Use `NavigationMeshSourceGeometryData2D.add_projected_obstruction(outline, true)` combined with `NavigationServer2D.bake_from_source_geometry_data_async()` to carve craters or dynamic barricades into a `NavigationRegion2D` without stalling the main thread (see [nav_polygon_carver_2d.gd](../scripts/nav_polygon_carver_2d.gd)).

### 3. NavigationPolygon Bake Profiling
Measure bake cost and inspect `NavigationServer2D.get_process_info(NavigationServer2D.INFO_POLYGON_COUNT)` and `INFO_EDGE_COUNT` to keep 2D polygon complexity within frame budgets (see [navmesh_profiler.gd](../scripts/navmesh_profiler.gd)).
