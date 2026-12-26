class_name CrowdAgent2D extends CharacterBody2D
## A completely node-less 2D avoidance agent using the NavigationServer2D API.

@export var max_speed: float = 150.0
var _server_agent_rid: RID

func _ready() -> void:
	# Create the agent on the server and assign it to the default 2D map.
	_server_agent_rid = NavigationServer2D.agent_create()
	NavigationServer2D.agent_set_map(_server_agent_rid, get_world_2d().get_navigation_map())
	
	# Enable avoidance and set physical dimensions.
	NavigationServer2D.agent_set_avoidance_enabled(_server_agent_rid, true)
	NavigationServer2D.agent_set_radius(_server_agent_rid, 16.0)
	NavigationServer2D.agent_set_max_speed(_server_agent_rid, max_speed)
	
	# Crowd Tuning: Configure neighbor detection.
	NavigationServer2D.agent_set_neighbor_distance(_server_agent_rid, 200.0)
	NavigationServer2D.agent_set_max_neighbors(_server_agent_rid, 20)
	
	# Time horizons: How far ahead to predict agent/obstacle collisions.
	NavigationServer2D.agent_set_time_horizon_agents(_server_agent_rid, 1.0)
	NavigationServer2D.agent_set_time_horizon_obstacles(_server_agent_rid, 0.5)
	
	# Bind callback to safely receive computed velocity.
	NavigationServer2D.agent_set_avoidance_callback(_server_agent_rid, _on_velocity_computed)

func _physics_process(_delta: float) -> void:
	# Sync current position and desired velocity with NavigationServer2D.
	NavigationServer2D.agent_set_position(_server_agent_rid, global_position)
	var preferred_velocity: Vector2 = Vector2.RIGHT * max_speed
	NavigationServer2D.agent_set_velocity(_server_agent_rid, preferred_velocity)

func _on_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
	move_and_slide()

func _exit_tree() -> void:
	if _server_agent_rid.is_valid():
		NavigationServer2D.free_rid(_server_agent_rid)
