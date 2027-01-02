// Turns a square to the camera, with its top as far up as the effect's own "up" is.

// How far it is drawn in front of where it is, in parts of its size. Keeps it out of walls.
uniform float nearer = 0.4;

// Also tells how far above its middle the corner is, in parts of its size.
vec3 facing(vec2 corner, mat4 model, mat4 eye, vec3 eye_at, out float height) {
	vec3 middle = model[3].xyz;
	float size = length(model[0].xyz);
	vec3 to_eye = eye_at - middle;
	float far = length(to_eye);
	to_eye /= far;
	vec3 up = normalize(model[1].xyz) + eye[1].xyz * 0.1;
	vec3 right = normalize(cross(up, to_eye));
	up = cross(to_eye, right);
	vec3 world = middle + (right * corner.x + up * corner.y) * size + to_eye * min(nearer * size, far * 0.5);
	height = dot(world - middle, normalize(model[1].xyz)) / size;
	return (inverse(model) * vec4(world, 1.0)).xyz;
}

vec2 turned(vec2 corner, float angle) {
	float c = cos(angle);
	float s = sin(angle);
	return vec2(corner.x * c - corner.y * s, corner.x * s + corner.y * c);
}
