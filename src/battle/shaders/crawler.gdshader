shader_type canvas_item;
render_mode blend_premul_alpha;
// Something made of shadow: it holds together at the hands and head, and smokes away behind. Red: light on its form. Green: eyes.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 part;
uniform float seed = 0.0;
uniform float solid = 1.0;
uniform float glow = 1.0;
uniform float eyes = 1.0;
vec4 pic(sampler2D page, vec2 uv) {
	vec2 q = (uv - part.xy) / part.zw;
	return texture(page, uv) * step(0.0, q.x) * step(q.x, 1.0) * step(0.0, q.y) * step(q.y, 1.0);
}
void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec2 g = UV / px;
	float a = texture(noise, g * 0.0042 + vec2(seed, TIME * 0.42)).r - 0.5, b = texture(noise, g * 0.011 + vec2(-seed, TIME * 0.8)).g - 0.5;
	vec4 c = pic(TEXTURE, UV);
	float s = 0.0; // smoke that comes off it, upwards and back
	for (int i = 1; i < 6; i++) {
		float k = float(i);
		s += pic(TEXTURE, UV + px * (vec2(3.0, 7.0) * k + vec2(a, b) * 6.0 * k)).a * (1.0 - k / 6.5);
	}
	s = smoothstep(0.25, 1.9, s * (1.0 + (a + b) * 2.2)) * 0.72 * (1.0 - c.a);
	float body = c.a * smoothstep(0.0, 0.25, solid * 1.8 + (a + b) * 0.8 - 0.8);
	float al = (body + s) * smoothstep(0.0, 0.4, solid);
	float e = step(0.45, c.g) * c.a * eyes;
	vec3 col = vec3(0.012, 0.008, 0.020) * al + (vec3(1.25, 0.47, 0.15) * pow(c.r, 1.95) * glow) * body;
	COLOR = vec4(mix(col, vec3(1.0, 0.74, 0.30), e), al) * COLOR.a;
}
