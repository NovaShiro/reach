shader_type canvas_item;
render_mode blend_premul_alpha;
// A dragon's breath from the left end to the right: a jet at the teeth that rolls open into billows, white-hot inside, red and sooty where it dies. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float open = 1.0; // how wide it rolls out at the far end
void fragment() {
	float x = UV.x;
	float y = UV.y * 2.0 - 1.0;
	float reach = smoothstep(0.0, 0.16, prog) * 1.2;
	float tail = smoothstep(0.80, 1.0, prog) * 1.25; // it lets go at the mouth first
	float wide = mix(0.10, 0.80 * open, pow(x, 0.8));
	float sway = (texture(noise, vec2(x * 0.32 - t * 0.9 + seed, seed)).r - 0.5) * 0.34 * x;
	float a = (y + sway) / wide;
	// billows: large rolls, carried along and turning outwards, with small licks on top
	float roll = texture(noise, vec2(x * 0.75 - t * 1.55 + seed, a * 0.22 + seed * 3.0)).r;
	float curl = texture(noise, vec2(x * 1.5 - t * 2.3 - roll * 0.25, a * 0.42 - abs(a) * t * 0.12 + seed)).g;
	float lick = texture(noise, vec2(x * 3.2 - t * 3.6 + roll * 0.4, a * 0.9 + curl * 0.35)).r;
	float d = 1.0 - abs(a) + (roll - 0.5) * mix(0.35, 1.7, x) + (curl - 0.5) * mix(0.2, 1.1, x) + (lick - 0.5) * 0.45;
	float front = reach - x + (curl - 0.5) * 0.30;
	float back = x - tail + 0.06 + (roll - 0.5) * 0.35;
	float body = smoothstep(0.02, 0.16, d) * smoothstep(0.0, 0.10, front) * smoothstep(0.0, 0.10, back);
	float heat = d * mix(1.45, 0.72, x) + (lick - 0.5) * 0.35 - smoothstep(0.25, 0.0, front) * 0.25;
	vec3 c = mix(vec3(0.10, 0.025, 0.015), vec3(0.62, 0.09, 0.02), smoothstep(0.08, 0.30, heat));
	c = mix(c, col.rgb, smoothstep(0.28, 0.52, heat));
	c = mix(c, vec3(1.0, 0.76, 0.26), smoothstep(0.50, 0.80, heat));
	c = mix(c, vec3(1.0, 0.96, 0.80), smoothstep(0.85, 1.15, heat));
	float edge = 1.0 - smoothstep(0.86, 1.0, abs(y) + (lick - 0.5) * 0.12);
	float k = body * edge * smoothstep(0.0, 0.015, x) * (1.0 - smoothstep(0.88, 1.0, x + (curl - 0.5) * 0.2));
	float glow = exp(-max(abs(a) - 0.7, 0.0) * 2.6) * edge * smoothstep(0.0, 0.1, front) * smoothstep(0.0, 0.1, back) * (1.0 - smoothstep(0.8, 1.0, x));
	COLOR = vec4(c * k + col.rgb * glow * 0.16 * (1.0 - k), k * mix(0.96, 0.80, x)) * COLOR.a;
}
