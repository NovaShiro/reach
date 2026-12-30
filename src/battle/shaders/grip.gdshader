shader_type canvas_item;
render_mode blend_premul_alpha;
// One arm of the Page Eater (tools/crawler.mjs grip). Red: light. Green: bone. It is drawn only above the hole it came through.
uniform vec4 part;
uniform float floor_y = 0.0;
varying vec2 at;
void vertex() { at = VERTEX; }
vec4 pic(sampler2D page, vec2 uv) {
	vec2 q = (uv - part.xy) / part.zw;
	return texture(page, uv) * step(0.0, q.x) * step(q.x, 1.0) * step(0.0, q.y) * step(q.y, 1.0);
}
void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE * 2.2;
	vec4 c = pic(TEXTURE, UV);
	float o = 0.0; // an inked outline, like everything else that lives here
	for (int i = 0; i < 8; i++) { float a = float(i) * 0.7854; o = max(o, pic(TEXTURE, UV + vec2(cos(a), sin(a)) * px).a); }
	float l = c.r;
	vec3 hide = mix(vec3(0.030, 0.022, 0.034), vec3(0.125, 0.090, 0.100), smoothstep(0.34, 0.42, l));
	hide = mix(hide, vec3(0.270, 0.205, 0.200), smoothstep(0.66, 0.72, l));
	vec3 bone = mix(vec3(0.135, 0.105, 0.110), vec3(0.420, 0.345, 0.280), smoothstep(0.36, 0.44, l));
	bone = mix(bone, vec3(0.730, 0.640, 0.520), smoothstep(0.66, 0.73, l));
	vec3 k = mix(hide, bone, smoothstep(0.4, 0.6, c.g));
	float deep = smoothstep(4.0, -70.0, at.y - floor_y);
	k *= 0.30 + 0.70 * deep;
	float above = step(at.y, floor_y);
	COLOR = vec4(mix(vec3(0.010, 0.007, 0.014) * o, k, c.a), max(c.a, o)) * above * COLOR.a;
}
