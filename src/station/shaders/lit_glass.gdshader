shader_type spatial;
render_mode blend_premul_alpha, depth_draw_never, cull_back, specular_schlick_ggx, fog_disabled;
// A window pane for computers, which mirrors the room and its lamps.

uniform vec3 tint : source_color = vec3(0.45, 0.75, 1.0);

varying vec3 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float streak = smoothstep(0.55, 1.0, sin((place.x + place.y * 0.6 + place.z) * 0.9)) * 0.02;
	ALBEDO = vec3(0.0);
	EMISSION = tint * (0.01 + streak + edge * 0.08);
	ROUGHNESS = 0.04;
	SPECULAR = 0.5;
	ALPHA = 0.02 + edge * 0.2;
	PREMUL_ALPHA_FACTOR = 0.0;
}
