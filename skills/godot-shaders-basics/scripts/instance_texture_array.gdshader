// instance_texture_array.gdshader
// Selecting unique textures in a 2D batch using TextureArrays and Instance Uniforms
shader_type canvas_item;

// Regular uniform array (shared by all batched instances)
uniform sampler2DArray textures_collection : source_color;

// Instance-specific index (unique per instance, keeps single draw call batch)
instance uniform int texture_index = 0;

void fragment() {
	COLOR = texture(textures_collection, vec3(UV, float(texture_index)));
}
