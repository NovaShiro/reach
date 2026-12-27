shader_type canvas_item;
render_mode blend_premul_alpha;
// An explosion drawn the anime way: a ball of boiling fire that cools from the outside into dark smoke and tears apart. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
void fragment() {
	vec2 p = (UV - vec2(0.5, 0.56)) * 2.0;
	float g = 1.0 - pow(1.0 - prog, 3.5);
	p.y += prog * 0.16;
	float r = length(p);
	float n = texture(noise, p * 0.55 / (0.4 + g * 0.6) + seed + vec2(0.0, t * 0.12)).r;
	float m = texture(noise, p * 1.5 / (0.4 + g * 0.6) - seed + vec2(0.0, t * 0.2)).r;
	float lump = n * 0.65 + m * 0.35;
	float size = 0.72 * g + 0.04;
	float d = r + (lump - 0.5) * 0.6 * g;
	float body = 1.0 - smoothstep(size - 0.05, size, d);
	float tear = smoothstep(prog * 1.5 - 0.62, prog * 1.5 - 0.42, lump); // it comes apart into holes
	body *= tear;
	float heat = clamp(1.25 - d / max(size, 0.01) - prog * 1.35 + (m - 0.5) * 0.9, 0.0, 1.0);
	float rim = smoothstep(0.0, 0.2, size - d);
	vec3 smoke = mix(vec3(0.07, 0.05, 0.075), vec3(0.26, 0.2, 0.22), smoothstep(0.4, 0.75, lump - p.y * 0.18));
	vec3 fire = mix(col.rgb * vec3(0.75, 0.3, 0.25), col.rgb * 1.15, smoothstep(0.12, 0.42, heat));
	fire = mix(fire, vec3(1.0, 0.95, 0.78), smoothstep(0.45, 0.8, heat));
	vec3 c = mix(smoke, fire, smoothstep(0.04, 0.2, heat));
	float glow = exp(-max(r - size * 0.6, 0.0) * 5.0) * (1.0 - smoothstep(0.0, 0.45, prog)) * (1.0 - smoothstep(0.75, 1.0, r));
	float al = body * mix(0.7, 1.0, rim) * (1.0 - smoothstep(0.72, 1.0, prog)) * (1.0 - smoothstep(0.9, 1.0, r));
	COLOR = vec4(c * al + col.rgb * glow * 0.8, al);
}
