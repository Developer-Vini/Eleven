shader_type canvas_item;
render_mode unshaded, skip_vertex_transform;

uniform sampler2D screen_texture: hint_screen_texture;

const float curvature = 5.0;

void fragment() {
	vec2 centred_uv = SCREEN_UV * 2.0 - 1.0;
	vec2 uv_offset = centred_uv.yx / curvature;
	vec2 warped_uv = centred_uv + centred_uv * uv_offset * uv_offset;
	vec3 scanlines = vec3(sin(2.0 * warped_uv.y * 640.0) * 0.01 + 0.95);
	
	vec3 screen_color = texture(screen_texture, (warped_uv + 1.0) / 2.0).rgb * scanlines;
	//COLOR = vec4(warped_uv, 0, 1);
	COLOR = vec4(screen_color, 1.0);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
