# harvest_respawn_manager.gd
# [GDSKILLS] godot-game-loop-harvest
# EXPORT_REFERENCE: harvest_respawn_manager.gd

extends Node
## Global Registry for managing depleted 2D resource nodes.
## This is an "Open World" persistence pattern for harvesting.

signal node_respawned(node: CollisionObject2D)

## Tracking of nodes currently depleted and their remaining respawn time.
var _depleted_nodes: Array[Dictionary] = []

func register_depletion(node: CollisionObject2D, respawn_time: float) -> void:
	var depletion_info: Dictionary = {
		"node": node,
		"respawn_at": Time.get_ticks_msec() + int(respawn_time * 1000.0)
	}
	_depleted_nodes.append(depletion_info)

	# Node-specific handling (hiding and disabling collision)
	node.collision_layer = 1 << 15 # Layer 16 (Inactive)
	node.hide()

func _process(_delta: float) -> void:
	var current_time: int = Time.get_ticks_msec()

	var i: int = _depleted_nodes.size() - 1
	while i >= 0:
		var node_info: Dictionary = _depleted_nodes[i]
		if current_time >= int(node_info["respawn_at"]):
			_respawn_node(node_info["node"] as CollisionObject2D)
			_depleted_nodes.remove_at(i)
		i -= 1

func _respawn_node(node: CollisionObject2D) -> void:
	if not is_instance_valid(node):
		return
	if node.has_method("respawn"):
		node.call("respawn")
	else:
		node.collision_layer = 1 << 0 # Layer 1 (World)
		node.show()
	node_respawned.emit(node)
