shader_type canvas_item;
render_mode blend_premul_alpha;
// The seal of the court: three parts, each written by a stroke of the gavel.
uniform vec3 parts = vec3(0.0); // how much of the ring, the wheel and the scales is written
uniform vec3 hot = vec3(0.0); // how white each still is
uniform vec4 col : source_color = vec4(0.25, 0.70, 0.57, 1.0);
uniform float a = 1.0;
uniform float carve = 0.0; // how deep it has gone into the floor
uniform float from = 0.0; // where the writing begins, in turns

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float turn = fract(atan(p.y, p.x) / TAU - from);
	float both = min(turn, 1.0 - turn) * 2.0; // it runs round both ways and meets
	float back = 1.0 - both;
	vec3 at = vec3(both, back, r / 0.42);
	vec3 on = smoothstep(at - 0.03, at, parts * 1.04) * step(vec3(0.001), parts);
	vec3 edge = exp(-abs(parts * 1.04 - at) * 26.0) * step(parts, vec3(0.999)) * step(vec3(0.001), parts);
	vec3 m = texture(TEXTURE, UV).rgb;
	vec3 near = textureLod(TEXTURE, UV, 3.0).rgb;
	vec3 wide = textureLod(TEXTURE, UV, 5.0).rgb;
	float dark = dot(textureLod(TEXTURE, UV + vec2(0.0, -0.007), 1.0).rgb, on);
	vec3 heat = clamp(hot + edge * 1.5, 0.0, 1.0);
	float line = clamp(dot(m, on), 0.0, 1.0);
	float white = clamp(dot(m * on, heat) + dot(near * on, heat) * 0.4, 0.0, 1.0);
	float halo = dot(near, on) * 0.42 + dot(wide * on, vec3(0.34) + heat * 0.5);
	float breath = 0.90 + 0.10 * sin(TIME * 2.4 + r * 6.0);
	vec3 c = mix(col.rgb, vec3(0.93, 1.0, 0.97), white) * line + col.rgb * halo * breath;
	float disc = smoothstep(1.0, 0.95, r) * carve;
	float under = clamp(line * 0.85 + disc * 0.42 + dark * carve * 0.75 * (1.0 - line), 0.0, 1.0);
	COLOR = vec4(c * a, under * a);
}
