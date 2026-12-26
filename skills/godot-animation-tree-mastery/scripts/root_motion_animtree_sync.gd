# root_motion_animtree_sync.gd
# CharacterBody2D synchronization with AnimationTree 2D Root Motion
extends CharacterBody2D

@onready var anim_tree: AnimationTree = $AnimationTree

func _physics_process(delta: float) -> void:
	var rm: Vector3 = anim_tree.get_root_motion_position()
	var root_pos: Vector2 = Vector2(rm.x, rm.y)
	
	if delta > 0.0:
		velocity = root_pos / delta
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
