# dynamic_shader_animation.gd
# Animating Shader Uniforms via AnimationPlayer for 2D VFX sync
extends Sprite2D

@onready var anim_player: AnimationPlayer = $AnimationPlayer

func setup_dissolve_track(anim: Animation) -> void:
	# Shader uniforms are accessed via material property path
	var track_idx: int = anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track_idx, NodePath(":material:shader_parameter/dissolve_value"))
	anim.track_insert_key(track_idx, 0.0, 0.0)
	anim.track_insert_key(track_idx, 1.0, 1.0)
