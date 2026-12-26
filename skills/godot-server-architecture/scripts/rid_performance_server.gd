# skills/server-architecture/code/rid_performance_server.gd
extends Node2D

## Server Architecture Expert Pattern
## Implements High-Performance 2D RID Management (Scene Tree Bypass).

var _canvas_item_rids: Array[RID] = []
var _texture_rid: RID

func _enter_tree() -> void:
	# 1. Resource ID (RID) Mastery in 2D
	# Expert logic: Manually manage 2D drawing without Sprite2D / Node2D nodes.
	_texture_rid = RenderingServer.texture_2d_placeholder_create()

func spawn_2d_instances(count: int, area_size: float) -> void:
	# 2. Direct RenderingServer 2D Calls
	# Bypasses the overhead of 10,000 Node2D objects.
	var canvas_rid: RID = get_canvas()
	for i in range(count):
		var item: RID = RenderingServer.canvas_item_create()
		RenderingServer.canvas_item_set_parent(item, canvas_rid)
		
		var pos: Vector2 = Vector2(
			randf_range(-area_size, area_size),
			randf_range(-area_size, area_size)
		)
		var xform: Transform2D = Transform2D.IDENTITY.translated(pos)
		RenderingServer.canvas_item_set_transform(item, xform)
		RenderingServer.canvas_item_add_rect(item, Rect2(-8, -8, 16, 16), Color.WHITE)
		_canvas_item_rids.append(item)

func query_physics_direct(origin: Vector2, target: Vector2) -> Dictionary:
	# 3. Direct PhysicsServer2D Queries
	var space_state: PhysicsDirectSpaceState2D = PhysicsServer2D.space_get_direct_state(get_world_2d().space)
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(origin, target)
	return space_state.intersect_ray(query)

func _exit_tree() -> void:
	for rid in _canvas_item_rids:
		RenderingServer.free_rid(rid)
	if _texture_rid.is_valid():
		RenderingServer.free_rid(_texture_rid)
