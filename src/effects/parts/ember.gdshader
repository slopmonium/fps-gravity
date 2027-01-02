shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
// A hot spot on a wall that cools down: bright in the middle, burnt around it.

#include "res://src/station/shaders/web_colours.gdshaderinc"

uniform float moment : hint_range(0.0, 1.0) = 0.0;
uniform vec3 hot : source_color = vec3(1.0, 0.85, 0.55);
uniform vec3 warm : source_color = vec3(1.0, 0.36, 0.05);
uniform float glow = 3.0; // How much brighter than white it is, where the screen can show that it glows.

const vec3 BURNT = vec3(0.07, 0.07, 0.08);

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float way = atan(at.y, at.x);
	float ragged = 1.0 + 0.10 * sin(way * 5.0 + 1.0) + 0.07 * sin(way * 9.0 + 4.0) + 0.05 * sin(way * 17.0);
	float far = length(at) * ragged * 1.15;
	float cooled = 1.0 - exp(-moment * 7.0);
	float heat = clamp(1.0 - far / mix(0.75, 0.30, cooled), 0.0, 1.0) * (1.0 - cooled);
	vec3 colour = mix(BURNT, as_web_gives(warm), smoothstep(0.02, 0.35, heat));
	colour = mix(colour, as_web_gives(hot), smoothstep(0.3, 0.8, heat));
	ALBEDO = as_web_shows(colour);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	ALBEDO *= 1.0 + glow * smoothstep(0.1, 0.6, heat);
#endif
	float burnt = smoothstep(1.0, 0.15, far) * 0.7;
	ALPHA = max(burnt, smoothstep(0.0, 0.3, heat)) * (1.0 - smoothstep(0.55, 1.0, moment));
}
