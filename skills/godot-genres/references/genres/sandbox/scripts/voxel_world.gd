# skills/genre-sandbox/scripts/voxel_world.gd
extends Node2D

## Voxel World Manager (Expert Pattern)
## Handles chunk management for voxel worlds. 
## Barebones structure for Dictionary-based sparse storage.

class_name VoxelWorld

@export var chunk_size: int = 16
@export var render_distance: int = 4
@export var player: Node2D

var chunks: Dictionary[Vector2i, Node2D] = {}

func _process(_delta: float) -> void:
    if not player:
        return

    var player_chunk := _world_to_chunk(player.global_position)
    _update_chunks(player_chunk)

func _update_chunks(center: Vector2i) -> void:
    # 1. Identify needs
    var needed: Array[Vector2i] = []
    for x in range(-render_distance, render_distance + 1):
        for y in range(-render_distance, render_distance + 1):
            needed.append(center + Vector2i(x, y))

    # 2. Unload
    var to_remove: Array[Vector2i] = []
    for key in chunks:
        if not key in needed:
            to_remove.append(key)

    for key in to_remove:
        chunks[key].queue_free()
        chunks.erase(key)

    # 3. Load (Simplistic main thread for example; offload generation to WorkerThreadPool)
    for key in needed:
        if not chunks.has(key):
            _create_chunk(key)

func _create_chunk(coord: Vector2i) -> void:
    var chunk := Node2D.new()
    chunk.name = "Chunk_%d_%d" % [coord.x, coord.y]
    chunk.position = Vector2(coord * chunk_size)
    chunks[coord] = chunk
    add_child(chunk)

func _world_to_chunk(pos: Vector2) -> Vector2i:
    return Vector2i(floori(pos.x / chunk_size), floori(pos.y / chunk_size))

## EXPERT USAGE:
## extend this script to integrate actual mesh generation.

# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/io/background_loading.html
# - https://docs.godotengine.org/en/stable/tutorials/physics/large_world_coordinates.html
# - https://docs.godotengine.org/en/stable/classes/class_resourceloader.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-scene-management/SKILL.md — chunk node load/unload lifecycle
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-open-world/SKILL.md — streaming radii and origin shift pairing
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-sandbox/SKILL.md
# =============================================================================
