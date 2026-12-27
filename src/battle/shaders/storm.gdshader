shader_type canvas_item;
render_mode blend_premul_alpha;
// Lightning wound around a body: strands climb in a spiral, jump to a new shape many times a second, and crackle at the feet.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color = vec4(0.4, 0.72, 1.0, 1.0);
uniform float seed = 0.0;
uniform float power = 1.0;
uniform float back = 0.0; // 1 draws the half that runs behind the body
float n1(float y, float s) { return texture(noise, vec2(y, s)).r - 0.5; }
void fragment() {
	vec2 p = vec2((UV.x - 0.5) * 2.0, UV.y);
	float tick = floor(TIME * 15.0);
	float e = 0.0, core = 0.0;
	float body = mix(0.40, 0.56, smoothstep(0.15, 0.95, p.y));
	for (int i = 0; i < 5; i++) {
		float k = float(i);
		float s = seed + k * 0.271 + tick * 0.137;
		float life = fract(TIME * 0.9 + k * 0.37 + seed);
		float turn = p.y * (7.0 + k) + TIME * (3.2 + k * 0.5) * (mod(k, 2.0) < 0.5 ? 1.0 : -1.0) + k * 1.26;
		float jag = n1(p.y * 0.9 + s, s * 3.1) * 0.42 + n1(p.y * 3.4 - s, s * 5.3) * 0.2 + n1(p.y * 9.0, s * 7.7) * 0.08;
		float x = sin(turn) * body + jag;
		float slope = abs(cos(turn)) * body * (7.0 + k);
		float d = abs(p.x - x) / sqrt(1.0 + slope * slope * 0.12);
		float front = smoothstep(-0.25, 0.35, cos(turn) * mix(1.0, -1.0, back));
		// every strand lives for a moment, running upward
		float run = smoothstep(0.0, 0.12, (1.0 - p.y) - life * 1.3 + 0.75) * smoothstep(0.0, 0.15, life * 1.7 - (1.0 - p.y) + 0.12);
		float a = front * run * (0.65 + 0.35 * fract(sin(tick * 7.1 + k * 3.3) * 91.7));
		e += 0.016 / (d + 0.014) * a;
		core += smoothstep(0.022, 0.006, d) * a;
	}
	// sparks running over the ground
	float g = abs((p.y - 0.955) - n1(p.x * 1.6 + tick * 0.21, seed + tick * 0.11) * 0.05);
	float gm = smoothstep(0.95, 0.3, abs(p.x)) * (1.0 - back);
	e += 0.004 / (g + 0.004) * gm * 0.6;
	core += smoothstep(0.006, 0.002, g) * gm * 0.7;
	float rim = smoothstep(1.0, 0.75, abs(p.x)) * smoothstep(0.02, 0.14, p.y) * smoothstep(1.0, 0.97, p.y);
	float haze = exp(-dot(vec2(p.x * 1.5, (p.y - 0.55) * 2.1), vec2(p.x * 1.5, (p.y - 0.55) * 2.1))) * 0.16 * back;
	float glow = pow(clamp(e * 0.62, 0.0, 1.5), 1.35) + haze;
	core = clamp(core, 0.0, 1.0);
	float k2 = rim * power;
	COLOR = vec4((col.rgb * glow + vec3(0.95, 0.98, 1.0) * core) * k2, core * k2 * 0.8);
}
