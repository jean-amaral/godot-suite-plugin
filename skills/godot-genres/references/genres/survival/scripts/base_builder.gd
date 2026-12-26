class_name BaseBuilder extends Node2D

@export var tile_map: TileMapLayer
@export var wooden_wall_source_id: int = 1
@export var wooden_wall_atlas_coords: Vector2i = Vector2i.ZERO

## Snaps a global 2D coordinate to the TileMapLayer grid and places a structure.
func build_structure(hit_position: Vector2) -> void:
    if not tile_map:
        return
    # 1. Convert global 2D position to TileMapLayer cell coordinates.
    var grid_pos: Vector2i = tile_map.local_to_map(tile_map.to_local(hit_position))

    # 2. Verify the target cell is empty (-1 = no tile).
    if tile_map.get_cell_source_id(grid_pos) == -1:
        # 3. Place the structure tile at the snapped coordinates.
        tile_map.set_cell(grid_pos, wooden_wall_source_id, wooden_wall_atlas_coords)
        print("Structure successfully snapped and built!")
    else:
        push_warning("Cannot build here: Cell is already occupied.")
