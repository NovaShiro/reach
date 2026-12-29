shader_type canvas_item;
render_mode blend_mix;
// The voice of a great bell. Nothing burns: the air itself is pushed, and the picture behind it bends as each wave goes by, with a dull bronze gleam on the crests.
// One sheet carries up to four waves, so that they cross each other. w: centre x, y, radius (all in pixels of the sheet), strength.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform vec2 px = vec2(2000.0, 1200.0);
uniform vec4 w0 = vec4(0.0);
uniform vec4 w1 = vec4(0.0);
uniform vec4 w2 = vec4(0.0);
uniform vec4 w3 = vec4(0.0);
uniform float t = 0.0;
uniform float prog = 0.0;
uniform float seed = 0.0;
vec4 wave(vec2 p, vec4 w) { // xy: push, z: gleam, w: how much of it is here
	if (w.w <= 0.001) return vec4(0.0);
	vec2 d = p - w.xy;
	d.y *= 1.12;
	float r = length(d);
	vec2 way = d / max(r, 1.0);
	float a = atan(d.y, d.x) / 6.28318;
	float n = texture(noise, vec2(a * 4.0 + seed, r * 0.0006 - t * 0.12)).r - 0.5;
	float u = (w.z - r + n * 7.0) / (150.0 + 60.0 * w.w); // 0 at the front, 1 at the end of the train
	if (u < -0.12 || u > 1.6) return vec4(0.0);
	float body = smoothstep(-0.12, 0.05, u) * exp(-max(u, 0.0) * 2.3) * smoothstep(1.6, 1.0, u);
	float s = sin(u * 6.28318 * 3.0 + 1.2);
	float near = smoothstep(10.0, 90.0, r);
	float torn = 0.55 + 0.6 * smoothstep(0.25, 0.70, texture(noise, vec2(a * 2.0 - seed, 0.3 + seed - t * 0.05)).g); // never quite even
	float crest = (pow(max(0.0, s), 3.0) + 0.35 * exp(-abs(u) * 9.0)) * body * torn;
	return vec4(way * s * body, crest, body) * w.w * near;
}
void fragment() {
	vec2 p = UV * px;
	vec4 k = wave(p, w0) + wave(p, w1) + wave(p, w2) + wave(p, w3);
	if (k.w < 0.004) discard;
	vec2 uv = SCREEN_UV - k.xy * vec2(1.0, 1.0) * 17.0 * SCREEN_PIXEL_SIZE;
	vec2 split = k.xy * 3.5 * SCREEN_PIXEL_SIZE;
	vec3 c = vec3(textureLod(screen, uv + split, 0.0).r, textureLod(screen, uv, 0.0).g, textureLod(screen, uv - split, 0.0).b);
	c *= 1.0 - 0.22 * min(1.0, k.w);
	c += col.rgb * k.z * 0.42;
	COLOR = vec4(c, smoothstep(0.0, 0.10, k.w));
}
