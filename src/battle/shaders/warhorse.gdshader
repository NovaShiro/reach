shader_type canvas_item;
// The horse out of the fire. floor_y: nothing is drawn below this line (it is still in the ground). gone: it burns away from behind.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec2 cells = vec2(4.0, 3.0);
uniform float floor_y = 2.0;
uniform float heat = 0.0; // still glowing from below
uniform float gone = 0.0;
uniform float t = 0.0;
uniform vec4 col : source_color = vec4(1.0, 0.3, 0.12, 1.0);
void fragment() {
	vec2 q = fract(UV * cells);
	vec4 c = texture(TEXTURE, UV);
	float n = texture(noise, q * vec2(1.4, 1.1) + vec2(t * 0.5, t * 0.9)).r;
	c.a *= 1.0 - smoothstep(floor_y - 0.012, floor_y, q.y + (n - 0.5) * 0.03);
	float near = exp(-max(floor_y - q.y, 0.0) * 7.0);
	c.rgb = mix(c.rgb, mix(col.rgb, vec3(1.0, 0.86, 0.55), n), clamp(heat * (0.35 + near) * (0.5 + n), 0.0, 0.92));
	float e = gone * 1.5 - (q.x * 0.75 + n * 0.55);
	c.a *= 1.0 - smoothstep(0.0, 0.05, e) * step(0.001, gone);
	c.rgb = mix(c.rgb, vec3(1.0, 0.50, 0.14), smoothstep(-0.22, 0.0, e) * step(0.001, gone));
	COLOR = c;
}
