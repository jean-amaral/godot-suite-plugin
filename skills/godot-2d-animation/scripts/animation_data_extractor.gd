extends Node2D
class_name AnimationDataExtractor

# 1. Define the metadata property (Value Track target)
@export var projectile_scene: PackedScene
@export var current_spawn_offset: Vector2 = Vector2.ZERO:
	set(value):
		current_spawn_offset = value
		_update_spawn_point()

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var spawn_marker: Marker2D = $SpawnMarker

func _ready() -> void:
	# Playing via AnimationPlayer updates 'current_spawn_offset' on keyed frames
	anim_player.play(&"attack_shoot")

func _update_spawn_point() -> void:
	if is_instance_valid(spawn_marker):
		spawn_marker.position = current_spawn_offset

# 2. Call Method Track Implementation
# Use this to pass complex arguments directly to a function on a specific frame
func spawn_projectile(damage: int, specific_offset: Vector2) -> void:
	if not projectile_scene:
		return
	var projectile: Node2D = projectile_scene.instantiate() as Node2D
	if projectile:
		projectile.set("damage", damage)
		projectile.global_position = global_position + specific_offset
		get_parent().add_child(projectile)
