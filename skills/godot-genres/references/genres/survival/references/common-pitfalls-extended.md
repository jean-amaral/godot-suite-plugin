# Common Pitfalls

1.  **Tedium**: Harvesting takes too long. **Fix**: Scale resource gathering with tool tier (Stone Axe = 1 wood, Steel Axe = 5 wood).
2.  **Inventory Clutter**: Too many unique items that don't stack. **Fix**: Be generous with stack sizes and storage options.
3.  **No Goals**: Player survives but gets bored. **Fix**: Add a tech tree or a "boss" to work towards.


---

## 🚀 Elite Technical Implementations (Batch 09)

### 1. TileMapLayer-Snap Pattern (Base-Building)
For performant 2D base-building, use `TileMapLayer` rather than spawning thousands of individual `Sprite2D`/`StaticBody2D` nodes.

```gdscript
class_name BaseBuilder extends Node2D

@export var tile_map_layer: TileMapLayer
@export var wooden_wall_source_id: int = 0
@export var wooden_wall_atlas_coords: Vector2i = Vector2i(1, 0)

## Snaps a global 2D coordinate to the grid and places a structure.
func build_structure(hit_position: Vector2) -> void:
    # 1. Convert global space to TileMapLayer cell coordinate.
    var local_pos: Vector2 = tile_map_layer.to_local(hit_position)
    var grid_pos: Vector2i = tile_map_layer.local_to_map(local_pos)
    
    # 2. Verify the target cell is empty.
    if tile_map_layer.get_cell_source_id(grid_pos) == -1:
        # 3. Place the structure tile at the snapped coordinates.
        tile_map_layer.set_cell(grid_pos, wooden_wall_source_id, wooden_wall_atlas_coords)
        print("Structure successfully snapped and built!")
    else:
        push_warning("Cannot build here: Cell is already occupied.")
```

### 2. AStar-Path-Avoidance (Dynamic AI Routing)
When players build structures, AI must immediately find new paths. `AStarGrid2D` provides an efficient way to update the pathfinding graph in real-time by flagging specific cells as solid.

```gdscript
class_name AIPathingSystem extends Node

var _astar_grid: AStarGrid2D

func _ready() -> void:
    _astar_grid = AStarGrid2D.new()
    _astar_grid.region = Rect2i(-100, -100, 200, 200)
    _astar_grid.cell_size = Vector2(1, 1)
    _astar_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    _astar_grid.update()

## Called whenever a structure is placed in the world.
func on_structure_built(grid_coords: Vector2i) -> void:
    if _astar_grid.is_in_bounds(grid_coords.x, grid_coords.y):
        # Mark the point as solid, instantly routing AI around the new structure.
        _astar_grid.set_point_solid(grid_coords, true)

## Queries the shortest path for an AI agent.
func get_ai_path(start: Vector2i, target: Vector2i) -> Array[Vector2i]:
    return _astar_grid.get_id_path(start, target)
```

### 3. FastNoiseLite Biome-Generation Pattern
Procedural world generation requires organic transitions between ecosystems. Use `FastNoiseLite` to generate a noise map and map its gradients (-1.0 to 1.0) to specific biomes.

```gdscript
class_name BiomeGenerator extends Node

var _biome_noise: FastNoiseLite

func _ready() -> void:
    _biome_noise = FastNoiseLite.new()
    _biome_noise.seed = randi() 
    _biome_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
    _biome_noise.fractal_octaves = 5
    _biome_noise.frequency = 0.05

## Samples the noise at a specific coordinate to determine the biome type.
func get_biome_at_coordinate(x: float, y: float) -> String:
    var noise_val: float = _biome_noise.get_noise_2d(x, y)
    
    if noise_val < -0.25:
        return "Deep_Ocean"
    elif noise_val < 0.0:
        return "Shallow_Water"
    elif noise_val < 0.4:
        return "Forest"
    else:
        return "Mountain"
```


- Master Skill: [godot-master](../../../../../godot-master/SKILL.md)
