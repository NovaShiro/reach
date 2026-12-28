shader_type canvas_item;
render_mode blend_premul_alpha;
// Amakaze's seal, laid over the floor between five pins: a five-pointed star drawn from pin to pin, two rings with old letters between them, and in
// the middle the crest of her house, a falcon with open wings over a gunsight. The pins stand at 0.80 of the half width divided by 1.12.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float draw = 0.0; // 0..1 the star runs from pin to pin, then the rings close, then the crest
uniform float heat = 0.0;
uniform float fade = 1.0;
const float TAU_ = 6.28318;
float seg(vec2 p, vec2 a, vec2 b) { vec2 q = p - a; vec2 e = b - a; return length(q - e * clamp(dot(q, e) / max(dot(e, e), 0.00001), 0.0, 1.0)); }
float ink(float d, float w) { return 1.0 - smoothstep(w * 0.55, w, d); }
float hash(float n) { return fract(sin(n * 91.7 + 3.1) * 4375.5); }
vec2 pin(int k) { float a = -TAU_ / 4.0 + float(k) * TAU_ / 5.0; return vec2(cos(a), sin(a)) * 0.80; }
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * 1.12;
	float r = length(p);
	float star = clamp(draw / 0.55, 0.0, 1.0);
	float ring = clamp((draw - 0.30) / 0.45, 0.0, 1.0);
	float mark = clamp((draw - 0.65) / 0.35, 0.0, 1.0);
	float lines = 0.0;
	float near = 9.0;
	float spark_ = 0.0;
	float pins = 0.0;
	for (int k = 0; k < 5; k++) {
		vec2 a = pin(k);
		vec2 b = pin(k + 2 > 4 ? k - 3 : k + 2);
		vec2 c = pin(k + 1 > 4 ? 0 : k + 1);
		vec2 e = mix(a, b, star);
		float d = seg(p, a, e);
		near = min(near, d);
		vec2 side = normalize(vec2(-(b - a).y, (b - a).x)) * 0.030;
		lines = max(lines, max(ink(d, 0.013), ink(seg(p, a + side, e + side), 0.006) * 0.8));
		spark_ += exp(-length(p - e) * 34.0) * step(0.001, star) * (1.0 - step(0.999, star)); // the running end of every line
		float dc = seg(p, a, mix(a, c, ring)); // the five sides round it
		lines = max(lines, ink(dc, 0.007) * 0.75);
		near = min(near, dc + 0.03);
		float dp = length(p - a);
		pins = max(pins, max(ink(abs(dp - 0.085), 0.012), ink(abs(dp - 0.055), 0.007)));
		near = min(near, dp * 0.6);
	}
	// rings, and the letters between them, creeping round
	float ang = atan(p.y, p.x) / TAU_ + 0.5;
	float five = abs(fract(ang * 5.0 + 0.25) - 0.5) * 2.0; // closes from every pin at once
	float shown = 1.0 - smoothstep(ring * 1.05 - 0.03, ring * 1.05, 1.0 - five);
	float rings = max(ink(abs(r - 1.045), 0.014), max(ink(abs(r - 0.905), 0.010), ink(abs(r - 0.455), 0.009) * mark)) * max(shown, step(r, 0.6));
	float cell = fract(ang + t * 0.02) * 30.0;
	float id = floor(cell);
	vec2 g = vec2((fract(cell) - 0.5) * 0.20, r - 0.975);
	float h1 = hash(id + 7.0);
	float h2 = hash(id * 3.0 + 1.0);
	float x0 = -0.022 + 0.022 * step(0.5, h1);
	float s = seg(g, vec2(x0, -0.040), vec2(x0, 0.040));
	s = min(s, seg(g, vec2(-0.025, 0.036 - 0.05 * h1), vec2(0.030, 0.010 - 0.04 * h2)));
	s = min(s, seg(g, vec2(0.030, 0.036 * (h2 * 2.0 - 1.0)), vec2(-0.010, -0.036 * (h1 * 2.0 - 1.0))));
	rings = max(rings, ink(s, 0.0085) * shown);
	// the falcon
	vec2 f = vec2(abs(p.x), p.y) / 0.46; // both halves alike
	float w = 9.0;
	w = min(w, seg(f, vec2(0.0, -0.30), vec2(0.0, 0.34)) - 0.055 + 0.05 * abs(f.y + 0.05)); // body
	w = min(w, length(f - vec2(0.0, -0.42)) - 0.085); // head
	w = min(w, seg(f, vec2(0.05, -0.16), vec2(0.46, -0.52)) - 0.035); // the arm of the wing
	w = min(w, seg(f, vec2(0.46, -0.52), vec2(0.88, -0.34)) - 0.022);
	for (int k = 0; k < 6; k++) { // feathers
		float u = float(k) / 5.0;
		vec2 a = u < 0.5 ? mix(vec2(0.10, -0.18), vec2(0.46, -0.50), u * 2.0) : mix(vec2(0.46, -0.50), vec2(0.86, -0.36), u * 2.0 - 1.0);
		w = min(w, seg(f, a, a + vec2(0.05 + 0.07 * u, 0.40 + 0.18 * sin(u * 3.14))) - 0.030);
	}
	w = min(w, seg(f, vec2(0.0, 0.30), vec2(0.15, 0.66)) - 0.030); // tail
	w = min(w, seg(f, vec2(0.0, 0.30), vec2(0.0, 0.72)) - 0.030);
	float bird = 1.0 - smoothstep(0.0, 0.030, w);
	lines *= 1.0 - mark * (1.0 - smoothstep(0.44, 0.45, r)); // the star stops at the crest
	near = mix(near, 9.0, mark * (1.0 - smoothstep(0.40, 0.45, r)));
	bird *= smoothstep(0.0, 1.0, mark * 1.6 - 0.6 * length(f));
	float all_ = max(max(lines, rings), max(pins * smoothstep(0.0, 0.06, draw), bird));
	float n = texture(noise, p * 0.6 + vec2(seed, t * 0.3)).r;
	float m = texture(noise, p * 1.7 - vec2(t * 0.2, seed)).g;
	float edge = 1.0 - smoothstep(1.05, 1.11, r);
	float glow = (exp(-near * 13.0) * 0.55 * smoothstep(0.0, 0.2, draw) + exp(-r * 3.0) * mark * 0.45 + heat * (0.15 + 0.45 * n) * 0.45) * edge;
	float disc = (1.0 - smoothstep(1.035, 1.055, r)) * ring * (0.50 + 0.40 * heat);
	float vein = n * 0.6 + m * 0.4;
	vec3 floor_ = mix(vec3(0.050, 0.010, 0.014), mix(mix(col.rgb * vec3(0.40, 0.06, 0.08), col.rgb * vec3(0.85, 0.42, 0.40), smoothstep(0.42, 0.46, vein)), col.rgb, smoothstep(0.58, 0.62, vein)), heat * 0.95);
	vec3 hot = mix(mix(col.rgb, vec3(1.0, 0.78, 0.42), 0.55), vec3(1.0, 0.97, 0.88), 0.20 + 0.80 * heat);
	vec3 c = floor_ * disc * (1.0 - all_) + hot * all_ + col.rgb * glow * (1.0 - all_) + vec3(1.0, 0.95, 0.8) * spark_ * 1.4;
	COLOR = vec4(c, clamp(all_ + disc * (1.0 - all_) + glow * 0.25 + spark_ * 0.5, 0.0, 1.0)) * fade * COLOR.a;
}
