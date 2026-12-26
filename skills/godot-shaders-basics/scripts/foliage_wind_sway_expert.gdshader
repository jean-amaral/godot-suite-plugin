// foliage_wind_sway_expert.gdshader
// High-performance 2D sprite sway for trees, grass, and foliage
shader_type canvas_item;

uniform float wind_speed : hint_range(0.0, 10.0) = 2.0;
uniform float wind_strength : hint_range(0.0, 50.0) = 8.0;
uniform float wind_detail : hint_range(0.0, 5.0) = 1.0;

void vertex() {
	// Sway top of sprite (UV.y close to 0 in 2D texture coordinates)
	float sway = sin(TIME * wind_speed + VERTEX.x * wind_detail) * wind_strength;
	VERTEX.x += sway * (1.0 - UV.y);
}
