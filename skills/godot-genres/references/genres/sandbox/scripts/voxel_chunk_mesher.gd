extends MeshInstance2D
class_name SandboxChunkMesher

## Expert 2D Chunk Meshing (Godot 4.7).
## Uses SurfaceTool on WorkerThreadPool to batch exposed 2D tiles into one ArrayMesh.

const CHUNK_SIZE: int = 16
const TILE_PX: float = 16.0
var _cells: PackedByteArray # 16x16 = 256 bytes

func regenerate_mesh() -> void:
	# Expert Pattern: Offload geometry generation to save frame budget
	WorkerThreadPool.add_task(_build_surface)

func _build_surface() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for x in CHUNK_SIZE:
		for y in CHUNK_SIZE:
			if _get_cell(x, y) > 0:
				_add_quad(st, Vector2(x, y) * TILE_PX)

	st.index()
	var final_mesh := st.commit()
	call_deferred("set_mesh", final_mesh)

func _add_quad(st: SurfaceTool, top_left: Vector2) -> void:
	var p0 := Vector3(top_left.x, top_left.y, 0.0)
	var p1 := Vector3(top_left.x + TILE_PX, top_left.y, 0.0)
	var p2 := Vector3(top_left.x + TILE_PX, top_left.y + TILE_PX, 0.0)
	var p3 := Vector3(top_left.x, top_left.y + TILE_PX, 0.0)
	st.add_vertex(p0); st.add_vertex(p1); st.add_vertex(p2)
	st.add_vertex(p0); st.add_vertex(p2); st.add_vertex(p3)

func _get_cell(x: int, y: int) -> int:
	if x < 0 or x >= CHUNK_SIZE or y < 0 or y >= CHUNK_SIZE or _cells.size() < CHUNK_SIZE * CHUNK_SIZE:
		return 0
	return _cells[x + (y * CHUNK_SIZE)]

## [SKILL NOTICE]: Use 'WorkerThreadPool' to generate voxel meshes. 
## This prevents frame drops when players modify large chunks of the world.

# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/3d/procedural_geometry/surfacetool.html
# - https://docs.godotengine.org/en/stable/tutorials/3d/procedural_geometry/arraymesh.html
# - https://docs.godotengine.org/en/stable/classes/class_workerthreadpool.html
# - https://docs.godotengine.org/en/stable/tutorials/performance/thread_safe_apis.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — off-thread meshing + call_deferred set_mesh
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-gdscript-mastery/SKILL.md — WorkerThreadPool task discipline
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-sandbox/SKILL.md
# =============================================================================
