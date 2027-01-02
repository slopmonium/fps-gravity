shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// A flash of light with rays, white in the middle.

#include "res://src/station/shaders/web_colours.gdshaderinc"
#include "billboard.gdshaderinc"

uniform vec3 colour : source_color = vec3(1.0, 0.62, 0.2);
uniform float turn = 0.0; // Radians.
uniform float strength : hint_range(0.0, 1.0) = 1.0; // Falls to 0 while it fades.
uniform float glow = 4.0; // How much brighter than white it is, where the screen can show that it glows.

void vertex() {
	float above;
	VERTEX = facing(turned(VERTEX.xy, turn), MODEL_MATRIX, INV_VIEW_MATRIX, CAMERA_POSITION_WORLD, above);
}

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float way = atan(at.y, at.x);
	float rays = 0.5 + 0.28 * sin(way * 3.0 + 0.7 + turn) + 0.22 * sin(way * 7.0 + 2.0 - turn * 3.0);
	float far = length(at) / mix(0.42, 1.0, rays * rays);
	float light = clamp(1.0 - far, 0.0, 1.0) * strength;
	ALBEDO = as_web_shows(mix(as_web_gives(colour), vec3(1.0), smoothstep(0.25, 0.7, light)));
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	ALBEDO *= 1.0 + glow * light;
#endif
	ALPHA = smoothstep(0.0, 0.45, light);
}
