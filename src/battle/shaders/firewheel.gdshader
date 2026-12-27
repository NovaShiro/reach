shader_type canvas_item;
render_mode blend_premul_alpha;
// A wheel of fire around a spinning body: long flames wound round and round, black smoke-fire between them, open in the middle. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float hollow = 0.30;
uniform float spin = 2.4;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) / 6.28318;
	float tw = a - r * 0.85 - t * spin; // the arms trail behind the turn
	float n = texture(noise, vec2(tw * 2.0 + seed, r * 0.42 - t * 0.35)).r;
	float m = texture(noise, vec2(tw * 5.0 - seed, r * 1.1 - t * 0.8)).g;
	float arms = 0.5 + 0.5 * sin(tw * 6.28318 * 3.0);
	float outer = 0.62 + 0.30 * arms * (0.5 + n) + (m - 0.5) * 0.22;
	float f = min(outer - r, (r - hollow) * 1.5 + (n - 0.5) * 0.30);
	float shape = smoothstep(0.0, 0.05, f);
	float heat = clamp(arms * 0.75 + (m - 0.5) * 1.1 + (n - 0.5) * 0.6, 0.0, 1.0);
	vec3 c = mix(vec3(0.02, 0.006, 0.012), col.rgb * vec3(0.8, 0.25, 0.25), smoothstep(0.22, 0.42, heat));
	c = mix(c, col.rgb * 1.15, smoothstep(0.42, 0.72, heat));
	c = mix(c, vec3(1.0, 0.90, 0.62), smoothstep(0.82, 1.02, heat));
	c += col.rgb * (1.0 - smoothstep(0.0, 0.12, f)) * shape * 0.8;
	float halo = exp(-max(r - 0.60, 0.0) * 6.0) * smoothstep(hollow * 0.6, hollow + 0.1, r) * (1.0 - shape);
	float on = (1.0 - smoothstep(0.90, 1.0, r)) * smoothstep(0.0, 0.06, prog) * (1.0 - smoothstep(0.94, 1.0, prog));
	COLOR = vec4((c * shape + col.rgb * halo * 0.6) * on, shape * 0.9 * on) * COLOR.a;
}
