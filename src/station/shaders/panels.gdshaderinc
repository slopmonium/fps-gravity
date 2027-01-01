// What a surface of the station is made of, before any light falls on it.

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
	vec3 normal; // In the space of the room.
	vec3 paint;
	float rough;
	float open; // 0 in the gaps between panels, where little light gets in.
	float lean; // How much the surface leans towards the usual light from above.
};

Panel panel_at(vec2 uv, vec3 facing) {
	Panel panel = Panel(facing, colour, roughness, 1.0, 0.0);
	if (tiled) {
		uv /= tile_size;
		vec3 mask = texture(tile_mask, uv).rgb;
		vec2 bump = texture(tile_normal, uv).rg * 2.0 - 1.0;
		vec3 side = abs(facing);
		vec3 along = side.x > max(side.y, side.z) ? vec3(0.0, 0.0, -1.0) : vec3(1.0, 0.0, 0.0);
		vec3 up = side.y > max(side.x, side.z) ? vec3(0.0, 0.0, -1.0) : vec3(0.0, 1.0, 0.0);
		panel.normal = normalize(facing + along * bump.x - up * bump.y);
		panel.lean = bump.y * -0.35 + bump.x * 0.2;
		panel.open = mask.r;
		panel.rough = clamp(1.0 - mask.g * 1.15, 0.1, 1.0);
		panel.paint = mix(colour * (0.9 + 0.2 * mask.g), accent, mask.b) * mix(seam, 1.0, panel.open);
	}
	return panel;
}
