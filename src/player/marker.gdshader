shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A hologram that breathes.

uniform vec3 colour : source_color = vec3(0.35, 0.85, 1.0);

void fragment() {
	ALBEDO = colour * (0.75 + 0.25 * sin(TIME * 6.0));
	ALPHA = 0.85;
}
