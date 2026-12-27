shader_type canvas_item;
render_mode blend_premul_alpha;
// A crescent of pure force flying to the right, drawn in strokes: a white cutting edge, gold behind it, then blood red torn into long
// splinters that lag behind. prog 0..1, gone 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float gone = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float y = p.y / 0.94;
	float in_y = max(1.0 - y * y, 0.0);
	float bow = 0.86 - 1.05 * y * y;
	float d = bow - p.x;
	float n = texture(noise, vec2(d * 0.085 - t * 0.8 + seed, y * 1.35 + seed)).r; // long strokes along the flight
	float m = texture(noise, vec2(d * 0.16 - t * 1.4, y * 3.6 - seed)).g;
	float h = texture(noise, vec2(d * 0.30 - t * 2.0, y * 9.0 + seed)).r; // the hairs of the brush
	float s = n * 0.52 + m * 0.34 + h * 0.14;
	float w = pow(in_y, 0.6) * (0.30 + 1.15 * pow(smoothstep(0.38, 0.72, s), 1.5));
	float k = d / max(w, 0.001);
	float shape = smoothstep(-0.006, 0.008, d) * (1.0 - smoothstep(0.72, 1.0, k + (h - 0.5) * 0.3)) * step(0.004, in_y);
	shape *= smoothstep(gone * 1.3 - 0.16, gone * 1.3, s + 0.18 * (1.0 - abs(y)));
	float core = 1.0 - smoothstep(0.0, 0.040 * pow(in_y, 0.5) + 0.003, d);
	float gold = exp(-max(d - 0.02, 0.0) * 13.0);
	float depth = smoothstep(0.02, 0.62, d + (n - 0.5) * 0.35);
	float ridge = pow(1.0 - abs(2.0 * smoothstep(0.30, 0.70, m) - 1.0), 6.0) * (0.35 + 0.65 * h); // bright lines between the strokes
	vec3 c = mix(col.rgb * vec3(0.62, 0.40, 0.45), vec3(0.055, 0.006, 0.012), clamp(depth * 0.92 + (0.5 - h) * 0.5, 0.0, 1.0));
	c += col.rgb * ridge * (0.75 - 0.35 * depth);
	c = mix(c, vec3(1.0, 0.56, 0.20), clamp(gold * (0.55 + 0.6 * h), 0.0, 1.0));
	c = mix(c, vec3(1.0, 0.95, 0.86), core);
	float halo = exp(-abs(d) * 7.5) * pow(in_y, 0.8) * (1.0 - shape) * (1.0 - gone) * (1.0 - smoothstep(0.88, 1.0, abs(p.x)));
	float on = smoothstep(0.0, 0.04, prog) * (1.0 - smoothstep(0.93, 1.0, prog));
	COLOR = vec4((c * shape + col.rgb * halo * 0.6) * on, shape * 0.97 * on) * COLOR.a;
}
