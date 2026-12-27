shader_type canvas_item;
render_mode blend_premul_alpha;
// A hole in the world: nothing in the middle, a ring of bent light, and a tilted wheel of burning dust falling in.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float open = 1.0;
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) / max(open, 0.02);
	float r = length(p);
	vec2 q = vec2(p.x + p.y * 0.18, (p.y - p.x * 0.18) * 3.6); // the wheel lies almost flat
	float rq = length(q);
	float aq = atan(q.y, q.x) / 6.28318;
	float spin = aq + t * 0.55 + 0.35 / (rq + 0.15);
	float n = texture(noise, vec2(spin * 3.0, rq * 0.9 - t * 0.15 + seed)).r * 0.6 + texture(noise, vec2(spin * 7.0, rq * 2.2 + seed)).r * 0.4;
	float core = 0.27;
	float wheel = smoothstep(0.34, 0.46, rq) * (1.0 - smoothstep(0.6, 0.97, rq)) * smoothstep(0.32, 0.72, n);
	float front = step(0.0, q.y); // the near half passes before the darkness
	float black = 1.0 - smoothstep(core - 0.02, core, r);
	float bent = exp(-abs(r - core - 0.03) * 38.0) + 0.45 * exp(-abs(r - core - 0.12) * 26.0) * smoothstep(0.3, 0.7, texture(noise, vec2(atan(p.y, p.x) / 6.28318 * 3.0 + t * 0.5, seed)).r);
	float doom = (1.0 - smoothstep(0.2, 0.95, r)) * 0.8;
	wheel *= mix(1.0 - black, 1.0, front);
	vec3 c = mix(col.rgb, vec3(1.0), smoothstep(0.6, 0.36, rq) * 0.7) * wheel * 1.6;
	c += mix(col.rgb, vec3(1.0), 0.6) * bent * (1.0 - black) * 1.2;
	float edge = 1.0 - smoothstep(0.85, 1.0, r);
	COLOR = vec4(c * edge, clamp(max(black, doom) + wheel * 0.4, 0.0, 1.0) * edge) * COLOR.a;
}
