// Triplanar World Texture Projection
shader_type spatial;

//# UV-less mapping for cliffs, caves, or procedural meshes.
//# Blends textures based on surface normals.

uniform sampler2D wall_texture : source_color;
uniform float triplanar_sharpness = 2.0;

void fragment() {
    vec3 world_n = normalize(mat3(INV_VIEW_MATRIX) * NORMAL);
    vec3 blending = abs(world_n);
    blending /= max(blending.x + blending.y + blending.z, 0.0001);
    blending = pow(blending, vec3(triplanar_sharpness));
    blending /= max(blending.x + blending.y + blending.z, 0.0001);
    
    vec3 world_v = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
    vec3 x_tex = texture(wall_texture, world_v.zy).rgb;
    vec3 y_tex = texture(wall_texture, world_v.xz).rgb;
    vec3 z_tex = texture(wall_texture, world_v.xy).rgb;
    
    ALBEDO = x_tex * blending.x + y_tex * blending.y + z_tex * blending.z;
}
// =============================================================================
// GDSkills research links (agents) — does not affect runtime
// Official docs:
// - https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html
// - https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html
// - https://docs.godotengine.org/en/stable/tutorials/shaders/your_first_shader/your_first_3d_shader.html
// Related skills:
// - ../godot-shaders-basics/SKILL.md — world-space projection math
// - ../godot-3d-world-building/SKILL.md — cliffs/caves/terrain materials
// Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-3d-materials/SKILL.md
// =============================================================================
