shader_type canvas_item;
render_mode blend_premul_alpha;
// Black flame drawn off two sword points by a spinning body: each blade pulls a ribbon of it, wound round and round, wider with every turn.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float turn = 3.14; // where the swords point now
uniform float len = 1.0; // how far the ribbons are wound, in radians
uniform float start = 0.24; // radius of the sword points
uniform float pitch = 0.145; // how far apart the windings lie
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float body = 0.0;
	float rim = 0.0;
	float glow = 0.0;
	for (int s = 0; s < 2; s++) {
		float since = mod(turn - float(s) * 0.62 - a, 6.28318); // how long ago this blade passed here
		for (int k = 0; k < 4; k++) {
			float th = since + float(k) * 6.28318;
			float on = 1.0 - smoothstep(len * 0.72, len + 0.01, th);
			float mid = start + float(s) * 0.05 + pitch * th / 6.28318 + 0.05 * th / 6.28318 * float(k);
			float wide = (0.022 + 0.030 * min(th, 9.0) * 0.62) * (0.25 + 0.75 * on) * step(th, len);
			float n = texture(noise, vec2(th * 0.21 - t * 0.55 + seed + float(s) * 0.37, r * 1.3)).r;
			float m = texture(noise, vec2(th * 0.62 - t * 1.3, r * 3.4 - t * 0.9 + seed)).g;
			float e = r - mid;
			// flat on the inside, long licking tongues on the outside
			float f = e < 0.0 ? 1.0 + e / max(wide * 0.75, 0.001) + (m - 0.5) * 0.5 : 1.0 - e / max(wide * (0.7 + 2.0 * n), 0.001) + (m - 0.5) * 0.9;
			float b = smoothstep(0.0, 0.10, f) * step(0.001, wide);
			body = max(body, b);
			rim = max(rim, b * (1.0 - smoothstep(0.05, 0.42, f)));
			glow = max(glow, exp(-max(-f, 0.0) * 3.2) * on * step(0.001, wide));
		}
	}
	vec3 c = mix(vec3(0.010, 0.003, 0.008), col.rgb, smoothstep(0.15, 0.7, rim));
	c = mix(c, vec3(1.0, 0.82, 0.5), smoothstep(0.78, 1.0, rim) * 0.8);
	float fade = (1.0 - smoothstep(0.90, 1.0, r)) * smoothstep(0.0, 0.05, prog) * (1.0 - smoothstep(0.95, 1.0, prog));
	COLOR = vec4((c * body + col.rgb * glow * (1.0 - body) * 0.5) * fade, body * 0.97 * fade) * COLOR.a;
}
