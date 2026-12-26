# skills/genre-sandbox/code/voxel_chunk_manager.gd
extends Node2D

## 2D Tile Chunk Manager Expert Pattern
## Manages chunked 2D grid rendering using MultiMeshInstance2D for optimization.

@export var chunk_size: Vector2i = Vector2i(16, 16)
@export var cell_size: float = 32.0
@export var tile_mesh: Mesh

var _chunks: Dictionary[Vector2i, MultiMeshInstance2D] = {}

func set_cell_block(world_cell: Vector2i, block_type: int) -> void:
    var chunk_coord := Vector2i(
        floori(float(world_cell.x) / chunk_size.x),
        floori(float(world_cell.y) / chunk_size.y)
    )
    var local_pos := world_cell - (chunk_coord * chunk_size)
    _update_chunk(chunk_coord, local_pos, block_type)

func _update_chunk(coord: Vector2i, local_pos: Vector2i, block_type: int) -> void:
    if not _chunks.has(coord):
        _create_chunk(coord)

    var mm: MultiMeshInstance2D = _chunks[coord]
    var index: int = _get_index(local_pos)

    if block_type > 0:
        var xform := Transform2D(0.0, Vector2(local_pos) * cell_size)
        mm.multimesh.set_instance_transform_2d(index, xform)
    else:
        mm.multimesh.set_instance_transform_2d(index, Transform2D().scaled(Vector2.ZERO))

func _create_chunk(coord: Vector2i) -> void:
    var mm := MultiMeshInstance2D.new()
    mm.multimesh = MultiMesh.new()
    mm.multimesh.transform_format = MultiMesh.TRANSFORM_2D
    mm.multimesh.use_custom_data = true
    mm.multimesh.instance_count = chunk_size.x * chunk_size.y
    mm.multimesh.mesh = tile_mesh

    add_child(mm)
    mm.global_position = Vector2(coord * chunk_size) * cell_size
    _chunks[coord] = mm

func _get_index(pos: Vector2i) -> int:
    return pos.x + (pos.y * chunk_size.x)

## EXPERT NOTE:
## For performance, NEVER update MultiMesh instance transforms every frame.
## Only update when the voxel data changes.
## For 'genre-sandbox' games like Minecraft, use a custom MESH GENERATOR 
## (SurfaceTool) to create an optimized "Greedy Meshed" chunk instead of 
## individual meshes to reduce draw calls from thousands to one.

# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html
# - https://docs.godotengine.org/en/stable/classes/class_multimeshinstance3d.html
# - https://docs.godotengine.org/en/stable/classes/class_multimesh.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — MultiMesh buffer update discipline
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-3d-world-building/SKILL.md — TileMapLayer alternative for varied block meshes
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-sandbox/SKILL.md
# =============================================================================
