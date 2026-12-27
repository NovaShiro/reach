shader_type canvas_item;
render_mode blend_disabled;
// The world behind the fighters, cut along one line: the upper half slides off the lower one, and light stands in the wound.
// Only the picture behind this layer is moved, so no fighter is ever hidden.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float line = 0.5; // height of the cut in this rectangle, at its middle
uniform float slope = 0.05;
uniform float slip = 0.0; // how far the halves have moved, as a part of the screen's width
uniform float open = 0.0; // width of the wound
uniform float glow = 0.0;
uniform float t = 0.0;
void fragment() {
	float n = texture(noise, vec2(UV.x * 2.6, t * 0.5)).r - 0.5;
	float at = line + slope * (UV.x - 0.5);
	float y = UV.y - at;
	float up = step(y, 0.0);
	float gap = open * (0.75 + 0.9 * n + 0.25 * sin(UV.x * 40.0 + t * 9.0));
	vec2 move = vec2(slip * (up * 2.0 - 1.0), slip * (up * 2.0 - 1.0) * slope * 0.6);
	vec3 c = textureLod(screen, SCREEN_UV - move, 0.0).rgb;
	float k = abs(y) / max(gap, 0.0005);
	c = mix(c, c * vec3(0.62, 0.40, 0.42), up * glow * 0.55 * (1.0 - smoothstep(0.0, 0.5, abs(y))));
	vec3 wound = mix(vec3(1.0, 0.95, 0.82), col.rgb * 1.1, smoothstep(0.15, 0.9, k));
	c = mix(c, wound, (1.0 - smoothstep(0.8, 1.0, k)) * step(0.0006, open));
	c += col.rgb * exp(-abs(y) * 16.0) * glow * 0.75;
	COLOR = vec4(c, 1.0);
}
