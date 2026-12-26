shader_type canvas_item;
// Flames that burn around a fighter. power 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float power = 0.5;
uniform float seed = 0.0;
void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float y = 1.0 - UV.y;
	float a = texture(noise, vec2(UV.x * 0.8 + seed, UV.y * 0.5 + TIME * 0.62)).g;
	float b = texture(noise, vec2(UV.x * 1.7 - seed, UV.y * 0.9 + TIME * 1.05)).r;
	float n = a * 0.62 + b * 0.38;
	float reach = mix(0.55, 1.0, power);
	float wide = 0.62 * sqrt(max(1.0 - y / reach, 0.0)) * (0.75 + 0.25 * smoothstep(0.0, 0.2, y)) + 0.02;
	float v = 1.0 - x / wide + (n - 0.55) * (0.5 + y * 1.6) - smoothstep(0.35, 1.0, y / reach) * 0.55;
	v *= smoothstep(0.0, 0.07, y) * (1.0 - smoothstep(0.75, 1.0, x)) * (1.0 - smoothstep(0.86, 1.0, y));
	float body = smoothstep(0.03, 0.3, v);
	float core = smoothstep(0.45, 0.75, v);
	vec3 c = mix(col.rgb * 0.75, mix(col.rgb, vec3(1.0), 0.55), core);
	COLOR = vec4(c, body * mix(0.3, 0.9, power));
}
