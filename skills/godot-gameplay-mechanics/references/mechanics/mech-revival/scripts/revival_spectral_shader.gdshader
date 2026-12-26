shader_type canvas_item;
render_mode blend_mix;

// Expert 2D Spectral Shader for downed/ghostly sprites.
// Simulates a translucent, glowing soul effect on a Sprite2D / CanvasItem.

uniform vec4 ghost_color : source_color = vec4(0.4, 0.8, 1.0, 0.5);
uniform float glow_intensity : hint_range(0.0, 5.0) = 1.5;
uniform float wave_speed : hint_range(0.0, 10.0) = 2.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float pulse = (sin(TIME * wave_speed) + 1.0) * 0.5;
	vec3 rgb = mix(tex.rgb, ghost_color.rgb * glow_intensity, 0.65);
	float alpha = tex.a * ghost_color.a * (0.5 + pulse * 0.5);
	COLOR = vec4(rgb, alpha);
}
