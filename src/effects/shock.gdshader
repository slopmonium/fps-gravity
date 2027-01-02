shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// A ball of fire that turns into a thin shell while it fades.

uniform float strength : hint_range(0.0, 1.0) = 1.0; // Falls to 0 while it fades.
uniform vec3 hot : source_color = vec3(1.0, 0.95, 0.75);
uniform vec3 cold : source_color = vec3(1.0, 0.3, 0.12);

void fragment() {
	float left = strength;
	float edge = 1.0 - abs(dot(NORMAL, VIEW));
	float fire = left * left;
	float shell = mix(pow(edge, 2.5), 1.0, fire);
	ALBEDO = mix(cold, hot, clamp(fire * 1.5 - edge, 0.0, 1.0)) * 1.3;
	ALPHA = clamp(shell * left * 1.2, 0.0, 1.0);
}
