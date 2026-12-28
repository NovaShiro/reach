shader_type canvas_item;
render_mode blend_premul_alpha;
// A column of fire that goes off upwards and tears into tongues at its top: thin, then broad at once, then drawn out to a thread. Fire winds round it and rushes up; it flares at the foot. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float ratio = 1.6; // height over width
void fragment() {
	float x = UV.x * 2.0 - 1.0;
	float up = 1.0 - UV.y; // 0 at the foot
	float open = smoothstep(0.0, 0.10, prog) * (1.0 - 0.10 * smoothstep(0.1, 0.5, prog));
	float shut = 1.0 - smoothstep(0.50, 1.0, prog);
	float wide = 0.34 * open * pow(shut, 1.4);
	float flare = exp(-up * 9.0) * 0.55 * open * shut + 0.10 * up * open * shut;
	float n = texture(noise, vec2(x * 0.45 + seed, up * ratio * 0.30 + t * 1.5)).r;
	float m = texture(noise, vec2(x * 1.10 - seed, up * ratio * 0.70 + t * 2.6)).g;
	float half_ = wide + flare + (n * 0.6 + m * 0.4 - 0.5) * 0.24 * (wide + flare) * 2.0;
	// how high it has come; its head is all tongues, longest in the middle
	float high = (0.25 + 0.75 * (1.0 - pow(1.0 - clamp(prog / 0.22, 0.0, 1.0), 2.0))) * 0.97;
	float tong = texture(noise, vec2(x * 1.7 + seed * 2.0, up * ratio * 0.22 + t * 1.3)).r * 0.65 + texture(noise, vec2(x * 3.6 - seed, up * ratio * 0.5 + t * 2.1)).g * 0.35;
	float tip = smoothstep(high * 0.40, high, up); // 0 below, 1 at the very top
	half_ *= 1.0 - 0.45 * tip * tip;
	float d = abs(x) / max(half_, 0.0001);
	float wind_ = sin(up * ratio * 7.0 - t * 26.0 + x / max(half_, 0.001) * 1.6) * 0.5 + 0.5;
	float body = (1.0 - smoothstep(0.96, 1.0, d)) * smoothstep(tip * 0.86 - 0.05, tip * 0.86, tong * (1.15 - 0.35 * min(d, 1.0)) + 0.02) * step(up, high);
	float heat = 1.18 - d * 0.95 + (m - 0.5) * 0.7 + (wind_ - 0.5) * 0.22 - smoothstep(0.35, 0.9, prog) * 0.25 - tip * 0.62;
	vec3 c = col.rgb * vec3(0.50, 0.10, 0.11);
	c = mix(c, col.rgb * vec3(0.95, 0.34, 0.28), smoothstep(0.17, 0.23, heat));
	c = mix(c, col.rgb, smoothstep(0.34, 0.41, heat));
	c = mix(c, vec3(1.0, 0.72, 0.28), smoothstep(0.50, 0.58, heat));
	c = mix(c, vec3(1.0, 0.97, 0.88), smoothstep(0.70, 0.80, heat));
	float glow = exp(-max(abs(x) - half_, 0.0) * 5.5) * 0.6 * open * shut * (1.0 - smoothstep(0.7, 1.0, abs(x))) * (1.0 - smoothstep(high * 0.55, high, up));
	float foot = smoothstep(0.0, 0.010, up - 0.045 * (1.0 - sqrt(1.0 - min(d * d, 1.0)))); // it stands on a round
	COLOR = vec4(c * body + col.rgb * glow * (1.0 - body), body) * foot * (1.0 - smoothstep(0.86, 1.0, prog)) * COLOR.a;
}
