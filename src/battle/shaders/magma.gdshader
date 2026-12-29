shader_type canvas_item;
render_mode blend_premul_alpha;
// Molten rock thrown up out of a crack: a crown that rises, tears into strands and drops back; dark where it cools, white hot low down. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
void fragment() {
	float x = UV.x * 2.0 - 1.0;
	float y = 1.0 - UV.y - 0.09 + 0.07 * x * x; // 0 at the floor, which bends away at the sides
	float up = 1.0 - pow(1.0 - clamp(prog / 0.32, 0.0, 1.0), 2.4);
	float fall = clamp((prog - 0.30) / 0.70, 0.0, 1.0);
	float sway = texture(noise, vec2(y * 0.5 + seed, x * 0.35 + seed - t * 0.15)).r - 0.5;
	float lean = (x + sway * 0.22 * y) / (0.50 + 0.62 * max(y, 0.0) + 0.10 * fall); // it opens like a flower as it climbs
	float a = texture(noise, vec2(lean * 0.30 + seed, seed * 3.1)).r;
	float b = texture(noise, vec2(lean * 0.85 + seed * 2.0, seed + 0.4)).g;
	float top = sqrt(max(0.0, 1.0 - lean * lean)) * (0.08 + 0.70 * smoothstep(0.2, 0.85, a * 0.65 + b * 0.35)) * up * (1.0 - fall * fall);
	float run = texture(noise, vec2(lean * 0.75 + seed + sway * 0.2, y * 0.55 - t * 0.8 + fall * 0.9)).r;
	float fine = texture(noise, vec2(lean * 1.7 - seed + sway * 0.4, y * 1.3 - t * 1.5)).g;
	float edge = top - y + (run - 0.5) * 0.34 + (fine - 0.5) * 0.20;
	float body = smoothstep(0.0, 0.05, edge) * smoothstep(0.22 + fall * 0.36, 0.34 + fall * 0.36, run * 0.55 + fine * 0.55 + (1.0 - clamp(y / max(top, 0.02), 0.0, 1.0)) * 0.34);
	body *= (1.0 - smoothstep(0.74, 0.90, y + (fine - 0.5) * 0.25)) * (1.0 - smoothstep(0.80, 0.98, abs(x) + (run - 0.5) * 0.3));
	float crest = smoothstep(0.17, 0.02, edge);
	float vein = smoothstep(0.54, 0.62, run * 0.5 + fine * 0.5);
	float base = smoothstep(0.16, 0.0, y + (fine - 0.5) * 0.12);
	float heat = clamp((1.0 - y / max(top, 0.05)) * 0.75 + vein * 0.55 - fall * 0.55, 0.0, 1.0);
	vec3 c = mix(vec3(0.10, 0.03, 0.03), col.rgb, smoothstep(0.10, 0.50, heat));
	c = mix(c, vec3(1.0, 0.56, 0.20), smoothstep(0.48, 0.80, heat));
	c = mix(c, vec3(1.0, 0.90, 0.66), smoothstep(0.86, 1.05, heat + base * 0.4 * (1.0 - fall)));
	c = mix(c, col.rgb * 1.15, crest * 0.5);
	vec2 g = vec2(lean * 11.0, y * 10.0 + prog * 3.0 - prog * prog * -5.0); // loose drops above the crown
	vec2 cell = floor(g);
	float r = fract(sin(dot(cell + floor(seed * 90.0), vec2(12.98, 78.23))) * 43758.5);
	float drop = smoothstep(0.30, 0.16, length(fract(g) - 0.5 - (r - 0.5) * 0.4) / (0.35 + r)) * step(0.70, r) * smoothstep(0.34, 0.04, y - top) * step(0.0, y - top) * (1.0 - fall) * step(abs(lean), 0.95) * up;
	float mist = smoothstep(0.30, 0.0, abs(y - 0.05)) * (1.0 - x * x) * up * (1.0 - fall) * (0.25 + 0.5 * run); // glow lying round its foot
	float k = body * smoothstep(-0.05, 0.04, y + (run - 0.5) * 0.08) * (1.0 - smoothstep(0.72, 1.0, prog));
	COLOR = vec4(mix(vec3(0.62, 0.14, 0.06) * mist * 0.7, c, k) + vec3(1.0, 0.58, 0.24) * drop * 0.9, max(k * 0.95, mist * 0.45) + drop * 0.6) * COLOR.a;
}
