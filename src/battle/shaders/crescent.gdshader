shader_type canvas_item;
render_mode blend_premul_alpha;
// A crescent of water thrown by a blade: it sweeps round, stands for a blink with a moonlit edge, and breaks into foam from its tail. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float reach = 2.05;
uniform float fat = 0.30;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float a = atan(p.y, p.x);
	float r = length(p);
	float go = 1.0 - pow(1.0 - clamp(prog * 2.6, 0.0, 1.0), 3.0);
	float head = mix(-reach, reach, go);
	float gone = mix(-reach - 0.4, reach + 0.5, smoothstep(0.34, 1.0, prog));
	float u = clamp((a + reach) / (2.0 * reach), 0.0, 1.0);
	float thick = fat * pow(sin(u * 3.14159), 0.8) * (0.55 + 0.45 * go);
	float outer = 0.84 + 0.05 * prog;
	float n = texture(noise, vec2(a * 0.42 - t * 0.9 + seed, r * 0.8)).r;
	float m = texture(noise, vec2(a * 1.3 - t * 1.7, r * 2.2 - seed)).g;
	float inside = (outer - r) / max(thick, 0.001); // 0 at the edge, 1 at the hollow side
	float eat = smoothstep(gone - 0.5, gone + 0.7, a);
	float torn = inside + (m - 0.5) * (0.45 + 1.3 * (1.0 - eat)) + (1.0 - eat) * 0.5;
	float body = smoothstep(-0.03, 0.03, inside) * (1.0 - smoothstep(0.86, 1.0, torn)) * step(abs(a), reach) * (1.0 - smoothstep(head - 0.03, head, a)) * smoothstep(0.02, 0.15, eat);
	float rim = 1.0 - smoothstep(0.0, 0.16, inside);
	float stripe = smoothstep(0.55, 0.68, n * 0.55 + m * 0.5);
	float lace = smoothstep(0.55, 0.95, torn) * smoothstep(0.35, 0.6, m);
	vec3 c = mix(col.rgb * 0.95, vec3(0.012, 0.018, 0.085), smoothstep(0.1, 0.6, inside));
	c += vec3(0.9, 0.95, 1.0) * (rim * 1.2 + stripe * 0.45 + lace * 0.9);
	float glow = exp(-abs(r - outer) * 11.0) * step(abs(a), reach) * (1.0 - smoothstep(head - 0.05, head + 0.05, a)) * eat * (1.0 - smoothstep(0.9, 1.0, r));
	float drops = step(0.735, texture(noise, vec2(a * 2.4 + seed, r * 2.4 - prog * 0.9)).g) * smoothstep(0.86, 0.9, r) * (1.0 - smoothstep(0.94, 1.0, r)) * eat * step(a, head);
	COLOR = vec4(c * body + col.rgb * glow * 0.75 + vec3(0.8, 0.9, 1.0) * drops, clamp(body * 0.96 + drops, 0.0, 1.0));
}
