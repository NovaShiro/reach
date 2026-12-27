shader_type canvas_item;
render_mode blend_premul_alpha;
// Black fire drawn off a blade: UV.x runs from the blade (0) to the far end (1), UV.y across. It streams away from the blade and frays into tongues.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float len = 3.0; // length in widths, keeps the flames the same size while it grows
void fragment() {
	float x = UV.x * len;
	float y = UV.y * 2.0 - 1.0;
	float n = texture(noise, vec2(x * 0.17 - t * 1.5 + seed, y * 0.16 + seed)).r;
	float m = texture(noise, vec2(x * 0.42 - t * 2.4, y * 0.42 - seed)).g;
	float w = mix(0.16, 1.0, smoothstep(0.0, 0.24, UV.x)) * pow(1.0 - UV.x, 0.42); // thin at the blade, full behind it, a point at the end
	float reach = w * (0.42 + 0.52 * n + 0.45 * (m - 0.45));
	float f = (reach - abs(y + (n - 0.5) * 0.35 * UV.x)) / 0.34;
	float shape = smoothstep(0.0, 0.08, f) * step(0.01, w);
	float rim = shape * (1.0 - smoothstep(0.14, 0.62, f + (m - 0.5) * 0.35));
	float vein = shape * smoothstep(0.05, 0.0, abs(n - 0.5)) * 0.5;
	vec3 c = mix(vec3(0.010, 0.003, 0.008), col.rgb, clamp(smoothstep(0.1, 0.75, rim) + vein, 0.0, 1.0));
	c = mix(c, vec3(1.0, 0.84, 0.55), clamp(smoothstep(0.80, 1.0, rim) * 0.7, 0.0, 1.0));
	float halo = exp(-max(-f, 0.0) * 1.8) * (1.0 - shape) * w * (1.0 - smoothstep(0.75, 1.0, abs(y)));
	COLOR = vec4(c * shape + col.rgb * vec3(0.9, 0.35, 0.3) * halo * 0.55, shape * 0.97);
}
