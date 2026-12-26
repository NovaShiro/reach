shader_type canvas_item;
render_mode blend_premul_alpha;
// The spirit itself, with nothing behind it: figure, raised sword and the light pouring off them. The fight shows through everywhere else.
uniform sampler2D spirit : source_color, filter_linear_mipmap;
uniform sampler2D sword : source_color, filter_linear_mipmap;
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
uniform float fade = 1.0;
void fragment() {
	vec2 big = UV; // the figure's own larger canvas
	vec2 uv = big * 1.25 - vec2(0.125, 0.25); // where the sword and face are measured
	float n = texture(noise, uv * vec2(1.1, 0.7) + vec2(t * 0.05, t * 0.32)).r - 0.5;
	float m = texture(noise, uv * vec2(1.7, 0.9) + vec2(-t * 0.07, t * 0.22)).r - 0.5;
	float lick = texture(noise, uv * vec2(2.2, 1.0) + vec2(0.0, t * 0.75)).r;
	float beat = 0.85 + 0.15 * sin(t * 7.0);
	float loose = smoothstep(0.09, 0.34, distance(uv * vec2(1.0, 0.62), (face + vec2(0.0, 0.05)) * vec2(1.0, 0.62)));
	vec2 foot = vec2(face.x * 0.8 + 0.1, 1.0);
	vec2 zs = (big - foot) / (1.0 + 0.012 * t + 0.004 * sin(t * 2.4)) + foot;
	// it rises out of its own fire: the lower part and the far sides burn away
	float rough = texture(noise, big * vec2(1.6, 0.9) + vec2(0.0, t * 0.4)).r - 0.5;
	float low = 1.0 - smoothstep(0.7, 0.93, big.y + rough * 0.34);
	float rim = smoothstep(0.0, 0.13, big.x + rough * 0.1) * smoothstep(0.0, 0.13, 1.0 - big.x + rough * 0.1) * smoothstep(0.0, 0.07, big.y + rough * 0.05);
	float keep = low * rim;
	vec4 s = look(spirit, zs + vec2(n * 0.018, m * 0.012) * loose * (1.0 - 0.75 * smoothstep(0.55, 0.8, uv.y)));
	s.a *= keep;
	float halo = near(spirit, zs + vec2(n * 0.05, 0.03 + m * 0.05)) * rim * (1.0 - smoothstep(0.8, 1.0, big.y));
	vec3 light = glow.rgb * halo * (1.0 - s.a) * aura * beat * (0.2 + 1.2 * lick);
	vec3 col = s.rgb * s.a;
	float a = s.a;
	// burning edge where the figure breaks up
	light += glow.rgb * s.a * (1.0 - keep) * 1.6;
	float e = 1.0 - smoothstep(0.0, 0.12, distance(uv * vec2(1.0, 0.8), face * vec2(1.0, 0.8)));
	light += glow.rgb * e * e * eyes * 0.8;
	light += mix(glow.rgb, vec3(1.0), 0.5) * (1.0 - smoothstep(0.0, 0.012, abs(uv.y - face.y))) * (1.0 - smoothstep(0.0, 0.42, abs(uv.x - face.x))) * eyes * 0.9;
	float w = 1.0 - draw;
	vec2 hilt = vec2(0.2, 0.86);
	float turn = mix(-0.14, 0.045, raise);
	vec2 q = (uv - hilt - vec2(0.0, mix(0.13, -0.06, raise))) * vec2(2.0, 1.0);
	q = vec2(q.x * cos(turn) - q.y * sin(turn), q.x * sin(turn) + q.y * cos(turn)) * vec2(0.5, 1.0) + hilt;
	q += vec2(w * 1.05, -w * 0.13);
	vec4 k = look(sword, q);
	float close = near(sword, q);
	float flame = max(close, near(sword, q + vec2(n * 0.03, 0.05 + 0.05 * lick)) * smoothstep(0.3, 0.75, lick) * 1.3);
	light += glow.rgb * flame * aura * beat * 1.4 + vec3(1.0) * close * close * aura * 0.5;
	float shine = 1.0 - smoothstep(0.0, 0.05, abs(uv.x + uv.y * 0.35 - (t * 1.15 - 0.35)));
	k.rgb += vec3(1.0, 0.97, 0.9) * shine * 0.8 + mix(glow.rgb, vec3(1.0), 0.4) * max(0.0, aura - 0.6) * 0.3;
	light *= 1.0 - k.a * 0.8;
	light *= 1.0 - 0.72 * max(col.r, max(col.g, col.b)) * s.a; // bright spirits keep their detail
	col = mix(col, k.rgb, k.a);
	a = max(a, k.a);
	light *= smoothstep(0.0, 0.1, big.x) * smoothstep(0.0, 0.1, 1.0 - big.x) * (1.0 - smoothstep(0.84, 0.97, big.y + rough * 0.16)); // no straight edges
	light += mix(glow.rgb, vec3(1.0), 0.35) * (sparks(uv, 7.0, 1.5, 1.0) + sparks(uv, 11.0, 2.3, 7.0)) * smoothstep(0.02, 0.3, halo + flame);
	float ink = texture(noise, big * vec2(0.5, 2.2)).r;
	float show = fade * smoothstep(0.0, 0.12, open * 1.5 - (1.0 - big.y) - ink * 0.35); // grows upward out of the ground
	COLOR = vec4((col + light) * show, clamp(a + max(light.r, max(light.g, light.b)) * 0.35, 0.0, 1.0) * show);
}
