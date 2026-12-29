shader_type canvas_item;
render_mode blend_premul_alpha;
// All of it at once: a beam so dense that it has an edge. White inside, fire around it, two dark strands winding along it, and blows of pressure running down its length.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform float ratio = 3.5; // how many times longer than wide
void fragment() {
	float x = UV.x * ratio;
	float y = UV.y * 2.0 - 1.0;
	float reach = smoothstep(0.0, 0.09, prog) * (ratio + 0.8);
	float shut = smoothstep(0.86, 1.0, prog);
	float knock = fract(x * 0.62 - t * 4.6);
	float bump = exp(-pow((knock - 0.5) * 5.0, 2.0));
	float w = mix(0.34, 1.0, smoothstep(0.0, 0.55, x)) * (1.0 + 0.55 * exp(-prog * 26.0)) * (1.0 + 0.13 * bump) * (1.0 - shut) * 0.54;
	float n = texture(noise, vec2(x * 0.42 - t * 4.2 + seed, y * 0.20)).r - 0.5;
	float m = texture(noise, vec2(x * 1.25 - t * 6.5, y * 0.65 + seed)).g - 0.5;
	float d = (abs(y) + n * 0.10 + m * 0.07) / max(w, 0.004);
	float body = 1.0 - smoothstep(0.96, 1.04, d);
	float streak = texture(noise, vec2(x * 0.30 - t * 5.4, y * 1.5 + seed)).r;
	float heat = 1.0 - d + (streak - 0.5) * 0.42 + bump * 0.10;
	vec3 c = mix(vec3(0.20, 0.025, 0.012), vec3(0.66, 0.10, 0.02), smoothstep(0.02, 0.16, heat));
	c = mix(c, col.rgb, smoothstep(0.14, 0.32, heat));
	c = mix(c, vec3(1.0, 0.74, 0.27), smoothstep(0.32, 0.56, heat));
	c = mix(c, vec3(1.0, 0.97, 0.84), smoothstep(0.60, 0.90, heat));
	float alpha = body;
	float glowing = 0.0;
	for (int i = 0; i < 3; i++) { // strands of darker fire winding round it: in front on the way down, behind on the way up
		float ph = x * 2.5 - t * 21.0 + float(i) * 2.0944;
		float at = sin(ph) * 0.97 * w;
		float near = smoothstep(-0.1, 0.6, cos(ph));
		float slope = 1.0 + 1.4 * abs(cos(ph)) * w;
		float thick = (0.050 + 0.055 * near + m * 0.09) * slope;
		float l = 1.0 - smoothstep(thick * 0.25, thick, abs(y - at));
		float k = l * mix(0.75 * (1.0 - body), 0.80, near) * (1.0 - shut);
		c = mix(c, mix(vec3(0.95, 0.24, 0.04), vec3(0.62, 0.085, 0.02), l), k * 0.40);
		glowing += exp(-abs(abs(y - at) - thick * 0.8) * 34.0) * near * (1.0 - shut);
		alpha = max(alpha, k);
	}
	c += col.rgb * glowing * 0.35 * alpha;
	float lick = texture(noise, vec2(x * 0.8 - t * 3.4, abs(y) * 0.7 - t * 0.5 + seed)).r;
	float out_ = max(d - 1.0, 0.0) * w;
	float flame = smoothstep(0.40, 0.70, lick + 0.24 - out_ * 1.7) * (1.0 - body) * (1.0 - shut);
	float halo = exp(-out_ * 5.5) * (1.0 - shut);
	float side = 1.0 - smoothstep(0.74, 1.0, abs(y));
	float front = 1.0 - smoothstep(reach - 0.25 - y * y * 0.9, reach - y * y * 0.9, x);
	float start = smoothstep(0.0, 0.05, x);
	vec3 o = mix(vec3(0.58, 0.08, 0.02), col.rgb, smoothstep(0.55, 0.85, lick)) * flame * exp(-out_ * 3.5);
	float oa = flame * 0.7 * exp(-out_ * 3.5);
	vec3 r = c * alpha + (o + col.rgb * halo * 0.34) * (1.0 - alpha);
	COLOR = vec4(r, alpha + oa * (1.0 - alpha)) * side * front * start * COLOR.a;
}
