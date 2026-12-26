// screenspace_full_quad_2d.gdshader
// Full-screen 2D canvas effect / screen tinting shader
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
	vec4 c = texture(screen_texture, SCREEN_UV);
	COLOR = c * tint_color;
}
