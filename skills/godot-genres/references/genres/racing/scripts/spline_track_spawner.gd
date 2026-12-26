extends Path2D
class_name SplineTrackSpawner

## Expert 2D Track Spawner (Godot 4.7).
## Places obstacles/points evenly along a Curve2D.

@export var obstacle_scene: PackedScene
@export var spacing: float = 64.0

func generate_obstacles() -> void:
	if not curve or not obstacle_scene:
		return
	var length: float = curve.get_baked_length()
	var current_offset: float = 0.0

	while current_offset < length:
		var pos: Vector2 = curve.sample_baked(current_offset)
		var next_pos: Vector2 = curve.sample_baked(minf(current_offset + 2.0, length))
		var tangent_angle: float = (next_pos - pos).angle() if next_pos != pos else 0.0

		var obj := obstacle_scene.instantiate() as Node2D
		add_child(obj)
		obj.global_position = global_position + pos
		obj.rotation = tangent_angle

		current_offset += spacing

## [SKILL NOTICE]: Use 'sample_baked_up_vector()' when spawning items 
## on splines to ensure they respect the track's banking and slopes.
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_path3d.html
# - https://docs.godotengine.org/en/stable/classes/class_curve3d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-project-foundations/SKILL.md — Path2D/Curve3D scene setup
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-physics-3d/SKILL.md — spawned obstacle collision
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-racing/SKILL.md
# =============================================================================
