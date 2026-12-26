# root_motion_physics_sync.gd
# Expert 2D Root Motion extraction for CharacterBody2D
extends CharacterBody2D

@onready var anim_player: AnimationPlayer = $AnimationPlayer

func _physics_process(delta: float) -> void:
	# Extract 2D displacement from AnimationPlayer 3D root-motion Vector3
	var rm: Vector3 = anim_player.get_root_motion_position()
	var motion_pos: Vector2 = Vector2(rm.x, rm.y)
	
	if delta > 0.0:
		velocity = motion_pos / delta
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
