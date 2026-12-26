// dissolve_scissor_expert.gdshader
// Expert 2D dissolve effect using noise texture and edge glow
shader_type canvas_item;

uniform sampler2D noise_tex : source_color;
uniform float dissolve_value : hint_range(0.0, 1.0) = 0.0;
uniform vec4 edge_color : source_color = vec4(1.0, 0.5, 0.0, 1.0);
uniform float edge_thickness : hint_range(0.0, 0.2) = 0.05;

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV);
	float noise = texture(noise_tex, UV).r;
	if (noise < dissolve_value) {
		discard;
	}
	if (noise < dissolve_value + edge_thickness && dissolve_value > 0.0) {
		COLOR = vec4(edge_color.rgb, tex_color.a * edge_color.a);
	} else {
		COLOR = tex_color;
	}
}
