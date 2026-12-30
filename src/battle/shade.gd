class_name Shade
extends Node2D
## The shadow a fighter really throws: their own picture, bent along a spine that runs over the ground away from the light.
## The feet are held, the far end comes after. At the end it goes soft and boils away into smoke.
const ROWS := 26
var of: UnitView
var toward := 0.0 ## where the light sends it, in radians from straight behind them; the ground is seen from above
var long := 0.0 ## how far it reaches, 1 is as long as they are tall
var side := -1.0 ## the side of the picture that is away from the light
var dark := 0.0
var melt := 0.0 ## 1: gone soft, boiling into smoke
var _t := randf() * 9.0
var _past := PackedFloat32Array() # where the light sent it, the newest first, sixty to the second
var _owed := 0.0
var _m: ShaderMaterial

func _init() -> void:
	_m = Vfx.shade("shade", {"seed": randf()})
	material = _m
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _process(dt: float) -> void:
	if not is_instance_valid(of): return queue_free()
	_t += dt
	_owed += dt * 60.0
	while _owed >= 1.0:
		_owed -= 1.0
		_past.insert(0, toward)
		if _past.size() > 40: _past.resize(40)
	position = of.home
	queue_redraw()

## Which way the light sent the shadow a while ago: the further from the feet, the later it hears of it.
func _heard(h: float) -> float:
	if _past.is_empty(): return toward
	var k := clampf(h, 0.0, 1.2) * 17.0
	var i := mini(int(k), _past.size() - 1)
	return lerpf(_past[i], _past[mini(i + 1, _past.size() - 1)], k - int(k))

func _draw() -> void:
	if dark <= 0.01 or long <= 0.01: return
	var s := of.sprite
	var own := absf(s.scale.y)
	var m := -1.0 if s.scale.x * (-1.0 if s.flip else 1.0) < 0.0 else 1.0
	var r := s.region()
	var cut: Rect2 = r[0]
	var to: Rect2 = r[1]
	var page := s.page()
	var size := page.get_size()
	var tall := maxf(1.0, -to.position.y)
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var cs := PackedColorArray()
	var ids := PackedInt32Array()
	var p := Vector2(0, 2)
	var last := 0.0
	for i in ROWS + 1:
		var h := lerpf(-to.end.y / tall, 1.0, float(i) / ROWS)
		var mid := (h + last) * 0.5
		var a := _heard(mid) + sin(mid * 5.0 - _t * 3.0) * 0.03 * mid # it is never quite still
		p += Vector2(side * cos(a), sin(a) * 0.42) * long * (h - last) * tall * own
		last = h
		var wide := Vector2(-sin(a) * 0.9, side * cos(a) * 0.36)
		if wide.y > 0.0 and wide.x < 0.0 or wide.x < -0.35: wide = -wide
		var v: float = (cut.position.y + (tall - h * tall)) / size.y
		for e in 2:
			var x: float = to.position.x + to.size.x * e
			pts.append(p + wide * x * own * m)
			uvs.append(Vector2((cut.position.x + cut.size.x * e) / size.x, v))
			cs.append(Color(clampf(h, 0.0, 1.0), 0, 0, 1.0 - 0.45 * clampf(h, 0.0, 1.0))) # a shadow is thinner the further it reaches
		if i > 0:
			var n := i * 2
			ids.append_array([n - 2, n - 1, n, n - 1, n + 1, n])
	_m.set_shader_parameter("part", Vector4(cut.position.x / size.x, cut.position.y / size.y, cut.size.x / size.x, cut.size.y / size.y))
	_m.set_shader_parameter("t", _t)
	_m.set_shader_parameter("dark", dark)
	_m.set_shader_parameter("smoke", 0.08 + 1.1 * melt)
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), ids, pts, cs, uvs, PackedInt32Array(), PackedFloat32Array(), page.get_rid())
