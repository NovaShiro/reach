shader_type canvas_item;
// Lets the foot of a painted splash melt into the ground.
void vertex() {}
void fragment() {
	float x = UV.x * 2.0 - 1.0;
	COLOR.a *= 1.0 - smoothstep(0.72, 0.94, UV.y + 0.2 * x * x);
}
