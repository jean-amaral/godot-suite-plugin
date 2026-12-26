extends Node
class_name MobileShaderFallback

## Expert 2D CanvasItem Material Fallback for Mobile
## Strips heavy shader passes or switches complex ShaderMaterials to simple CanvasItemMaterials on low-end mobile.

func optimize_canvas_item_materials(root: Node) -> void:
	if not OS.has_feature("mobile"):
		return
	
	_traverse_and_fallback(root)

func _traverse_and_fallback(node: Node) -> void:
	if node is CanvasItem:
		var ci: CanvasItem = node as CanvasItem
		var mat: Material = ci.material
		if mat and mat is ShaderMaterial:
			# Fallback to standard 2D canvas item material on low-end chipsets if needed
			if OS.get_processor_count() <= 4:
				var simple_mat: CanvasItemMaterial = CanvasItemMaterial.new()
				ci.material = simple_mat
	
	for child in node.get_children():
		_traverse_and_fallback(child)
