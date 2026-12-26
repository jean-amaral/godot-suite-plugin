# physics_server_direct.gd
# Bypassing SceneTree overhead for high-density 2D simulations
extends Node2D

# EXPERT NOTE: For MMO-scale logic or massive swarm physics, Nodes are too expensive. 
# Create bodies directly on PhysicsServer2D and manage RIDs.

var server_bodies: Array[RID] = []

func spawn_server_body(xform: Transform2D) -> RID:
	var body_rid: RID = PhysicsServer2D.body_create()
	PhysicsServer2D.body_set_mode(body_rid, PhysicsServer2D.BODY_MODE_KINEMATIC)
	# Link to the 2D world's physics space
	PhysicsServer2D.body_set_space(body_rid, get_world_2d().space)
	PhysicsServer2D.body_set_state(body_rid, PhysicsServer2D.BODY_STATE_TRANSFORM, xform)
	
	server_bodies.append(body_rid)
	return body_rid

func _exit_tree() -> void:
	for rid in server_bodies:
		PhysicsServer2D.free_rid(rid)
