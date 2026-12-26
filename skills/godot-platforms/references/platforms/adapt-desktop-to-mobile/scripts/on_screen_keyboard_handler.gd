extends Control
class_name OnScreenKeyboardHandler

## Expert Virtual Keyboard Management
## When a LineEdit or TextEdit is focused on mobile, the OS pops up a virtual keyboard
## that covers the bottom 30-50% of the screen. We shift the UI UP to keep the input visible.

@export var layout_container: Control

var _last_keyboard_height: int = 0

func _process(_delta: float) -> void:
	if not OS.has_feature("mobile") or not layout_container:
		return
	var keyboard_height: int = DisplayServer.virtual_keyboard_get_height()
	if keyboard_height != _last_keyboard_height:
		_last_keyboard_height = keyboard_height
		_on_virtual_keyboard_changed(float(keyboard_height))

func _on_virtual_keyboard_changed(keyboard_height: float) -> void:
	var tween: Tween = create_tween()
	if keyboard_height > 0:
		tween.tween_property(layout_container, "position:y", -keyboard_height, 0.2).set_trans(Tween.TRANS_SINE)
	else:
		tween.tween_property(layout_container, "position:y", 0.0, 0.2).set_trans(Tween.TRANS_SINE)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		var focus_owner: Control = get_viewport().gui_get_focus_owner()
		if focus_owner and (focus_owner is LineEdit or focus_owner is TextEdit):
			var local_event: InputEvent = focus_owner.make_input_local(event)
			if not focus_owner.get_rect().has_point((local_event as InputEventScreenTouch).position):
				focus_owner.release_focus()
				DisplayServer.virtual_keyboard_hide()
