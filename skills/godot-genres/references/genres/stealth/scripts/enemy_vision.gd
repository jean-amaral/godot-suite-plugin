class_name EnemyVision
extends Node2D

@export var forward_vision_range := 20.0    # Main vision cone
@export var peripheral_range := 10.0        # Side vision
@export var forward_fov := 60.0             # Degrees
@export var peripheral_fov := 120.0          # Degrees
@export var detection_speed := 1.0          # How fast detection builds

var detection_level := 0.0  # 0-100
var target: Node2D = null

func _physics_process(delta: float) -> void:
    var player := get_player_if_visible()
    if player:
        # Detection rate varies by:
        # - Distance (closer = faster)
        # - Lighting on player
        # - Player movement (moving = more visible)
        # - In peripheral vs direct vision
        var rate := calculate_detection_rate(player)
        detection_level = min(100, detection_level + rate * delta)
    else:
        detection_level = max(0, detection_level - detection_speed * 0.5 * delta)

func get_player_if_visible() -> Node2D:
    var player := get_tree().get_first_node_in_group("player") as Node2D
    if not player:
        return null

    var to_player: Vector2 = player.global_position - global_position
    var distance: float = to_player.length()
    var forward: Vector2 = Vector2.RIGHT.rotated(global_rotation)
    var angle: float = absf(rad_to_deg(forward.angle_to(to_player.normalized())))

    # Check forward cone
    if angle < forward_fov / 2.0 and distance < forward_vision_range:
        if has_line_of_sight(player):
            return player

    # Check peripheral (less effective)
    elif angle < peripheral_fov / 2.0 and distance < peripheral_range:
        if has_line_of_sight(player):
            return player

    return null

func has_line_of_sight(player: Node2D) -> bool:
    var space := get_world_2d().direct_space_state
    var query := PhysicsRayQueryParameters2D.create(global_position, player.global_position)
    var result := space.intersect_ray(query)
    return not result.is_empty() and result.collider == player

func calculate_detection_rate(player: Node2D) -> float:
    var distance: float = global_position.distance_to(player.global_position)
    var distance_factor: float = 1.0 - (distance / forward_vision_range)

    var light_factor: float = float(player.call("get_light_level")) if player.has_method("get_light_level") else 1.0
    var vel: Vector2 = player.get("velocity") if "velocity" in player else Vector2.ZERO
    var movement_factor: float = 1.0 if vel.length() > 0.5 else 0.3

    return detection_speed * distance_factor * light_factor * movement_factor * 50.0
