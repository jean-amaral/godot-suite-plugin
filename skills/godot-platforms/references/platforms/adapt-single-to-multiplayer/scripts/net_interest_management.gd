extends Area2D
class_name NetInterestManagement2D

## 2D Area-based relevance management for multiplayer replication

var active_peers: Array[int] = []

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _on_area_entered(area: Area2D) -> void:
	var peer_id: int = area.get_multiplayer_authority()
	if not active_peers.has(peer_id):
		active_peers.append(peer_id)

func _on_area_exited(area: Area2D) -> void:
	var peer_id: int = area.get_multiplayer_authority()
	active_peers.erase(peer_id)
