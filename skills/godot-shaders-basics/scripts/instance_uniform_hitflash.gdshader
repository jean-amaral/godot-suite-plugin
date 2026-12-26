// instance_uniform_hitflash.gdshader
// High-performance 2D hit flash using instance uniforms for batching
shader_type canvas_item;

// Instance uniforms allow thousands of 2D nodes to have unique flash states
// while sharing a single draw call (batching).
instance uniform float hit_flash_intensity : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV);
	COLOR = mix(tex_color, vec4(flash_color.rgb, tex_color.a), hit_flash_intensity);
}
