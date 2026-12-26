# l_system_tree_gen.gd
# Procedural 2D tree/plant growth using L-Systems
extends Node2D

# Turtle graphics approach to 2D plant generation.

func generate_lsystem_string(axiom: String, rules: Dictionary[String, String], iterations: int) -> String:
	var current: String = axiom
	for i in range(iterations):
		var next_str: String = ""
		for ch in current:
			next_str += rules.get(ch, ch)
		current = next_str
	return current

func draw_lsystem_2d(canvas: Node2D, instructions: String, branch_length: float, angle_rad: float, color: Color = Color.FOREST_GREEN) -> void:
	var state_stack: Array[Transform2D] = []
	var current_transform: Transform2D = Transform2D.IDENTITY
	
	for cmd in instructions:
		match cmd:
			"F":
				var next_pos: Vector2 = current_transform * Vector2(0, -branch_length)
				canvas.draw_line(current_transform.origin, next_pos, color, 2.0)
				current_transform.origin = next_pos
			"+":
				current_transform = current_transform.rotated(angle_rad)
			"-":
				current_transform = current_transform.rotated(-angle_rad)
			"[":
				state_stack.append(current_transform)
			"]":
				if not state_stack.is_empty():
					current_transform = state_stack.pop_back()
