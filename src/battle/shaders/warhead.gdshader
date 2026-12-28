shader_type canvas_item;
render_mode blend_premul_alpha;
// A half sphere of raging light standing on the ground. The bottom of the square is a little below the ground line at floor_y.
// front 0: the inside, seen behind whoever is caught in it; 1: the skin of it, in front of them. size 0..1: how far it has grown.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float size = 1.0;
uniform float front = 0.0;
uniform float rage = 0.0; // the closer to the end, the whiter
uniform float floor_y = 0.80;
void fragment() {
	vec2 p = vec2((UV.x - 0.5) * 2.0, (floor_y - UV.y) * 2.0) / 0.80; // 1 = the edge of the dome when it is full
	vec2 q = p / max(size, 0.001);
	float r = length(q);
	float foot = length(vec2(q.x, q.y / 0.20)); // where it stands, an ellipse lies on the floor
	bool inside = q.y >= 0.0 ? r < 1.0 : foot < 1.0;
	float a = atan(p.y, p.x) / 6.28318;
	float torn = (texture(noise, vec2(a * 6.0 + t * 0.25 + seed, t * 0.7)).r - 0.5) * 0.07; // its skin is never still
	r *= 1.0 + torn;
	inside = q.y >= 0.0 ? r < 1.0 : foot < 1.0;
	float edge = q.y >= 0.0 ? r : foot;
	// the skin of the ball, turned and running upwards
	float z = sqrt(max(1.0 - min(r * r, 1.0), 0.0));
	vec2 s = vec2(atan(q.x, z + 0.05) * 0.55, asin(clamp(q.y, -1.0, 1.0)) * 0.55);
	float w = texture(noise, s * 0.6 + vec2(t * 0.10 + seed, -t * 0.22)).r;
	float n = texture(noise, s * 1.1 + vec2(w * 0.35 + t * 0.16, -t * 0.42)).g;
	float m = texture(noise, s * 2.3 - vec2(w * 0.4 + seed, t * 0.75)).r;
	float veins = 1.0 - abs(n * 0.6 + m * 0.4 - 0.5) * 2.0;
	float fil = smoothstep(0.86, 0.985, veins);
	float broad = smoothstep(0.62, 0.95, veins);
	float rim = pow(clamp(edge, 0.0, 1.0), 6.0);
	float line = smoothstep(0.968, 0.980, edge) * (1.0 - smoothstep(0.988, 1.0, edge));
	vec3 deep = col.rgb * vec3(0.42, 0.07, 0.09);
	vec3 red = col.rgb * vec3(0.92, 0.30, 0.26);
	vec3 gold = vec3(1.0, 0.70, 0.27);
	vec3 white = vec3(1.0, 0.96, 0.86);
	vec4 o = vec4(0.0);
	if (inside) {
		float al = 1.0 - smoothstep(0.985, 1.0, edge);
		if (front < 0.5) {
			// inside: white hot at the ground in the middle, gold, orange, dark red under the skin, in flat bands with licking borders
			float heat = 1.12 - length(vec2(q.x * 0.95, q.y * 1.05)) + (n - 0.5) * 0.55 + (m - 0.5) * 0.25 + rage * 0.55;
			vec3 c = mix(deep, red, smoothstep(0.16, 0.22, heat));
			c = mix(c, col.rgb, smoothstep(0.38, 0.45, heat));
			c = mix(c, gold, smoothstep(0.60, 0.68, heat));
			c = mix(c, white, smoothstep(0.84, 0.95, heat));
			o = vec4(c, 1.0) * al;
		} else {
			vec3 c = mix(red, gold, broad) * broad * 0.30 + mix(gold, white, 0.6) * fil * 0.85 + mix(gold, white, 0.4) * rim * 0.55 + white * line * 1.1;
			o = vec4(c, clamp(fil * 0.5 + rim * 0.35 + line, 0.0, 1.0)) * al;
		}
	} else if (front < 0.5) {
		// flares that leap off it, and the glow round it
		float out_ = edge - 1.0;
		float tongues = texture(noise, vec2(a * 5.0 + seed, out_ * 0.5 - t * 0.9)).r * 0.6 + texture(noise, vec2(a * 11.0 - t * 0.2, out_ * 0.8 - t * 1.4)).g * 0.4;
		float lick = (1.0 - smoothstep(0.0, 0.015, out_ - 0.24 * pow(max(tongues - 0.30, 0.0) * 1.7, 1.6))) * step(0.0, q.y);
		vec3 c = mix(red, gold, 1.0 - smoothstep(0.0, 0.07, out_));
		float glow = exp(-max(out_, 0.0) * (q.y >= 0.0 ? 7.0 : 3.0)) * 0.55;
		vec2 e = abs(UV * 2.0 - 1.0);
		glow *= (1.0 - smoothstep(0.75, 1.0, e.x)) * (1.0 - smoothstep(0.75, 1.0, e.y));
		o = vec4(c * lick + col.rgb * glow * (1.0 - lick), lick);
	}
	COLOR = o * COLOR.a;
}
