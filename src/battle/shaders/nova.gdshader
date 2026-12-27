shader_type canvas_item;
render_mode blend_premul_alpha;
// A star dying: a cross of white light, a torn shell of burning threads racing outward, and a thin ring ahead of it. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float strength = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) / 6.28318;
	float g = 1.0 - pow(1.0 - prog, 3.2);
	float at = 0.8 * g;
	float n = texture(noise, p * 0.7 / (0.25 + g) + seed).r;
	float m = texture(noise, p * 1.9 / (0.25 + g) - seed + t * 0.05).r;
	float fil = texture(noise, vec2(a * 5.0 + seed, r * 0.35 - g * 0.5)).r;
	float d = r - at + (n - 0.5) * 0.26 * g;
	float thick = 0.10 + 0.24 * g;
	float shell = smoothstep(-thick, -0.02, d) * (1.0 - smoothstep(-0.02, 0.05, d));
	float threads = smoothstep(0.38 + prog * 0.18, 0.72 + prog * 0.1, m * 0.55 + fil * 0.5);
	float gone = 1.0 - smoothstep(0.45, 1.0, prog);
	float body = shell * threads * gone;
	float inner = (1.0 - smoothstep(0.0, at + 0.02, r)) * smoothstep(0.4, 0.8, n * 0.5 + m * 0.5) * gone * 0.5;
	float ring = exp(-abs(r - min(at * 1.16, 0.97)) * 70.0) * (1.0 - smoothstep(0.25, 0.8, prog));
	float heart = exp(-r * r * mix(7.0, 60.0, smoothstep(0.0, 0.35, prog))) * (1.0 - smoothstep(0.1, 0.55, prog));
	float cross_ = (exp(-abs(p.y) * 60.0) * exp(-abs(p.x) * 2.2) + exp(-abs(p.x) * 70.0) * exp(-abs(p.y) * 3.2)) * (1.0 - smoothstep(0.0, 0.42, prog));
	float edge = 1.0 - smoothstep(0.88, 1.0, r);
	vec3 deep = col.rgb * vec3(0.85, 0.32, 0.3);
	float hot = clamp((d + thick) / thick, 0.0, 1.0);
	vec3 c = mix(deep, col.rgb * 1.2, hot) * body * 1.5 + vec3(1.0, 0.95, 0.85) * pow(body, 2.5) * (1.0 - prog) * 1.6;
	c += mix(deep, col.rgb, 0.4) * inner + mix(col.rgb, vec3(1.0), 0.75) * ring * 1.1 + vec3(1.0, 0.97, 0.9) * (heart * 1.7 + cross_ * 1.3);
	float k = edge * strength;
	COLOR = vec4(c * k, clamp(body * 0.85 + inner * 0.6 + heart * 0.8, 0.0, 1.0) * k);
}
