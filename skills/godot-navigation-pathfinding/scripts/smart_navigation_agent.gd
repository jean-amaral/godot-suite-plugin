# skills/navigation-pathfinding/scripts/smart_navigation_agent.gd
extends NavigationAgent2D

## Smart Navigation Agent Expert Pattern (2D)
## Enhanced NavigationAgent2D with arrival slowdown and dynamic obstacle avoidance.

class_name SmartNavigationAgent

signal path_updated
signal target_unreachable
signal obstacle_detected(obstacle_position: Vector2)

@export var look_ahead_distance: float = 32.0
@export var obstacle_check_distance: float = 24.0
@export var dynamic_speed_adjustment: bool = true

var _parent_body: CharacterBody2D
var _last_velocity: Vector2 = Vector2.ZERO

func _ready() -> void:
	_parent_body = get_parent() as CharacterBody2D
	if not _parent_body:
		push_error("SmartNavigationAgent must be a child of CharacterBody2D")
	
	velocity_computed.connect(_on_velocity_computed)
	target_reached.connect(_on_target_reached)
	navigation_finished.connect(_on_navigation_finished)

func move_to(target_pos: Vector2) -> void:
	target_position = target_pos
	
	if is_target_reachable():
		path_updated.emit()
	else:
		target_unreachable.emit()

func update_movement(_delta: float) -> Vector2:
	if not _parent_body or is_navigation_finished():
		return Vector2.ZERO
	
	var next_pos: Vector2 = get_next_path_position()
	var direction: Vector2 = _parent_body.global_position.direction_to(next_pos)
	
	# Dynamic speed based on proximity to target
	var speed_multiplier: float = 1.0
	if dynamic_speed_adjustment:
		var dist_to_target: float = _parent_body.global_position.distance_to(target_position)
		if dist_to_target < path_desired_distance * 3.0:
			speed_multiplier = clampf(dist_to_target / (path_desired_distance * 3.0), 0.3, 1.0)
	
	var desired_velocity: Vector2 = direction * max_speed * speed_multiplier
	
	# Avoidance: in Godot 4.1+, assign the `velocity` property directly
	if avoidance_enabled:
		velocity = desired_velocity
		# Safe velocity is delivered in _on_velocity_computed callback
		return _last_velocity
	else:
		return desired_velocity

func check_for_obstacles() -> bool:
	if not _parent_body:
		return false
	
	var space: PhysicsDirectSpaceState2D = _parent_body.get_world_2d().direct_space_state
	var forward_dir: Vector2 = _parent_body.transform.x.normalized()
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
		_parent_body.global_position,
		_parent_body.global_position + forward_dir * obstacle_check_distance
	)
	query.exclude = [_parent_body.get_rid()]
	
	var result: Dictionary = space.intersect_ray(query)
	if not result.is_empty():
		obstacle_detected.emit(result["position"])
		return true
	
	return false

func _on_velocity_computed(safe_velocity: Vector2) -> void:
	if _parent_body:
		_last_velocity = safe_velocity

func _on_target_reached() -> void:
	_last_velocity = Vector2.ZERO

func _on_navigation_finished() -> void:
	_last_velocity = Vector2.ZERO

## EXPERT USAGE:
## extends CharacterBody2D
## 
## @onready var nav: SmartNavigationAgent = $SmartNavigationAgent
## 
## func _physics_process(delta: float) -> void:
##     if nav.is_navigation_finished():
##         return
##     
##     velocity = nav.update_movement(delta)
##     move_and_slide()
## 
## func go_to(pos: Vector2) -> void:
##     nav.move_to(pos)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationagents.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationobstacles.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-characterbody-2d/SKILL.md — parent CharacterBody2D applies safe velocity
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-state-machine-advanced/SKILL.md — unreachable/finished signals drive AI states
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md
# =============================================================================
