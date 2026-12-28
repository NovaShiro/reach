shader_type canvas_item;
// The loom of the sky. It is drawn round the rim like a line, wakes, and when it is broken its light runs out through the cracks.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform float show = 1.0;
uniform float turn = 0.0; // where the drawing began
uniform float awake = 0.0;
uniform float broken = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = fract(atan(p.x, -p.y) / 6.28318 - turn);
	vec4 c = texture(TEXTURE, UV);
	float on = 1.0 - smoothstep(show - 0.02, show, a * 0.98);
	if (show >= 1.0) on = 1.0;
	float front = exp(-abs(a * 0.98 - show) * 60.0) * step(show, 0.999);
	c.rgb += c.rgb * front * 3.0;
	float rim = smoothstep(0.60, 0.66, r);
	c.rgb *= 1.0 + awake * (0.35 + 0.35 * sin(TIME * 5.0 + r * 9.0)) * (1.0 - rim * 0.6);
	float n = texture(noise, UV * 1.7).r * 0.6 + texture(noise, UV * 4.1 + 0.3).g * 0.4;
	float k = broken * 1.2;
	float keep = smoothstep(k - 0.05, k, n + 0.02);
	float burn = (1.0 - smoothstep(0.0, 0.12, n + 0.02 - k)) * step(0.001, broken);
	c.rgb += vec3(1.0, 0.75, 0.35) * burn * 1.6;
	c.a *= on * keep;
	COLOR = c * COLOR;
}
