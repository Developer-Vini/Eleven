shader_type canvas_item;
varying float j[1];
uniform sampler2D existing_screen_texture: hint_screen_texture;
vec2 pixelize(vec2 uv) {
	float mult = 720.0/j[0]/j[0];
	uv.x = floor(uv.x * mult) / mult;
	uv.y = floor(uv.y * mult) / mult;
	return uv;
}

void vertex() {
	j[0] = COLOR.a*50000.0;
	// Called for every vertex the material is visible on.
}

void fragment() {
	
	vec4 screen_color = texture(existing_screen_texture, pixelize(SCREEN_UV));
	COLOR = screen_color;
	// Called for every pixel the material is visible on.
}
