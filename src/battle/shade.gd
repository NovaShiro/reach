class_name Shade
extends Node2D
## The shadow a fighter really throws: their own picture, bent along a spine that runs over the ground away from the light.
## The feet are held, the far end comes after. When it gets up it peels off the ground from the feet, and the head comes last.
const ROWS := 26
var of: UnitView
var toward := 0.0 ## where the light sends it, in radians from straight behind them; the ground is seen from above
var long := 0.0 ## how far it reaches, 1 is as long as they are tall
var rise := 0.0 ## 0 lies on the ground, 1 stands behind them
var curl := 0.0 ## 1: broken over them like a wave
var side := -1.0 ## the side of the picture that is away from the light
var grown := 1.0
var eyes := 0.0
var dark := 0.0
var _t := randf() * 9.0
var _past := PackedFloat32Array() # where the light sent it, the newest first, sixty to the second
var _owed := 0.0
var _eyes := Node2D.new()
var _look := Vector2.ZERO
var _m: ShaderMaterial

func _init() -> void:
	_m = Vfx.shade("shade", {"seed": randf()})
	material = _m
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_eyes.draw.connect(_draw_eyes)
	add_child(_eyes)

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
	_eyes.queue_redraw()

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
	var p := Vector2(side * 34.0 * smoothstep(0.0, 0.5, rise), 2.0 - 4.0 * rise)
	var high := of.tall * 0.87 / (tall * own)
	var last := 0.0
	for i in ROWS + 1:
		var h := lerpf(-to.end.y / tall, 1.0, float(i) / ROWS)
		var mid := (h + last) * 0.5
		var a := _heard(mid) + sin(mid * 5.0 - _t * 4.2) * 0.10 * mid # it is never quite still
		var up := clampf(rise * 2.5 - mid * 1.5, 0.0, 1.0)
		up = up * up * (3.0 - 2.0 * up)
		var whip := sin(clampf(rise * 2.5 - mid * 1.5 - 0.55, 0.0, 1.0) * PI) * 0.34 * mid # it comes up too far, and settles
		var turn := up * PI * 0.5 + whip + curl * (0.25 + 2.35 * pow(maxf(mid, 0.0), 0.85)) + sin(_t * 3.1 + mid * 3.4) * 0.05 * up * mid
		var flat := Vector2(side * cos(a), sin(a) * 0.42) * long
		var ahead := Vector2(side, 0.06) * grown # standing, it leans in the plane of the picture
		var run := flat.lerp(ahead, up) * cos(turn) + Vector2(0, -1.0) * grown * sin(turn)
		p += run * (h - last) * tall * own
		last = h
		var lie := Vector2(-sin(a) * 0.9, side * cos(a) * 0.36)
		if lie.y > 0.0 and lie.x < 0.0 or lie.x < -0.35: lie = -lie
		var wide := lie.lerp(Vector2(grown * (1.0 + 0.05 * sin(_t * 5.0 + h * 7.0)), 0.0), up)
		if absf(h - high) <= 1.0 / ROWS: _look = p
		var v: float = (cut.position.y + (tall - h * tall)) / size.y
		for e in 2:
			var x: float = to.position.x + to.size.x * e
			pts.append(p + wide * x * own * m)
			uvs.append(Vector2((cut.position.x + cut.size.x * e) / size.x, v))
			cs.append(Color(clampf(h, 0.0, 1.0), 0, 0, 1.0 - (0.45 * clampf(h, 0.0, 1.0) * (1.0 - up)))) # a shadow is thinner the further it reaches
		if i > 0:
			var n := i * 2
			ids.append_array([n - 2, n - 1, n, n - 1, n + 1, n])
	_m.set_shader_parameter("part", Vector4(cut.position.x / size.x, cut.position.y / size.y, cut.size.x / size.x, cut.size.y / size.y))
	_m.set_shader_parameter("t", _t)
	_m.set_shader_parameter("dark", dark)
	_m.set_shader_parameter("smoke", 0.08 + 0.50 * rise + 0.45 * curl)
	_m.set_shader_parameter("ember", 0.9 * smoothstep(0.15, 0.8, rise))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), ids, pts, cs, uvs, PackedInt32Array(), PackedFloat32Array(), page.get_rid())

func _draw_eyes() -> void:
	if eyes <= 0.01: return
	for e in [-1.0, 1.0]:
		var p := _look + Vector2(e * 8.5 * grown - side * 6.0, 0)
		_eyes.draw_circle(p, 13.0 * grown, Color(1.0, 0.40, 0.08, 0.13 * eyes))
		_eyes.draw_circle(p, 8.0 * grown, Color(1.0, 0.45, 0.10, 0.20 * eyes))
		_eyes.draw_set_transform(p, 0.32 * e, Vector2(1.0, 0.42 * eyes)) # the lids open
		_eyes.draw_circle(Vector2.ZERO, 5.4 * grown, Color(1.0, 0.80, 0.40, 1.0))
		_eyes.draw_set_transform_matrix(Transform2D.IDENTITY)
