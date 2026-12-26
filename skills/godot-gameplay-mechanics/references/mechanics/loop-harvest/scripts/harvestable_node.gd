# harvestable_node.gd
# [GDSKILLS] godot-game-loop-harvest
# EXPORT_REFERENCE: harvestable_node.gd

extends StaticBody2D

signal harvested(data: HarvestResourceData, amount: int)
signal took_damage(current_health: int, max_health: int)
signal interaction_failed(reason: StringName) # Feedback for &"wrong_tool" or &"low_tier"

@export var resource_data: HarvestResourceData
@export var visual_to_shake: Node2D # "Hit Juice" visual target (Sprite2D / Node2D)
@export var respawn_manager: Node # (Optional) Global HarvestRespawnManager

var current_health: int
var _original_visual_pos: Vector2

func _ready() -> void:
	if not respawn_manager:
		respawn_manager = get_node_or_null("/root/HarvestRespawnManager")

	if resource_data:
		current_health = resource_data.health
	if visual_to_shake:
		_original_visual_pos = visual_to_shake.position

func apply_hit(tool: HarvestToolData) -> void:
	# 1. Tool-Specific Validation (enums — never free-form strings)
	if resource_data.required_tool_type != HarvestToolData.ToolType.ANY and tool.tool_type != resource_data.required_tool_type:
		interaction_failed.emit(&"wrong_tool")
		return

	if tool.tier < resource_data.required_tier:
		interaction_failed.emit(&"low_tier")
		return

	# 2. Damage Logic
	current_health -= tool.damage
	took_damage.emit(current_health, resource_data.health)

	# 3. Hit Juice (Shake the 2D visual)
	_apply_hit_juice()

	if current_health <= 0:
		_on_depleted()

func _apply_hit_juice() -> void:
	if not visual_to_shake:
		return

	var tween: Tween = create_tween()
	var shake_offset := Vector2(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0))
	tween.tween_property(visual_to_shake, "position", _original_visual_pos + shake_offset, 0.05)
	tween.tween_property(visual_to_shake, "position", _original_visual_pos, 0.05)

func _on_depleted() -> void:
	var yield_amount: int = randi_range(resource_data.yield_range.x, resource_data.yield_range.y)

	# Instance item scene if it exists (e.g. drop gems or logs)
	if resource_data.item_scene:
		var item: Node = resource_data.item_scene.instantiate()
		get_parent().add_child(item)
		if item is Node2D:
			(item as Node2D).global_position = global_position

	harvested.emit(resource_data, yield_amount)

	if respawn_manager and respawn_manager.has_method("register_depletion"):
		respawn_manager.call("register_depletion", self, resource_data.respawn_time)
	else:
		_hide_and_wait()

func _hide_and_wait() -> void:
	collision_layer = 1 << 15 # Layer 16 (Inactive)
	hide()
	await get_tree().create_timer(resource_data.respawn_time).timeout
	respawn()

func respawn() -> void:
	current_health = resource_data.health
	collision_layer = 1 << 0 # Layer 1 (World)
	show()
