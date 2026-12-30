shader_type canvas_item;
render_mode blend_premul_alpha;
// The lock on the gate of the dead, struck by the gavel: runes write themselves on the air, the air cracks like glass, falls out, and what is behind it shows.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform sampler2D seal : filter_linear_mipmap;
uniform vec3 parts = vec3(0.0); // how much of the ring, the wheel and the scales is written
uniform float hot = 0.0;
uniform float crack = 0.0; // how far the cracks have run, 0..1.2
uniform float open = 0.0; // how far the air has fallen out, 0..1.2
uniform float a = 1.0;
uniform vec2 hit = vec2(0.0, -0.3); // where he struck it
uniform vec4 col : source_color = vec4(0.25, 0.70, 0.57, 1.0);
const float SIDE = 1.30; // the picture reaches this far past the ring

vec2 cell(vec2 p) { return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); }

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * SIDE;
	float r = length(p);
	// broken glass: long splinters round the blow, smaller ones close to it
	vec2 h = p - hit;
	float hr = length(h);
	vec2 g = vec2(atan(h.y, h.x) / TAU * 15.0, log(hr + 0.07) * 2.5);
	vec2 gi = floor(g), gf = fract(g);
	float d1 = 9.0, d2 = 9.0;
	vec2 who = vec2(0.0), mid = vec2(0.0);
	for (int y = -1; y < 2; y++) for (int x = -1; x < 2; x++) {
		vec2 o = vec2(float(x), float(y));
		vec2 id = gi + o;
		id.x = mod(id.x + 30.0, 15.0);
		vec2 c = o + 0.12 + 0.76 * cell(id) - gf;
		float d = dot(c, c);
		if (d < d1) { d2 = d1; d1 = d; who = id; mid = c + g; } else if (d < d2) d2 = d;
	}
	float line = sqrt(d2) - sqrt(d1);
	float away = exp(mid.y / 2.5) - 0.07; // how far this splinter lies from the blow
	float luck = cell(who + 7.0).x;
	vec2 at = hit + vec2(cos(mid.x / 15.0 * TAU), sin(mid.x / 15.0 * TAU)) * away;
	float lim = 0.80 + 0.16 * luck; // the hole keeps inside the ring, its rim is jagged
	float fell = smoothstep(0.0, 0.06, open * 1.5 - away - luck * 0.18) * step(length(at), lim);
	float ran = smoothstep(0.0, 0.10, crack * 1.7 - hr + (luck - 0.5) * 0.2) * smoothstep(1.18, 0.98, r + luck * 0.14);
	float w = 0.030 + 0.030 * smoothstep(0.6, 0.0, hr);
	float cut = smoothstep(w, w * 0.25, line) * ran;
	float halo = smoothstep(0.24, 0.0, line) * ran * 0.22;

	// the seal
	vec2 su = p * 0.5 + 0.5;
	float turn = fract(atan(p.y, p.x) / TAU + 0.25);
	float both = min(turn, 1.0 - turn) * 2.0;
	vec3 want = vec3(both, 1.0 - both, r / 0.42);
	vec3 on = smoothstep(want - 0.03, want, parts * 1.04) * step(vec3(0.001), parts);
	vec3 edge = exp(-abs(parts * 1.04 - want) * 22.0) * step(parts, vec3(0.999)) * step(vec3(0.001), parts);
	vec2 slip = (cell(who) - 0.5) * 0.05 * smoothstep(0.0, 0.3, crack * 1.7 - hr); // each splinter shows its piece a little out of place
	float sp = TIME * 0.35 * step(0.02, open);
	vec2 ru = mat2(vec2(cos(sp), sin(sp)), vec2(-sin(sp), cos(sp))) * p * 0.5 + 0.5;
	float in_ = step(r, 1.0);
	vec3 m = vec3(texture(seal, ru).r, texture(seal, su + slip).gb) * in_;
	vec3 n1 = vec3(textureLod(seal, ru, 3.5).r, textureLod(seal, su + slip, 3.5).gb) * smoothstep(1.08, 0.96, r);
	vec3 keep = vec3(1.0, 1.0 - fell, 1.0 - fell);
	float s = clamp(dot(m, on * keep), 0.0, 1.0);
	float glow = dot(n1, on * keep) * 0.55;
	float white = clamp(hot + dot(edge, m) * 2.0, 0.0, 1.0);
	vec3 c = mix(col.rgb, vec3(0.92, 1.0, 0.97), white) * s + col.rgb * glow * (1.0 + hot);
	float k = s * 0.85;
	// the panes that still hang there: a breath of cold on them
	float pane = ran * (1.0 - fell) * step(r, 1.0) * (0.05 + 0.13 * luck);
	c += vec3(0.30, 0.62, 0.55) * pane;
	k += pane * 0.8;

	// behind it: down, and down
	float ang = atan(p.y, p.x) / TAU;
	float lr = log(r + 0.035);
	vec2 q0 = vec2(ang * 2.0 + lr * 0.42 - TIME * 0.10, lr * 0.34 - TIME * 0.30);
	float n = texture(noise, q0).r;
	float nn = texture(noise, q0 * 2.0 + vec2(TIME * 0.06 + n * 0.10, n * 0.16)).g;
	float n3 = texture(noise, vec2(ang * 6.0 + lr * 1.1 - TIME * 0.2, lr * 0.95 - TIME * 0.62)).b;
	float mist = smoothstep(0.30, 0.85, n * 0.52 + nn * 0.33 + n3 * 0.15);
	float arms = 0.5 + 0.5 * sin(TAU * (ang * 3.0 + lr * 0.62 - TIME * 0.16) + (n - 0.5) * 5.0); // it turns, slowly, and draws the eye down
	vec3 u = mix(vec3(0.004, 0.010, 0.014), vec3(0.03, 0.15, 0.135), mist * (0.35 + 0.65 * arms));
	u += vec3(0.16, 0.50, 0.40) * pow(mist * arms, 2.2) * 0.9;
	u += vec3(0.60, 1.0, 0.84) * (exp(-r * r * 60.0) * 0.9 + exp(-r * 6.0) * 0.40 * (0.6 + 0.4 * mist)); // a light far down
	u *= mix(1.0, 0.35, smoothstep(0.45, 1.0, r)); // the walls are dark
	c = mix(c, u, fell * step(r, 1.02));
	k = mix(k, 1.0, fell * step(r, 1.02));
	c += vec3(0.80, 1.0, 0.93) * cut * (1.0 - fell) + col.rgb * halo * (1.0 - fell);
	k = max(k, cut * (1.0 - fell));
	// the raw edge of the hole
	c += vec3(0.55, 1.0, 0.82) * smoothstep(0.10, 0.0, line) * fell * smoothstep(0.55, 0.95, length(at)) * 0.9;
	COLOR = vec4(c * a, clamp(k, 0.0, 1.0) * a);
}
