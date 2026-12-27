shader_type canvas_item;
render_mode blend_premul_alpha;
// A small living sun: boiling skin, a white heart and a ragged crown of fire. It stays as long as its quad does.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float heat = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) / 6.28318;
	float body = 0.42;
	vec2 ball = p / body * (1.0 + 0.35 * r * r);
	float n = texture(noise, ball * 0.32 + vec2(t * 0.22 + seed, t * 0.1)).r;
	float m = texture(noise, ball * 0.8 - vec2(t * 0.3, seed)).r;
	float disc = 1.0 - smoothstep(body - 0.015, body + 0.01, r);
	float skin = smoothstep(0.35, 0.75, n * 0.55 + m * 0.5);
	float lit = 1.0 - smoothstep(0.0, body, r) * 0.55;
	float crown = texture(noise, vec2(a * 2.0 + seed, r * 0.8 - t * 0.7)).r * 0.6 + texture(noise, vec2(a * 5.0 - seed, r * 1.5 - t * 1.2)).r * 0.4;
	float reach = 1.0 - smoothstep(0.0, 0.42, r - body);
	float fire = smoothstep(0.95 - reach * 0.5, 1.2 - reach * 0.45, crown + reach * 0.35) * (1.0 - disc);
	float halo = exp(-max(r - body, 0.0) * 7.0) * (1.0 - smoothstep(0.7, 1.0, r));
	float limb = smoothstep(body * 0.55, body, r);
	vec3 c = mix(col.rgb * vec3(1.0, 0.75, 0.6), vec3(1.0, 0.96, 0.82), clamp(smoothstep(0.45, 0.8, n * 0.5 + m * 0.5) * 0.85 + lit * 0.22 * heat - limb * 0.4, 0.0, 1.0)) * disc;
	c += mix(col.rgb, vec3(1.0), 0.6) * smoothstep(body - 0.05, body, r) * disc * 0.5;
	c += col.rgb * fire * 1.15 + vec3(1.0, 0.9, 0.7) * pow(fire, 3.0) * 0.6 + col.rgb * halo * 0.65;
	COLOR = vec4(c, clamp(disc + fire * 0.5, 0.0, 1.0)) * COLOR.a;
}
