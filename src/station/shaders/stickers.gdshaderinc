// Labels, screws and vents that lie on other surfaces. See art/tools/stickers.py for what the sheet holds.

uniform sampler2D sheet : hint_default_transparent, filter_linear_mipmap_anisotropic, repeat_disable;

// Where to draw a corner so that the surface beneath never shows through: a little closer to the eye, where it looks the
// same. Both places are in the same space, in metres.
vec3 raised(vec3 place, vec3 eye) {
	vec3 way = eye - place;
	return place + way * min(0.005, 0.04 / max(length(way), 0.001));
}

// How much of the sticker there is. Its rim stays sharp from close up, and gets soft far away.
float sticker_at(vec2 uv, vec3 right, vec3 up, inout Panel panel) {
	vec4 seen = texture(sheet, uv);
	vec2 bump = seen.rg * 2.0 - 1.0;
	panel.normal = normalize(panel.normal + right * bump.x + up * bump.y);
	panel.paint *= seen.b;
	float soft = max(fwidth(seen.a), 0.02);
	return smoothstep(0.5 - soft, 0.5 + soft, seen.a);
}
