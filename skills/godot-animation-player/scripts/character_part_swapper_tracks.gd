# character_part_swapper_tracks.gd
# Swapping 2D sprite textures / visibility via AnimationPlayer tracks for customization
extends Node2D

# This pattern uses Value tracks with NodePath properties 
# to enable/disable specific 2D character accessories during animations.

func setup_sheathe_track(anim: Animation) -> void:
	var track_idx: int = anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track_idx, NodePath("WeaponSprite:visible"))
	anim.track_insert_key(track_idx, 0.0, true)
	anim.track_insert_key(track_idx, 0.5, false)
