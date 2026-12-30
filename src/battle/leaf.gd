class_name Leaf
extends Node2D
## The page they stood on, torn out of the floor: it hangs from the hands that hold it, slides off the ground after them, and is stuffed into a mouth, tail end last.
const COLS := 30
const ROWS := 34
const LIE := 0.36
var _m := Vfx.shade("leaf", {"page": Db.tex("fx/page")})
var hold := Vector2.ZERO ## where the hands are, measured from this node
var grab := 160.0 ## how far apart they are
var eaten := 0.0 ## how much of its length has gone in
var bunch := 0.0 ## 0 it is spread between two hands, 1 it is one crumpled rope
var half := Vector2.ZERO # of the piece on the floor, screen points
var length := 0.0
var mid := Vector2.ZERO # of the piece, from this node
var _uv := Rect2()
var _t := 0.0

## piece: middle and half size on the field. page_at, page_w: how the print lies on the floor.
func cut(piece: Rect2, page_at: Vector2, page_w: float) -> void:
	half = piece.size / 2.0
	mid = piece.get_center() - position
	length = piece.size.y / LIE
	_uv = Rect2((piece.position - page_at) / Vector2(page_w, page_w * LIE) + Vector2(0.5, 0.5), piece.size / Vector2(page_w, page_w * LIE))
	hold = mid - Vector2(0, half.y)
	material = _m
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()

func _draw() -> void:
	if eaten >= length - 4.0: return
	var far := mid.y - half.y
	var h := maxf(0.0, far - hold.y)
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var ids := PackedInt32Array()
	var free := smoothstep(0.0, 130.0, h)
	var span := length - eaten
	for j in ROWS + 1:
		var a := span * j / ROWS
		var s := (eaten + a) / length
		var k := 46.0 * free + 0.01
		var hang := (a + h - sqrt((a - h) * (a - h) + k * k) + sqrt(h * h + k * k) - h) * 0.5 if h > 0.5 else 0.0 # how much of a hangs down; past that it lies on the floor
		hang = clampf(hang, 0.0, a)
		var y := hold.y + hang + (a - hang) * LIE
		var u := smoothstep(0.0, 1.0, a / maxf(h, 1.0)) if h > 1.0 else 1.0
		var air := free * (1.0 - smoothstep(h * 0.75, h * 1.05 + 1.0, a))
		var top := lerpf(grab, 34.0, bunch)
		var opens := smoothstep(0.0, lerpf(250.0, 520.0, bunch), a)
		var wide := lerpf(half.x * 2.0, lerpf(top, half.x * 2.0 * lerpf(1.0, 0.74, bunch), opens), free)
		var tight := 1.0 - wide / (half.x * 2.0)
		var loose := clampf(1.0 - (length - eaten - h) / 160.0, 0.0, 1.0) # its last edge is off the floor and swings
		var x0 := lerpf(hold.x, mid.x, u) + sin(a * 0.017 - _t * 8.0) * 13.0 * air + sin(a * 0.010 - _t * 10.0) * 46.0 * loose * pow(a / span, 1.5)
		for i in COLS + 1:
			var c := float(i) / COLS
			var fold := sin(c * 34.0 + s * 5.0 + sin(c * 13.0) * 1.7)
			var roll := sin(c * 7.0 - a * 0.014 + _t * 6.0)
			var p := Vector2(x0 + (c - 0.5) * wide, y)
			p.y += (fold * 7.0 * tight + roll * 9.0 * air + absf(c - 0.5) * 34.0 * free * (1.0 - opens)) # it sags between the hands
			pts.append(p)
			uvs.append(_uv.position + _uv.size * Vector2(c, s))
			var slope := cos(c * 34.0 + s * 5.0 + sin(c * 13.0) * 1.7) * tight * 0.75 + cos(c * 7.0 - a * 0.014 + _t * 6.0) * 0.17 * air
			cols.append(Color(clampf(0.50 + 0.06 * air + slope * 0.42, 0.0, 1.0), clampf(tight * 1.2, 0.0, 1.0), c, s))
	for j in ROWS: for i in COLS:
		var q := j * (COLS + 1) + i
		ids.append_array([q, q + 1, q + COLS + 1, q + 1, q + COLS + 2, q + COLS + 1])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), ids, pts, cols, uvs)

## A torn-off bit of it: it tumbles, and settles on the floor.
class Scrap extends Node2D:
	var _pts := PackedVector2Array()
	var _v := Vector2.ZERO
	var _spin := randf_range(-6.0, 6.0)
	var _roll := randf() * TAU
	var _beat := randf_range(6.0, 11.0)
	var _t := 0.0
	var life := 1.2
	var floor_y := INF
	var _dim := randf_range(0.75, 1.1)
	func _init(k := 14.0) -> void:
		k *= randf_range(0.5, 1.5)
		var n := 4 + randi() % 3
		for i in n: _pts.append(Vector2.from_angle((i + randf_range(-0.3, 0.3)) * TAU / n) * k * randf_range(0.6, 1.2))
		rotation = randf() * TAU
	func throw(v: Vector2, l: float, down: float) -> void:
		_v = v
		life = l
		floor_y = down
	func _process(dt: float) -> void:
		_t += dt
		if _t >= life: return queue_free()
		if position.y < floor_y or _v.y < 0.0:
			_v += Vector2(-_v.x * 2.4, 620.0 - _v.y * 3.0) * dt # paper: the air holds it up
			position += (_v + Vector2(sin(_roll) * 60.0, 0)) * dt
			rotation += _spin * dt
			_roll += _beat * dt
		queue_redraw()
	func _draw() -> void:
		var a := 1.0 - smoothstep(0.75, 1.0, _t / life)
		var lit := 0.55 + 0.45 * absf(cos(_roll))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.22 + 0.78 * absf(cos(_roll)), 1.0))
		draw_colored_polygon(_pts, Color(0.44 * lit * _dim, 0.375 * lit * _dim, 0.275 * lit * _dim, a))
		for i in 3: draw_line(Vector2(-6, -5 + i * 4.5), Vector2(6 - i * 1.5, -5 + i * 4.5), Color(0.05, 0.035, 0.05, 0.7 * a), 1.1)
		var ring := _pts.duplicate()
		ring.append(_pts[0])
		draw_polyline(ring, Color(0.02, 0.014, 0.02, 0.8 * a), 1.2, true)
