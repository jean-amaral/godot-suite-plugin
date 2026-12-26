class_name EasterPaletteOverride
extends Node

## Applies an Easter Pastel palette to all child Control nodes.
## Useful for instantly "Spring-ifying" a UI menu.

const COLOR_PINK: Color = Color("FFC1CC")
const COLOR_CYAN: Color = Color("E0FFFF")
const COLOR_YELLOW: Color = Color("FFFFE0")
const COLOR_MINT: Color = Color("98FF98")

@export var target_root: Control
@export var apply_on_ready: bool = true

func _ready() -> void:
	if apply_on_ready:
		apply_theme()

func apply_theme() -> void:
	var root: Node = target_root if target_root else get_parent()
	if not root is Control:
		return

	_apply_to_node_recursive(root as Control)

func _apply_to_node_recursive(node: Node) -> void:
	if node is Control:
		var ctrl := node as Control
		if ctrl is Panel:
			_override_stylebox(ctrl, "panel", COLOR_PINK)
		elif ctrl is Button:
			_override_stylebox(ctrl, "normal", COLOR_CYAN)
			_override_stylebox(ctrl, "hover", COLOR_YELLOW)
			_override_stylebox(ctrl, "pressed", COLOR_MINT)
		elif ctrl is Label:
			ctrl.add_theme_color_override("font_color", Color.WHITE)
			ctrl.add_theme_color_override("font_outline_color", COLOR_PINK)
			ctrl.add_theme_constant_override("outline_size", 4)

	for child in node.get_children():
		_apply_to_node_recursive(child)

func _override_stylebox(control: Control, theme_item: String, color: Color) -> void:
	var existing: StyleBox = control.get_theme_stylebox(theme_item)
	var new_style: StyleBoxFlat

	if existing is StyleBoxFlat:
		new_style = (existing as StyleBoxFlat).duplicate() as StyleBoxFlat
	else:
		new_style = StyleBoxFlat.new()
		new_style.set_corner_radius_all(8)

	new_style.bg_color = color
	control.add_theme_stylebox_override(theme_item, new_style)
	control.add_theme_color_override("font_color", Color.WHITE)
