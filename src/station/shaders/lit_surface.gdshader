shader_type spatial;
render_mode specular_schlick_ggx;
// A surface of the station for computers, where the lamps of the room shine on it while the game runs.

#include "panels.gdshaderinc"

const float DULL = 0.05; // What reflectivity is for things that are not made of metal.
const float POLISHED = 0.6;

global uniform float station_power; // 1 is normal, lower when the lights fail.

varying vec3 facing;

void vertex() {
	facing = NORMAL;
}

void fragment() {
	Panel panel = panel_at(UV, normalize(facing));
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(panel.normal, 0.0)).xyz);
	ALBEDO = panel.paint;
	ROUGHNESS = panel.rough;
	METALLIC = clamp((reflectivity - DULL) / (POLISHED - DULL), 0.0, 1.0);
	AO = mix(0.5, 1.0, panel.open);
	AO_LIGHT_AFFECT = 0.5;
	EMISSION = glow * glow_strength * station_power;
}
