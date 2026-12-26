# bezier_curve_extraction.gd
# Extracting Bezier track data for custom 2D physics/logic
extends Node

func get_bezier_at_runtime(anim: Animation, track_path: String, time: float) -> float:
	var track_idx: int = anim.find_track(NodePath(track_path), Animation.TYPE_BEZIER)
	if track_idx == -1:
		return 0.0
	
	# bezier_track_interpolate returns exact value of Bezier curve at timestamp
	return anim.bezier_track_interpolate(track_idx, time)

func trigger_2d_particle_burst(particles: GPUParticles2D, anim: Animation, time: float) -> void:
	var intensity: float = get_bezier_at_runtime(anim, "VFX:intensity", time)
	if intensity > 0.8:
		particles.restart()
