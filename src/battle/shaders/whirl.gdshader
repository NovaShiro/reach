shader_type canvas_item;
render_mode blend_premul_alpha;
// A whirlpool lying on the ground: arms of foam running inward to a black throat. The quad is already flattened. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) / 6.28318;
	float open = smoothstep(0.0, 0.18, prog) * (1.0 - smoothstep(0.86, 1.0, prog));
	float tw = a - 0.55 * log(r + 0.05) - t * (0.55 + 0.5 * prog);
	float n = texture(noise, vec2(tw * 2.0, r * 0.7 + t * 0.35 + seed)).r;
	float m = texture(noise, vec2(r * 2.6 + t * 0.5, tw * 2.0)).g;
	float edge = (0.93 + (n - 0.5) * 0.14) * open;
	float in_ = 1.0 - smoothstep(edge - 0.04, edge, r);
	float arm = pow(0.5 + 0.5 * sin(tw * 6.28318 * 4.0 + n * 3.0), 3.0);
	float foam = smoothstep(0.5, 0.78, arm * 0.45 + m * 0.6) * smoothstep(0.1, 0.35, r);
	float throat = 1.0 - smoothstep(0.05, 0.36, r);
	vec3 deep = mix(vec3(0.01, 0.015, 0.07), col.rgb * 0.5, smoothstep(0.15, 0.95, r));
	vec3 c = deep + col.rgb * arm * 0.35 * (1.0 - throat) + mix(col.rgb, vec3(1.0), 0.6) * foam * (0.85 - throat * 0.5);
	c *= 1.0 - throat * 0.85;
	c += mix(col.rgb, vec3(1.0), 0.5) * smoothstep(edge - 0.1, edge - 0.03, r) * in_ * 0.7;
	COLOR = vec4(c * in_, in_ * 0.96);
}
