shader_type canvas_item;
// The same fighter from somewhere else: drained, darkened or bleached, with a tint that keeps the shadows deep.
uniform float sat = 1.0;
uniform float val = 1.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform float amount = 0.0;
void fragment() {
	float g = dot(COLOR.rgb, vec3(0.30, 0.59, 0.11));
	vec3 c = mix(vec3(g), COLOR.rgb, sat);
	vec3 dyed = tint.rgb * smoothstep(0.0, 1.0, g * 1.5) * 1.15;
	COLOR.rgb = mix(c, dyed, amount) * val;
}
