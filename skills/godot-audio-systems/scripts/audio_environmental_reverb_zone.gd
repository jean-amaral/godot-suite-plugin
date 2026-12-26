class_name AudioEnvironmentalReverbZone
extends Area2D

## Expert Area2D-based reverb management.
## Dynamically modifies bus reverb parameters when entering the 2D zone.

@export var reverb_index: int = 0
@export var room_size: float = 0.8

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body is CharacterBody2D:
		var effect: AudioEffectReverb = AudioServer.get_bus_effect(reverb_index, 0) as AudioEffectReverb
		if effect:
			effect.room_size = room_size
