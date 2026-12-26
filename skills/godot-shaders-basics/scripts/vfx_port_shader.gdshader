// skills/shaders-basics/scripts/vfx_port_shader.gdshader
shader_type canvas_item;
render_mode blend_mix;

// Expert 2D VFX Shader Template
// Includes common 2D VFX patterns: Panning, Noise, and Color Modulation.

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D main_texture : source_color;
uniform sampler2D noise_texture : hint_default_white;
uniform vec2 speed = vec2(0.5, 0.2);

void fragment() {
	vec2 uv_offset = fract(UV + TIME * speed);
	vec4 base_col = texture(main_texture, UV) * albedo;
	float noise = texture(noise_texture, uv_offset).r;
	COLOR = base_col * noise;
}
