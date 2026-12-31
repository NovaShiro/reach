shader_type canvas_item;
render_mode blend_mix;
// A living root. UV.x runs along it in widths, UV.y across. lit: how much of the green light runs in it.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color = vec4(0.55, 0.85, 0.30, 1.0);
uniform float seed = 0.0;
uniform float lit = 0.3;
void fragment() {
	float y = UV.y * 2.0 - 1.0;
	float warp = texture(noise, vec2(UV.x * 0.035 + seed, 0.3)).r - 0.5;
	float n = texture(noise, vec2(UV.x * 0.030 + seed, y * 0.42 + warp * 0.6 + UV.x * 0.02)).r;
	float fine = texture(noise, vec2(UV.x * 0.09 + seed * 2.0, y * 0.95 + warp)).r;
	float groove = smoothstep(0.36, 0.52, n) * 0.6 + smoothstep(0.35, 0.6, fine) * 0.4;
	float up = sqrt(max(0.0, 1.0 - y * y));
	float light = clamp(0.30 + 0.75 * (up * 0.7 - y * 0.45), 0.0, 1.0);
	light = floor(light * 4.0 + 0.5) / 4.0 * 0.6 + light * 0.4; // in flat tones, like everything else here
	vec3 c = mix(vec3(0.055, 0.032, 0.022), vec3(0.42, 0.30, 0.215), light * (0.35 + 0.65 * groove));
	c = mix(c, vec3(0.16, 0.22, 0.08) * (0.5 + light), smoothstep(0.55, 0.75, texture(noise, vec2(UV.x * 0.02 + seed + 0.4, y * 0.2)).r) * smoothstep(0.3, -0.5, y) * 0.7);
	float run = smoothstep(0.35, 1.0, sin(UV.x * 0.5 - TIME * 9.0 + seed * 9.0));
	c += col.rgb * (1.0 - smoothstep(0.30, 0.42, n)) * up * lit * (0.35 + 0.9 * run);
	float ink = smoothstep(0.74, 0.92, abs(y));
	c = mix(c, vec3(0.020, 0.012, 0.012), ink);
	COLOR = vec4(c, (1.0 - smoothstep(0.94, 1.0, abs(y))) * COLOR.a);
}
