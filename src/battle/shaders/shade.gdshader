shader_type canvas_item;
render_mode blend_premul_alpha;
// A living shadow: black, its edge smoking away more the further from the feet, with a thread of ember light along the rim. COLOR.r is the height on the body.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 part; // the piece of the page that is this picture
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float dark = 1.0;
uniform float smoke = 0.3; // how much the edge comes apart
uniform float ember = 0.0;
varying float h;
varying float fade;
void vertex() { h = COLOR.r; fade = COLOR.a; }
float shape(sampler2D page, vec2 uv) {
	vec2 q = (uv - part.xy) / part.zw;
	return texture(page, clamp(uv, part.xy, part.xy + part.zw)).a * step(0.0, q.x) * step(q.x, 1.0) * step(0.0, q.y) * step(q.y, 1.0);
}
void fragment() {
	vec2 q = (UV - part.xy) / part.zw;
	float a = texture(noise, vec2(q.x * 0.9 + seed, q.y * 0.7 + t * 0.55)).r - 0.5;
	float b = texture(noise, vec2(q.x * 2.3 - seed, q.y * 1.9 + t * 1.1)).g - 0.5;
	float loose = smoke * (0.12 + 0.88 * smoothstep(0.05, 1.0, h));
	vec2 uv = UV + vec2(a * 0.10 + b * 0.05, max(0.0, a + b) * 0.10) * loose * part.zw;
	vec2 px = part.zw * 0.0075;
	float c = shape(TEXTURE, uv), s = 0.0;
	for (int i = 0; i < 8; i++) {
		float w = float(i) * 0.7854;
		s += shape(TEXTURE, uv + vec2(cos(w), sin(w)) * px * (1.0 + loose * 1.6));
	}
	s /= 8.0;
	float soft = mix(c, s, 0.35 + 0.5 * loose);
	float body = smoothstep(0.08 + loose * 0.32 * (0.5 + b), 0.46 + loose * 0.22, soft + a * loose * 0.38);
	float rim = body * (1.0 - smoothstep(0.55, 0.96, s)) * smoothstep(0.34, 0.60, s) * ember; // thin things stay black
	float k = body * dark * fade;
	COLOR = vec4(vec3(0.012, 0.006, 0.020) * k + vec3(0.86, 0.27, 0.05) * rim * fade * (0.5 + 0.8 * (a + 0.5)), k);
}
