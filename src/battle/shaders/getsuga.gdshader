shader_type canvas_item;
render_mode blend_premul_alpha;
// A crescent of black fire flying to the right. The heart is black, the edge burns, tongues of it tear off behind. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float gone = 0.0; // 0 whole .. 1 burnt away
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float y = p.y / 0.93;
	float in_y = max(1.0 - y * y, 0.0);
	float bow = 0.80 - 1.15 * y * y; // where the cutting edge is
	float d = bow - p.x; // how far behind the edge
	float n = texture(noise, vec2(p.x * 0.30 + t * 1.5 + seed, p.y * 0.62 + seed)).r;
	float m = texture(noise, vec2(p.x * 0.75 + t * 2.7, p.y * 1.7 - seed)).g;
	float tongue = pow(smoothstep(0.30, 0.78, n * 0.62 + m * 0.42), 1.4);
	float w = pow(in_y, 0.62) * (0.26 + 1.15 * tongue);
	float k = d / max(w, 0.001);
	float shape = smoothstep(-0.012, 0.012, d + (m - 0.5) * 0.02) * (1.0 - smoothstep(0.80, 1.0, k + (m - 0.5) * 0.35)) * step(0.004, in_y);
	shape *= smoothstep(gone * 1.25 - 0.2, gone * 1.25, n * 0.6 + m * 0.5);
	float lead = exp(-abs(d) * 26.0) * smoothstep(0.0, 0.12, in_y);
	float lick = smoothstep(0.52, 0.86, k + (m - 0.5) * 0.5) * shape;
	float vein = smoothstep(0.06, 0.0, abs(n - 0.52)) * shape * smoothstep(0.02, 0.2, d) * 0.55;
	vec3 fire = mix(col.rgb * vec3(0.75, 0.22, 0.25), col.rgb * 1.2, lick);
	vec3 c = vec3(0.012, 0.004, 0.010) * shape + fire * (lick * 0.95 + vein) + mix(col.rgb * 1.3, vec3(1.0, 0.93, 0.80), smoothstep(0.55, 1.0, lead)) * lead * (1.0 - gone);
	float halo = exp(-max(-d, 0.0) * 9.0) * exp(-max(k - 0.9, 0.0) * 2.4) * pow(in_y, 0.8) * (1.0 - shape);
	halo *= (1.0 - smoothstep(0.86, 1.0, abs(p.x))) * (1.0 - gone);
	float al = clamp(shape * 0.97 + lead * 0.8, 0.0, 1.0);
	float on = smoothstep(0.0, 0.05, prog) * (1.0 - smoothstep(0.92, 1.0, prog));
	COLOR = vec4((c + col.rgb * vec3(0.85, 0.30, 0.28) * halo * 0.55) * on, al * on) * COLOR.a;
}
