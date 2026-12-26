class_name MobileShaderPrecompiler2D
extends Node2D

## Prewarms 2D materials to prevent first-render pipeline hitching on mobile

@export var scenes_to_prewarm: Array[PackedScene] = []

func _ready() -> void:
	for scene in scenes_to_prewarm:
		if scene:
			var inst: Node = scene.instantiate()
			add_child(inst)
			if inst is CanvasItem:
				(inst as CanvasItem).modulate.a = 0.001
	await get_tree().process_frame
	for child in get_children():
		child.queue_free()
