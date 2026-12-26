shader_type canvas_item;
render_mode blend_premul_alpha;
// A shockwave racing outward along the ground, with a torn burning rim. The quad is already flattened. prog 0..1.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float seed = 0.0;
uniform float strength = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x) / 6.28318;
	float n = texture(noise, vec2(a * 3.0 + seed, r * 0.5 - prog * 1.3)).r;
	float ray = texture(noise, vec2(a * 9.0 + seed, r * 0.1 - prog * 0.6)).g;
	float g = 1.0 - pow(1.0 - prog, 2.6);
	float at = g * 0.86;
	float d = r - at + (n - 0.5) * 0.12;
	float w = mix(0.16, 0.05, g);
	float rim = 1.0 - smoothstep(0.0, w * 0.35, abs(d));
	float skirt = smoothstep(-w * 4.5, 0.0, d) * (1.0 - smoothstep(0.0, w * 0.4, d));
	float heart = (1.0 - smoothstep(0.0, 0.55, r)) * (1.0 - smoothstep(0.0, 0.35, prog));
	float k = (1.0 - smoothstep(0.5, 1.0, prog)) * (1.0 - smoothstep(0.9, 1.0, r)) * strength;
	vec3 c = col.rgb * skirt * (0.25 + 1.2 * smoothstep(0.4, 0.8, ray)) + mix(col.rgb, vec3(1.0), 0.7) * rim + vec3(1.0) * heart * 0.45 + col.rgb * heart * 0.8;
	COLOR = vec4(c * k, clamp(rim * 0.6 + heart * 0.25, 0.0, 1.0) * k);
}
