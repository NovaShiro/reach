shader_type canvas_item;
render_mode blend_premul_alpha;
// The floor has become a page. Something swims along under it, arms have come up through it, and a piece of it is torn out: the page below is blank.
uniform sampler2D page : repeat_enable, filter_linear_mipmap; // tools/page.mjs: tone, ink, creases
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec2 size = vec2(2000.0, 400.0); // of this rectangle, screen points
uniform vec2 from = vec2(0.0); // where it went in; all places here are measured from the upper left corner
uniform float spread = 0.0; // how far the paper has come from there
uniform vec2 hump = vec2(0.0);
uniform float high = 0.0; // how strongly it bulges
uniform vec4 torn = vec4(0.0); // the piece that is taken: middle, half size
uniform float took = 0.0; // how much of it is gone, from the far edge, 0..1
uniform vec3 holes[7]; // place, half width
uniform float gone = 0.0; // it crumbles away again
uniform float page_w = 1000.0;
uniform vec2 page_at = vec2(0.0);
const float LIE = 0.36; // the floor is seen from low down

float n(vec2 p) { return texture(noise, p).r - 0.5; }
float lump(vec2 g) { // how high the paper stands, g on the ground
	vec2 h = vec2(hump.x, hump.y / LIE), f = vec2(from.x, from.y / LIE);
	vec2 q = g - h;
	float a = exp(-dot(q * vec2(0.80, 1.0), q * vec2(0.80, 1.0)) / 20000.0) * high * (1.0 + n(g * 0.0016 + TIME * 0.05) * 0.5);
	vec2 w = h - f;
	float l = max(1.0, length(w)), u = clamp(dot(g - f, w) / (l * l), 0.0, 1.0);
	float side = length(g - f - w * u) + n(g * 0.0011) * 70.0;
	return a * 250.0 + exp(-side * side / 4200.0) * min(1.0, high + 0.45) * 34.0 * smoothstep(0.0, 60.0, l); // the furrow it leaves
}
void fragment() {
	vec2 px = UV * size;
	vec2 g = vec2(px.x, px.y / LIE);
	float up = lump(g);
	g.y += up * 0.9; // what stands up covers what lies behind it
	up = mix(up, lump(g), 0.7);
	g.y = px.y / LIE + up * 0.9;
	up = lump(g);
	vec2 e = vec2(7.0, 0.0);
	vec2 slope = vec2(lump(g + e.xy) - lump(g - e.xy), lump(g + e.yx) - lump(g - e.yx)) / 14.0;
	vec2 uv = (g - vec2(page_at.x, page_at.y / LIE)) / page_w + 0.5;
	vec3 t = texture(page, uv).rgb;
	float worry = 0.35 + 0.65 * clamp(up / 60.0, 0.0, 2.2); // the more it is stretched, the more it creases
	vec2 d = vec2(1.0 / 512.0, 0.0);
	float crease = (textureLod(page, uv * 1.7, 0.0).b - 0.5) * worry;
	float light = 0.66 - slope.x * 0.42 - slope.y * 0.16 + crease * 0.65 + clamp(up, 0.0, 200.0) * 0.0012;

	// where it ends
	vec2 a = g - vec2(from.x, from.y / LIE);
	float r = length(a);
	float ang = atan(a.y, a.x);
	float ragged = n(vec2(ang * 0.35, 0.3)) * 190.0 + n(g * 0.0009) * 130.0 + n(g * 0.0030) * 44.0;
	float in_ = spread - r + ragged * smoothstep(0.0, 260.0, spread);
	vec2 b = min(px, size - px); // and it never fills more than its rectangle
	in_ = min(in_, (min(b.x * 0.9, b.y / LIE) - 34.0) * 1.0 + n(g * 0.0008 + 0.4) * 150.0 + n(g * 0.0031) * 46.0);
	in_ -= smoothstep(0.0, 1.0, gone) * 1500.0 * (0.35 + n(g * 0.0014) + 0.4 * gone);
	float cover = smoothstep(0.0, 5.0, in_);
	float curl = smoothstep(46.0, 0.0, in_); // its edge is brown, and lifts
	vec3 c = mix(vec3(0.060, 0.045, 0.036), vec3(0.560, 0.475, 0.345) * (0.55 + 0.62 * t.r), clamp(light, 0.0, 1.3));
	c = mix(c, vec3(0.014, 0.010, 0.016), t.g * 0.88);
	c = mix(c, vec3(0.115, 0.065, 0.035), curl * 0.75);
	c += vec3(0.20, 0.16, 0.10) * smoothstep(9.0, 3.0, in_);
	// the piece that is torn out
	vec2 k = abs(px - torn.xy) - torn.zw;
	float jag = n(px * vec2(0.0011, 0.0022)) * 34.0 + n(px * vec2(0.0036, 0.005)) * 12.0;
	float inside = -max(k.x, k.y / 0.6) + jag;
	float line = (torn.y - torn.w + took * 2.2 * torn.w) - px.y + jag * 0.6; // it leaves the floor from the far edge
	float hole = smoothstep(0.0, 1.5, min(inside, line)) * step(0.001, took);
	float cast = smoothstep(26.0, 0.0, min(inside, line)); // the torn edge throws a shadow on the page below
	vec3 blank = vec3(0.480, 0.435, 0.355) * (0.72 + 0.30 * t.r) * (0.86 + 0.5 * (textureLod(page, uv * 0.8 + 0.3, 1.0).b - 0.5));
	blank *= 1.0 - 0.72 * cast;
	c = mix(c, blank, hole);
	c += vec3(0.42, 0.38, 0.30) * smoothstep(5.0, 1.0, abs(min(inside, line) + 2.0)) * step(0.001, took) * (1.0 - hole) * 0.7; // white fibres
	// where the arms came through
	for (int i = 0; i < 7; i++) {
		if (holes[i].z < 1.0) continue;
		vec2 q = (px - holes[i].xy) / vec2(1.0, 0.40);
		float w = holes[i].z * (1.0 + 0.55 * n(vec2(atan(q.y, q.x) * 0.35, float(i) * 0.31))) - length(q);
		c = mix(c, vec3(0.006, 0.005, 0.010), smoothstep(-1.0, 2.0, w));
		c += vec3(0.34, 0.30, 0.22) * smoothstep(4.0, 0.0, abs(w + 3.0)) * 0.8;
		c *= 1.0 - 0.4 * smoothstep(-26.0, 0.0, w) * (1.0 - smoothstep(-1.0, 2.0, w));
	}
	float shade = smoothstep(-34.0, 0.0, in_) * 0.55; // it lies a finger above the stone
	COLOR = vec4(c * cover, max(cover, shade * (1.0 - cover) * step(1.0, spread)));
}
