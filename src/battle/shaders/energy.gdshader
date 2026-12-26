shader_type canvas_item;
render_mode blend_add;
// A surge of glowing energy around a target: see-through, white-hot at the heart. prog runs 0..1 over its life.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float seed = 0.0;
uniform float t = 0.0;
uniform float twist = 1.0; // how strongly it spirals
uniform float strength = 1.0;
void fragment() {
	float x = (UV.x - 0.5) * 2.0;
	float y = 1.0 - UV.y;
	float grow = 1.0 - pow(1.0 - clamp(prog / 0.22, 0.0, 1.0), 3.0);
	float gone = smoothstep(0.5, 1.0, prog);
	// Wrap the pattern around an upright cylinder so it reads as spinning.
	float wide = mix(0.62, 0.42, y) * mix(0.4, 1.0, grow) + 0.3 * exp(-y * 11.0);
	float u = clamp(x / wide, -1.0, 1.0);
	float ang = asin(u) / 3.14159;
	float n = texture(noise, vec2(ang * 0.9 + t * 1.5 * twist + seed, UV.y * 0.7 + ang * 0.5 * twist + t * 1.3)).r;
	float m = texture(noise, vec2(ang * 1.6 + t * 2.2 * twist - seed, UV.y * 0.55 + ang * twist + t * 2.1)).g;
	float edge = 1.0 - smoothstep(0.55, 1.0, abs(x) / wide + (n - 0.5) * 0.7);
	float top = 1.0 - smoothstep(0.55, 1.0, y / max(grow, 0.05) + (m - 0.5) * 0.8);
	float a = edge * top * smoothstep(0.0, 0.05, y);
	float wisps = smoothstep(0.42 + gone * 0.5, 0.85 + gone * 0.3, n * 0.5 + m * 0.6);
	float hot = smoothstep(0.72 + gone * 0.4, 1.0 + gone * 0.2, m * 0.8 + n * 0.35);
	vec3 c = col.rgb * (0.28 + 1.15 * wisps) + vec3(1.0) * hot * 0.9;
	COLOR = vec4(c * a * (1.0 - gone) * strength, 1.0);
}
