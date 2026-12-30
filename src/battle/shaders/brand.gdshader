shader_type canvas_item;
render_mode blend_premul_alpha;
// Fire that hangs on an edge and is left behind by it. UV.x: how long ago the edge was here, UV.y: 0 at the shaft .. 1 at the edge.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float heat = 1.0;
void fragment() {
	float age = UV.x;
	float n = texture(noise, vec2(age * 0.55 - t * 0.7 + seed, UV.y * 0.9 + t * 0.25)).r;
	float m = texture(noise, vec2(age * 1.3 - t * 1.4 + seed, UV.y * 3.2)).g;
	float edge = smoothstep(0.0, 0.10, UV.y) * (1.0 - smoothstep(0.93, 1.0, UV.y));
	float burn = smoothstep(age * 1.05 - 0.12, age * 1.05 + 0.14, n * 0.75 + 0.22 + 0.28 * UV.y); // it is eaten away as it gets older
	float white = pow(1.0 - age, 5.0) * smoothstep(0.45, 0.95, UV.y);
	vec3 deep = col.rgb * vec3(0.55, 0.20, 0.18);
	vec3 c = mix(col.rgb, deep, smoothstep(0.10, 0.75, age + (m - 0.5) * 0.4)) + vec3(1.0, 0.86, 0.62) * (white * 1.1 + 0.35 * smoothstep(0.62, 0.85, m) * (1.0 - age));
	float k = edge * burn * (1.0 - age * age) * heat * COLOR.a;
	COLOR = vec4(c * k, k * 0.62);
}
