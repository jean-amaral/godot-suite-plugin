extends Node
class_name SandboxWorldSerializer

## Expert Sandbox Serialization (Godot 4.8).
## Serializes all player-placed 'Persist' nodes to JSON without unsafe str_to_var().

const SAVE_PATH: String = "user://sandbox_world.json"

func save_world() -> void:
	var data: Array[Dictionary] = []
	for node: Node in get_tree().get_nodes_in_group("Persist"):
		if not node is Node2D or node.scene_file_path.is_empty():
			continue
		var n2d: Node2D = node as Node2D
		var node_data: Dictionary = {
			"res": n2d.scene_file_path,
			"pos": [n2d.global_position.x, n2d.global_position.y],
			"rot": n2d.global_rotation,
		}
		data.append(node_data)

	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))

func load_world() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Array:
		return

	for raw_entry: Variant in parsed:
		if not raw_entry is Dictionary:
			continue
		var entry: Dictionary = raw_entry as Dictionary
		var res_path: String = str(entry.get("res", ""))
		if not res_path.begins_with("res://"):
			continue
		var scene: PackedScene = load(res_path) as PackedScene
		if scene == null:
			continue
		var inst: Node2D = scene.instantiate() as Node2D
		if inst == null:
			continue
		get_tree().current_scene.add_child(inst)
		var pos_arr: Variant = entry.get("pos", [0.0, 0.0])
		if pos_arr is Array and pos_arr.size() >= 2:
			inst.global_position = Vector2(float(pos_arr[0]), float(pos_arr[1]))
		inst.global_rotation = float(entry.get("rot", 0.0))

## [SKILL NOTICE]: Serialize numeric components explicitly in JSON instead of
## str_to_var(), which still deserializes Object payloads in Godot 4.8 (RCE risk).

# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html
# - https://docs.godotengine.org/en/stable/classes/class_json.html
# - https://docs.godotengine.org/en/stable/classes/class_fileaccess.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-save-load-systems/SKILL.md — schema/versioned world saves
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-resource-data-patterns/SKILL.md — Resource vs JSON tradeoffs for chunks
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-sandbox/SKILL.md
# =============================================================================
