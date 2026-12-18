shader_type canvas_item;


uniform float red_percent : hint_range(0.0, 1.0, 0.1) = 0.0;

void fragment() {
	vec4 base_color = texture(
		TEXTURE , UV
	);
	vec4 red_color = vec4(
		1.0 , 0.0 , 0.0 , base_color.a
	);
	COLOR = mix(
		base_color , red_color , red_percent
	);
}
