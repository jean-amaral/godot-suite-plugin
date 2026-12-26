class_name EasterCameraPopJuice
extends Camera2D

## Expert 2D camera juice for 'Egg Pops' or collection events.
## Pulses the Camera2D zoom temporarily to emphasize the impact.

func trigger_pop_kick(zoom_delta: float = 0.08) -> void:
	var base_zoom: Vector2 = zoom
	var target_zoom: Vector2 = base_zoom + Vector2(zoom_delta, zoom_delta)
	var tween: Tween = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)

	tween.tween_property(self, "zoom", target_zoom, 0.05)
	tween.tween_property(self, "zoom", base_zoom, 0.2)
