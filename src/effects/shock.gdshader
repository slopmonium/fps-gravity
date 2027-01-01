shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
// A ball of fire that turns into a thin shell while it fades.

uniform vec3 hot : source_color = vec3(1.0, 0.85, 0.7);
uniform vec3 cold : source_color = vec3(1.0, 0.18, 0.3);

void fragment() {
	float left = ALPHA; // Falls from 1 to 0, as the node gets more transparent.
	float edge = 1.0 - abs(dot(NORMAL, VIEW));
	float shell = mix(pow(edge, 3.0), 1.0, left * left);
	ALBEDO = mix(cold, hot, left * left) * 1.6;
	ALPHA = shell * left;
}
