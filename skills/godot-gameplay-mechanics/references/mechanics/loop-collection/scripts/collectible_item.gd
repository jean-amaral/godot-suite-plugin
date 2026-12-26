class_name CollectibleItem
extends Area2D

## Pickup actor: unique item_id within a collection_id hunt.
## One-shot Area2D overlap — monitoring disabled after first collect.

# Hunt category (e.g. "red_eggs_2024")
@export var collection_id: String = "easter_egg"

# Stable per-instance ID (e.g. "red_egg_07") — required for saves and compass
@export var item_id: String = ""

@export var consume_on_collect: bool = true
@export var vfx_on_collect: PackedScene

signal item_collected(collection_id: String, item_id: String)

var _already_collected: bool = false


func _ready() -> void:
	add_to_group(&"collectible")

	if item_id.is_empty():
		push_warning("CollectibleItem: item_id must be set on '%s'" % name)

	body_entered.connect(_on_body_entered)
	_sync_with_manager()


func _sync_with_manager() -> void:
	var manager := _get_manager()
	if manager and not item_id.is_empty() and manager.is_item_collected(collection_id, item_id):
		_disable_pickup()


func _on_body_entered(body: Node2D) -> void:
	if _already_collected:
		return
	if body.is_in_group(&"player"):
		collect()


func collect() -> void:
	if _already_collected:
		return

	_already_collected = true
	monitoring = false
	monitorable = false

	if vfx_on_collect:
		var vfx: Node2D = vfx_on_collect.instantiate() as Node2D
		if vfx:
			get_parent().add_child(vfx)
			vfx.global_position = global_position

	item_collected.emit(collection_id, item_id)

	var manager := _get_manager()
	if manager:
		manager.register_item(collection_id, item_id)

	if consume_on_collect:
		queue_free()


func _disable_pickup() -> void:
	_already_collected = true
	monitoring = false
	monitorable = false
	hide()


func _get_manager() -> CollectionManager:
	return get_tree().get_first_node_in_group(&"collection_manager") as CollectionManager
