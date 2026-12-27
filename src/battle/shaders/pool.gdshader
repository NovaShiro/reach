shader_type canvas_item;
render_mode blend_mix;
// Black water lying on the ground: slow rings, a moon's glint, a torn wet edge. The quad is already flattened. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float n = texture(noise, p * 0.45 + seed + vec2(t * 0.03, 0.0)).r;
	float open = smoothstep(0.0, 0.16, prog) * (1.0 - smoothstep(0.86, 1.0, prog));
	float edge = 0.9 * open + (n - 0.5) * 0.16;
	float a = 1.0 - smoothstep(edge - 0.03, edge, r);
	float rim = smoothstep(edge - 0.09, edge - 0.03, r) * a;
	float ring = pow(0.5 + 0.5 * sin(r * 34.0 - t * 7.0 + n * 5.0), 9.0) * (1.0 - r);
	float way = 0.05 + 0.2 * (0.5 + 0.5 * p.y) + 0.07 * sin(p.y * 19.0 + t * 2.0) + 0.05 * sin(p.y * 43.0 - t * 3.1);
	float glint = (1.0 - smoothstep(way * 0.3, way, abs(p.x + 0.03 * sin(p.y * 27.0 + t * 2.4)))) * smoothstep(0.15, 0.8, sin(p.y * 62.0 + t * 1.5 + sin(p.x * 9.0)) * 0.5 + 0.5) * smoothstep(-0.7, 0.0, p.y);
	vec3 c = mix(vec3(0.012, 0.016, 0.07), col.rgb * 0.24, r * r);
	c += col.rgb * (rim * 0.9 + ring * 0.5) + vec3(0.8, 0.88, 1.0) * glint * 0.6;
	COLOR = vec4(c, a * 0.93);
}
