# skills/input-handling/scripts/input_remapper.gd
extends Node

## Input Remapper Expert Pattern
## Runtime input rebinding with conflict detection and persistence.

class_name InputRemapper

const CONFIG_PATH := "user://input_bindings.cfg"

func rebind_action(action_name: String, new_event: InputEvent) -> bool:
	# Check for conflicts
	for existing_action in InputMap.get_actions():
		if existing_action == action_name:
			continue
		for event in InputMap.action_get_events(existing_action):
			if _events_match(event, new_event):
				push_warning("Input conflict: %s already bound to %s" % [new_event, existing_action])
				return false
	
	# Clear existing binding
	InputMap.action_erase_events(action_name)
	
	# Add new binding
	InputMap.action_add_event(action_name, new_event)
	
	return true

func save_bindings() -> void:
	var config := ConfigFile.new()
	
	for action in InputMap.get_actions():
		var events := InputMap.action_get_events(action)
		if events.size() > 0:
			config.set_value("bindings", action, _serialize_events(events))
	
	config.save(CONFIG_PATH)

func load_bindings() -> void:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		return
		
	for action in config.get_section_keys("bindings"):
		var event_data = config.get_value("bindings", action)
		var events := _deserialize_events(event_data)
		
		InputMap.action_erase_events(action)
		for event in events:
			InputMap.action_add_event(action, event)

func _events_match(event_a: InputEvent, event_b: InputEvent) -> bool:
	if event_a.get_class() != event_b.get_class():
		return false
		
	if event_a is InputEventKey:
		return event_a.keycode == (event_b as InputEventKey).keycode
	elif event_a is InputEventMouseButton:
		return event_a.button_index == (event_b as InputEventMouseButton).button_index
	elif event_a is InputEventJoypadButton:
		return event_a.button_index == (event_b as InputEventJoypadButton).button_index
	
	return false

func _serialize_events(events: Array[InputEvent]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for event: InputEvent in events:
		if event is InputEventKey:
			var key_ev: InputEventKey = event as InputEventKey
			result.append({
				"type": "key",
				"keycode": key_ev.keycode,
				"physical_keycode": key_ev.physical_keycode,
			})
		elif event is InputEventMouseButton:
			var mb_ev: InputEventMouseButton = event as InputEventMouseButton
			result.append({"type": "mouse_button", "button_index": mb_ev.button_index})
		elif event is InputEventJoypadButton:
			var jb_ev: InputEventJoypadButton = event as InputEventJoypadButton
			result.append({"type": "joy_button", "button_index": jb_ev.button_index})
	return result

func _deserialize_events(data: Variant) -> Array[InputEvent]:
	var result: Array[InputEvent] = []
	if not data is Array:
		return result
	for entry: Variant in data:
		if not entry is Dictionary:
			continue
		var d: Dictionary = entry as Dictionary
		match str(d.get("type", "")):
			"key":
				var key_ev: InputEventKey = InputEventKey.new()
				key_ev.keycode = int(d.get("keycode", KEY_NONE)) as Key
				key_ev.physical_keycode = int(d.get("physical_keycode", KEY_NONE)) as Key
				result.append(key_ev)
			"mouse_button":
				var mb_ev: InputEventMouseButton = InputEventMouseButton.new()
				mb_ev.button_index = int(d.get("button_index", MOUSE_BUTTON_NONE)) as MouseButton
				result.append(mb_ev)
			"joy_button":
				var jb_ev: InputEventJoypadButton = InputEventJoypadButton.new()
				jb_ev.button_index = int(d.get("button_index", JOY_BUTTON_INVALID)) as JoyButton
				result.append(jb_ev)
	return result

## EXPERT USAGE:
## InputRemapper.load_bindings()  # In autoload _ready()
## InputRemapper.rebind_action("jump", event)
## InputRemapper.save_bindings()
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_inputmap.html
# - https://docs.godotengine.org/en/stable/tutorials/inputs/controllers_gamepads_joysticks.html
# - https://docs.godotengine.org/en/stable/tutorials/inputs/input_examples.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-save-load-systems/SKILL.md — ConfigFile binding store
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-project-foundations/SKILL.md — default Input Map seed
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-input-handling/SKILL.md
# =============================================================================
