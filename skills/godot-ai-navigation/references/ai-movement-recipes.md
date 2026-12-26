# 2D AI Movement Recipes

## Advanced 2D Patterns

### Chase Player (Threshold Retargeting)

```gdscript
extends CharacterBody2D

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@export var speed: float = 150.0
@export var chase_range: float = 300.0
@export var retarget_threshold: float = 24.0

var player: Node2D
var _last_target: Vector2 = Vector2.INF

func _physics_process(_delta: float) -> void:
	if not player:
		return
	
	var distance: float = global_position.distance_to(player.global_position)
	
	if distance <= chase_range:
		if player.global_position.distance_to(_last_target) >= retarget_threshold:
			nav_agent.target_position = player.global_position
			_last_target = player.global_position
		
		if not nav_agent.is_navigation_finished():
			var next_pos: Vector2 = nav_agent.get_next_path_position()
			var direction: Vector2 = global_position.direction_to(next_pos)
			velocity = direction * speed
			move_and_slide()
```

### Patrol Points

```gdscript
extends CharacterBody2D

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@export var patrol_points: Array[Vector2] = []
@export var speed: float = 100.0

var current_point_index: int = 0

func _ready() -> void:
	actor_setup.call_deferred()

func actor_setup() -> void:
	await get_tree().physics_frame
	if not patrol_points.is_empty():
		nav_agent.target_position = patrol_points[0]

func _physics_process(_delta: float) -> void:
	if patrol_points.is_empty():
		return
	if nav_agent.is_navigation_finished():
		_go_to_next_patrol_point()
		return
	
	var next_pos: Vector2 = nav_agent.get_next_path_position()
	var direction: Vector2 = global_position.direction_to(next_pos)
	velocity = direction * speed
	move_and_slide()

func _go_to_next_patrol_point() -> void:
	current_point_index = (current_point_index + 1) % patrol_points.size()
	nav_agent.target_position = patrol_points[current_point_index]
```
