class_name RevivalSoulGrave
extends Area2D

## Expert 2D Soul Retrieval (Dark Souls / Hollow Knight style).
## Persistence object left at death site containing lost resources.

var lost_currency: int = 0

func setup(amount: int) -> void:
	lost_currency = amount

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		if body.has_method("add_currency"):
			body.call("add_currency", lost_currency)
		queue_free()
