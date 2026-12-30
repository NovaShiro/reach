shader_type canvas_item;
render_mode blend_premul_alpha;
// Air that cannot get out of the way of a spear: it piles up in a burning bow round the point and tears off backwards. It drives to the right.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float power = 0.0; // 0 nothing .. 1 full
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float side = abs(p.y);
	float n = texture(noise, vec2(p.x * 0.45 + t * 2.3 + seed, p.y * 0.7 + seed)).r;
	float m = texture(noise, vec2(p.x * 0.9 + t * 3.6 + seed, p.y * 2.6)).g;
	float bow = 0.84 - 0.62 * p.y * p.y - (n - 0.5) * 0.15 * (0.25 + side); // where the front stands
	float d = bow - p.x; // how far behind it
	float inside = smoothstep(0.0, 0.03, d);
	float skin = inside * exp(-d * mix(13.0, 5.0, side));
	float tongue = inside * smoothstep(0.42, 0.78, m + 0.30 * side) * exp(-d * 1.55) * smoothstep(0.0, 0.35, side + 0.12);
	float out_ = (1.0 - smoothstep(0.55, 0.96, side)) * smoothstep(-0.55, 0.35, p.x);
	float hot = inside * exp(-d * 34.0) * (1.0 - side * 0.7);
	float glow = exp(-abs(d) * 6.0) * 0.30;
	vec3 deep = col.rgb * vec3(0.72, 0.30, 0.24);
	vec3 c = mix(deep, col.rgb, clamp(skin * 1.6, 0.0, 1.0)) * (skin * 0.95 + tongue * 0.85) + vec3(1.0, 0.90, 0.72) * hot * 1.25 + col.rgb * glow * 0.6;
	float a = clamp(skin * 0.55 + tongue * 0.45 + hot, 0.0, 1.0);
	float k = out_ * power;
	COLOR = vec4(c * k, a * k);
}
