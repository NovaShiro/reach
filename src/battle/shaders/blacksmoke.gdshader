shader_type canvas_item;
render_mode blend_premul_alpha;
// Thick black smoke that boils up out of the ground: soft round billows that roll as they climb, pulled into wisps at the top.
// The side of the lantern has a breath of light in it, no more; it is black.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform float up = 0.0; // how high it has come, 0..1
uniform float dens = 1.0;
uniform float seed = 0.0;
uniform float wide = 1.0; // width over height, so that the billows stay round
uniform float lamp = 1.0; // the side of the light: 1 right, -1 left
uniform float glow = 1.0;
float n(vec2 p) { // the noise without its fine grain
	vec2 e = vec2(0.012, 0.0);
	return (textureLod(noise, p, 2.0).r * 2.0 + textureLod(noise, p + e.xy, 2.0).r + textureLod(noise, p - e.xy, 2.0).r + textureLod(noise, p + e.yx, 2.0).r + textureLod(noise, p - e.yx, 2.0).r) / 6.0;
}
float thick(vec2 uv, float t) {
	float h = 1.0 - uv.y; // from the ground
	vec2 p = vec2(uv.x * wide, uv.y) * vec2(1.0, 0.72);
	vec2 w = vec2(n(p * 0.16 + vec2(seed, t * 0.10)), n(p * 0.16 + vec2(seed + 0.4, t * 0.13))) - 0.5;
	p += w * (0.35 + 0.5 * h);
	float a = n(p * 0.20 + vec2(seed * 1.7, t * 0.17));
	float b = n(p * 0.46 + vec2(-seed, t * 0.31));
	float m = a * 0.66 + b * 0.34;
	float x = abs(uv.x - 0.5) * 2.0;
	float side = 1.0 - smoothstep(0.25, 1.0, x + (m - 0.5) * 0.7);
	float top = up * (1.0 - 0.3 * x * x);
	float col = 1.0 - smoothstep(top * 0.15, top * 1.10 + 0.02, h + (0.5 - m) * 1.2 * up);
	float foot = smoothstep(0.0, 0.16, h);
	return side * col * foot * smoothstep(0.15, 0.62, m + 0.30 * (1.0 - h));
}
void fragment() {
	float t = TIME;
	float d = thick(UV, t);
	float l = thick(UV + vec2(lamp * 0.07 / wide, -0.07), t); // what stands between here and the light
	float a = smoothstep(0.0, 0.75, d) * dens;
	float lit = smoothstep(0.0, 0.55, d - l) * glow;
	vec3 c = vec3(0.010, 0.006, 0.016) + vec3(0.17, 0.070, 0.030) * lit;
	COLOR = vec4(c * a, a) * COLOR.a;
}
