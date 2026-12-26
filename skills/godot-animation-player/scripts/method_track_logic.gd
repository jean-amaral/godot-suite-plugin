# method_track_logic.gd
# Using Method Tracks for high-precision 2D game logic triggers
extends Node2D

# EXPERT NOTE: In Godot 4.7, use Animation.UPDATE_DISCRETE for method tracks 
# to ensure precise frame-accurate execution.

func setup_hitbox_track(anim: Animation) -> void:
	var track_idx: int = anim.add_track(Animation.TYPE_METHOD)
	anim.track_set_path(track_idx, NodePath("HitboxArea2D"))
	anim.value_track_set_update_mode(track_idx, Animation.UPDATE_DISCRETE)
	
	anim.track_insert_key(track_idx, 0.25, {
		"method": &"enable_hitbox",
		"args": []
	})
	anim.track_insert_key(track_idx, 0.45, {
		"method": &"disable_hitbox",
		"args": []
	})
