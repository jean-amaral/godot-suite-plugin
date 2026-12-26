extends Node
## Pre-warm shader pipelines during loading screens to avoid first-frame stutter in 2D.

func warmup_scenes(scenes: Array[PackedScene]) -> void:
	for scene in scenes:
		var inst: Node = scene.instantiate()
		add_child(inst)
		if inst is CanvasItem:
			(inst as CanvasItem).visible = true
	await get_tree().process_frame
	for child in get_children():
		child.queue_free()
