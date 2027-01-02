// A surface that lamps shine on while the game runs: robots, the rifle, and on computers the whole station.
// Shaders that define STICKER first draw stickers instead.

#include "panels.gdshaderinc"
#ifdef STICKER
#include "stickers.gdshaderinc"
#endif

const float DULL = 0.05; // What reflectivity is for things that are not made of metal.
const float POLISHED = 0.6;

global uniform float station_power; // 1 is normal, lower when the lights fail.

void vertex() {
#ifdef STICKER
	VERTEX = raised(VERTEX, (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz);
#endif
}

void fragment() {
#ifdef STICKER
	Panel panel = Panel(NORMAL, colour, roughness, reflectivity, 1.0);
	ALPHA = sticker_at(UV, TANGENT, BINORMAL, panel);
#else
	Panel panel = panel_at(UV, NORMAL, TANGENT, BINORMAL, COLOR.r);
#endif
	NORMAL = panel.normal;
	ALBEDO = panel.paint;
	ROUGHNESS = panel.rough;
	METALLIC = clamp((panel.mirror - DULL) / (POLISHED - DULL), 0.0, 1.0);
	AO = mix(0.5, 1.0, panel.open);
	AO_LIGHT_AFFECT = 0.5;
	EMISSION = glow * glow_strength * station_power;
}
