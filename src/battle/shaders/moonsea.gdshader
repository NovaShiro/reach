shader_type canvas_item;
render_mode blend_premul_alpha;
// The drowned moon: a cratered ball with a black sea rising inside it, that can be cut in two. front 1 draws only the glass of water before the enemy.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float show = 1.0;
uniform float fill = 0.0;
uniform float split = 0.0;
uniform float slant = -0.55;
uniform float front = 0.0;
void fragment() {
	vec2 q = (UV * 2.0 - 1.0) * 1.7;
	vec2 along = vec2(cos(slant), sin(slant));
	vec2 n = vec2(-along.y, along.x);
	float s = dot(q, n) > 0.0 ? 1.0 : -1.0;
	vec2 p = q - s * (n * split * 0.34 + along * split * 0.5);
	float half_ = split > 0.001 ? smoothstep(0.0, 0.012, s * dot(p, n)) : 1.0;
	float r = length(p);
	float ball = (1.0 - smoothstep(0.985, 1.0, r)) * half_;
	float z = sqrt(max(1.0 - r * r, 0.0));
	vec2 uv = p / (0.55 + 0.6 * z);
	float a = texture(noise, uv * 0.42 + vec2(t * 0.012, seed)).r;
	float b = texture(noise, uv * 1.15 - vec2(t * 0.012, -seed)).g;
	float light_ = clamp(dot(normalize(vec3(p, z)), normalize(vec3(-0.45, -0.6, 0.65))), 0.0, 1.0);
	float sea = smoothstep(0.46, 0.54, a);
	float pit = smoothstep(0.60, 0.64, b) - 0.7 * smoothstep(0.64, 0.70, b);
	vec3 moon = mix(vec3(0.80, 0.85, 0.97), vec3(0.42, 0.48, 0.70), sea * 0.8 + pit * 0.35) * (0.28 + 0.85 * light_);
	// the water inside
	float wave = 0.05 * sin(p.x * 5.0 + t * 5.0) + 0.03 * sin(p.x * 11.0 - t * 7.0) + (a - 0.5) * 0.12;
	float level = 1.12 - 2.35 * fill;
	float d = p.y - level - wave;
	float wet = smoothstep(0.0, 0.015, d);
	float c1 = texture(noise, uv * 0.9 + vec2(t * 0.10, t * 0.06)).r;
	float c2 = texture(noise, uv * 0.9 - vec2(t * 0.08, -t * 0.11) + 0.37).r;
	float caus = pow(1.0 - abs(c1 - c2) * 3.2 * step(abs(c1 - c2), 0.31), 7.0) * step(abs(c1 - c2), 0.31);
	float rays = smoothstep(0.52, 0.78, texture(noise, vec2((p.x + p.y * 0.35) * 0.9 + t * 0.05, 0.3)).r) * (1.0 - smoothstep(-0.9, 0.7, p.y));
	vec3 water = mix(col.rgb * 0.34, vec3(0.008, 0.012, 0.05), smoothstep(-0.7, 0.75, p.y)) + col.rgb * caus * 0.55 * (0.25 + 0.75 * z) + col.rgb * rays * 0.35;
	float foam = (1.0 - smoothstep(0.0, 0.055, abs(d - 0.012))) * (0.55 + 0.7 * smoothstep(0.4, 0.62, c1));
	vec3 c = mix(moon, water, wet) + vec3(0.85, 0.93, 1.0) * foam * ball;
	float rim = pow(clamp(r, 0.0, 1.0), 9.0);
	c += mix(col.rgb, vec3(1.0), 0.45) * rim * 0.95;
	float glint = smoothstep(0.86, 0.9, r) * (1.0 - smoothstep(0.93, 0.96, r)) * smoothstep(0.55, 0.95, dot(normalize(p + 1e-4), normalize(vec2(-0.6, -0.8))));
	c += vec3(1.0) * glint;
	float edge = split > 0.001 ? exp(-abs(dot(p, n)) * 26.0) * half_ * ball : 0.0;
	c += (vec3(1.0) + col.rgb) * edge * 1.3;
	float al = ball;
	if (front > 0.5) {
		al = ball * (rim * 0.55 + wet * 0.17);
		c = (mix(col.rgb, vec3(1.0), 0.4) * rim * 0.8 + col.rgb * caus * 0.34 * wet + vec3(1.0) * glint + vec3(0.85, 0.93, 1.0) * foam * 0.8 + (vec3(1.0) + col.rgb) * edge) * ball;
		COLOR = vec4(c, al) * show;
	} else {
		float rr = length(q);
		float ang = atan(q.y, q.x) / 6.28318;
		float beam = texture(noise, vec2(ang * 3.0, seed + t * 0.05)).r;
		float halo = exp(-max(rr - 0.97, 0.0) * (4.2 + 3.0 * (0.5 - beam))) * (1.0 - smoothstep(1.35, 1.7, rr)) * (1.0 - al);
		COLOR = vec4(c * al + mix(col.rgb, vec3(0.7, 0.8, 1.0), 0.35) * halo * 0.62 * (1.0 - split * 0.5), al) * show;
	}
}
