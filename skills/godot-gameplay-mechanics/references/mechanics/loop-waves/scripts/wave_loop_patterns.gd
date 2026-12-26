# wave_loop_patterns.gd
extends Node2D

# 1. Background Scene Preloading
# EXPERT NOTE: Prevents frame-stutters when a massive wave or big boss is about to spawn.
func prepare_boss_wave(scene_path: String) -> void:
	ResourceLoader.load_threaded_request(scene_path)

# 2. Deferred Spawning for Physics Safety
# EXPERT NOTE: Ensures 2D physics engines aren't interrupted by mid-frame instantiations.
func spawn_enemy_deferred(scene: PackedScene, spawn_pos: Vector2) -> void:
	var enemy := scene.instantiate() as Node2D
	if enemy:
		enemy.position = spawn_pos
		call_deferred(&"add_child", enemy)

# 3. Mass Broadcasting to Enemy Groups
# EXPERT NOTE: Instantly commands all mobs on the map to switch behavior states using StringName.
func enrage_active_enemies() -> void:
	get_tree().call_group(&"enemies", &"enter_enrage_mode")

# 4. Asynchronous 2D Navigation Pathfinding
# EXPERT NOTE: Offloads 2D pathfinding calculations to background threads to handle hundreds of agents.
func request_enemy_path(start: Vector2, end: Vector2, callback: Callable) -> void:
	var params := NavigationPathQueryParameters2D.new()
	params.map = get_world_2d().navigation_map
	params.start_position = start
	params.target_position = end
	var result := NavigationPathQueryResult2D.new()
	NavigationServer2D.query_path(params, result, callback.bind(result))

# 5. Bypassing Nodes for Swarms (Server-Side 2D)
# EXPERT NOTE: Spawns physical bodies directly in PhysicsServer2D for extreme scale (10,000+ units).
func create_server_only_mob(xform: Transform2D) -> RID:
	var body_rid: RID = PhysicsServer2D.body_create()
	PhysicsServer2D.body_set_mode(body_rid, PhysicsServer2D.BODY_MODE_KINEMATIC)
	PhysicsServer2D.body_set_space(body_rid, get_world_2d().space)
	PhysicsServer2D.body_set_state(body_rid, PhysicsServer2D.BODY_STATE_TRANSFORM, xform)
	return body_rid

# 6. Deep Duplication of Resource Stats
# EXPERT NOTE: Ensures every spawned mob gets a unique copy of the base stats to prevent shared health pools.
@export var base_enemy_stats: Resource
func setup_individual_stats(enemy_node: Node) -> void:
	if enemy_node.has_method(&"set_stats") and base_enemy_stats:
		enemy_node.call(&"set_stats", base_enemy_stats.duplicate(true))

# 7. Optimized Enemy Counting
# EXPERT NOTE: Quickly queries the engine's group count without iterating.
func get_active_enemy_count() -> int:
	return get_tree().get_node_count_in_group(&"enemies")

# 8. Fast MultiMeshInstance2D Transforms
# EXPERT NOTE: Manipulates thousands of 2D instance transforms in a single call for minion swarms.
func batch_update_swarm_visuals(multi_mesh: MultiMesh, index: int, xform: Transform2D) -> void:
	multi_mesh.set_instance_transform_2d(index, xform)

# 9. Proper 2D Avoidance Masking
# EXPERT NOTE: Stops swarming enemies from walking inside each other using NavigationServer2D.
func setup_mob_avoidance(agent_rid: RID, layer: int) -> void:
	NavigationServer2D.agent_set_avoidance_enabled(agent_rid, true)
	NavigationServer2D.agent_set_avoidance_mask(agent_rid, layer)

# 10. Despawning with Screen Notifications
# EXPERT NOTE: Frees engine memory automatically when a wave pushes an enemy out of bounds.
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
