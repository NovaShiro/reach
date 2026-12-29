shader_type canvas_item;
render_mode blend_premul_alpha;
// Water vomited out in a thick rope from the left end to the right: dark, twisting, white where it tears. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
void fragment() {
	float x = UV.x;
	float reach = smoothstep(0.0, 0.22, prog) * 1.15;
	float tail = smoothstep(0.62, 1.0, prog) * 1.15; // it lets go at the mouth first
	float w0 = texture(noise, vec2(x * 0.45 - t * 1.5 + seed, seed)).r - 0.5;
	float y = (UV.y * 2.0 - 1.0 + w0 * 0.34 * x) / mix(0.17, 0.52, pow(x, 0.75));
	float twist = texture(noise, vec2(x * 0.7 - t * 1.9 + seed, y * 0.20 + x * 0.55 - seed)).r;
	float fine = texture(noise, vec2(x * 1.8 - t * 3.1, y * 0.45 - x * 0.7 + seed)).g;
	float edge = 1.0 - abs(y) + (twist - 0.5) * 0.9 + (fine - 0.5) * 0.5;
	float body = smoothstep(0.0, 0.10, edge) * smoothstep(0.0, 0.10, reach - x + (fine - 0.5) * 0.25) * smoothstep(0.0, 0.10, x - tail + 0.10 + (twist - 0.5) * 0.2);
	float rim = smoothstep(0.42, 0.05, edge);
	float vein = smoothstep(0.55, 0.64, twist * 0.5 + fine * 0.5);
	vec3 c = mix(col.rgb * 0.14, col.rgb * 0.66, smoothstep(0.30, 0.62, twist * 0.6 + fine * 0.4));
	c = mix(c, vec3(0.70, 0.87, 0.90), clamp(rim * 0.7 + vein * 0.55 + smoothstep(0.2, 0.0, reach - x) * 0.4, 0.0, 0.92));
	float k = body * (1.0 - smoothstep(0.80, 0.98, abs(UV.y * 2.0 - 1.0) + (fine - 0.5) * 0.2)) * smoothstep(0.0, 0.03, x) * (1.0 - smoothstep(0.90, 1.0, x + (fine - 0.5) * 0.15));
	COLOR = vec4(c * k, k * 0.95) * COLOR.a;
}
