# ghost_replayer.gd
# [GDSKILLS] godot-game-loop-time-trial
# EXPORT_REFERENCE: ghost_replayer.gd

extends Node2D

## Replays 2D ghost samples. Expects recorder format: `{ "t": float, "p": Vector2, "r": float }`.
## Position uses Vector2.lerp; rotation uses lerp_angle for shortest-path angle interpolation.

@export var ghost_visual: Node2D
@export var interpolation_enabled: bool = true

var recording_data: Array = []
var is_playing: bool = false
var playback_time: float = 0.0
var _data_size: int = 0
var _last_index: int = 0

func start_playback(data: Array) -> void:
	if data.is_empty():
		return
	recording_data = data
	_data_size = recording_data.size()
	playback_time = 0.0
	_last_index = 0
	is_playing = true
	_apply_transform(recording_data[0])
	if ghost_visual:
		ghost_visual.show()

func stop_playback() -> void:
	is_playing = false
	if ghost_visual:
		ghost_visual.hide()

func _process(delta: float) -> void:
	if not is_playing:
		return
	playback_time += delta
	if playback_time >= float(recording_data[_data_size - 1]["t"]):
		_apply_transform(recording_data[_data_size - 1])
		is_playing = false
		return
	_update_transform()

func _update_transform() -> void:
	var idx := _find_keyframe_index(playback_time)
	if idx < 0:
		return
	var frame_a: Dictionary = recording_data[idx]
	var frame_b: Dictionary = recording_data[idx + 1]
	if not interpolation_enabled:
		_apply_transform(frame_a)
		return
	var duration: float = float(frame_b["t"]) - float(frame_a["t"])
	if duration <= 0.0001:
		_apply_transform(frame_a)
		return
	var weight: float = (playback_time - float(frame_a["t"])) / duration
	var pos_a: Vector2 = frame_a["p"]
	var pos_b: Vector2 = frame_b["p"]
	var target_pos: Vector2 = pos_a.lerp(pos_b, weight)
	var rot_a: float = float(frame_a.get("r", 0.0))
	var rot_b: float = float(frame_b.get("r", 0.0))
	var target_rot: float = lerp_angle(rot_a, rot_b, weight)
	if ghost_visual:
		ghost_visual.global_position = target_pos
		ghost_visual.global_rotation = target_rot

func _apply_transform(frame: Dictionary) -> void:
	if not ghost_visual:
		return
	ghost_visual.global_position = frame["p"]
	ghost_visual.global_rotation = float(frame.get("r", 0.0))

func _find_keyframe_index(time: float) -> int:
	# Resume from last index — samples are strictly ordered by `"t"`.
	for i in range(_last_index, _data_size - 1):
		if time < float(recording_data[i + 1]["t"]):
			_last_index = i
			return i
	return -1
