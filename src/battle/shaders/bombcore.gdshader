shader_type canvas_item;
render_mode blend_premul_alpha;
// Fire pressed into a ball: a black crust turning over a white-hot inside, with everything around it falling in along spiral arms.
// crush 0..1: how hard it has been pressed together.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float crush = 0.0;
uniform float cells = 5.0; // how many plates the crust is broken into, across
uniform float hot = 0.0; // a small one glows through
vec2 spot(vec2 c) { c = mod(c, 64.0); return fract(sin(vec2(dot(c, vec2(127.1, 311.7)), dot(c, vec2(269.5, 183.3)))) * 43758.5453); }
// How far it is to the nearest crack between the plates, and which plate this is.
vec2 crust(vec2 p) {
	vec2 g = floor(p), f = fract(p), at = vec2(0.0), who = vec2(0.0);
	float best = 9.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec2 o = vec2(float(i), float(j));
		vec2 q = o + 0.12 + 0.76 * spot(g + o) - f;
		float l = dot(q, q);
		if (l < best) { best = l; at = q; who = g + o; }
	}
	float e = 9.0;
	for (int j = -2; j <= 2; j++) for (int i = -2; i <= 2; i++) {
		vec2 o = vec2(float(i), float(j));
		vec2 q = o + 0.12 + 0.76 * spot(g + o) - f;
		vec2 way = q - at;
		if (dot(way, way) > 0.0001) e = min(e, dot(0.5 * (at + q), normalize(way)));
	}
	return vec2(e, spot(who + 7.0).x);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ang = atan(p.y, p.x) / 6.28318;
	float R = 0.44 + 0.012 * sin(t * 31.0) + (texture(noise, vec2(ang + t * 0.2, t * 0.7)).r - 0.5) * 0.05 * (1.0 - crush);
	vec3 c = vec3(0.0);
	float a = 0.0;
	float q = r / R;
	if (q < 1.0) {
		float z = sqrt(1.0 - q * q);
		vec3 n = vec3(p / R, z);
		n.xy = mat2(vec2(0.92, 0.39), vec2(-0.39, 0.92)) * n.xy;
		float turn = t * mix(0.9, 2.6, crush);
		vec2 m = vec2(atan(n.x, n.z) * 0.62 + turn, asin(clamp(n.y, -1.0, 1.0)) * 0.75) * cells * 0.62;
		m += (texture(noise, m * 0.045 + seed).rg - 0.5) * 0.55; // the plates are not cut with a ruler
		vec2 k = crust(m + floor(seed * 40.0));
		float beat = 0.5 + 0.5 * sin(t * 19.0 + k.y * 6.28);
		float gap = mix(0.055, 0.17, crush) + 0.05 * hot + 0.015 * beat;
		float crack = 1.0 - smoothstep(gap * 0.35, gap, k.x);
		float under = 1.0 - smoothstep(0.0, gap * 3.6, k.x);
		float rim = pow(1.0 - z, 2.2);
		vec3 fire = mix(col.rgb, vec3(1.0, 0.86, 0.50), 0.30 + 0.45 * max(crush, hot));
		c = mix(vec3(0.050, 0.012, 0.014), vec3(0.13, 0.028, 0.022), k.y); // each plate its own black
		c += vec3(0.20, 0.075, 0.05) * pow(max(dot(n, normalize(vec3(-0.45, -0.70, 0.55))), 0.0), 3.0) * (1.0 - under);
		c += vec3(0.66, 0.085, 0.018) * under * (0.65 + 0.35 * beat + 0.6 * hot);
		c = mix(c, fire, crack);
		c = mix(c, vec3(1.0, 0.95, 0.80), crack * (1.0 - smoothstep(0.0, gap * 0.45, k.x)) * (0.35 + 0.65 * crush));
		c = mix(c, mix(col.rgb, vec3(1.0, 0.93, 0.74), 0.25 + 0.6 * crush), clamp(rim * 1.2, 0.0, 1.0));
		c = mix(c, vec3(1.0, 0.80, 0.42), 0.55 * crush * exp(-q * q * 1.6)); // pressed, it is brightest in the middle
		a = 1.0 - smoothstep(0.985, 1.0, q);
		c *= a;
	}
	float out_ = max(q - 1.0, 0.0);
	float edge = 1.0 - smoothstep(0.72, 1.0, r);
	float arm = texture(noise, vec2(ang * 3.0 + log(r + 0.05) * 0.9 + t * 1.1, log(r + 0.05) * 0.55 + t * 1.5 + seed)).r;
	float fine = texture(noise, vec2(ang * 8.0 + log(r + 0.05) * 1.6 + t * 1.6, log(r + 0.05) * 1.1 + t * 2.4)).g;
	float s = smoothstep(0.50, 0.80, arm * 0.6 + fine * 0.45) * exp(-out_ * 1.7);
	float halo = exp(-out_ * mix(5.0, 4.0, crush));
	float ring = exp(-abs(q - 1.03) * 34.0);
	vec3 o = (col.rgb * (s * 0.9 + halo * 0.55) + mix(col.rgb, vec3(1.0, 0.92, 0.7), 0.6) * ring * (0.55 + 0.5 * crush)) * edge;
	float dark = exp(-out_ * 2.2) * 0.62 * edge; // it takes the light from around itself
	COLOR = vec4(c + o * (1.0 - a), a + (1.0 - a) * clamp(dark + s * 0.35 * edge, 0.0, 1.0)) * COLOR.a;
}
