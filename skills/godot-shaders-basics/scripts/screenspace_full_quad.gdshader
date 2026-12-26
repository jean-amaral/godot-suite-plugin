// screenspace_full_quad.gdshader
// Full-screen 3D post-process quad (Godot 4.3+ / 4.7 Reversed-Z safe)
// Attach to a 2x2 QuadMesh (flip_faces = true) parented to Camera3D.
shader_type spatial;
render_mode unshaded, fog_disabled;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void vertex() {
	// Reversed-Z depth buffer: z = 1.0 maps to the near clip plane without clipping
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec4 screen_col = texture(screen_texture, SCREEN_UV);
	ALBEDO = (screen_col * tint_color).rgb;
}
