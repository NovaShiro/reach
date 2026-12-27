shader_type canvas_item;
// A standing banner: the cloth beats in the wind, the pole does not. gone 0..1 burns it away from the hem up.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform float pole = 0.79; // where the pole stands
uniform float bar = 0.215; // height of the crossbar
uniform float hem = 0.66;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float gone = 0.0;
uniform float gust = 1.0;
uniform vec4 dim : source_color = vec4(1.0);
void fragment() {
	vec2 u = UV;
	float down = clamp((u.y - bar) / (hem - bar), 0.0, 1.3);
	float off = smoothstep(0.02, 0.16, pole - u.x);
	float w = down * off * gust;
	float ph = u.x * 9.0 + u.y * 7.0 + t * 8.0 + seed * 6.0;
	u.x += w * (0.030 * sin(ph) + 0.022 * sin(t * 4.2 + seed * 9.0));
	u.y += w * 0.013 * sin(ph * 1.2 + 1.0);
	vec4 c = texture(TEXTURE, u);
	c.rgb *= dim.rgb * (1.0 + w * 0.30 * cos(ph));
	float n = texture(noise, UV * vec2(0.8, 1.6) + seed).r;
	float e = n * 0.5 + UV.y * 0.6 - (1.0 - gone * 1.35) - 0.12;
	c.a *= 1.0 - smoothstep(-0.02, 0.0, e) * step(0.001, gone);
	c.rgb = mix(c.rgb, vec3(1.0, 0.42, 0.10), smoothstep(-0.10, -0.01, e) * step(0.001, gone));
	COLOR = c;
}
