shader_type canvas_item;
render_mode blend_premul_alpha;
// Black flames leaping from the ground, burning red along every edge. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
void fragment() {
	float up = 1.0 - UV.y;
	float x = UV.x * 2.0 - 1.0;
	float n = texture(noise, vec2(UV.x * 0.55 + seed, UV.y * 0.55 + t * 1.25)).r;
	float m = texture(noise, vec2(UV.x * 1.5 - seed, UV.y * 1.2 + t * 2.1)).g;
	float high = smoothstep(0.0, 0.16, prog) * (1.0 - 0.45 * smoothstep(0.45, 1.0, prog));
	x += (texture(noise, vec2(up * 0.5 - t * 0.8, seed)).r - 0.5) * 0.5 * up;
	float u = up / max(high, 0.02);
	float w = 0.86 * pow(max(1.0 - u, 0.0), 0.72) * (0.72 + 0.28 * smoothstep(0.0, 0.12, up));
	float f = w - abs(x) + (n - 0.52) * 0.95 * (0.35 + u) + (m - 0.5) * 0.42 * u;
	f -= smoothstep(0.55, 1.0, prog) * (0.35 + 0.8 * n);
	float shape = smoothstep(0.0, 0.035, f) * step(u, 1.25);
	float rim = shape * (1.0 - smoothstep(0.04, 0.24, f));
	float hot = shape * (1.0 - smoothstep(0.0, 0.07, f));
	float vein = smoothstep(0.05, 0.0, abs(m - 0.5)) * shape * 0.35;
	float halo = exp(min(f, 0.0) * 6.5) * (1.0 - shape);
	vec3 c = vec3(0.012, 0.004, 0.010) * shape + mix(col.rgb * vec3(0.8, 0.22, 0.25), col.rgb * 1.2, rim) * (rim + vein) + vec3(1.0, 0.85, 0.6) * hot * 0.8;
	float edge = (1.0 - smoothstep(0.82, 1.0, abs(UV.x * 2.0 - 1.0))) * smoothstep(0.0, 0.05, up) * (1.0 - smoothstep(0.9, 1.0, up));
	float on = edge * (1.0 - smoothstep(0.86, 1.0, prog));
	COLOR = vec4((c + col.rgb * vec3(0.9, 0.3, 0.28) * halo * 0.5) * on, shape * 0.95 * on) * COLOR.a;
}
