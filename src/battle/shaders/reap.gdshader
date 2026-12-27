shader_type canvas_item;
render_mode blend_premul_alpha;
// One flat sweep seen from the side: a wide band of force that runs round an ellipse from behind him, past the viewer, to the front.
// half: 0 draws the far side, 1 the near side. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float near = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, -p.x) ; // 0 behind him, +PI/2 nearest to us, PI in front
	if (a < 0.0) a += 6.28318;
	float go = 1.0 - pow(1.0 - clamp(prog * 3.4, 0.0, 1.0), 2.5);
	float head = mix(-0.2, 3.75, go);
	float tail = mix(-1.2, 3.9, smoothstep(0.30, 1.0, prog));
	float u = clamp((a - tail) / max(head - tail, 0.01), 0.0, 1.0);
	float n = texture(noise, vec2(a * 0.10 - t * 0.7 + seed, r * 2.1)).r;
	float m = texture(noise, vec2(a * 0.24 - t * 1.3, r * 5.0 - seed)).g;
	float s = n * 0.55 + m * 0.45;
	float w = (0.10 + 0.52 * smoothstep(0.35, 0.72, s)) * pow(u, 0.5) * pow(clamp((head - a) * 2.2, 0.0, 1.0), 0.6);
	float d = 0.94 - r; // the point of the blade runs on the outside
	float k = d / max(w, 0.001);
	float side = near > 0.5 ? step(0.0, p.y) : step(p.y, 0.0);
	float shape = smoothstep(-0.004, 0.012, d) * (1.0 - smoothstep(0.84, 1.0, k)) * step(a, head) * step(tail, a) * side;
	shape *= smoothstep(0.0, 1.1, (head - a) + (s - 0.5) * 2.2 + d * 0.8 - 0.1); // its front is a brush stroke, not an edge
	float core = 1.0 - smoothstep(0.0, 0.035 + 0.03 * u, d);
	float gold = 1.0 - smoothstep(0.03, 0.15, d + (m - 0.5) * 0.05);
	float groove = smoothstep(0.50, 0.43, m) * smoothstep(0.05, 0.2, d);
	float h = texture(noise, vec2(a * 0.5 - t * 2.0, r * 11.0 + seed)).r;
	float depth = smoothstep(0.02, 0.42, d + (n - 0.5) * 0.2);
	float ridge = pow(1.0 - abs(2.0 * smoothstep(0.30, 0.70, m) - 1.0), 6.0) * (0.35 + 0.65 * h);
	vec3 c = mix(col.rgb * vec3(0.62, 0.40, 0.45), vec3(0.055, 0.006, 0.012), clamp(depth * 0.92 + (0.5 - h) * 0.5, 0.0, 1.0));
	c += col.rgb * ridge * (0.75 - 0.35 * depth);
	c = mix(c, vec3(1.0, 0.56, 0.20), clamp(gold * (0.35 + 0.6 * h), 0.0, 1.0) * (1.0 - groove * 0.4));
	c = mix(c, vec3(1.0, 0.95, 0.86), core);
	float halo = exp(-abs(d) * 9.0) * step(a, head) * step(tail, a) * side * (1.0 - shape) * u * smoothstep(0.0, 0.8, head - a) * (1.0 - smoothstep(0.96, 1.0, r));
	COLOR = vec4(c * shape + col.rgb * halo * 0.5, shape * 0.96);
}
