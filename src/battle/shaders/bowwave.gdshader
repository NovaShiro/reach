shader_type canvas_item;
render_mode blend_premul_alpha;
// The sea a ship throws aside: it stands up in front of the stem, rolls over in scallops and runs back along the hull. The ship sails to the right.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float high = 0.0; // 0 nothing .. 1 full speed
uniform float solid = 1.0;
float crest(float s, float q) { // height of layer q, s behind the front
	float rise = 1.0 - pow(1.0 - clamp(s / 0.13, 0.0, 1.0), 2.2);
	float back = exp(-max(s - 0.10, 0.0) * (3.0 + q * 1.2));
	float lobe = abs(sin(s * (24.0 - q * 5.0) + t * (17.0 + q * 3.0) + q * 1.7 + seed * 9.0));
	return rise * back * (1.0 - 0.26 * q) * (0.80 + 0.24 * sqrt(lobe));
}
void fragment() {
	float y = 1.0 - UV.y;
	float px = fwidth(UV.y);
	float n = texture(noise, vec2(UV.x * 0.9 + t * 0.7 + seed, y * 0.5 - t * 0.4)).r;
	float m = texture(noise, vec2(UV.x * 1.8 + t * 1.3, y * 1.2 + seed)).g;
	vec3 c = vec3(0.0);
	float a = 0.0;
	for (int i = 0; i < 3; i++) {
		float q = float(i);
		float bend = 0.10 * sin(clamp(y / max(high, 0.05), 0.0, 1.0) * 2.6) * (1.0 - q * 0.25); // the front leans out and rolls back in
		float s = 0.84 - q * 0.05 + bend - UV.x + (n - 0.5) * 0.02;
		float top = crest(s, q) * high * 0.86 + (m - 0.5) * 0.05 * high;
		float d = min(top - y, s * 1.2);
		float in_ = smoothstep(0.0, px * 1.5, d);
		float lip = 1.0 - smoothstep(0.018, 0.034 + 0.05 * m, d);
		float deep = clamp((top - y) / max(top, 0.02), 0.0, 1.0);
		vec3 w = mix(col.rgb * (0.62 - 0.12 * q), col.rgb * vec3(0.10, 0.17, 0.23), smoothstep(0.05, 0.62, deep + (n - 0.5) * 0.3));
		float line = smoothstep(0.045, 0.02, abs(fract(deep * 3.2 + s * 1.5 + n * 0.5) - 0.5) - 0.01) * (1.0 - deep) * 0.55; // lines drawn along the roll
		w = mix(w, mix(col.rgb, vec3(0.90, 0.98, 0.97), 0.72), clamp(lip * 0.95 + line, 0.0, 1.0));
		w = mix(w, vec3(0.80, 0.94, 0.94), smoothstep(0.10, 0.03, y) * smoothstep(0.42, 0.6, m) * 0.8);
		c = mix(c, w, in_);
		a = mix(a, 1.0, in_);
	}
	a *= solid * smoothstep(0.0, 0.08 + 0.05 * n, y) * smoothstep(0.0, 0.22, UV.x) * smoothstep(0.02, 0.12, high);
	COLOR = vec4(c * a, a) * COLOR.a;
}
