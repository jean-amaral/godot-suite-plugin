class_name SecretKonamiLegacy
extends Node

## Classic Konami Code Specialization.
## Self-contained 2D input sequence matcher for the classic cheat code.

signal konami_unlocked

const KONAMI_SEQUENCE: Array[StringName] = [
	&"ui_up", &"ui_up",
	&"ui_down", &"ui_down",
	&"ui_left", &"ui_right",
	&"ui_left", &"ui_right",
	&"ui_accept"
]
const META_PATH: String = "user://meta_secrets.cfg"

@export var input_timeout: float = 0.75

var _buffer: Array[StringName] = []
var _last_input_time: float = 0.0

func _input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	for action in [&"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_accept", &"ui_cancel"]:
		if event.is_action_pressed(action):
			_record_action(action)
			return

func _record_action(action: StringName) -> void:
	var now: float = Time.get_ticks_msec() / 1000.0
	if now - _last_input_time > input_timeout:
		_buffer.clear()
	_last_input_time = now
	_buffer.append(action)
	if _buffer.size() > KONAMI_SEQUENCE.size():
		_buffer.pop_front()
	if _buffer == KONAMI_SEQUENCE:
		_buffer.clear()
		_persist_unlock("konami_legacy_achieved")
		konami_unlocked.emit()

func _persist_unlock(secret_id: String) -> void:
	var cfg := ConfigFile.new()
	cfg.load(META_PATH)
	cfg.set_value("Unlocks", secret_id, true)
	cfg.save(META_PATH)
