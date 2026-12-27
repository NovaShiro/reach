shader_type canvas_item;
render_mode blend_premul_alpha;
// A burning rock flying to the right: dark stone with glowing cracks, a bow of white heat, and a long torn tail.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float prog = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
void fragment() {
	vec2 s = vec2(4.0, 1.0); // the quad is four times as long as it is high
	vec2 p = (UV - vec2(0.875, 0.5)) * s * 2.0; // the head is at 0,0 with a radius of about 0.5
	float r = length(p);
	float rock = 0.40 + (texture(noise, normalize(p + 0.0001) * 0.21 + seed).r - 0.5) * 0.2;
	float disc = 1.0 - smoothstep(rock - 0.03, rock, r);
	float back = clamp(-p.x / 7.0, 0.0, 1.0);
	float n = texture(noise, vec2(p.x * 0.13 + t * 2.4 + seed, p.y * 0.33)).r;
	float m = texture(noise, vec2(p.y * 0.8 + seed, p.x * 0.22 + t * 3.4)).g;
	float w = mix(0.86, 0.1, pow(back, 0.75));
	float side = 1.0 - smoothstep(0.25, 1.0, abs(p.y) / w + (n - 0.5) * 0.9);
	float tail = side * step(p.x, 0.0) * (1.0 - smoothstep(0.45, 1.0, back + (m - 0.5) * 0.5));
	float bow = smoothstep(0.88, 0.42, length(p * vec2(1.0, 0.9)) + (m - 0.5) * 0.25) * step(0.0, p.x);
	float fire = max(tail, bow);
	float hot = smoothstep(0.55, 1.0, fire * (0.6 + 0.8 * m)) * (1.0 - back * 1.3);
	float vein = smoothstep(0.06, 0.0, abs(texture(noise, p * 0.4 + seed).r - 0.5));
	vec3 stone = mix(vec3(0.10, 0.05, 0.06), vec3(0.34, 0.16, 0.12), smoothstep(-0.4, 0.4, p.x - p.y)) + col.rgb * vein * 1.6 + vec3(1.0, 0.8, 0.5) * smoothstep(rock - 0.13, rock, r) * smoothstep(-0.1, 0.4, p.x);
	vec3 c = col.rgb * vec3(0.9, 0.55, 0.5) * fire + col.rgb * pow(fire, 2.0) * 0.7 + vec3(1.0, 0.92, 0.7) * max(hot, 0.0);
	float al = fire * 0.72;
	c = mix(c, stone, disc);
	al = mix(al, 1.0, disc);
	COLOR = vec4(c, al) * COLOR.a;
}
