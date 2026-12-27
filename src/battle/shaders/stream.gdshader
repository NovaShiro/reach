shader_type canvas_item;
render_mode blend_premul_alpha;
// A rushing torrent from the left end to the right: water, breath or falling light. It shoots out, pours, and thins away. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float solid = 0.7;
uniform float white = 1.0;
uniform float spread = 0.55; // how narrow it leaves its source
void fragment() {
	float x = UV.x;
	float y = UV.y * 2.0 - 1.0;
	float reach = smoothstep(0.0, 0.1, prog) * 1.1;
	float gone = smoothstep(0.8, 1.0, prog);
	float n = texture(noise, vec2(x * 0.55 - t * 2.3 + seed, y * 0.28 + seed)).r;
	float m = texture(noise, vec2(y * 0.8 - seed, x * 0.9 - t * 3.4)).g;
	float w = mix(spread, 1.0, pow(x, 0.7)) * 0.72 * (1.0 - gone);
	float d = abs(y + (n - 0.5) * 0.16) / max(w, 0.01);
	float body = (1.0 - smoothstep(0.72, 1.0, d + (m - 0.5) * 0.55)) * (1.0 - smoothstep(reach - 0.05, reach, x));
	float core = 1.0 - smoothstep(0.1, 0.55, d + (n - 0.5) * 0.35);
	float str = smoothstep(0.45, 0.75, n * 0.5 + m * 0.55);
	float halo = exp(-max(d - 0.6, 0.0) * 3.2) * (1.0 - smoothstep(0.8, 1.0, abs(y))) * (1.0 - smoothstep(reach - 0.05, reach, x)) * (1.0 - gone);
	float ends = smoothstep(0.0, 0.03, x) * (1.0 - smoothstep(-0.05, 0.0, x - 1.0 + 0.07 * y * y)); // rounded where it lands
	vec3 c = col.rgb * body * (0.55 + 0.6 * str) + vec3(1.0) * body * (core * 0.65 + str * core * 0.4) * white + col.rgb * halo * 0.45;
	COLOR = vec4(c * ends, body * solid * ends) * COLOR.a;
}
