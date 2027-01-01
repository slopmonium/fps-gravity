shader_type spatial;
render_mode ambient_light_disabled, specular_schlick_ggx;
// A surface of the station. Its light was baked in Blender; lamps in the game, such as muzzle flashes, add to it.

uniform vec3 colour : source_color = vec3(0.8);
uniform vec3 accent : source_color = vec3(0.8);
uniform vec3 glow : source_color = vec3(0.0);
uniform float glow_strength = 0.0;
uniform float roughness : hint_range(0.0, 1.0) = 0.5;
uniform float reflectivity : hint_range(0.0, 1.0) = 0.05;
uniform bool tiled = false;
uniform float tile_size = 4.0; // Metres.
uniform float seam : hint_range(0.0, 1.0) = 0.45; // How light the gaps between panels are.
uniform sampler2D tile_normal : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tile_mask : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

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
	vec3 normal = normalize(facing);
	vec3 paint = colour;
	float rough = roughness;
	float open = 1.0;
	float lean = 0.0;
	if (tiled) {
		vec2 uv = UV / tile_size;
		vec3 mask = texture(tile_mask, uv).rgb;
		vec2 bump = texture(tile_normal, uv).rg * 2.0 - 1.0;
		vec3 side = abs(normal);
		vec3 along = side.x > max(side.y, side.z) ? vec3(0.0, 0.0, -1.0) : vec3(1.0, 0.0, 0.0);
		vec3 up = side.y > max(side.x, side.z) ? vec3(0.0, 0.0, -1.0) : vec3(0.0, 1.0, 0.0);
		normal = normalize(normal + along * bump.x - up * bump.y);
		lean = bump.y * -0.35 + bump.x * 0.2;
		open = mask.r;
		rough = clamp(1.0 - mask.g * 1.15, 0.1, 1.0);
		paint = mix(colour * (0.9 + 0.2 * mask.g), accent, mask.b) * mix(seam, 1.0, open);
	}
	vec3 root = texture(light_map, UV2).rgb;
	vec3 light = root * root * brightest * (1.0 + lean) * station_power;
	float edge = pow(1.0 - clamp(dot(normal, normalize(eye - place)), 0.0, 1.0), 5.0);
	float mirror = (reflectivity + (1.0 - reflectivity) * edge * (1.0 - rough)) * open;
	ALBEDO = paint;
	ROUGHNESS = max(rough, 0.3);
	SPECULAR = 0.3;
	EMISSION = paint * light * mix(0.7, 1.0, open) * (1.0 - mirror)
			+ reflection(normal, rough) * mirror * station_power
			+ glow * glow_strength * station_power;
}
