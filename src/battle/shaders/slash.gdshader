shader_type canvas_item;
render_mode blend_premul_alpha;
// One huge sword cut: a long tapering crescent. It opens from left to right, then thins and tears into streaks. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float bend = 0.5;
uniform float seed = 0.0;
uniform float strength = 1.0;
void fragment() {
	float x = UV.x * 2.0 - 1.0;
	float y = UV.y * 2.0 - 1.0;
	float open = 1.0 - pow(1.0 - clamp(prog / 0.2, 0.0, 1.0), 3.0);
	float gone = smoothstep(0.32, 1.0, prog);
	float body = pow(max(1.0 - x * x, 0.0), 0.75);
	float mid = bend * (x * x - 0.45);
	float d = y - mid; // below the line is the trailing side
	float n = texture(noise, vec2(UV.x * 0.55 + seed - prog * 0.5, d * 2.2 + seed)).r;
	float m = texture(noise, vec2(UV.x * 1.6 + seed - prog * 0.9, d * 7.0)).g;
	float w = body * 0.42 * (1.0 - gone * 0.85);
	float front = smoothstep(-0.018, 0.0, d);
	float tail = 1.0 - smoothstep(0.0, max(w, 0.001), d + (n - 0.5) * 0.24 * body);
	float shape = front * tail * step(0.001, body);
	float shown = smoothstep(0.0, 0.08, open * 2.2 - 1.1 - x) * smoothstep(gone * 2.3 - 1.25, gone * 2.3 - 0.9, x + (m - 0.5) * 0.5);
	float hot = (1.0 - smoothstep(0.0, w * 0.34 + 0.004, abs(d - 0.01))) * body;
	float streak = smoothstep(0.42, 0.75, m);
	float halo = exp(-abs(d) * 7.0) * body;
	float k = shown * strength * (1.0 - smoothstep(0.85, 1.0, prog));
	vec3 c = col.rgb * shape * (0.55 + 0.75 * streak) + vec3(1.0) * hot * front * 1.1 + col.rgb * halo * 0.5;
	float a = max(shape * 0.75, hot);
	COLOR = vec4(c * k, a * k);
}
