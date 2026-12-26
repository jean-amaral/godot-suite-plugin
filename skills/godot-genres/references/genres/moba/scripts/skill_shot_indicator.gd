extends Node2D
class_name SkillShotIndicator2D

## 2D Skill-Shot Indicator Expert Pattern
## Procedural ground telegraphing for 2D ability paths.

@export var indicator_color: Color = Color(1, 0, 0, 0.4)
@export var width: float = 40.0
@export var range_distance: float = 350.0

var _is_active: bool = false

func activate() -> void:
	_is_active = true
	queue_redraw()

func deactivate() -> void:
	_is_active = false
	queue_redraw()

func _process(_delta: float) -> void:
	if _is_active:
		var mouse_pos: Vector2 = get_global_mouse_position()
		rotation = (mouse_pos - global_position).angle()
		queue_redraw()

func _draw() -> void:
	if not _is_active:
		return
	var rect := Rect2(Vector2(0, -width * 0.5), Vector2(range_distance, width))
	draw_rect(rect, indicator_color)
