shader_type canvas_item;
render_mode blend_premul_alpha;
// The page that is torn out of the floor. COLOR.r: how it meets the light. COLOR.g: how tightly it is bunched. COLOR.b: how far across it, COLOR.a: how far along.
uniform sampler2D page : repeat_enable, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear;
uniform float fade = 1.0;
varying vec4 v;
void vertex() { v = COLOR; }
void fragment() {
	vec3 t = texture(page, UV).rgb;
	float side = min(v.b, 1.0 - v.b), end = min(v.a, 1.0 - v.a) * 0.55;
	float rag = (texture(noise, UV * 0.9).r - 0.5) * 0.045 + (texture(noise, UV * 2.6).g - 0.5) * 0.018;
	float in_ = min(side, end) - 0.018 + rag;
	float a = smoothstep(0.0, 0.004, in_);
	float crease = textureLod(page, UV * 1.7, 0.0).b - 0.5 + (textureLod(page, UV * 3.1 + 0.4, 0.0).b - 0.5) * v.g;
	float light = v.r * 1.25 + crease * (0.45 + 0.9 * v.g);
	vec3 c = mix(vec3(0.070, 0.052, 0.042), vec3(0.600, 0.510, 0.370) * (0.55 + 0.62 * t.r), clamp(light, 0.0, 1.35));
	c = mix(c, vec3(0.014, 0.010, 0.016), t.g * 0.88);
	c += vec3(0.30, 0.27, 0.20) * smoothstep(0.012, 0.002, in_); // white torn fibres
	a *= fade;
	COLOR = vec4(c * a, a);
}
