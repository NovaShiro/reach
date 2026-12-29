shader_type canvas_item;
render_mode blend_add;
// Something burning inside a body: light through the gaps between the plates. power 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float power = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ang = atan(p.y, p.x) / 6.28318;
	float ray = smoothstep(0.42, 0.78, texture(noise, vec2(ang * 4.0 + seed, t * 0.5 - r * 0.12)).r);
	float g = exp(-r * r * 9.0) * 1.1 + exp(-r * r * 3.4) * 0.35 + ray * exp(-r * 2.6) * 0.75;
	vec3 c = mix(col.rgb, vec3(1.0, 0.90, 0.62), clamp(exp(-r * r * 16.0) * power, 0.0, 1.0));
	COLOR = vec4(c, g * power * (1.0 - smoothstep(0.7, 1.0, r)) * COLOR.a);
}
