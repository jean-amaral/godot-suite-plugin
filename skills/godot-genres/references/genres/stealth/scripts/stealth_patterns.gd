# stealth_patterns.gd
extends Node2D

# 1. Physics Server Raycasting (Nodeless LOS)
# EXPERT NOTE: Direct raycasting via the space state is drastically faster for many AI agents.
func has_line_of_sight(from: Vector2, to: Vector2, exclude: Array[RID]) -> bool:
    var space := get_world_2d().direct_space_state
    var query := PhysicsRayQueryParameters2D.create(from, to)
    query.exclude = exclude
    return space.intersect_ray(query).is_empty()

# 2. Vision Cone DOT Product
# EXPERT NOTE: Efficiently check if a player is within an AI's forward-facing view cone.
func target_in_cone(forward: Vector2, to_target: Vector2, threshold_dot: float) -> bool:
    return forward.dot(to_target.normalized()) > threshold_dot

# 3. CanvasItem Audio Routing for AI Hearing
# EXPERT NOTE: Use specific buses for "noise" sounds so AI can listen to and prioritize them.
func play_stealth_noise(player: AudioStreamPlayer2D, is_loud: bool) -> void:
    player.bus = &"AI_Audible" if is_loud else &"Default"
    player.play()

# 4. Group Alert State Broadcasting
# EXPERT NOTE: Notify all guards in range without needing direct references to each.
func broadcast_alert() -> void:
    get_tree().call_group(&"guards", &"enter_alert_mode")

# 5. Asynchronous Navigation Queries
# EXPERT NOTE: Query complex investigation paths without stalling the main thread.
func request_investigation(nav: NavigationAgent2D, target: Vector2) -> void:
    var params := NavigationPathQueryParameters2D.new()
    params.map = nav.get_navigation_map()
    params.start_position = nav.global_position
    params.target_position = target
    # NavigationServer2D.query_path(...) can be used for advanced multi-pathing

# 6. Suspending Off-Screen AI Processors
# EXPERT NOTE: Use visibility notifiers to stop heavy stealth logic when the guard is off-screen.
func _on_visibility_notifier_screen_exited() -> void:
    set_physics_process(false)

# 7. Light/Shadow Masking Check
# EXPERT NOTE: Logic for detecting if a 2D player shares a specific light mask bit.
func is_player_in_shadow(player: CanvasItem, shadow_mask: int) -> bool:
    return bool(player.light_mask & shadow_mask)

# 8. Optimized AI State Matching (StringName)
# EXPERT NOTE: Use StringName for 2x faster hash comparisons in high-frequency AI state machines.
func process_stealth_state(state: StringName) -> void:
    match state:
        &"patrol": pass
        &"alert": pass
        &"combat": pass

# 9. ShapeCast2D for Noise Radius (Hearing)
# EXPERT NOTE: Get all entities within a physical "hearing" sphere instantly.
func get_entities_in_radius(pos: Transform2D, shape_rid: RID) -> Array:
    var space := get_world_2d().direct_space_state
    var query := PhysicsShapeQueryParameters2D.new()
    query.transform = pos
    query.shape_rid = shape_rid
    return space.intersect_shape(query)

# 10. Dynamic Avoidance Masking
# EXPERT NOTE: Enable RVO avoidance only for guards to prevent them from bumping into each other.
func setup_ai_avoidance(agent_rid: RID) -> void:
    NavigationServer2D.agent_set_avoidance_enabled(agent_rid, true)
    NavigationServer2D.agent_set_avoidance_mask(agent_rid, 1)

# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate3d.html
# - https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html
# - https://docs.godotengine.org/en/stable/classes/class_navigationserver3d.html
# - https://docs.godotengine.org/en/stable/classes/class_visibleonscreennotifier3d.html
# - https://docs.godotengine.org/en/stable/tutorials/scripting/groups.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md — nodeless intersect_ray / intersect_shape recipes
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md — investigation paths and avoidance masks
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-audio-systems/SKILL.md — AI_Audible bus routing for hearing
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-stealth/SKILL.md
# =============================================================================
