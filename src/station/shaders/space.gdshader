shader_type sky;
// Space: stars, a planet with a lit edge, its ring, and the sun. All colours are sRGB.

#include "web_colours.gdshaderinc"

uniform vec3 to_sun = vec3(-0.604, 0.453, -0.655);
uniform vec3 to_planet = vec3(-0.78, 0.02, -0.55);
uniform vec3 planet_light = vec3(0.30, 0.62, 0.72); // Not the sun's: that would leave it dark.
uniform float planet_size = 0.42; // The sine of half its width.
uniform vec3 night = vec3(0.010, 0.016, 0.035);
uniform vec3 haze = vec3(0.05, 0.10, 0.20);
uniform vec3 land = vec3(0.90, 0.52, 0.30);
uniform vec3 cloud = vec3(0.98, 0.86, 0.72);
uniform vec3 air = vec3(0.35, 0.70, 1.0);

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float soft(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
			mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y),
			f.z);
}

float stars(vec3 way, float scale, float share) {
	vec3 p = way * scale;
	vec3 cell = floor(p);
	float luck = hash(cell);
	float off = length(fract(p) - 0.5 - (vec3(hash(cell + 7.0), hash(cell + 13.0), hash(cell + 23.0)) - 0.5) * 0.6);
	return step(1.0 - share, luck) * smoothstep(0.16, 0.0, off) * (0.4 + 0.6 * hash(cell + 31.0));
}

void sky() {
	vec3 way = EYEDIR;
	vec3 sun = normalize(to_sun);
	vec3 planet = normalize(to_planet);
	float band = pow(soft(way * 3.0 + 4.0) * soft(way * 7.0), 2.0) * smoothstep(0.7, 0.0, abs(dot(way, normalize(vec3(0.3, 0.8, -0.5)))));
	vec3 colour = night + haze * band * 7.0 + vec3(0.16, 0.05, 0.16) * pow(soft(way * 2.2 - 9.0), 3.0) * 0.9;
	colour += vec3(0.85, 0.92, 1.0) * (stars(way, 110.0, 0.06) * 1.6 + stars(way, 55.0, 0.04) * 2.6);

	float ahead = dot(way, planet);
	float off = length(way - planet * ahead); // How far from the middle, as a sine.
	if (ahead > 0.0) {
		if (off < planet_size) {
			float deep = sqrt(1.0 - pow(off / planet_size, 2.0));
			vec3 normal = normalize((way - planet * ahead) / planet_size - planet * deep);
			vec3 spun = vec3(normal.x + normal.y * 0.35, normal.y - normal.x * 0.35, normal.z);
			float bands = soft(vec3(spun.y * 9.0, spun.x * 1.2, spun.z) + soft(spun * 5.0) * 0.9);
			float day = smoothstep(-0.12, 0.75, dot(normal, normalize(planet_light)));
			colour = mix(land, cloud, smoothstep(0.3, 0.75, bands)) * (0.012 + day * 1.05);
			colour = mix(colour, air * (0.05 + day * 1.1), pow(1.0 - deep, 2.5) * 0.85);
		} else {
			float glow = exp(-(off - planet_size) * 26.0);
			vec3 rim = normalize(way - planet * ahead);
			colour += air * glow * 0.55 * smoothstep(-0.4, 0.9, dot(rim, normalize(planet_light)));
		}
	}
	float near_sun = max(dot(way, sun), 0.0);
	colour += vec3(1.0, 0.93, 0.8) * (smoothstep(0.9994, 0.9997, near_sun) * 6.0 + pow(near_sun, 900.0) * 0.9 + pow(near_sun, 40.0) * 0.12);
	COLOR = min(as_web_shows(colour), vec3(12.0));
}
