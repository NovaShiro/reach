shader_type canvas_item;
render_mode blend_premul_alpha;
// A line of fire standing on the floor. UV.x along it, UV.y 0 at the foot .. 1 as high as it can go. COLOR.a: how much of it burns here.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color = vec4(1.0, 0.25, 0.10, 1.0);
uniform float t = 0.0;
void fragment() {
	float h = UV.y;
	float a = texture(noise, vec2(UV.x * 2.6, h * 0.42 - t * 0.85 + UV.x)).r;
	float b = texture(noise, vec2(UV.x * 7.0 + 0.3, h * 0.80 - t * 1.60)).g;
	float reach = 0.28 + 0.85 * texture(noise, vec2(UV.x * 1.4 + t * 0.10, t * 0.45)).r;
	float flame = a * 0.7 + b * 0.4 + 0.42 - h / reach;
	float k = smoothstep(0.02, 0.30, flame) * smoothstep(0.0, 0.03, h);
	float hot = smoothstep(0.30, 0.95, flame);
	vec3 c = mix(col.rgb * vec3(0.62, 0.22, 0.20), col.rgb, smoothstep(0.10, 0.45, flame));
	c = mix(c, vec3(1.0, 0.82, 0.48), hot * 0.85);
	k *= COLOR.a;
	COLOR = vec4(c * k, k * (0.55 + 0.25 * hot));
}
