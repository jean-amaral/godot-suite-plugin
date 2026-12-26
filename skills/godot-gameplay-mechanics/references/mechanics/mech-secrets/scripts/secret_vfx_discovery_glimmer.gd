class_name SecretDiscoveryGlimmer
extends Node2D

## Expert 2D Discovery 'Glimmer' VFX.
## A subtle PointLight2D visual cue for hidden objects that pulses occasionally.

@export var glimmer_light: PointLight2D
@export var glimmer_frequency: float = 10.0 # Seconds between glimmers

func _ready() -> void:
	_glimmer_loop()

func _glimmer_loop() -> void:
	while is_inside_tree():
		await get_tree().create_timer(glimmer_frequency + randf_range(-2.0, 2.0)).timeout
		if not is_inside_tree() or not glimmer_light:
			break
		var tween: Tween = create_tween()
		tween.tween_property(glimmer_light, "energy", 2.0, 0.5)
		tween.tween_property(glimmer_light, "energy", 0.0, 0.5)
