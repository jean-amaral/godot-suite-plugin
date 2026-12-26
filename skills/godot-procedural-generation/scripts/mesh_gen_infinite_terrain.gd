# mesh_gen_infinite_terrain.gd
# Dynamic Mesh generation for 3D terrain [ArrayMesh]
extends MeshInstance3D

# EXPERT NOTE: For infinite 3D terrain, generating a custom ArrayMesh 
# is better than tiling StaticBody3D planes.

func generate_plane(width: int, depth: int, noise: FastNoiseLite = null) -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	for z: int in range(depth - 1):
		for x: int in range(width - 1):
			var y00: float = noise.get_noise_2d(float(x), float(z)) if noise else 0.0
			var y10: float = noise.get_noise_2d(float(x + 1), float(z)) if noise else 0.0
			var y01: float = noise.get_noise_2d(float(x), float(z + 1)) if noise else 0.0
			var y11: float = noise.get_noise_2d(float(x + 1), float(z + 1)) if noise else 0.0

			var v00: Vector3 = Vector3(float(x), y00, float(z))
			var v10: Vector3 = Vector3(float(x + 1), y10, float(z))
			var v01: Vector3 = Vector3(float(x), y01, float(z + 1))
			var v11: Vector3 = Vector3(float(x + 1), y11, float(z + 1))

			st.add_vertex(v00)
			st.add_vertex(v10)
			st.add_vertex(v01)
			st.add_vertex(v10)
			st.add_vertex(v11)
			st.add_vertex(v01)

	st.index()
	st.generate_normals()
	mesh = st.commit()
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/3d/procedural_geometry/arraymesh.html
# - https://docs.godotengine.org/en/stable/tutorials/3d/procedural_geometry/surfacetool.html
# - https://docs.godotengine.org/en/stable/classes/class_fastnoiselite.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-3d-world-building/SKILL.md — LOD / visibility ranges around generated chunks
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-physics-3d/SKILL.md — trimesh/convex collision after mesh commit
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-procedural-generation/SKILL.md
# =============================================================================
