shader_type canvas_item;
render_mode blend_premul_alpha;
// A wall of sea running towards the left edge: a steep front that curls over, a long back, foam along the top and at the foot.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0; // unused: the wave is moved and raised by whoever sends it
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float high = 0.0; // 0 flat water, 1 full height
uniform float curl = 0.0; // how far the crest hangs over
uniform float solid = 0.9;
void fragment() {
	float x = UV.x;
	float y = 1.0 - UV.y; // 0 at the ground
	float n = texture(noise, vec2(x * 0.9 + t * 0.35 + seed, y * 0.7 - t * 0.5)).r;
	float m = texture(noise, vec2(x * 2.3 - t * 0.2, y * 1.6 + t * 0.9 + seed)).g;
	// the front leans forward the more it curls
	float lean = curl * 0.17 * pow(clamp(y / max(high * 0.86, 0.01), 0.0, 1.2), 2.6);
	float hollow = curl * 0.07 * sin(clamp(y / max(high * 0.8, 0.01), 0.0, 1.0) * 3.14159);
	float front = 0.24 - lean + hollow + (n - 0.5) * 0.02;
	float s = x - front; // how far behind the front
	float top = high * 0.86 * (1.0 - smoothstep(0.1, 0.78, s) * 0.88) * (1.0 + 0.05 * sin(x * 17.0 + t * 5.0)) + (m - 0.5) * 0.05 * high;
	float body = smoothstep(0.0, 0.012, s) * (1.0 - smoothstep(top - 0.012, top + 0.004, y)) * (1.0 - smoothstep(0.86, 1.0, x));
	float deep = clamp((top - y) / max(high, 0.05), 0.0, 1.0);
	// streaks drawn up the face of the wave
	float up = texture(noise, vec2(s * 5.0 + y * 1.2 + seed, y * 0.55 - t * 1.5)).r;
	float streak = smoothstep(0.5, 0.74, up) * exp(-s * 4.0);
	float foam = exp(-abs(top - y) * 34.0 / max(high, 0.2)) + exp(-s * 46.0) * smoothstep(0.35, 1.0, y / max(top, 0.01)) + exp(-abs(y - 0.07) * 24.0) * exp(-s * 1.6) * 0.95;
	foam = smoothstep(0.32, 0.9, foam * (0.55 + m * 0.95));
	float glow = smoothstep(0.75, 0.2, deep) * exp(-s * 3.2); // light through the thin crest
	vec3 dark = col.rgb * vec3(0.10, 0.17, 0.22);
	vec3 c = mix(dark, col.rgb * 0.62, clamp(glow * 0.9 + n * 0.22, 0.0, 1.0)) + col.rgb * streak * 0.4;
	c = mix(c, vec3(0.86, 0.95, 0.94), foam * 0.88);
	float a = body * mix(solid, 1.0, foam) * smoothstep(0.0, 0.07 + 0.05 * n, y); // no hard edge on the floor
	// spray thrown off the crest
	float spray = smoothstep(0.62, 0.8, texture(noise, vec2(x * 3.4 + t * 1.2, y * 3.0 + t * 0.6)).r) * exp(-max(y - top, 0.0) * 16.0 / max(high, 0.2)) * step(top, y) * smoothstep(-0.16, 0.02, s) * exp(-max(s, 0.0) * 5.0) * high;
	c = c * a + vec3(0.8, 0.93, 0.95) * spray * 0.7;
	COLOR = vec4(c, clamp(a + spray * 0.4, 0.0, 1.0)) * COLOR.a;
}
