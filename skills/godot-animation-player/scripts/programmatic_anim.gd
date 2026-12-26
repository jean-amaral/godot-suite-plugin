# skills/animation-player/code/programmatic_anim.gd
extends Node

## Programmatic Track Generation Expert Pattern
## Technical blueprints for building 2D Animation resources via code.

func create_procedural_transition(node: Node2D, target_pos: Vector2) -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 1.0
	
	var track_idx: int = anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track_idx, NodePath(str(node.name) + ":position"))
	anim.track_insert_key(track_idx, 0.0, node.position)
	anim.track_insert_key(track_idx, 1.0, target_pos)
	anim.track_set_interpolation_type(track_idx, Animation.INTERPOLATION_CUBIC)
	
	return anim
