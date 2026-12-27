shader_type canvas_item;
render_mode blend_premul_alpha;
// A band of living water laid along a line: UV.x runs along it, UV.y across. Only the part between tail and head is there.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float head = 1.0;
uniform float tail = 0.0;
uniform float dark = 1.0;
void fragment() {
	float x = UV.x;
	float y = UV.y * 2.0 - 1.0;
	float n = texture(noise, vec2(x * 0.9 - t * 1.1 + seed, y * 0.22 + seed)).r;
	float m = texture(noise, vec2(x * 2.6 - t * 1.9 - seed, y * 0.5)).g;
	float w = smoothstep(tail, tail + 0.22, x) * (1.0 - smoothstep(head - 0.10, head, x));
	w = pow(w, 0.6) * 0.82;
	float d = abs(y + (n - 0.5) * 0.45) / max(w, 0.001);
	float body = (1.0 - smoothstep(0.86, 1.0, d + (m - 0.5) * 0.55)) * step(0.003, w);
	float edge = smoothstep(0.52, 0.92, d) * body;
	float vein = smoothstep(0.60, 0.72, n * 0.45 + m * 0.6);
	vec3 c = mix(col.rgb * 0.85, vec3(0.012, 0.02, 0.09), dark * (1.0 - smoothstep(0.15, 0.85, d)));
	c += vec3(0.86, 0.94, 1.0) * (edge * smoothstep(0.36, 0.6, m) * 0.95 + vein * 0.6);
	c += col.rgb * smoothstep(head - 0.16, head - 0.02, x) * 0.9;
	float glow = exp(-max(d - 0.8, 0.0) * 2.6) * (1.0 - smoothstep(0.7, 1.0, abs(y))) * smoothstep(0.0, 0.2, w) * 0.4;
	COLOR = vec4(c * body + col.rgb * glow * (1.0 - body), body * 0.95) * COLOR.a;
}
