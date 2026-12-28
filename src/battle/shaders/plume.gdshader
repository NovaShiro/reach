shader_type canvas_item;
render_mode blend_premul_alpha;
// Smoke that climbs out of a crack, still lit by the fire under it: narrow at the foot, curling, wider and thinner the higher it gets. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float ratio = 2.0;
uniform float lean = 0.0;
void fragment() {
	float up = 1.0 - UV.y;
	float climb = 1.0 - pow(1.0 - clamp(prog / 0.55, 0.0, 1.0), 2.2);
	float h = up / max(climb, 0.01); // 1 at the top of what has risen so far
	float w1 = texture(noise, vec2(seed, up * 0.35 - t * 0.22)).r - 0.5;
	float x = UV.x * 2.0 - 1.0 - (w1 * 0.75 + lean * up) * smoothstep(0.0, 0.5, up);
	float wide = mix(0.20, 0.66, pow(up, 0.7)) * (1.0 + 0.35 * prog);
	float n = texture(noise, vec2(x * 0.40 + seed, up * ratio * 0.62 - t * 0.50)).r;
	float m = texture(noise, vec2(x * 0.80 - seed, up * ratio * 1.25 - t * 0.85)).g;
	float lump = n * 0.68 + m * 0.32;
	float d = abs(x) / wide + (0.5 - lump) * 0.80;
	float top = h + (0.5 - lump) * 0.55;
	float body = (1.0 - smoothstep(0.90, 0.95, d)) * (1.0 - smoothstep(0.90, 0.94, top));
	float torn = smoothstep(0.38, 1.0, prog);
	body *= smoothstep(torn * 1.1 - 0.12, torn * 1.1, lump + 0.12 + up * 0.10 * torn);
	float light = lump + (0.5 - abs(x + 0.18) / wide) * 0.22;
	vec3 c = vec3(0.075, 0.036, 0.048);
	c = mix(c, vec3(0.165, 0.083, 0.090), smoothstep(0.44, 0.47, light));
	c = mix(c, vec3(0.290, 0.160, 0.150), smoothstep(0.60, 0.63, light));
	float heat = (1.0 - up * 1.7) * (1.0 - 0.75 * prog) + (0.5 - lump) * 1.1 - prog * 0.55;
	c = mix(c, col.rgb * vec3(0.62, 0.16, 0.15), smoothstep(0.24, 0.29, heat));
	c = mix(c, col.rgb * vec3(1.0, 0.62, 0.50), smoothstep(0.48, 0.54, heat));
	c = mix(c, vec3(1.0, 0.78, 0.40), smoothstep(0.76, 0.82, heat));
	float al = body * smoothstep(0.0, 0.03, up - 0.05 * d * d) * (1.0 - smoothstep(0.90, 1.0, max(abs(UV.x * 2.0 - 1.0), up))) * mix(0.96, 0.70, prog);
	COLOR = vec4(c * al, al) * COLOR.a;
}
