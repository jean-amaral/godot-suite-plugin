class_name AudioFootstepSurfaceSelector
extends RayCast2D

## Expert multi-surface footstep selector for 2D.
## Detects floor type via Physics and picks the correct sound bank.

var surface_sounds: Dictionary[StringName, AudioStream] = {}

func get_step_stream() -> AudioStream:
	if not is_colliding():
		return null
	var collider: Object = get_collider()
	if not collider:
		return null
	
	if collider.has_meta(&"surface_type"):
		var s_type: StringName = collider.get_meta(&"surface_type")
		if surface_sounds.has(s_type):
			return surface_sounds[s_type]
	
	return null
