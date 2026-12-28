shader_type canvas_item;
render_mode blend_premul_alpha;
// The path of a bullet, still burning: UV.x runs from the muzzle to where it went, UV.y across. head: how far it has come; gone: 0 fresh .. 1 burnt out.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float len = 12.0; // length in widths
uniform float head = 1.0;
uniform float gone = 0.0;
void fragment() {
	float x = UV.x * len;
	float y = UV.y * 2.0 - 1.0;
	float n = texture(noise, vec2(x * 0.10 - t * 0.5 + seed, y * 0.18 + t * 0.35)).r;
	float m = texture(noise, vec2(x * 0.31 - t * 0.9 - seed, y * 0.40 + t * 0.7)).g;
	float on = 1.0 - smoothstep(head - 0.012, head, UV.x);
	float near = smoothstep(0.0, 0.05, UV.x);
	float age = clamp(gone + (head - UV.x) * 0.10, 0.0, 1.0);
	float lick = 0.10 + 0.55 * pow(n * 0.6 + m * 0.5, 2.0) * smoothstep(0.0, 0.25, gone + 0.15);
	float d = abs(y + (n - 0.5) * 0.5 * age) / max(lick * (1.0 - age * 0.55), 0.001);
	float holes = smoothstep(age * 1.15 - 0.20, age * 1.15, n * 0.6 + m * 0.4 + 0.06);
	float fire = (1.0 - smoothstep(0.75, 1.0, d)) * holes;
	float core = (1.0 - smoothstep(0.035, 0.075, abs(y))) * (1.0 - smoothstep(0.15, 0.5, gone));
	float heat = clamp(1.15 - d - age * 0.7 + (m - 0.5) * 0.7, 0.0, 1.0);
	vec3 c = mix(col.rgb * vec3(0.55, 0.16, 0.14), col.rgb, smoothstep(0.05, 0.45, heat));
	c = mix(c, vec3(1.0, 0.93, 0.72), smoothstep(0.55, 0.95, heat));
	float glow = exp(-abs(y) * 4.2) * (1.0 - smoothstep(0.8, 1.0, abs(y))) * (1.0 - age) * 0.55;
	vec3 o = c * fire + col.rgb * glow * (1.0 - fire) + vec3(1.0, 0.97, 0.88) * core;
	COLOR = vec4(o, clamp(fire * 0.9 + core, 0.0, 1.0)) * on * near * COLOR.a;
}
