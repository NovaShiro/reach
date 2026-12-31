shader_type canvas_item;
render_mode blend_premul_alpha;
// The floor as the King of Order wants it: straight lines, square stones, everything in its place. When he has spoken, the whole square goes down.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float seed = 0.0;
uniform float t = 0.0;
uniform float head = 0.0; // how far the lines have come, 0 .. 1.3, from his side
uniform float glow = 1.0;
uniform float sunk = 0.0;
uniform float fade = 1.0;
float line(float x, float w) { float f = fwidth(x); float d = abs(fract(x - 0.5) - 0.5); return 1.0 - smoothstep(w * f * 0.5, w * f * 0.5 + f, d); }
float edge(float d, float w) { float f = fwidth(d); return 1.0 - smoothstep(w * f, (w + 1.2) * f, abs(d)); }
void fragment() {
	float v = UV.y;
	float hw = mix(0.375, 0.5, v);
	float x = (UV.x - 0.5) / hw; // -1 .. 1 across the square
	float z = v * 1.6 / (1.0 + 0.6 * v); // depth
	float inside = step(abs(x), 1.0);
	float from = (x + 1.0) * 0.5;
	float come = 1.0 - smoothstep(head - 0.06, head, from + 0.05 * abs(z - 0.5));
	float front = exp(-abs(from - head + 0.04) * 26.0) * step(head, 1.15);
	float grid = max(line(x * 5.0, 1.0), line(z * 5.0, 1.0));
	vec2 tile = floor(vec2(x * 5.0 + 0.0, z * 5.0));
	float own = fract(sin(dot(tile, vec2(12.9898, 78.233)) + seed) * 43758.5453);
	vec2 q = fract(vec2(x * 5.0, z * 5.0));
	float bevel = smoothstep(0.0, 0.16, q.y) * (1.0 - smoothstep(0.92, 1.0, q.y)) * smoothstep(0.0, 0.06, q.x) * (1.0 - smoothstep(0.94, 1.0, q.x));
	float polish = bevel * (0.35 + 0.65 * own) * (0.5 + 0.5 * texture(noise, vec2(x * 0.5 + z * 0.25 + seed, z * 0.4 - t * 0.03)).r) * (0.75 + 0.25 * sin(t * 2.2 + own * 6.28)); // each stone has its own light
	float halo = max(exp(-abs(fract(x * 5.0 - 0.5) - 0.5) * 22.0), exp(-abs(fract(z * 5.0 - 0.5) - 0.5) * 16.0)) * 0.22;
	float run = pow(max(0.0, sin(from * 9.0 - t * 5.0)), 8.0);
	float rim = max(edge(abs(x) - 0.996, 1.6), max(edge(v - 0.012, 1.4), edge(v - 0.988, 1.6)));
	// the walls it has left standing round itself
	float deep = 0.24 * sunk;
	float back = step(v, deep) * step(0.001, sunk);
	float side = step(1.0 - deep * 0.42 * (1.0 - v * 0.5), abs(x)) * (1.0 - back) * step(0.001, sunk);
	float stone = texture(noise, vec2(UV.x * 2.4 + seed, v * 1.3)).r;
	float wall = max(back, side);
	vec3 c = col.rgb * (halo + 0.10 * run + 0.30 * polish) * glow;
	float lit = grid * (0.34 + 0.50 * run) * glow;
	c += mix(col.rgb, vec3(1.0, 0.95, 0.82), 0.45) * lit;
	c += vec3(1.0, 0.93, 0.76) * front * (grid + 0.25) * glow;
	float a = max(max(lit * 0.8, 0.30 * bevel), 0.55 * sunk);
	c = mix(c, col.rgb * (0.10 + 0.55 * smoothstep(0.55, 1.0, v / max(deep, 0.001)) * glow) + vec3(0.035, 0.03, 0.05) * stone, back);
	c = mix(c, vec3(0.05, 0.045, 0.07) * (0.6 + stone) + col.rgb * 0.10 * glow, side);
	a = mix(a, 0.94, wall);
	float r = clamp(rim * (0.30 + 0.45 * glow), 0.0, 1.0);
	c = mix(c, vec3(1.0, 0.92, 0.72), r);
	a = max(a, r);
	float k = inside * come * fade * COLOR.a;
	COLOR = vec4(c * k, clamp(a, 0.0, 1.0) * k);
}
