shader_type canvas_item;
render_mode blend_premul_alpha;
// One thread of light. UV.x runs along it, UV.y across. head: how far it has been drawn; gone: 0 whole .. 1 burnt away, from the place "cut" to both ends.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float len = 12.0; // length in widths
uniform float head = 1.0;
uniform float tail = 0.0;
uniform float gone = 0.0;
uniform float cut = 0.5;
uniform float heat = 0.0; // 0 at rest .. 1 pulled tight
uniform float thin = 0.085;
void fragment() {
	float x = UV.x * len;
	float y = abs(UV.y * 2.0 - 1.0);
	float n = texture(noise, vec2(x * 0.05 - TIME * 0.35 + seed, seed * 3.0)).r;
	float on = (1.0 - smoothstep(head - 0.004, head, UV.x)) * smoothstep(tail - 0.004, tail, UV.x + 0.0001);
	float far = abs(UV.x - cut) / max(max(cut, 1.0 - cut), 0.001);
	float left = smoothstep(gone * 1.15 - 0.10, gone * 1.15, far + (n - 0.5) * 0.12);
	if (gone <= 0.0) left = 1.0;
	float edge = gone > 0.0 ? 1.0 - smoothstep(0.0, 0.10, abs(far - gone * 1.15)) : 0.0;
	float bead = smoothstep(0.90, 0.99, fract(UV.x * max(1.0, floor(len / 9.0)) - TIME * 0.9 + seed)); // light that runs along it
	float w = thin * (1.0 + 0.5 * heat);
	float core = 1.0 - smoothstep(w * 0.55, w, y);
	float glow = exp(-y * (6.5 - 2.5 * heat)) * (1.0 - smoothstep(0.75, 1.0, y)) * (0.34 + 0.34 * heat + 0.4 * n);
	vec3 c = mix(col.rgb, vec3(1.0, 0.97, 0.90), 0.45 + 0.35 * heat + 0.3 * bead);
	vec3 o = c * core + col.rgb * glow * (1.0 + bead * 1.6 + edge * 3.0) + vec3(1.0, 0.95, 0.85) * edge * core;
	COLOR = vec4(o, core * 0.95) * on * left * COLOR.a;
}
