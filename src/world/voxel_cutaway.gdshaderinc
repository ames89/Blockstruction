// Shared by the two voxel shaders. A cone from the camera to the player is
// dithered away: discard keeps the material opaque, so there is no sorting and
// it stays cheap on phones.
uniform sampler2D atlas : source_color, filter_nearest;
uniform vec3 cut_target;
uniform float cut_floor;
uniform float cut_radius = 0.0;
uniform float cut_margin;
uniform float cut_face_margin;
uniform float soft_edge;
uniform float min_alpha;

varying vec3 world_pos;
varying flat vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = mat3(MODEL_MATRIX) * NORMAL;
}

float bayer2(vec2 p) {
	p = mod(floor(p), 2.0); // small numbers: phones may lack precision
	return fract(p.x * 0.5 + p.y * p.y * 0.75);
}

bool is_cut(vec3 camera, vec2 pixel) {
	// The floor stays; so does everything when there is no cutaway.
	if (cut_radius <= 0.0 || world_pos.y <= cut_floor + 0.02) {
		return false;
	}
	// A face that the player is in front of cannot hide the player: a wall
	// beside them stays whole.
	if (dot(cut_target - world_pos, world_normal) > cut_face_margin) {
		return false;
	}
	vec3 axis = cut_target - camera;
	float axis_length = length(axis);
	if (axis_length < 0.01) {
		return false;
	}
	vec3 direction = axis / axis_length;
	float along = dot(world_pos - camera, direction);
	if (along <= 0.0 || along >= axis_length - cut_margin) {
		return false;
	}
	float radius = cut_radius * along / axis_length;
	float off = length(world_pos - camera - direction * along);
	float alpha = max(min_alpha, smoothstep(radius * (1.0 - soft_edge), radius, off));
	float threshold = bayer2(pixel * 0.5) * 0.25 + bayer2(pixel);
	return alpha <= threshold + 0.001 && alpha < 1.0;
}
