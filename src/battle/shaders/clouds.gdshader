shader_type canvas_item;
render_mode blend_premul_alpha;
// A roof of storm clouds. They close in from both sides, and light runs through them from within. prog 0..1, flash: how bright just now.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float flash = 0.0;
uniform vec4 dark : source_color = vec4(0.05, 0.045, 0.11, 1.0);
void fragment() {
	vec2 q = vec2(UV.x * 2.4, UV.y * 0.75);
	float far = texture(noise, q * 0.5 + vec2(t * 0.035, seed)).r;
	float n = texture(noise, q + vec2(t * 0.07 + seed, far * 0.25)).r;
	float m = texture(noise, q * 2.6 - vec2(t * 0.05, seed)).r;
	float puff = far * 0.45 + n * 0.4 + m * 0.2;
	float shut = smoothstep(0.0, 0.2, prog) * (1.0 - smoothstep(0.84, 1.0, prog));
	float side = abs(UV.x - 0.5) * 2.0;
	float here = smoothstep(1.0 - shut * 1.25, 1.25 - shut * 1.25, side + (n - 0.5) * 0.3);
	float low = 0.62 + (puff - 0.5) * 0.95;
	float a = (1.0 - smoothstep(low - 0.12, low + 0.03, UV.y)) * here;
	float lip = smoothstep(low - 0.3, low - 0.03, UV.y);
	float up = texture(noise, q + vec2(t * 0.07 + seed, far * 0.25 - 0.045)).r;
	float shade = clamp((n - up) * 3.4 + 0.45, 0.0, 1.0);
	float where = smoothstep(0.45, 0.75, texture(noise, vec2(UV.x * 0.9 + floor(t * 7.0) * 0.31, seed)).r);
	vec3 c = mix(dark.rgb, dark.rgb * 2.6 + col.rgb * 0.13, shade * 0.75 + lip * 0.2);
	c += col.rgb * (where * (0.18 + flash) + flash * 0.25) * (0.35 + shade) * 0.9 + vec3(1.0) * where * flash * smoothstep(0.5, 0.9, shade) * 0.7;
	COLOR = vec4(c * a, a) * 0.97;
}
