shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;
// A window pane: almost nothing but a sheen at flat angles and a few soft streaks.

#include "web_colours.gdshaderinc"

uniform vec3 tint : source_color = vec3(0.45, 0.75, 1.0);

varying vec3 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float streak = smoothstep(0.55, 1.0, sin((place.x + place.y * 0.6 + place.z) * 0.9)) * 0.03;
	ALBEDO = as_web_shows(as_web_gives(tint) * (0.015 + streak + edge * 0.3));
}
