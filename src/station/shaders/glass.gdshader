shader_type spatial;
render_mode blend_premul_alpha, depth_draw_never, cull_back, specular_schlick_ggx, fog_disabled;
// A sheet of window glass. What it reflects comes from the room's Mirror, and on computers from lamps too.
// Windows have two sheets, whose reflections lie a little apart, as with thick glass.

uniform vec3 tint : source_color = vec3(0.45, 0.8, 0.75);

const float SHINE = 0.6; // 0.5 is real glass. In front of black space that hardly shows.
const float FAR_SHINE = 0.35; // Of the sheet outside.

void fragment() {
	// From Blender: red is 0 at the polished edge and 1 everywhere else, green is 1 for the sheet inside.
	float edge = 1.0 - COLOR.r;
	float flat_angle = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = vec3(0.0);
	ROUGHNESS = 0.02;
	SPECULAR = mix(FAR_SHINE, SHINE, COLOR.g);
	EMISSION = tint * (0.004 + 0.05 * flat_angle + 0.10 * edge * edge);
	ALPHA = 0.04 + 0.3 * flat_angle + 0.35 * edge;
}
