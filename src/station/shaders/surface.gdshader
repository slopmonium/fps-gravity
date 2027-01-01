shader_type spatial;
render_mode ambient_light_disabled, specular_schlick_ggx;
// A surface of the station. Its light was baked in Blender; lamps in the game, such as muzzle flashes, add to it.

#include "panels.gdshaderinc"
#include "web_colours.gdshaderinc"

// The same for all surfaces of one room.
uniform sampler2D light_map : hint_default_white, filter_linear, repeat_disable;
uniform sampler2D surroundings : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform vec3 room_low = vec3(-100.0);
uniform vec3 room_high = vec3(100.0);
uniform vec3 reflect_from = vec3(0.0);
uniform float brightest = 4.0;

global uniform float station_power; // 1 is normal, lower when the lights fail.

varying vec3 place; // All in the space of the room.
varying vec3 eye;
varying vec3 facing;

void vertex() {
	place = VERTEX;
	facing = NORMAL;
	eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

vec3 reflection(vec3 normal, float rough) {
	vec3 way = reflect(normalize(place - eye), normal);
	// Where that way leaves the room, as seen from where the picture was taken.
	vec3 far = max((room_high - place) / way, (room_low - place) / way);
	vec3 seen = place + way * min(min(far.x, far.y), far.z) - reflect_from;
	seen = normalize(seen);
	vec2 uv = vec2(atan(seen.x, -seen.z) / TAU + 0.5, acos(clamp(seen.y, -1.0, 1.0)) / PI);
	vec3 root = textureLod(surroundings, uv, 1.0 + rough * 7.0).rgb;
	return root * root * brightest;
}

void fragment() {
	Panel panel = panel_at(UV, normalize(facing));
	vec3 root = texture(light_map, UV2).rgb;
	vec3 light = root * root * brightest * (1.0 + panel.lean) * station_power;
	float edge = pow(1.0 - clamp(dot(panel.normal, normalize(eye - place)), 0.0, 1.0), 5.0);
	float mirror = (reflectivity + (1.0 - reflectivity) * edge * (1.0 - panel.rough)) * panel.open;
	ALBEDO = panel.paint;
	ROUGHNESS = max(panel.rough, 0.3);
	SPECULAR = 0.3;
	EMISSION = as_web_shows(as_web_gives(panel.paint) * light * mix(0.7, 1.0, panel.open) * (1.0 - mirror)
			+ reflection(panel.normal, panel.rough) * mirror * station_power
			+ as_web_gives(glow) * glow_strength * station_power);
}
