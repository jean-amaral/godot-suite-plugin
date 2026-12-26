# skills/shaders-basics/scripts/shader_parameter_animator.gd
extends Node

## Shader Parameter Animator (Expert Pattern)
## Animates shader uniforms via code (Singular Manager).
## Prevents creating unique Tweens for every single visual effect instance.

class_name ShaderAnimator

static func animate_material_float(material: ShaderMaterial, param_name: StringName, from: float, to: float, duration: float, trans: Tween.TransitionType = Tween.TRANS_SINE) -> Tween:
	var tween: Tween = Engine.get_main_loop().create_tween()
	material.set_shader_parameter(param_name, from)
	tween.tween_method(
		func(val: float) -> void: material.set_shader_parameter(param_name, val),
		from,
		to,
		duration
	).set_trans(trans)
	return tween

static func animate_material_color(material: ShaderMaterial, param_name: StringName, from: Color, to: Color, duration: float) -> Tween:
	var tween: Tween = Engine.get_main_loop().create_tween()
	material.set_shader_parameter(param_name, from)
	tween.tween_method(
		func(val: Color) -> void: material.set_shader_parameter(param_name, val),
		from,
		to,
		duration
	)
	return tween

static func animate_material_vector2(material: ShaderMaterial, param_name: StringName, from: Vector2, to: Vector2, duration: float) -> Tween:
	var tween: Tween = Engine.get_main_loop().create_tween()
	material.set_shader_parameter(param_name, from)
	tween.tween_method(
		func(val: Vector2) -> void: material.set_shader_parameter(param_name, val),
		from,
		to,
		duration
	)
	return tween
