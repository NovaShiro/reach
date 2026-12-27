shader_type canvas_item;
render_mode blend_premul_alpha;
// A few clean ribbons of energy circling the body, sized to the fighter. back = 1 draws the half that passes behind.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform vec4 col : source_color = vec4(0.16, 0.62, 1.0, 1.0);
uniform float seed = 0.0;
uniform float power = 1.0;
uniform float back = 0.0;
uniform vec2 size = vec2(100.0, 140.0); // of the rect, in pixels
uniform float tall = 130.0;             // the fighter's height in pixels
uniform float reach = 1.0;              // lower for fighters who stand on the ground: the ribbons still stop at the chest
// centre height (share of the body above the feet), radius across, tilt, speed, phase
const vec4 A[3] = { vec4(0.24, 0.29, -0.10, 2.6), vec4(0.56, 0.23, 0.17, -2.1), vec4(0.87, 0.24, -0.15, 1.8) };
const float PH[3] = { 0.0, 2.3, 4.4 };
void fragment() {
	vec2 p = UV * size - vec2(size.x * 0.5, size.y - tall * 0.04); // from the feet, y down
	float soft = 0.0, body = 0.0, white = 0.0;
	for (int i = 0; i < 3; i++) {
		float t = TIME + seed * 7.0;
		float rx = A[i].y * tall, ry = rx * 0.30;
		vec2 q = p - vec2(0.0, -(A[i].x * reach + 0.025 * sin(t * 1.7 + PH[i])) * tall);
		float c = cos(A[i].z), s = sin(A[i].z);
		q = vec2(c * q.x + s * q.y, -s * q.x + c * q.y);
		float ang = atan(q.y / ry, q.x / rx);
		float wob = (texture(noise, vec2(ang * 0.16 + t * 0.12, float(i) * 0.37 + seed)).r - 0.5) * 0.30;
		vec2 e = vec2(q.x / rx, q.y / ry);
		float f = length(e) - 1.0 - wob;
		float g = length(vec2(e.x / rx, e.y / ry)) / max(length(e), 0.001);
		float d = abs(f) / max(g, 0.001); // pixels from the ribbon's middle
		// along the ribbon: a thick head tapering to nothing, open for part of the circle
		float u = fract((ang * sign(A[i].w) - abs(A[i].w) * t - PH[i]) / 6.28318);
		float len = smoothstep(0.02, 0.34, u) * (1.0 - smoothstep(0.80, 0.86, u));
		float front = smoothstep(-0.12, 0.12, sin(ang));
		float vis = mix(front, (1.0 - front) * 0.75, back);
		float w = tall * 0.026 * len * vis;
		if (w > 0.05) {
			white = max(white, 1.0 - smoothstep(w * 0.22, w * 0.45, d));
			body = max(body, 1.0 - smoothstep(w * 0.85, w * 1.1, d));
			soft = max(soft, exp(-d / (tall * 0.022)) * len * vis);
		}
	}
	// shooting stars: quick sparks on the same kind of orbit that dash and dawdle, their tails longer the faster they go
	for (int i = 0; i < 3; i++) {
		float k = float(i);
		float t = TIME + seed * 11.0 + k * 2.3;
		float dir = i == 1 ? -1.0 : 1.0;
		float a1 = t * 1.9 + k * 2.1, a2 = t * 3.3 + k;
		float speed = 4.6 + 1.5 * 1.9 * cos(a1) + 0.45 * 3.3 * cos(a2); // never backwards
		float head = 4.6 * t + 1.5 * sin(a1) + 0.45 * sin(a2);
		float h = 0.50 + 0.30 * sin(t * 0.83 + k * 2.6) + 0.07 * sin(t * 2.1);
		float rx = tall * (0.27 + 0.05 * sin(t * 1.3 + k)), ry = rx * 0.30;
		float tilt = 0.26 * sin(t * 0.61 + k * 1.9);
		vec2 q = p - vec2(0.0, -h * reach * tall);
		float c = cos(tilt), s = sin(tilt);
		q = vec2(c * q.x + s * q.y, -s * q.x + c * q.y);
		vec2 e = vec2(q.x / rx, q.y / ry);
		float ang = atan(e.y, e.x);
		float g = length(vec2(e.x / rx, e.y / ry)) / max(length(e), 0.001);
		float d = abs(length(e) - 1.0) / max(g, 0.001);
		float behind = fract((head - ang * dir) / 6.28318) * 6.28318; // radians behind the head
		float tail = clamp(0.35 + speed * 0.28, 0.4, 2.9);
		float along = max(1.0 - behind / tail, 0.0);
		float vis = mix(smoothstep(-0.12, 0.12, sin(ang)), (1.0 - smoothstep(-0.12, 0.12, sin(ang))) * 0.75, back);
		float w = tall * 0.013 * along * vis;
		if (w > 0.05) {
			white = max(white, (1.0 - smoothstep(w * 0.3, w * 0.8, d)) * along);
			body = max(body, (1.0 - smoothstep(w * 0.7, w * 1.3, d)) * along);
			soft = max(soft, exp(-d / (tall * 0.012)) * along * vis);
		}
		// the star itself: a hot point with four thin rays
		float ha = head * dir;
		vec2 o = q - vec2(cos(ha) * rx, sin(ha) * ry);
		float hv = mix(smoothstep(-0.12, 0.12, sin(ha)), (1.0 - smoothstep(-0.12, 0.12, sin(ha))) * 0.75, back);
		float r = tall * (0.030 + 0.004 * speed);
		float ray = max(exp(-abs(o.y) / (tall * 0.004)) * max(1.0 - abs(o.x) / r, 0.0), exp(-abs(o.x) / (tall * 0.004)) * max(1.0 - abs(o.y) / r, 0.0));
		float dot_ = 1.0 - smoothstep(tall * 0.010, tall * 0.019, length(o));
		float star = max(ray, dot_) * hv;
		white = max(white, star);
		body = max(body, star);
		soft = max(soft, exp(-length(o) / (tall * 0.030)) * hv);
	}
	vec3 rgb = col.rgb * body + vec3(0.92, 0.98, 1.0) * white * (1.0 - col.rgb * 0.15);
	rgb = min(rgb, vec3(1.0)) + col.rgb * soft * 0.35 * (1.0 - body);
	float pw = min(power, 1.0);
	COLOR = vec4(rgb * pw, body * 0.92 * pw);
}
