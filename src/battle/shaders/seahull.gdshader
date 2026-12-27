shader_type canvas_item;
// A ship standing in the ground as if it were sea: everything under the waterline is hidden behind a lip of foam, water pours down her sides.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color;
uniform float water = 9999.0; // the waterline on the screen
uniform float unit = 1.0; // one step of the battlefield on the screen
uniform float wet = 1.0; // how much water still runs off her
uniform float t = 0.0;
varying vec2 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec4 b = texture(TEXTURE, UV);
	vec2 w = at / unit;
	float n = texture(noise, vec2(w.x * 0.0030 - t * 0.5, w.y * 0.002 + t * 0.2)).r;
	float d = (water - at.y) / unit + (n - 0.5) * 44.0; // height above the water
	float m = texture(noise, vec2(UV.x * 5.0 + (n - 0.5) * 0.10, UV.y * 0.9 - t * 1.25)).g;
	float l = texture(noise, vec2(UV.x * 13.0, UV.y * 1.6 - t * 2.1)).r;
	float run = smoothstep(0.62 - 0.26 * wet, 0.72 - 0.16 * wet, m * 0.62 + l * 0.42) * wet;
	vec3 c = b.rgb * mix(0.55, 1.0, smoothstep(0.0, 190.0, d)); // she darkens towards the water
	c = mix(c, mix(col.rgb * 0.5, vec3(0.86, 0.97, 0.96), smoothstep(0.35, 0.75, l)), run * 0.72);
	float foam = (1.0 - smoothstep(4.0, 34.0, d + (m - 0.5) * 30.0));
	c = mix(c, vec3(0.80, 0.94, 0.93), foam * 0.9);
	COLOR = vec4(c, b.a * smoothstep(0.0, 5.0, d)) * COLOR;
}
