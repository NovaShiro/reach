shader_type canvas_item;
render_mode blend_premul_alpha;
// Five claws have been through here: what they tore stands open, black at the lips, and light comes out of it. The claws went from left to right.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float seed = 0.0;
uniform float t = 0.0;
uniform float head = 0.0; // how far the claws have come, 0 .. 1.2
uniform float open = 0.0; // how wide the tears stand
uniform float dark = 1.0; // how black their lips are
uniform float bend = 0.16;
uniform float fan = 0.135; // how far apart they are
void fragment() {
	float x = UV.x;
	float mid = x - 0.5;
	vec3 sum = vec3(0.0);
	float a = 0.0;
	for (int i = 0; i < 5; i++) {
		float k = float(i) - 2.0;
		float late = 0.03 * abs(k + 0.6);
		float from = 0.03 + 0.05 * fract(sin(float(i) * 12.9 + seed) * 43.7);
		float to = 0.99 - 0.06 * fract(sin(float(i) * 7.3 + seed) * 91.1);
		float u = clamp((x - from) / (to - from), 0.0, 1.0);
		float n = texture(noise, vec2(x * 0.75 + seed, float(i) * 0.21 + seed)).r - 0.5;
		float m = texture(noise, vec2(x * 3.4 + seed, float(i) * 0.37)).g - 0.5;
		float y = UV.y - (0.5 + k * fan * (0.72 + 0.40 * u) + bend * (4.0 * mid * mid - 0.5) + n * 0.018 + m * 0.007);
		float shape = pow(u, 0.45) * pow(1.0 - u, 0.8) * 1.75; // thick where they went in, and a long thin end
		float w = 0.026 * shape * open * (1.0 - 0.12 * abs(k)) * (0.8 + 0.6 * (m + 0.5));
		float cut = (1.0 - smoothstep(head - late - 0.05, head - late, x)) * step(0.0001, u) * step(u, 0.9999);
		float d = abs(y);
		float core = (1.0 - smoothstep(w * 0.45, w + 0.0001, d)) * step(0.0004, w);
		float lip = (1.0 - smoothstep(w * 0.9, w * 2.6 + 0.004, d)) * shape;
		float ray = texture(noise, vec2(x * 5.0 + y * 1.2 + seed, float(i) * 0.31 - t * 0.35)).r;
		float glow = exp(-d * 34.0) * 0.40 * shape + exp(-d * 11.0) * 0.55 * smoothstep(0.50, 0.80, ray) * shape;
		vec3 c = vec3(1.0, 0.97, 0.88) * core + col.rgb * glow * min(open, 1.0);
		float hot = (1.0 - smoothstep(0.0, 0.14, abs(x - head + late + 0.03))) * exp(-d * 60.0) * step(head, 1.02);
		c += vec3(1.0, 0.94, 0.80) * hot;
		float ink = max(lip * dark * 0.80 * min(open * 1.4, 1.0), core);
		sum = sum * (1.0 - ink * 0.8 * cut) + c * cut;
		a = max(a, max(ink, glow * 0.18) * cut);
	}
	COLOR = vec4(sum * COLOR.a, clamp(a, 0.0, 1.0) * COLOR.a);
}
