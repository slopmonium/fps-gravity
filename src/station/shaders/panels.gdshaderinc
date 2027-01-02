// What a surface of the station is made of, before any light falls on it.

#include "finish.gdshaderinc"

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

struct Panel {
	vec3 normal; // In the same space as the ways that were given.
	vec3 paint;
	float rough;
	float mirror; // How much it reflects when seen from the front.
	float open; // 0 in the gaps between panels, where little light gets in.
};

// `right` and `up` are the ways in which the two parts of `uv` grow, which is in metres.
// `edge` is 1 on rounded edges.
Panel panel_at(vec2 uv, vec3 facing, vec3 right, vec3 up, float edge) {
	Panel panel = Panel(facing, colour, roughness, reflectivity, 1.0);
	if (tiled) {
		vec3 mask = texture(tile_mask, uv / tile_size).rgb;
		vec2 bump = texture(tile_normal, uv / tile_size).rg * 2.0 - 1.0;
		panel.normal += right * bump.x + up * bump.y;
		panel.open = mask.r;
		panel.rough = clamp(1.0 - mask.g * 1.15, 0.1, 1.0);
		panel.paint = mix(colour * (0.9 + 0.2 * mask.g), accent, mask.b) * mix(seam, 1.0, panel.open);
	}
	Grain close = grain_at(uv, edge);
	panel.normal = normalize(panel.normal + right * close.bump.x + up * close.bump.y);
	panel.rough = clamp(panel.rough + close.rough, 0.05, 1.0);
	panel.paint = mix(panel.paint * close.shade, as_web_shows(BARE), close.bare);
	panel.mirror = mix(panel.mirror, BARE_REFLECTIVITY, close.bare);
	return panel;
}
