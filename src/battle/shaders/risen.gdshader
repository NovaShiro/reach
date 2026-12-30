shader_type canvas_item;
render_mode blend_premul_alpha;
// Light that was shut in and has found the way up: it stands on the five tears in the floor like a torn curtain.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float seed = 0.0;
uniform float t = 0.0;
uniform float up = 0.0; // how high it has come
uniform float power = 1.0;
void fragment() {
	float h = 1.0 - UV.y;
	float mid = UV.x * 2.0 - 1.0;
	float lean = mid * h * 0.22; // it opens a little towards the top
	float x = mid - lean;
	float a = texture(noise, vec2(x * 0.62 + seed, h * 0.10 - t * 0.55)).r;
	float b = texture(noise, vec2(x * 2.1 + seed * 2.0, h * 0.16 - t * 1.1)).g;
	float c = texture(noise, vec2(x * 6.0 + seed, h * 0.05 - t * 0.4)).r;
	float side = 1.0 - smoothstep(0.35, 0.86, abs(x) + (a - 0.5) * 0.35);
	float base = 0.02 + 0.07 * texture(noise, vec2(x * 1.7 + seed, 0.3)).r + 0.05 * x * x; // where it comes out of the floor: not along a ruler
	float tall = max(up, 0.02) * (0.55 + 0.75 * a) * (1.0 - 0.35 * x * x);
	float body = (1.0 - smoothstep(tall * 0.25, tall, h)) * smoothstep(0.0, 0.1, up) * side;
	float beams = smoothstep(0.40, 0.72, b * 0.65 + c * 0.45);
	float foot = exp(-max(h - base, 0.0) * 7.0);
	float k = body * (0.16 + 0.70 * beams + 0.55 * foot);
	float white = body * smoothstep(0.62, 0.86, b * 0.6 + c * 0.5 + foot * 0.30);
	vec3 deep = mix(col.rgb, vec3(0.56, 0.42, 0.78), smoothstep(0.15, 0.9, h / max(up, 0.01)) * 0.65); // it takes the colour of his glass where it thins out
	vec3 o = deep * k + vec3(1.0, 0.95, 0.82) * white * 0.62;
	float ground = smoothstep(base - 0.05, base + 0.05, h);
	o *= ground;
	k *= ground;
	white *= ground;
	COLOR = vec4(o * power, clamp(k * 0.42 + white * 0.4, 0.0, 0.85) * power);
}
