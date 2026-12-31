shader_type canvas_item;
render_mode blend_add;
// Where a great blade has just been: a thin white edge, and behind it torn strands of light that are gone a moment later. UV.x along it, UV.y across it.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0; // 0..1 : it is drawn, and it goes
uniform float seed = 0.0;
uniform float lead = 0.0; // where the edge itself is: 0 in the middle (a thrust), towards 1 or -1 on one side (a cut)
void fragment() {
	float x = UV.x, y = UV.y * 2.0 - 1.0;
	float head = min(1.02, prog * 2.6), tail = max(0.0, prog * 1.5 - 0.5);
	float here = smoothstep(tail - 0.02, tail + 0.30, x + 0.001) * (1.0 - smoothstep(head - 0.03, head, x));
	float w = pow(max(0.0, sin(3.14159 * clamp(x * 0.92 + 0.05, 0.0, 1.0))), 0.7) * (1.0 - 0.55 * prog);
	float off = y - lead * w;
	float d = abs(off) / max(w, 0.001);
	float behind = lead == 0.0 ? 1.0 - smoothstep(0.0, 1.0, d) : (off * sign(lead) < 0.0 ? 1.0 - smoothstep(0.0, 1.5, d) : 1.0 - smoothstep(0.0, 0.14, d));
	float n = texture(noise, vec2(x * 0.9 - prog * 0.8 + seed, y * 2.6 + seed * 3.0)).r;
	float m = texture(noise, vec2(x * 2.4 - prog * 1.6 + seed, y * 7.0)).g;
	float strands = smoothstep(0.30 + 0.45 * prog, 0.62 + 0.45 * prog, n * 0.65 + m * 0.45);
	float body = behind * behind * strands;
	float edge = exp(-pow(d * 15.0, 2.0)) + 0.45 * exp(-pow(d * 5.0, 2.0));
	vec3 c = col.rgb * (body * 0.95 + edge * 0.55) + vec3(1.0) * exp(-pow(d * 19.0, 2.0)) * 0.95;
	COLOR = vec4(c, here * (1.0 - smoothstep(0.72, 1.0, prog)) * COLOR.a * col.a);
}
