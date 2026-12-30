shader_type canvas_item;
render_mode blend_premul_alpha;
// The wind out of the underworld: it leaves the gate at the left end and tears away to the right, widening. head and tail 0..1.3.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform float head = 0.0;
uniform float tail = 0.0;
uniform float dens = 1.0;
uniform float seed = 0.0;
uniform float mouth = 0.40; // how wide it is at the gate, half heights

void fragment() {
	float x = UV.x;
	float t = TIME;
	float w0 = texture(noise, vec2(x * 0.5 - t * 1.1 + seed, seed)).r - 0.5;
	float y = (UV.y * 2.0 - 1.0 + w0 * 0.30 * x) / mix(mouth, 0.92, pow(x, 0.6));
	float big = texture(noise, vec2(x * 0.60 - t * 0.95 + seed, y * 0.42 + w0 * 0.3 + 0.10 * sin(t * 1.7 + x * 4.0))).r;
	float mid = texture(noise, vec2(x * 1.35 - t * 1.9 + big * 0.10, y * 0.95 - x * 0.3 + seed + big * 0.18)).g;
	float hair = texture(noise, vec2(x * 1.6 - t * 2.9 + seed, y * 1.7 + big * 0.5)).b;
	float edge = 1.0 - abs(y) + (big - 0.5) * 1.1 + (mid - 0.5) * 0.5;
	float body = smoothstep(0.05, 0.65, edge);
	float cut = smoothstep(0.0, 0.16, head - x + (mid - 0.5) * 0.3 - abs(y) * 0.10) * smoothstep(0.0, 0.25, x - tail + 0.25 + (big - 0.5) * 0.4);
	float smoke = smoothstep(0.32, 0.80, big * 0.55 + mid * 0.45);
	float wisp = smoothstep(0.50, 0.95, mid * 0.5 + hair * 0.5) * smoothstep(0.0, 0.6, edge);
	vec3 c = mix(vec3(0.004, 0.012, 0.016), vec3(0.028, 0.105, 0.095), smoke);
	c += vec3(0.14, 0.44, 0.36) * (pow(smoke, 3.0) * 0.45 + wisp * 0.60);
	c += vec3(0.30, 0.75, 0.60) * smoothstep(0.20, 0.0, head - x) * step(x, head) * smoke * 0.4;
	float k = body * cut * mix(0.30, 1.0, smoke) * dens * smoothstep(1.0, 0.88, abs(UV.y * 2.0 - 1.0)) * smoothstep(1.0, 0.90, x) * smoothstep(0.0, 0.02, x);
	COLOR = vec4(c * k, k * 0.86);
}
