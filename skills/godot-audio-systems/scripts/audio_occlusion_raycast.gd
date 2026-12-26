class_name AudioOcclusionRaycast
extends Node2D

## Expert Audio Occlusion logic for 2D.
## Dynamically applies attenuation_filter_cutoff_hz when line-of-sight is blocked.

@export var audio_player: AudioStreamPlayer2D
@export var collision_mask: int = 1

const FREQ_CLEAR: float = 20500.0
const FREQ_OCCLUDED: float = 1200.0

func update_occlusion(listener_pos: Vector2) -> void:
	if not audio_player:
		return
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(global_position, listener_pos, collision_mask)
	var result: Dictionary = space_state.intersect_ray(query)
	
	if result.is_empty():
		audio_player.attenuation_filter_cutoff_hz = FREQ_CLEAR
	else:
		audio_player.attenuation_filter_cutoff_hz = FREQ_OCCLUDED
