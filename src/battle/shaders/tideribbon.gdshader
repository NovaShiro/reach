shader_type canvas_item;
render_mode blend_premul_alpha;
// Deep water torn along behind something heavy: UV.x runs from it (0) to the far end (1). Dark strands, a broken white edge, drops falling off the tail.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float len = 3.0; // length in widths, keeps the strands the same size while it grows
uniform float pale = 1.0; // how white the foam is
uniform float gone = 0.0; // 0 whole .. 1 fallen apart
void fragment() {
	float x = UV.x * len;
	float y = UV.y * 2.0 - 1.0;
	float n = texture(noise, vec2(x * 0.13 - t * 1.1 + seed, y * 0.20 + seed)).r;
	float m = texture(noise, vec2(x * 0.38 - t * 1.9, y * 0.55 - seed)).g;
	float s = texture(noise, vec2(x * 0.055 - t * 0.7, y * 1.25 + (n - 0.5) * 0.5 + seed)).r; // strands drawn along it
	float w = mix(0.30, 1.0, smoothstep(0.0, 0.18, UV.x)) * pow(1.0 - UV.x, 0.5);
	float mid = (n - 0.5) * 0.45 * UV.x;
	float reach = w * (0.62 + 0.30 * n + 0.42 * (m - 0.45));
	float d = reach - abs(y + mid);
	float tear = smoothstep(0.02, 0.10, m * 0.6 + n * 0.5 - UV.x * 0.42 - gone * 1.0);
	float body = smoothstep(0.0, 0.05, d) * tear;
	float foam = body * (1.0 - smoothstep(0.03, 0.17 + 0.16 * m, d)) * smoothstep(0.30, 0.52, m + 0.12);
	foam += body * smoothstep(0.60, 0.70, s) * 0.55 + body * smoothstep(0.12, 0.0, UV.x) * 0.5;
	foam *= pale;
	vec3 c = mix(col.rgb * vec3(0.07, 0.13, 0.19), col.rgb * 0.62, smoothstep(0.36, 0.66, s) * 0.75 + smoothstep(0.35, 0.0, d) * 0.35);
	c = mix(c, mix(col.rgb, vec3(0.90, 0.98, 0.97), 0.72), clamp(foam, 0.0, 1.0));
	float drop = smoothstep(0.73, 0.79, m) * smoothstep(-0.30, 0.0, d) * (1.0 - body) * w * (1.0 - gone);
	COLOR = vec4(c * body + mix(col.rgb, vec3(1.0), 0.55) * drop, clamp(body * 0.93 + drop, 0.0, 1.0)) * smoothstep(0.0, 0.02, UV.x) * COLOR.a;
}
