shader_type canvas_item;
render_mode blend_premul_alpha;
// Lightning falling to the bottom centre: a jagged white core, forks and a glow. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float seed = 0.0;
uniform float t = 0.0;
uniform float strength = 1.0;
uniform float fat = 1.0;
float path(float y, float s, float amp) {
	float a = texture(noise, vec2(y * 0.35 + s, s * 3.7)).r - 0.5;
	float b = texture(noise, vec2(y * 1.4 + s * 2.0, s * 5.1)).r - 0.5;
	float c = texture(noise, vec2(y * 5.0 - s, s * 1.3)).r - 0.5;
	return (a * 1.1 + b * 0.5 + c * 0.16) * amp;
}
float arc(vec2 p, float s, float w, float amp, float hold) {
	float d = abs(p.x - path(p.y, s, amp) * smoothstep(0.0, hold, 1.0 - p.y));
	return w / (d + w * 0.35);
}
void fragment() {
	vec2 p = vec2((UV.x - 0.5) * 2.0, UV.y);
	float s = seed + floor(t * 20.0) * 0.137; // a new shape twenty times a second
	float reach = smoothstep(0.0, 0.03, prog * 9.0 - UV.y);
	float al = (1.0 - smoothstep(0.45, 1.0, prog)) * (0.75 + 0.25 * sin(t * 90.0));
	float main = arc(p, s, 0.036 * fat, 1.0, 0.3);
	float fork = arc(p + vec2((1.0 - UV.y) * 0.25 - 0.1, 0.0), s + 0.31, 0.013, 1.5, 0.05) * smoothstep(0.1, 0.35, UV.y) * (1.0 - smoothstep(0.55, 0.85, UV.y));
	float twig = arc(p - vec2((UV.y - 0.3) * 0.9, 0.0), s + 0.77, 0.011, 0.9, 0.05) * smoothstep(0.28, 0.34, UV.y) * (1.0 - smoothstep(0.5, 0.75, UV.y));
	float twig2 = arc(p + vec2((UV.y - 0.5) * 0.8, 0.0), s + 0.53, 0.011, 0.8, 0.05) * smoothstep(0.48, 0.54, UV.y) * (1.0 - smoothstep(0.7, 0.92, UV.y));
	float e = main + fork + twig + twig2;
	float rim = smoothstep(1.0, 0.6, abs(p.x)) * smoothstep(0.0, 0.04, UV.y) * smoothstep(1.0, 0.97, UV.y);
	float core = smoothstep(1.0, 1.9, e);
	float glow = pow(clamp(e * 0.55, 0.0, 1.4), 1.6);
	float k = al * reach * rim * strength;
	COLOR = vec4((col.rgb * glow + vec3(1.0) * core) * k, core * k * 0.7);
}
