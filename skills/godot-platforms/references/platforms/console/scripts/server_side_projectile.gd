class_name ServerSideProjectile2D
extends RefCounted

## Expert headless / server-side 2D projectile with direct PhysicsServer2D

var _body_rid: RID

func _init(world_2d_rid: RID, shape_rid: RID) -> void:
	_body_rid = PhysicsServer2D.body_create()
	PhysicsServer2D.body_set_space(_body_rid, world_2d_rid)
	PhysicsServer2D.body_add_shape(_body_rid, shape_rid)
	PhysicsServer2D.body_set_mode(_body_rid, PhysicsServer2D.BODY_MODE_KINEMATIC)

func update_transform(new_transform: Transform2D) -> void:
	PhysicsServer2D.body_set_state(_body_rid, PhysicsServer2D.BODY_STATE_TRANSFORM, new_transform)

func free() -> void:
	if _body_rid.is_valid():
		PhysicsServer2D.free_rid(_body_rid)
