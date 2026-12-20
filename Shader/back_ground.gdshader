shader_type canvas_item;

uniform float pixel_size = 128.0;

void fragment(){
	vec4 base_color = texture(
		TEXTURE , UV
	);
	vec2 uv_position = floor(
		UV * pixel_size
	) / pixel_size;
	vec4 new_color = vec4(
		texture(
			TEXTURE , uv_position
		).rgb , base_color.a
	);
	COLOR = new_color;
}
