shader_type canvas_item;
// A spirit blade's picture. Four painted layers move on their own: sky, spirit, sword and the fire or water in front.
uniform sampler2D back : source_color, filter_linear_mipmap;
uniform sampler2D spirit : source_color, filter_linear_mipmap;
uniform sampler2D sword : source_color, filter_linear_mipmap;
uniform sampler2D front : source_color, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 glow : source_color = vec4(1.0, 0.5, 0.2, 1.0);
uniform vec2 face = vec2(0.58, 0.42);
uniform float t = 0.0;
uniform float open = 1.0; // 0 to 1: the brush stroke spreads across the screen
uniform float eyes = 1.0; // the flash of light in its eyes
uniform float draw = 1.0; // the sword sliding in
uniform float raise = 1.0; // 0 = held low, 1 = lifted
uniform float aura = 0.6; // light pouring off the sword and the spirit

vec4 look(sampler2D s, vec2 uv) {
	vec4 c = texture(s, uv);
	c.a *= step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
	return c;
}
// how close a point is to a painted shape: the small copies of the picture are already soft
float near(sampler2D s, vec2 uv) {
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) return 0.0;
	return textureLod(s, uv, 4.0).a * 0.45 + textureLod(s, uv, 5.2).a * 0.55;
}
float sparks(vec2 uv, float n, float speed, float seed) {
	uv = uv * vec2(n * 2.0, n) + vec2(sin(t * 0.7 + uv.y * 6.0) * 0.4, t * speed);
	vec2 c = floor(uv);
	vec2 h = fract(sin(vec2(dot(c, vec2(127.1, 311.7)), dot(c, vec2(269.5, 183.3))) + seed) * 43758.5);
	float d = length(fract(uv) - 0.2 - 0.6 * h);
	return smoothstep(0.17 * h.x, 0.0, d) * step(0.55, h.y) * (0.6 + 0.4 * sin(t * 9.0 + h.x * 40.0));
}
void fragment() {
	vec2 uv = UV;
	float n = texture(noise, uv * vec2(1.1, 0.7) + vec2(t * 0.05, t * 0.32)).r - 0.5;
	float m = texture(noise, uv * vec2(1.7, 0.9) + vec2(-t * 0.07, t * 0.22)).r - 0.5;
	vec2 zb = (uv - face) / (1.03 + 0.03 * t) + face;
	vec3 col = look(back, zb + vec2(n, m) * 0.006).rgb;
	col += glow.rgb * 0.12 * (0.5 + 0.5 * sin(t * 5.0)) * (1.0 - smoothstep(0.0, 0.5, distance(uv * vec2(1.0, 0.5), face * vec2(1.0, 0.5))));
	// the face stays still while everything loose around it moves
	float loose = smoothstep(0.09, 0.34, distance(uv * vec2(1.0, 0.62), (face + vec2(0.0, 0.05)) * vec2(1.0, 0.62)));
	vec2 zs = (uv - vec2(face.x, 1.0)) / (1.0 + 0.018 * t + 0.004 * sin(t * 2.4)) + vec2(face.x, 1.0);
	vec4 s = look(spirit, vec2(0.1, 0.2) + 0.8 * (zs + vec2(n * 0.02, m * 0.013) * loose * (1.0 - 0.75 * smoothstep(0.55, 0.8, uv.y))));
	float beat = 0.85 + 0.15 * sin(t * 7.0);
	float lick = texture(noise, uv * vec2(2.2, 1.0) + vec2(0.0, t * 0.75)).r;
	float halo = near(spirit, vec2(0.1, 0.2) + 0.8 * (zs + vec2(n * 0.05, 0.03 + m * 0.05))) * (1.0 - s.a);
	col += glow.rgb * halo * aura * beat * (0.25 + 1.1 * lick);
	col = mix(col, s.rgb, s.a);
	float e = 1.0 - smoothstep(0.0, 0.12, distance(uv * vec2(1.0, 0.8), face * vec2(1.0, 0.8)));
	col += glow.rgb * e * e * eyes;
	float streak = (1.0 - smoothstep(0.0, 0.012, abs(uv.y - face.y))) * (1.0 - smoothstep(0.0, 0.42, abs(uv.x - face.x)));
	col += mix(glow.rgb, vec3(1.0), 0.5) * streak * eyes * 0.9;
	float w = 1.0 - draw;
	// turn the sword about its hilt while the hands lift it
	vec2 hilt = vec2(0.2, 0.86);
	float turn = mix(-0.14, 0.045, raise);
	vec2 q = (uv - hilt - vec2(0.0, mix(0.13, -0.02, raise))) * vec2(2.0, 1.0);
	q = vec2(q.x * cos(turn) - q.y * sin(turn), q.x * sin(turn) + q.y * cos(turn)) * vec2(0.5, 1.0) + hilt;
	q += vec2(w * 1.05, -w * 0.13);
	vec4 k = look(sword, q);
	float close = near(sword, q);
	float flame = max(close, near(sword, q + vec2(n * 0.03, 0.05 + 0.05 * lick)) * smoothstep(0.3, 0.75, lick) * 1.3);
	col += glow.rgb * flame * aura * beat * 1.5 + vec3(1.0) * close * close * aura * 0.5;
	k.rgb += mix(glow.rgb, vec3(1.0), 0.4) * max(0.0, aura - 0.6) * 0.3 * k.a;
	float shine = 1.0 - smoothstep(0.0, 0.05, abs(uv.x + uv.y * 0.35 - (t * 1.15 - 0.35)));
	k.rgb += vec3(1.0, 0.97, 0.9) * shine * 0.8 * step(0.6, k.a);
	col = mix(col, k.rgb, k.a);
	vec4 f = look(front, uv + vec2(m * 0.045, n * 0.05 - 0.01));
	col = mix(col, f.rgb, f.a);
	col += mix(glow.rgb, vec3(1.0), 0.35) * (sparks(uv, 7.0, 1.5, 1.0) + sparks(uv, 11.0, 2.3, 7.0));
	float a = 1.0;
	float ink = texture(noise, uv * vec2(0.5, 2.2)).r;
	a *= smoothstep(0.0, 0.06, open * 1.45 - uv.x - ink * 0.35);
	COLOR = vec4(col, a * COLOR.a);
}
