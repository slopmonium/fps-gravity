shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Fire and smoke from a sheet of frames. In the sheet, red is heat and green is how the smoke catches light from above.

#include "res://src/station/shaders/web_colours.gdshaderinc"
#include "billboard.gdshaderinc"

global uniform float station_power; // 1 is normal, lower when the lights fail.

uniform sampler2D sheet : filter_linear_mipmap, repeat_disable;
uniform vec2 grid = vec2(5.0, 5.0);
uniform float moment : hint_range(0.0, 1.0) = 0.3;
uniform float tilt = 0.0; // Radians.
uniform float side = 1.0; // -1 shows it mirrored.
uniform vec3 cooling : source_color = vec3(0.50, 0.10, 0.02); // Fire where it is about to go out,
uniform vec3 burning : source_color = vec3(0.97, 0.42, 0.07); // where it burns,
uniform vec3 bright : source_color = vec3(1.0, 0.80, 0.36); // and where it is hottest.
uniform float ground = -10.0; // How high the surface is that it happens on, from its middle and in parts of its size.
uniform vec3 smoke : source_color = vec3(0.80, 0.79, 0.78);
uniform float glow = 2.0; // How much brighter than white fire is, where the screen can show that it glows.

const float HOTTEST = 0.66; // The most red in the sheet.

varying float height;

void vertex() {
	float above;
	VERTEX = facing(turned(vec2(VERTEX.x * side, VERTEX.y), tilt), MODEL_MATRIX, INV_VIEW_MATRIX, CAMERA_POSITION_WORLD, above);
	height = above;
}

// With colours already multiplied by how solid they are, so that frames mix without rims.
vec4 frame(float number, vec2 uv, float level) {
	vec4 seen = textureLod(sheet, (vec2(mod(number, grid.x), floor(number / grid.x)) + uv) / grid, level);
	return vec4(seen.rgb * seen.a, seen.a);
}

vec3 fire(float heat) {
	vec3 colour = mix(vec3(0.0), as_web_gives(cooling), smoothstep(0.0, 0.35, heat));
	colour = mix(colour, as_web_gives(burning), smoothstep(0.30, 0.62, heat));
	colour = mix(colour, as_web_gives(bright), smoothstep(0.58, 0.86, heat));
	return mix(colour, vec3(1.0), 0.8 * smoothstep(0.84, 1.0, heat));
}

void fragment() {
	float number = moment * (grid.x * grid.y - 1.0);
	vec2 uv = clamp(UV, vec2(0.01), vec2(0.99));
	// Worked out here, as it would jump where one frame ends. Coarser levels would show what is next to the frame.
	vec2 step = max(abs(dFdx(UV)), abs(dFdy(UV))) * vec2(textureSize(sheet, 0)) / grid;
	float level = clamp(log2(max(step.x, step.y)), 0.0, 4.0);
	vec4 seen = mix(frame(floor(number), uv, level), frame(floor(number) + 1.0, uv, level), fract(number));
	float solid = max(seen.a, 0.001);
	float heat = clamp(seen.r / solid / HOTTEST, 0.0, 1.0);
	vec3 cloud = as_web_gives(smoke) * seen.g / solid * mix(0.4, 1.0, clamp(station_power, 0.0, 1.0));
	ALBEDO = as_web_shows(cloud * (1.0 - heat * 0.8) + fire(heat));
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	ALBEDO *= 1.0 + glow * heat * heat;
#endif
	vec2 inside = min(UV, 1.0 - UV); // Smoke that drifts out of its frame must not end in a straight line.
	ALPHA = clamp(seen.a * 1.1, 0.0, 1.0) * smoothstep(0.0, 0.07, min(inside.x, inside.y)) * smoothstep(ground, ground + 0.16, height);
}
