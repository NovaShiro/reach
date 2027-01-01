shader_type canvas_item;
render_mode unshaded;
// The world, torn along two lines that cross, and what is behind it. open: 0 a hair .. 1 wide; pull: how hard what is around it is dragged in.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 size = vec2(1600.0, 900.0);
uniform vec4 one = vec4(-600.0, -150.0, 600.0, 150.0);
uniform vec4 two = vec4(-600.0, 150.0, 600.0, -150.0);
uniform float open = 0.0;
uniform float pull = 0.0;
uniform float t = 0.0;
uniform float on = 1.0;
uniform float shift = 1.0; // the screen's px for one of the battlefield's

// how far inside the tear a place is, in px (below 0: outside)
float tear(vec2 p, vec4 l, float s) {
	vec2 d = l.zw - l.xy;
	float len = length(d);
	d /= len;
	float u = dot(p - l.xy, d);
	float off = dot(p - l.xy, vec2(-d.y, d.x));
	float k = clamp(u / len, 0.0, 1.0);
	float mid = -dot(l.xy, d); // where the two cross
	float near = exp(-pow((u - mid) / (len * 0.27), 2.0));
	float side = off > 0.0 ? 1.0 : -1.0;
	// broken, not cut: the edge runs in straight pieces of unequal length
	float q = u / 46.0 + side * 3.7 + s;
	float a = texture(noise, vec2(floor(q) * 0.173, s)).r, b = texture(noise, vec2((floor(q) + 1.0) * 0.173, s)).r;
	float jag = mix(a, b, fract(q)) - 0.45;
	float fine = texture(noise, vec2(u * 0.011, s + side * 0.21)).r - 0.5;
	float ends = smoothstep(0.0, 0.16, k) * smoothstep(0.0, 0.16, 1.0 - k);
	float w = ends * (4.0 + open * (26.0 + 172.0 * near) * (1.0 + 0.85 * jag) + fine * 12.0 * open);
	float past = max(-u, u - len);
	return past > 0.0 ? -length(vec2(past, off)) : w - abs(off);
}

void fragment() {
	vec2 p = (UV - 0.5) * size;
	float f = max(tear(p, one, 0.13), tear(p, two, 0.57));
	float r = length(p * vec2(0.8, 1.25));
	float ang = atan(p.y, p.x);
	// what is behind it: no floor, no far wall; everything in there runs away from here
	float depth = log(r + 26.0);
	float turn = ang / 6.28318;
	float cloud = texture(noise, vec2(turn * 2.0 + depth * 0.24, depth * 0.55 + t * 0.55)).r;
	float cloud2 = texture(noise, vec2(turn * 3.0 - depth * 0.15 + 0.4, depth * 0.9 + t * 0.95)).r;
	float ray = pow(texture(noise, vec2(turn * 9.0 + 0.2, depth * 0.35 + t * 1.5)).r, 5.0);
	vec3 deep = mix(vec3(0.012, 0.004, 0.03), vec3(0.20, 0.09, 0.42), pow(cloud * cloud2 * 1.9, 1.6));
	deep += vec3(0.62, 0.50, 0.95) * ray * 1.5 * smoothstep(30.0, 190.0, r);
	vec2 cell = floor(p / 17.0), in_ = fract(p / 17.0) - 0.5;
	float star = texture(noise, cell * 0.0371).r;
	deep += vec3(0.85, 0.8, 1.0) * smoothstep(0.74, 0.80, star) * smoothstep(0.13, 0.0, length(in_)) * (0.6 + 0.4 * sin(t * 9.0 + star * 90.0));
	deep *= mix(0.25, 1.0, smoothstep(0.0, 120.0, r)); // darkest in the middle
	deep *= 1.0 - 0.45 * exp(-max(f, 0.0) / 26.0);
	// round it the world is dragged toward the edge
	float out_ = max(-f, 0.0);
	float drag = exp(-out_ / 120.0) * pull;
	vec2 to = -normalize(p + 0.001) * -46.0 * drag;
	to += vec2(-p.y, p.x) / (r + 1.0) * 26.0 * drag;
	vec3 world = texture(screen, SCREEN_UV + to * shift * SCREEN_PIXEL_SIZE).rgb * (1.0 - 0.35 * drag);
	float inside = smoothstep(-0.8, 0.8, f);
	float rim = exp(-abs(f) / 2.6), glow = exp(-out_ / (12.0 + 26.0 * open));
	vec3 c = mix(world, deep, inside);
	c += vec3(0.95, 0.90, 1.0) * rim * 1.1 + vec3(0.42, 0.26, 0.90) * (glow * 0.55 * (1.0 - inside) + exp(-max(f, 0.0) / 15.0) * inside * 0.5);
	float edge = smoothstep(0.5, 0.38, abs(UV.x - 0.5)) * smoothstep(0.5, 0.38, abs(UV.y - 0.5));
	COLOR = vec4(c, max(max(inside, rim), max(glow * 0.8, smoothstep(0.02, 0.2, drag))) * edge * on);
}
