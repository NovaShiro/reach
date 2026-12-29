shader_type canvas_item;
render_mode blend_premul_alpha;
// A star on its way, flying to the right: a small round white heart, a soft bow of light in front of it, and a long wake that frays into threads. The heart is at UV.x 0.9; the quad is "long" times as long as it is high.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float long = 8.0;
void fragment() {
	vec2 p = (UV - vec2(0.9, 0.5)) * vec2(long, 1.0) * 2.0;
	float back = clamp(-p.x / (long * 1.75), 0.0, 1.0);
	float r = length(p);
	float n = texture(noise, vec2(p.x * 0.05 + t * 3.0 + seed, p.y * 0.45 + seed)).r;
	float m = texture(noise, vec2(p.x * 0.018 + t * 1.6 - seed, p.y * 1.7)).g;
	float w = mix(0.40, 0.05, pow(back, 0.6));
	float y = abs(p.y + (n - 0.5) * 0.22 * smoothstep(0.02, 0.35, back));
	float behind = smoothstep(0.12, -0.12, p.x);
	float wake = exp(-pow(y / w, 2.0) * 1.6) * behind * pow(1.0 - back, 1.6);
	float threads = wake * smoothstep(0.38, 0.72, m + 0.25 * (1.0 - back));
	float core = exp(-pow(y / (w * 0.26), 2.0)) * behind * pow(1.0 - back, 3.2);
	float bow = exp(-r * r * 5.5);
	float heart = exp(-r * r * 38.0);
	float edge = smoothstep(1.0, 0.7, abs(p.y)) * smoothstep(0.0, 0.05, UV.x) * smoothstep(1.0, 0.985, UV.x);
	vec3 c = col.rgb * (wake * 0.30 + threads * 0.85 + bow * 0.75) + mix(col.rgb, vec3(1.0), 0.8) * (core * 0.8 + heart * 1.3);
	COLOR = vec4(c * edge, clamp(core * 0.4 + heart * 0.7 + threads * 0.2, 0.0, 1.0) * edge) * COLOR.a;
}
