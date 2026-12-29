shader_type canvas_item;
render_mode blend_premul_alpha;
// A star strikes the ground: a white heart, a crown of splinters thrown up and outwards, a torn ring racing along the floor, and the floor glowing where it hit. The ground line lies at UV.y 0.75. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float seed = 0.0;
uniform float strength = 1.0;
uniform float air = 0.0; // 1: it breaks on something held up, not on the floor
float hash(float n) { return fract(sin(n * 91.7 + seed * 57.0) * 4375.5); }
float crown(vec2 p, float cells, float shift, float g, float reach) {
	float a = atan(p.x, -p.y); // 0 is straight up
	float r = length(p);
	float s = 0.0;
	for (int k = -1; k <= 1; k++) {
		float id = floor(a * cells / 3.0 + shift) + float(k);
		float mid = (id + 0.5 - shift + (hash(id + shift * 9.0) - 0.5) * 0.7) * 3.0 / cells;
		if (abs(mid) > 1.38) continue;
		float len = reach * (0.35 + 0.65 * hash(id + 3.1 + shift)) * mix(1.0, 0.72, abs(mid) / 1.4);
		float tip = len * g;
		float root = len * pow(prog, 0.9) * 0.92;
		float u = clamp((r - root) / max(tip - root, 0.001), 0.0, 1.0);
		float w = 0.030 * (1.0 - u) * (0.5 + hash(id + 7.7)) * smoothstep(0.0, 0.25, u + 0.12);
		float off = abs(sin(a - mid)) * r;
		s = max(s, (1.0 - smoothstep(w * 0.45, w + 0.004, off)) * step(root, r) * step(r, tip));
	}
	return s;
}
void fragment() {
	vec2 p = (UV - vec2(0.5, 0.75)) * 2.0;
	float g = 1.0 - pow(1.0 - prog, 3.4);
	float up = 1.0 - smoothstep(-0.02, 0.05, p.y);
	float s = max(crown(p, 15.0, 0.0, g, 1.25), crown(p, 23.0, 0.37, g, 0.72) * 0.8) * up;
	s *= 1.0 - smoothstep(0.55, 1.0, prog);
	vec2 q = vec2(p.x, p.y / 0.27);
	float r = length(q);
	float n = texture(noise, vec2(atan(q.y, q.x) / 6.28318 * 4.0 + seed, prog * 0.4)).r;
	float d = r - g * 0.90 + (n - 0.5) * 0.16;
	float ring = (1.0 - smoothstep(0.0, mix(0.09, 0.022, g), abs(d))) * (1.0 - smoothstep(0.25, 0.8, prog));
	float skirt = smoothstep(-0.55, 0.0, d) * (1.0 - smoothstep(0.0, 0.05, d)) * (1.0 - smoothstep(0.1, 0.6, prog)) * smoothstep(0.3, 0.7, n);
	float scar = exp(-r * 3.4) * (1.0 - smoothstep(0.2, 1.0, prog)) * (0.55 + 0.9 * n);
	float first = 1.0 - smoothstep(0.0, 0.22, prog);
	float heart = exp(-length(p * vec2(1.0, 1.5) + vec2(0.0, 0.03)) * 8.0) * first * 1.7;
	float flare = exp(-abs(p.x) * mix(26.0, 90.0, prog * 4.0)) * exp(-max(-p.y, 0.0) * 1.9) * up * first;
	float edge = (1.0 - smoothstep(0.86, 1.0, abs(p.x))) * smoothstep(0.0, 0.08, UV.y);
	ring *= 1.0 - air;
	skirt *= 1.0 - air;
	scar *= 1.0 - air;
	vec3 c = mix(col.rgb, vec3(1.0), 0.62 * pow(1.0 - prog, 2.0)) * s;
	c += mix(col.rgb, vec3(1.0), 0.25) * ring * 0.8 + col.rgb * skirt * 0.45 + col.rgb * scar * 0.9;
	c += mix(col.rgb, vec3(1.0), 0.6) * (heart * 0.8 + flare * 0.7);
	COLOR = vec4(c * edge * strength, clamp(s * 0.5 + ring * 0.3 + heart * 0.4, 0.0, 1.0) * edge * strength);
}
