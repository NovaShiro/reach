shader_type canvas_item;
render_mode blend_premul_alpha;
// Black water over the whole field, seen flat: it runs out from one point behind a front of foam, carries the moon's road, and rocks in long swells.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform vec2 source = vec2(0.2, 0.5);
uniform float moon = 0.7; // where the reflection lies
uniform float opening = 0.16;
uniform float pull = 0.0; // rings running inward to the reflection
void fragment() {
	vec2 p = UV;
	vec2 d = (p - source) * vec2(1.0, 0.8);
	float n = texture(noise, vec2(p.x * 1.4, p.y * 0.9) + seed + vec2(t * 0.03, 0.0)).r;
	float m = texture(noise, vec2(p.x * 3.4 - t * 0.09, p.y * 4.2 + t * 0.12)).g;
	float open = smoothstep(0.0, opening, prog) * 1.35;
	float dist = length(d) + (n - 0.5) * 0.10;
	float in_ = 1.0 - smoothstep(open - 0.012, open, dist);
	float dry = smoothstep(0.84, 1.0, prog);
	float bank = 1.0 - smoothstep(0.30, 0.47, length((p - 0.5) * vec2(0.92, 1.0)) + (n - 0.5) * 0.10 + dry * 0.4);
	float body = in_ * bank;
	float foamfront = smoothstep(open - 0.075, open - 0.01, dist) * in_ * smoothstep(0.30, 0.62, m + 0.12) * (1.0 - smoothstep(1.0, 1.3, open));
	float persp = mix(150.0, 46.0, p.y); // swells crowd together in the distance
	float sw = sin(p.y * persp + sin(p.x * 13.0 + t * 1.3) * 1.4 + n * 9.0 - t * 3.4);
	float line = smoothstep(0.86, 0.99, sw) * smoothstep(0.42, 0.66, m);
	vec2 c0 = (p - vec2(moon, 0.52)) * vec2(1.0, 0.34);
	float rr = length(c0);
	float ring = pow(0.5 + 0.5 * sin(rr * 150.0 + t * mix(-7.0, 17.0, pull) + n * 3.0), 10.0) * exp(-rr * 9.0);
	float shake_ = 0.018 * sin(p.y * 90.0 + t * 6.0) + 0.012 * sin(p.y * 47.0 - t * 4.0);
	float road = 1.0 - smoothstep(0.03 + 0.05 * p.y, 0.09 + 0.09 * p.y, abs(p.x - moon + shake_));
	road *= smoothstep(-0.2, 0.75, sin(p.y * persp * 1.1 - t * 4.2 + sin(p.x * 31.0) * 1.3));
	vec3 c = mix(vec3(0.006, 0.010, 0.045), col.rgb * 0.22, smoothstep(0.25, 0.8, n) * 0.8);
	c += col.rgb * (line * 0.55 + ring * 0.8) + vec3(0.78, 0.87, 1.0) * road * 0.75;
	c += vec3(0.85, 0.93, 1.0) * foamfront * 1.1;
	float shore = smoothstep(0.02, 0.35, bank) * (1.0 - smoothstep(0.35, 0.9, bank));
	c += mix(col.rgb, vec3(1.0), 0.5) * shore * smoothstep(0.4, 0.6, m) * 0.7 * in_;
	COLOR = vec4(c * body, body * 0.94);
}
