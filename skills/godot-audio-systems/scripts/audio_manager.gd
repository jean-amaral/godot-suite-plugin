extends Node

## AudioManager Singleton Expert Pattern
## Centralized system for 2D, 3D, and non-positional sound pooling and bus management.

const MAX_POOL_SIZE: int = 32
var _pool_2d: Array[AudioStreamPlayer2D] = []
var _pool_3d: Array[AudioStreamPlayer3D] = []
var _pool_global: Array[AudioStreamPlayer] = []

func _ready() -> void:
	for i: int in range(MAX_POOL_SIZE):
		var p2d: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
		add_child(p2d)
		_pool_2d.append(p2d)

		var p3d: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		add_child(p3d)
		_pool_3d.append(p3d)

		var p_global: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(p_global)
		_pool_global.append(p_global)

func play_sound(stream: AudioStream, bus: StringName = &"SFX") -> AudioStreamPlayer:
	for player: AudioStreamPlayer in _pool_global:
		if not player.playing:
			player.stream = stream
			player.bus = bus
			player.play()
			return player
	return null

func play_sound_2d(stream: AudioStream, global_pos: Vector2, bus: StringName = &"SFX") -> AudioStreamPlayer2D:
	for player: AudioStreamPlayer2D in _pool_2d:
		if not player.playing:
			player.stream = stream
			player.global_position = global_pos
			player.bus = bus
			player.play()
			return player
	return null

func play_sound_3d(stream: AudioStream, global_pos: Vector3, bus: StringName = &"SFX") -> AudioStreamPlayer3D:
	for player: AudioStreamPlayer3D in _pool_3d:
		if not player.playing:
			player.stream = stream
			player.global_position = global_pos
			player.bus = bus
			player.play()
			return player
	return null
