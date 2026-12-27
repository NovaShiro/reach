shader_type canvas_item;
render_mode unshaded, blend_disabled;
// The dark light of the whole game: muted colours, no hard white, deep cool shadows, darker edges.
// The loudest colours are calmed the most; only the heart of a skill may still burn.
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform float deep = 1.0; // 1 on the battlefield and in town, less in menus
uniform float lift = 0.0; // the player's own brightness, -1 to 1
uniform float colour = 0.0; // the player's own strength of colour, -1 to 1
void fragment() {
	vec3 a = texture(screen, SCREEN_UV).rgb;
	float l = dot(a, vec3(0.299, 0.587, 0.114));
	float mx = max(a.r, max(a.g, a.b));
	float s = (mx - min(a.r, min(a.g, a.b))) / max(mx, 0.0001);
	float k = (mix(0.84, 0.76, deep) + colour * 0.4) * (1.0 - 0.28 * smoothstep(0.45, 1.0, s) * (1.0 - max(colour, 0.0)));
	vec3 c = mix(vec3(l), a, k);
	float toe = mix(0.8, 0.62, deep) + lift * 0.35;
	c *= toe + (1.0 - toe) * c;
	c *= mix(0.98, 0.95, deep) / (1.0 + 0.12 * c);
	c += clamp(1.0 - l * 1.8, 0.0, 1.0) * vec3(0.004, 0.009, 0.026) * deep;
	c *= vec3(0.96, 0.985, 1.05);
	vec2 q = SCREEN_UV - 0.5;
	c *= 1.0 - clamp(dot(q * q, vec2(1.3, 1.5)) * 0.85 - 0.05, 0.0, 0.4) * deep;
	float hot = smoothstep(0.86, 1.0, mx) * smoothstep(0.5, 0.95, l) * 0.3;
	COLOR = vec4(mix(c, a * 0.96, hot), 1.0);
}
