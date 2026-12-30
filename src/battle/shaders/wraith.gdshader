shader_type canvas_item;
render_mode blend_premul_alpha;
// One of the dead, flying to the right: bone where the light of the gate finds it, mist where its legs should be. Red: light. Green: eyes. Blue: how far forward.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 part;
uniform float seed = 0.0;
uniform float solid = 1.0;
vec4 pic(sampler2D page, vec2 uv) {
	vec2 q = (uv - part.xy) / part.zw;
	return texture(page, uv) * step(0.0, q.x) * step(q.x, 1.0) * step(0.0, q.y) * step(q.y, 1.0);
}
void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec2 g = UV / px;
	float n = texture(noise, g * vec2(0.0030, 0.0065) + vec2(seed + TIME * 1.3, seed)).r - 0.5, m = texture(noise, g * vec2(0.007, 0.015) + vec2(TIME * 2.1, -seed)).g - 0.5;
	vec4 c = pic(TEXTURE, UV);
	float s = 0.0, lit = 0.0;
	for (int i = 1; i < 9; i++) { // it is torn away behind
		float k = float(i);
		vec4 q = pic(TEXTURE, UV + px * (vec2(11.0, 0.0) * k + vec2(0.0, n * 5.0 + m * 3.0) * k));
		float o = 1.0 - k / 9.5;
		s += q.a * o;
		lit += q.r * q.a * o;
	}
	s = smoothstep(0.2, 3.2, s * (1.0 + (n + m) * 1.8)) * (1.0 - c.a);
	float fwd = smoothstep(0.12, 0.62, c.b);
	float body = c.a * clamp(fwd + 0.16 + (n + m) * 1.5, 0.0, 1.0);
	float l = pow(c.r, 0.80) * (0.86 + 0.42 * smoothstep(0.86, 1.0, c.b)); // the skulls catch most of it
	vec3 col = mix(vec3(0.010, 0.040, 0.040), vec3(0.25, 0.57, 0.48), smoothstep(0.08, 0.44, l));
	col = mix(col, vec3(0.84, 1.0, 0.92), smoothstep(0.38, 0.80, l)) * body;
	col += vec3(0.16, 0.46, 0.38) * s * 0.62 + vec3(0.20, 0.60, 0.48) * smoothstep(0.0, 2.0, lit) * 0.5 * (1.0 - c.a);
	float al = clamp(body * 0.94 + s * 0.42, 0.0, 1.0);
	float e = smoothstep(0.35, 0.7, c.g) * c.a;
	COLOR = vec4(mix(col, vec3(0.86, 1.0, 0.94), e), max(al, e)) * solid * COLOR.a;
}
