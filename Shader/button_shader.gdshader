shader_type canvas_item;

uniform float pixel_steps : hint_range(4.0, 64.0, 1.0) = 128.0;
uniform vec4 tint_color : source_color = vec4(0.416, 0.106, 0.604, 1.0);
uniform float border_thickness : hint_range(0.0, 0.2, 0.01) = 0.02;
uniform vec4 border_color : source_color = vec4(0.78, 0.49, 1.0, 1.0);

void fragment() {
	vec2 grid_uv = floor(UV * pixel_steps) / pixel_steps;
	vec2 centered = abs(grid_uv - vec2(0.5)) * 2.0;
	float edge = max(centered.x, centered.y);

	vec4 col = tint_color;
	if (edge > 1.0 - border_thickness) {
		col = border_color;
	}
	COLOR = col;
}
