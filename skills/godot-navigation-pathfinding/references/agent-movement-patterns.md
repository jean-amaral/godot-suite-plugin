# Agent movement patterns (2D)

> Editor intro / first `NavigationRegion2D` bake → Official Docs. This file keeps 2D chase/patrol/signal recipes referenced by `SKILL.md`.

## Advanced 2D Patterns

### Chase Player (Threshold Retargeting)

```gdscript
extends CharacterBody2D

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@export var speed: float = 150.0
@export var chase_range: float = 300.0
@export var retarget_threshold: float = 24.0

var player: Node2D
var _last_target_pos: Vector2 = Vector2.INF

func _physics_process(_delta: float) -> void:
	if not player:
		return
	
	var distance: float = global_position.distance_to(player.global_position)
	
	if distance <= chase_range:
		if player.global_position.distance_to(_last_target_pos) >= retarget_threshold:
			nav_agent.target_position = player.global_position
			_last_target_pos = player.global_position
		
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

## Avoidance & Signals

```gdscript
extends CharacterBody2D

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@export var speed: float = 140.0

func _ready() -> void:
	nav_agent.velocity_computed.connect(_on_velocity_computed)
	nav_agent.navigation_finished.connect(_on_navigation_finished)

func _physics_process(_delta: float) -> void:
	if nav_agent.is_navigation_finished():
		return
	var next_pos: Vector2 = nav_agent.get_next_path_position()
	var desired_velocity: Vector2 = global_position.direction_to(next_pos) * speed
	if nav_agent.avoidance_enabled:
		nav_agent.velocity = desired_velocity
	else:
		_on_velocity_computed(desired_velocity)

func _on_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
	move_and_slide()

func _on_navigation_finished() -> void:
	velocity = Vector2.ZERO
```
