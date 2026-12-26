class_name SportsCharacter extends CharacterBody2D

@onready var anim_tree: AnimationTree = $AnimationTree

func _physics_process(delta: float) -> void:
    if delta <= 0.0:
        return
    # Extract 2D root motion from AnimationTree Vector3 and rotate into facing space
    var rm: Vector3 = anim_tree.get_root_motion_position()
    var motion_2d := Vector2(rm.x, rm.y).rotated(global_rotation)
    velocity = motion_2d / delta
    move_and_slide()
