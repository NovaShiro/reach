shader_type canvas_item;
render_mode blend_premul_alpha;
// One unbroken wall of black fire left by something flying to the right. The wind of it lays the flames back: every tongue curls over into a crescent.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float ratio = 4.0; // width over height
uniform float head = 0.0; // how far it has run, 0..1
uniform float tail = 0.0; // how far it has burnt out behind, 0..1
uniform float strong = 1.0;
float tongues(float x, float f, float s) { // steep in front, long and hollow behind
	float q = fract(x * f + s);
	return pow(q, 1.7) * (1.0 - smoothstep(0.90, 1.0, q));
}
void fragment() {
	float h = (0.88 - UV.y) / 0.88; // 0 on the ground, 1 at the top
	float x = UV.x * ratio;
	float up = max(h, 0.0);
	float n = texture(noise, vec2(x * 0.16 - t * 0.50 + seed, up * 0.35)).r;
	float m = texture(noise, vec2(x * 0.46 - t * 1.10 - seed, up * 0.9 - t * 0.35)).g;
	// a point high up belongs to a root further forward: that is what bends the tongues back
	float root = x + 0.95 * up * up + 0.18 * up + (n - 0.5) * 0.30;
	float u = root / ratio;
	float big = tongues(root, 1.15, -t * 0.80 + seed);
	float small = tongues(root + 0.31, 2.7, -t * 1.5 - seed);
	float near = smoothstep(tail - 0.02, tail + 0.30, u); // sinks as it burns out
	float tall = (0.30 + 0.46 * big + 0.16 * small + 0.20 * (m - 0.5)) * mix(0.72, 1.12, clamp(u / max(head, 0.05), 0.0, 1.0)) * strong * near;
	float ends = smoothstep(0.0, 0.05, u) * (1.0 - smoothstep(head - 0.03, head + 0.005, u));
	tall *= ends;
	float foot = -0.02 - 0.05 * m;
	float f = min((tall - h) / 0.20, (h - foot) / 0.05);
	float shape = smoothstep(0.0, 0.10, f) * step(0.012, tall);
	float rim = shape * (1.0 - smoothstep(0.06, 0.46, f + (m - 0.5) * 0.3));
	float vein = shape * smoothstep(0.045, 0.0, abs(m - 0.50 - 0.05 * sin(root * 6.0))) * 0.45 * smoothstep(0.3, 0.9, f);
	vec3 c = mix(vec3(0.010, 0.003, 0.008), col.rgb, clamp(smoothstep(0.1, 0.65, rim) + vein, 0.0, 1.0));
	c = mix(c, vec3(1.0, 0.80, 0.48), smoothstep(0.78, 1.0, rim) * 0.7);
	float halo = exp(-max(-f, 0.0) * 1.5) * (1.0 - shape) * step(0.012, tall) * smoothstep(0.0, 0.1, UV.y) * smoothstep(1.0, 0.92, UV.y);
	float on = (1.0 - smoothstep(0.90, 1.0, prog)) * smoothstep(0.0, 0.04, UV.x) * smoothstep(1.0, 0.97, UV.x);
	COLOR = vec4((c * shape + col.rgb * vec3(0.9, 0.35, 0.3) * halo * 0.4) * on, shape * 0.97 * on) * COLOR.a;
}
