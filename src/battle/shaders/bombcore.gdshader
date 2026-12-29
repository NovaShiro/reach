shader_type canvas_item;
render_mode blend_premul_alpha;
// Fire pressed into a ball: a black crust turning over a white-hot inside, with everything around it falling in along spiral arms.
// crush 0..1: how hard it has been pressed together.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float crush = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ang = atan(p.y, p.x) / 6.28318;
	float R = 0.44 + 0.012 * sin(t * 31.0) + (texture(noise, vec2(ang + t * 0.2, t * 0.7)).r - 0.5) * 0.05 * (1.0 - crush);
	vec3 c = vec3(0.0);
	float a = 0.0;
	float q = r / R;
	if (q < 1.0) {
		float z = sqrt(1.0 - q * q);
		vec3 n = vec3(p / R, z);
		n.xy = mat2(vec2(0.92, 0.39), vec2(-0.39, 0.92)) * n.xy;
		float lon = atan(n.x, n.z) / 6.28318 + t * mix(0.55, 1.6, crush);
		float warp = texture(noise, vec2(lon * 1.3 + seed, n.y * 0.35 - t * 0.12)).r - 0.5;
		float v = texture(noise, vec2(lon * 1.6 + warp * 0.5, n.y * 0.55 + warp * 0.4 + seed)).g;
		float crack = 1.0 - smoothstep(0.0, mix(0.075, 0.095, crush), abs(v - 0.5));
		float under = 1.0 - smoothstep(0.0, 0.22, abs(v - 0.5));
		float rim = pow(1.0 - z, 2.0);
		c = vec3(0.075, 0.014, 0.014) + vec3(0.62, 0.075, 0.018) * under;
		c = mix(c, mix(col.rgb, vec3(1.0, 0.86, 0.50), 0.45 + 0.4 * crush), crack);
		c = mix(c, mix(col.rgb, vec3(1.0, 0.93, 0.74), 0.25 + 0.6 * crush), clamp(rim * (1.15 + 0.25 * crush), 0.0, 1.0));
		c += vec3(1.0, 0.7, 0.35) * pow(max(dot(n, normalize(vec3(-0.5, -0.6, 0.62))), 0.0), 9.0) * 0.28; // the light it stands in
		a = 1.0 - smoothstep(0.985, 1.0, q);
		c *= a;
	}
	float out_ = max(q - 1.0, 0.0);
	float edge = 1.0 - smoothstep(0.72, 1.0, r);
	float arm = texture(noise, vec2(ang * 3.0 + log(r + 0.05) * 0.9 + t * 1.1, log(r + 0.05) * 0.55 + t * 1.5 + seed)).r;
	float fine = texture(noise, vec2(ang * 8.0 + log(r + 0.05) * 1.6 + t * 1.6, log(r + 0.05) * 1.1 + t * 2.4)).g;
	float s = smoothstep(0.50, 0.80, arm * 0.6 + fine * 0.45) * exp(-out_ * 1.7);
	float halo = exp(-out_ * mix(5.0, 4.0, crush));
	float ring = exp(-abs(q - 1.03) * 34.0);
	vec3 o = (col.rgb * (s * 0.9 + halo * 0.55) + mix(col.rgb, vec3(1.0, 0.92, 0.7), 0.6) * ring * (0.6 + crush)) * edge;
	float dark = exp(-out_ * 2.2) * 0.62 * edge; // it takes the light from around itself
	COLOR = vec4(c + o * (1.0 - a), a + (1.0 - a) * clamp(dark + s * 0.35 * edge, 0.0, 1.0)) * COLOR.a;
}
