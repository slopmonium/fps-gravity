shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform;
// A hologram that breathes. It is drawn a little nearer than it is, so that flat details
// and crates on the surface don't hide it.

uniform vec3 colour : source_color = vec3(0.0, 0.66, 1.0);
uniform float nearer = 1.6; // Metres.

void vertex() {
	vec3 place = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float away = length(place);
	VERTEX = place * max(away - nearer, away * 0.3) / away; // The same spot on the screen.
	NORMAL = MODELVIEW_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	ALBEDO = colour * (1.05 + 0.25 * sin(TIME * 6.0));
	ALPHA = 0.9;
}
