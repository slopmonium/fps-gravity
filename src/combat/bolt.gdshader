shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, skip_vertex_transform;
// A bolt of energy: a hot core in a coloured glow, with a tail that gets thin. The origin is its
// head, and the Y axis of its transform reaches from the tail to there. The mesh, a capsule whose
// straight part is 1 m long, only wraps the glow. The colour is mixed in rather than added, as
// added light can't be seen on the bright walls.

uniform vec3 colour : source_color = vec3(1.0, 0.08, 0.3);
uniform vec3 heat : source_color = vec3(1.0, 0.82, 0.88);
uniform float brightness = 1.5; // Above 1, it shines on what is dark around it.
uniform float radius = 0.17; // Of the glow at the head. The same as that of the mesh.
uniform float core = 0.2; // Share of the radius.
uniform float tail = 0.25; // Share of the radius that is left at the end.
uniform vec2 fade = vec2(0.5, 3.0); // Metres from the eye, so that no bolt fills the view.

varying flat vec3 tip;
varying flat vec3 end;

void vertex() {
	vec3 along = normalize(MODEL_MATRIX[1].xyz);
	vec3 head = MODEL_MATRIX[3].xyz;
	vec3 back = head - MODEL_MATRIX[1].xyz;
	float straight = clamp(VERTEX.y, -0.5, 0.5);
	vec3 place = mix(back, head, straight + 0.5) + along * (VERTEX.y - straight)
			+ normalize(MODEL_MATRIX[0].xyz) * VERTEX.x + normalize(MODEL_MATRIX[2].xyz) * VERTEX.z;
	VERTEX = (VIEW_MATRIX * vec4(place, 1.0)).xyz;
	tip = (VIEW_MATRIX * vec4(head, 1.0)).xyz;
	end = (VIEW_MATRIX * vec4(back, 1.0)).xyz;
}

// How far outside the glow the line of sight passes: 0 in the middle, 1 at the rim.
float rim(vec2 place, float share) {
	return length(place) / (radius * mix(tail, 1.0, share));
}

void fragment() {
	// Look along the line of sight: what is left of the bolt is a flat line, and the nearest
	// place on it is easy to find.
	vec3 sight = normalize(VERTEX);
	vec3 right = normalize(cross(sight, vec3(0.0, 1.0, 0.001)));
	mat3 flat_view = mat3(right, cross(right, sight), sight);
	vec2 from = (end * flat_view).xy;
	vec2 to = (tip * flat_view).xy;
	vec2 line = to - from;
	float share = clamp(-dot(from, line) / max(dot(line, line), 1e-6), 0.0, 1.0);
	float out_there = rim(from + line * share, share);
	// The head covers the tail when the bolt comes straight at the eye.
	float at_head = rim(to, 1.0);
	share = at_head < out_there ? 1.0 : share;
	out_there = min(at_head, out_there);

	float hot = 1.0 - smoothstep(core * 0.5, core * 1.5, out_there);
	float body = 1.0 - smoothstep(0.4, 1.0, out_there);
	ALBEDO = mix(colour, heat, hot) * brightness;
	ALPHA = body * smoothstep(0.0, 0.5, share) * smoothstep(fade.x, fade.y, length(VERTEX));
}
