shader_type canvas_item;
render_mode blend_add;
// Drawn speed lines rushing in from the screen's edge at the moment of a great blow. The middle stays clear.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform vec2 at = vec2(0.5);
uniform float k = 0.0;
uniform float t = 0.0;
void fragment() {
	vec2 p = (UV - at) * vec2(1.0, 0.56);
	float a = atan(p.y, p.x) / 6.28318;
	float s = floor(t * 24.0) * 0.173;
	float n = texture(noise, vec2(a * 14.0, s)).r * 0.6 + texture(noise, vec2(a * 31.0, s + 0.4)).g * 0.4;
	float line = smoothstep(0.56, 0.66, n);
	float r = length(p) + (n - 0.5) * 0.35;
	COLOR = vec4(mix(col.rgb, vec3(1.0), 0.45) * line * smoothstep(0.26, 0.5, r) * k, 1.0);
}
