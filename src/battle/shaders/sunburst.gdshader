shader_type canvas_item;
render_mode blend_premul_alpha;
// The floor gives, and what was under it comes up: shafts of gold fire, side by side, each with its own height. UV.y 1: the floor.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color = vec4(0.90, 0.42, 0.09, 1.0);
uniform float seed = 0.0;
uniform float t = 0.0;
uniform float rise = 0.0; // 0..1 how high it has come
uniform float power = 1.0; // it thins out as it ends
uniform float thin = 0.0; // 1: only the shafts that stand before them
void fragment() {
	float x = (UV.x - 0.5) * 2.0, y = 1.0 - UV.y;
	float q = x / 0.66;
	y -= 0.16 * (1.0 - sqrt(max(1.0 - q * q, 0.0))) + 0.05; // it stands on a round of floor, not on a line
	float foot = smoothstep(-0.045, 0.03, y + (texture(noise, vec2(x * 3.0, seed)).r - 0.5) * 0.05);
	y = max(y, 0.0);
	x /= 0.62 + 0.38 * pow(y, 0.7); // it opens as it goes up
	float wide = smoothstep(1.0, 0.62, abs(x));
	float warp = (texture(noise, vec2(x * 0.5 + seed, y * 0.5 - t * 0.9)).r - 0.5) * 0.05 * (0.2 + y);
	float xx = x + warp;
	float big = texture(noise, vec2(xx * 0.62 + seed, 0.31)).r;
	float small = texture(noise, vec2(xx * 2.3 - seed, 0.77 + t * 0.05)).g;
	float tall = rise * (0.34 + 0.80 * (1.0 - x * x) * (0.45 + 0.75 * big)) * (0.72 + 0.5 * small);
	float stream = texture(noise, vec2(xx * 2.9 + seed * 2.0, y * 0.22 - t * 1.7)).r;
	float stream2 = texture(noise, vec2(xx * 6.5 - seed, y * 0.40 - t * 2.9)).g;
	float body = smoothstep(tall, tall * 0.55, y) * wide;
	float shaft = smoothstep(0.34, 0.62, small * 0.65 + stream * 0.55);
	float fire = body * mix(1.0, shaft, clamp(0.35 + y * 0.9 + thin * 0.7, 0.0, 1.0));
	fire *= smoothstep(0.0, 0.35, power * 1.5 - stream2 * 0.75 - y * (1.0 - power) * 0.8);
	float heart = smoothstep(0.55, 1.0, shaft * 0.7 + stream2 * 0.45) * smoothstep(tall * 0.9, 0.0, y);
	float base = exp(-y / 0.055) * wide * power;
	vec3 c = mix(vec3(0.26, 0.035, 0.01), col.rgb, smoothstep(1.0, 0.25, y / max(tall, 0.01)) * 0.8 + 0.25 * stream) * fire;
	c += vec3(1.0, 0.88, 0.60) * heart * fire * 0.55;
	c += vec3(1.0, 0.72, 0.36) * base * 0.6;
	c *= mix(1.0, 0.55, thin);
	float a = clamp(fire * 0.72 + base * 0.6, 0.0, 1.0) * mix(1.0, 0.35, thin);
	COLOR = vec4(c, a) * min(power * 1.6, 1.0) * foot;
}
