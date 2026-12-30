shader_type canvas_item;
render_mode blend_premul_alpha;
// Fire standing on something held in the hand: rooted in the middle, licking upwards, soft on every side.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float heat = 0.0;
void fragment() {
	vec2 p = (UV - vec2(0.5, 0.66)) * 2.0;
	float up = max(-p.y, 0.0);
	float n = texture(noise, vec2(p.x * 0.42 + seed, p.y * 0.34 + t * 1.15)).r;
	float m = texture(noise, vec2(p.x * 1.1 + seed + n * 0.12, p.y * 0.62 + t * 1.9)).g;
	p.x += (n - 0.5) * 0.55 * up;
	float r = length(vec2(p.x * (1.0 + up * 0.75), p.y < 0.0 ? p.y * 0.68 : p.y * 1.75));
	float body = 1.0 - smoothstep(0.10, 0.80, r);
	float fire = smoothstep(0.34, 0.66, body * 0.95 + (m - 0.5) * 0.95 * (0.35 + up));
	fire *= smoothstep(0.0, 0.25, body);
	float core = smoothstep(0.72, 1.0, body * 0.8 + m * 0.42);
	float halo = pow(body, 2.0) * 0.30;
	vec3 deep = col.rgb * vec3(0.60, 0.20, 0.16);
	vec3 c = mix(deep, col.rgb, smoothstep(0.15, 0.7, body + (m - 0.5) * 0.5)) * fire + vec3(1.0, 0.82, 0.52) * core * fire * 0.8 + col.rgb * halo;
	float k = min(heat, 1.5);
	COLOR = vec4(c * k, min(fire * 0.55, 1.0) * min(k, 1.0));
}
