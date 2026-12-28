shader_type canvas_item;
render_mode blend_premul_alpha;
// Everything is drawn into one point: strokes of light run inwards, faster the closer they come. power 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float power = 1.0;
uniform float twist = 1.4;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) / 6.28318 + twist * 0.10 / (r + 0.18);
	float flow = log(r + 0.02) * 0.42 + t * 1.5;
	float n = texture(noise, vec2(a * 4.0 + seed, flow * 0.30)).r;
	float m = texture(noise, vec2(a * 11.0 - seed, flow * 0.55 + 0.3)).g;
	float s = smoothstep(0.52, 0.74, n * 0.55 + m * 0.5);
	float edge = 1.0 - smoothstep(0.55 + 0.4 * power, 0.60 + 0.4 * power, r + (n - 0.5) * 0.5);
	float line = s * edge * smoothstep(0.03, 0.12, r) * (0.35 + 0.65 * (1.0 - r));
	float hole = 1.0 - smoothstep(0.02, 0.30, r); // the light round it dims
	float heart = exp(-r * r * 260.0) * 1.4 + exp(-r * 9.0) * 0.55;
	vec3 c = mix(col.rgb, vec3(1.0, 0.92, 0.70), smoothstep(0.45, 0.05, r)) * line + mix(col.rgb, vec3(1.0, 0.97, 0.86), 0.55) * heart;
	COLOR = vec4(c * power, clamp(line * 0.55 + heart * 0.6 + hole * 0.25, 0.0, 1.0) * power) * COLOR.a;
}
