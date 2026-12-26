# skills/adapt-2d-to-3d/scripts/sprite_plane.gd
extends Sprite3D

## Sprite Plane Expert Pattern
## Manages 2D-in-3D projection, billboard behaviors, and screen-space interactions.

class_name SpritePlane

@export var interactable: bool = true
@export_flags("Player", "World", "Enemy") var mouse_filter_layers: int = 1

signal clicked(local_pos: Vector2)
signal hover_started
signal hover_ended

var _is_hovered: bool = false
var _camera: Camera3D

func _ready() -> void:
	_camera = get_viewport().get_camera_3d()
	
	# Expert: Ensure correct flags for mixing 2D/3D
	centered = true
	alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD # Better depth sorting
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS

func _unhandled_input(event: InputEvent) -> void:
	if not interactable or not _camera: return
	
	if event is InputEventMouse:
		var mouse_event: InputEventMouse = event as InputEventMouse
		var mouse_pos: Vector2 = mouse_event.position
		var ray_origin: Vector3 = _camera.project_ray_origin(mouse_pos)
		var ray_normal: Vector3 = _camera.project_ray_normal(mouse_pos)
		
		# Raycast against the sprite's plane
		var xform: Transform3D = global_transform
		var plane: Plane = Plane(xform.basis.z, xform.origin)
		
		var intersect: Variant = plane.intersects_ray(ray_origin, ray_normal)
		
		if intersect is Vector3:
			# Check if intersection is within sprite bounds
			var local_pos: Vector3 = xform.affine_inverse() * (intersect as Vector3)
			var rect: Rect2 = get_item_rect()
			
			if rect.has_point(Vector2(local_pos.x, local_pos.y)):
				if not _is_hovered:
					_is_hovered = true
					hover_started.emit()
				
				if event is InputEventMouseButton:
					var mb: InputEventMouseButton = event as InputEventMouseButton
					if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
						clicked.emit(Vector2(local_pos.x, local_pos.y))
				
				return
		
		if _is_hovered:
			_is_hovered = false
			hover_ended.emit()

func world_to_screen_rect() -> Rect2:
	if not _camera:
		return Rect2()
	
	var aabb: AABB = get_aabb()
	var corners: Array[Vector3] = [
		aabb.position,
		aabb.position + Vector3(aabb.size.x, 0, 0),
		aabb.position + Vector3(0, aabb.size.y, 0),
		aabb.position + aabb.size
	]
	
	var min_pos: Vector2 = Vector2(INF, INF)
	var max_pos: Vector2 = Vector2(-INF, -INF)
	
	for corner: Vector3 in corners:
		var screen_pos: Vector2 = _camera.unproject_position(global_transform * corner)
		min_pos = min_pos.min(screen_pos)
		max_pos = max_pos.max(screen_pos)
		
	return Rect2(min_pos, max_pos - min_pos)

## EXPERT USAGE:
## Attach to Sprite3D. Use 'world_to_screen_rect()' to position 2D UI elements
## exactly over the 3D sprite (e.g. health bars).
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_sprite3d.html
# - https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html
# - https://docs.godotengine.org/en/stable/classes/class_camera3d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-3d-materials/SKILL.md — billboard / alpha-cut materials for Sprite3D planes
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-ui-containers/SKILL.md — screen-space UI anchored via world_to_screen_rect()
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-adapt-2d-to-3d/SKILL.md
# =============================================================================
