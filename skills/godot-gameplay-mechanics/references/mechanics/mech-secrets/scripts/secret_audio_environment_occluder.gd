class_name SecretAudioOccluder
extends Area2D

## Expert 2D Secret Room Audio Occlusion.
## Modifies AudioBus effects (e.g. Muffle/Reverb) when entering secret 2D areas.

@export var target_bus: String = "Master"
@export var effect_index: int = 0 # E.g. LowPassFilter

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index(target_bus), effect_index, true)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index(target_bus), effect_index, false)
