// What a material feels like from close up, and the few traces that hands and boots left on it.

#include "web_colours.gdshaderinc"

const vec3 BARE = vec3(0.62, 0.64, 0.67); // The metal under the paint, as the web shows it.
const float BARE_REFLECTIVITY = 0.45;

global uniform bool fine_grain; // Whether the device is quick enough for it.

uniform bool grained = false;
uniform sampler2D grain : hint_default_white, filter_linear_mipmap, repeat_enable; // See art/tools/finish.py.
uniform float grain_size = 0.25; // Metres.
uniform sampler2D wear : hint_default_black, filter_linear_mipmap, repeat_enable; // Red: where edges get bare. Green: smudges.
uniform float wear_size = 0.5; // Metres.
uniform float worn : hint_range(0.0, 1.0) = 0.02; // How much of the edges is bare. 0 is brand-new.

struct Grain {
	vec2 bump;
	float rough; // How much rougher it is than usual.
	float shade; // How much brighter it is than usual.
	float bare; // 1 where the paint is gone.
};

Grain grain_at(vec2 place, float edge) {
	Grain here = Grain(vec2(0.0), 0.0, 1.0, 0.0);
	if (grained && fine_grain) {
		vec4 feel = texture(grain, place / grain_size);
		vec2 used = texture(wear, place / wear_size).rg;
		here.bump = (feel.rg * 2.0 - 1.0) / 3.0; // They are stored steeper than they are.
		here.rough = feel.b - 0.5 + (used.g - 0.25) * 0.2 - edge * 0.06;
		here.shade = feel.a * 2.0 + edge * 0.04; // Hands and sleeves polish edges first.
		here.bare = edge * smoothstep(0.85 - worn, 1.0 - worn, used.r) * 0.6;
	}
	return here;
}
