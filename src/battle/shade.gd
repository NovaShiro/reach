class_name Shade
extends Node2D
## The shadow a fighter really throws: their own picture, black, laid over the ground away from the light. It can stand up.
var of: UnitView
var toward := 0.0 ## which way it lies, in radians from straight behind them; the ground is seen from above
var long := 0.0 ## how far it reaches, 1 is as long as they are tall
var stand := 0.0 ## 0 lies on the ground, 1 stands behind them
var side := -1.0 ## the side of the picture that is away from the light
var grown := 1.0
var over := 0.0 ## 0 behind them, 1 fallen over them
var eyes := 0.0
var dark := 0.0
var _t := 0.0

func _process(dt: float) -> void:
	if not is_instance_valid(of): return queue_free()
	_t += dt
	position = of.home
	queue_redraw()

func _draw() -> void:
	if dark <= 0.01 or long <= 0.01: return
	var s := of.sprite
	var k := stand * stand * (3.0 - 2.0 * stand)
	# lying: up the body runs along the ground, across the body is squeezed by the angle we look from
	var lie_up := Vector2(side * cos(toward), sin(toward) * 0.42) * long
	var lie_x := Vector2(-sin(toward) * 0.9, side * cos(toward) * 0.36)
	if lie_x.y * (1.0 if side < 0 else -1.0) > 0.0: lie_x = -lie_x
	var tall := Vector2(side * (0.10 - 0.34 * over) + 0.03 * sin(_t * 9.0), -1.0) * grown * (1.0 - 0.72 * over)
	var up := lie_up.lerp(tall, k)
	if k > 0.0 and k < 1.0: up = up.normalized() * lerpf(lie_up.length(), tall.length(), k)
	var across := lie_x.lerp(Vector2(grown, 0.0), k)
	var foot := Vector2(side * 40.0 * k * (1.0 - over), -6.0 * k)
	var own := absf(s.scale.y)
	var m := -1.0 if s.scale.x * (-1.0 if s.flip else 1.0) < 0.0 else 1.0
	var r := s.region()
	for q in [[1.05, Color(0.95, 0.42, 0.10, 0.62 * dark * k)], [1.0, Color(0.012, 0.006, 0.02, dark)]]:
		var z: float = q[0]
		if (q[1] as Color).a < 0.01: continue
		draw_set_transform_matrix(Transform2D(across * own * m * z, -up * own * z, foot))
		draw_texture_rect_region(s.page(), r[1], r[0], q[1])
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if eyes > 0.01:
		var h := foot + up * of.tall * 0.88
		for e in [-1.0, 1.0]:
			var p := h + Vector2(e * 9.0 * grown - side * 5.0, 0)
			draw_circle(p, 9.0 * grown, Color(1.0, 0.45, 0.10, 0.22 * eyes))
			draw_set_transform(p, 0.28 * e, Vector2(1.0, 0.45))
			draw_circle(Vector2.ZERO, 5.6 * grown, Color(1.0, 0.78, 0.36, eyes))
			draw_set_transform_matrix(Transform2D.IDENTITY)
