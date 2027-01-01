shader_type canvas_item;
render_mode blend_premul_alpha;
// What the wheel leaves in the air: burning metal along the outer edge, fire running back from it. UV.x: along the way it went, UV.y: across (0 outside).
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color = vec4(0.95, 0.48, 0.12, 1.0);
uniform float seed = 0.0;
uniform float t = 0.0;
uniform float drawn = 0.0; // how far along it has come
uniform float heat = 1.0; // 1 just struck .. 0 gone
uniform float turn = 0.0; // 1: the outside is the other side
void fragment() {
	float u = UV.x, y = mix(UV.y, 1.0 - UV.y, turn);
	float n = texture(noise, vec2(u * 1.7 + seed, y * 0.55 - t * 0.55)).r;
	float m = texture(noise, vec2(u * 4.3 - seed, y * 1.3 - t * 1.25)).g;
	float ends = smoothstep(0.0, 0.10, u) * smoothstep(1.0, 0.86, u);
	float there = smoothstep(drawn + 0.01, drawn - 0.16, u);
	float lead = exp(-pow((u - drawn) / 0.10, 2.0)) * step(u, drawn);
	float edge = 0.20 + (n - 0.5) * 0.07 * (1.5 - heat);
	float line = exp(-abs(y - edge) / (0.008 + 0.028 * heat)) * mix(smoothstep(0.35, 0.6, m * 0.6 + n * 0.5), 1.0, heat) * (0.25 + 0.75 * heat);
	float back = smoothstep(edge - 0.02, edge + 0.03, y);
	float reach = (0.30 + 0.50 * heat + 0.35 * lead) * (0.55 + 0.9 * n) * ends;
	float fire = back * smoothstep(reach, reach * 0.25, y - edge) * smoothstep(0.30, 0.62, m * 0.75 + n * 0.45 + 0.22 * heat);
	float eaten = smoothstep(0.0, 0.25, heat * 1.35 - m * 0.55 + lead);
	vec3 deep = vec3(0.50, 0.10, 0.02);
	float hot = clamp(1.0 - (y - edge) / max(reach, 0.02), 0.0, 1.0);
	vec3 c = mix(deep, col.rgb, pow(hot, 1.4)) * fire * (0.55 + 0.6 * heat);
	c += vec3(1.0, 0.90, 0.66) * pow(hot, 6.0) * fire * heat;
	c += (col.rgb * 0.9 + vec3(1.0, 0.95, 0.8) * (0.35 + 0.65 * heat) * smoothstep(0.35, 0.9, line)) * line * eaten;
	c += vec3(1.0, 0.93, 0.75) * lead * line * 1.4;
	c += col.rgb * vec3(0.8, 0.45, 0.2) * exp(-abs(y - edge) / 0.13) * 0.16 * heat;
	float a = clamp(fire * 0.75 + line, 0.0, 1.0);
	COLOR = vec4(c, a * 0.8) * there * ends * eaten;
}
