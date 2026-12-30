class_name Leaf
extends Node2D
## The page they stand on, torn out of the floor with them on it: its edges come up round them and meet over their heads, it is crushed to a ball, and it bursts.
## It has a back half behind them and a front half before them. All lengths are screen points.
const N := 28
const LIE := 0.36 # the floor is seen from low down
const PATCH := 4
var close := 0.0 ## 0 it lies on the floor, 1 it is shut
var ball := 90.0 ## half the width of the ball it becomes
var crush := 0.0 ## how badly it is crumpled
var alive := 0.0 ## how hard they fight inside it
var burst := 0.0 ## 0 whole; after that, seconds since it flew to pieces
var follow := Callable() ## says where it is held
var foot := Vector2.ZERO ## the lowest point of it, on the field
var tilt := 0.0
var squash := Vector2.ONE ## along and across the tilt
var half := Vector2.ZERO # of the piece on the floor
var _uv := Rect2()
var _t := 0.0
var _back := Half.new()
var _front := Half.new()
var _fly: Array[Vector3] = [] # where every torn piece goes

## piece: middle and half size on the field. page_at, page_w: how the print lies on the floor. rear, fore: between which depths they stand.
func cut(piece: Rect2, page_at: Vector2, page_w: float, rear: float, fore: float) -> void:
	half = piece.size / 2.0
	foot = piece.get_center()
	_uv = Rect2((piece.position - page_at) / Vector2(page_w, page_w * LIE) + Vector2(0.5, 0.5), piece.size / Vector2(page_w, page_w * LIE))
	for h: Half in [_back, _front]:
		h.position = Vector2(0, rear if h == _back else fore)
		get_parent().add_child(h)
	for i in (N / PATCH) * (N / PATCH): _fly.append(Vector3(randf_range(0.6, 1.5), randf_range(-1.0, 1.0), randf_range(-7.0, 7.0)))

func let_go() -> void:
	for h in [_back, _front]: if is_instance_valid(h): h.queue_free()
	queue_free()

## The middle of the ball, on the field.
func heart() -> Vector2: return foot - Vector2(0, ball)

func _bump(d: Vector3) -> float: # a crumpled ball is all knuckles and hollows
	return sin(d.x * 5.3 + d.y * 3.1 + 1.0) * 0.45 + sin(d.y * 7.7 - d.z * 4.3) * 0.35 + sin(d.z * 9.1 + d.x * 8.3 + 2.0) * 0.30 + absf(sin(d.x * 11.0 - d.y * 9.0 + d.z * 6.0)) * 0.35

func _init() -> void: process_priority = 50 # after the body whose hands and teeth hold it

func _process(dt: float) -> void:
	_t += dt
	if follow.is_valid(): follow.call()
	if burst > 0.0: burst += dt
	var pos := PackedVector3Array()
	pos.resize((N + 1) * (N + 1))
	for j in N + 1: for i in N + 1:
		var u := i * 2.0 / N - 1.0
		var w := j * 2.0 / N - 1.0
		var r := maxf(absf(u), absf(w))
		var flat := Vector2(u * half.x, w * half.y / LIE)
		var way := flat.normalized() if r > 0.0 else Vector2.RIGHT
		var k := smoothstep(0.0, 1.0, clampf(close * 1.5 - 0.25 * (w + 1.0), 0.0, 1.0)) # the far edge comes first: that is where it is held
		var turn := maxf(0.001, PI * 0.97 * r * k)
		var arc := lerpf(flat.length(), PI * ball * r, k)
		var rho := arc / turn
		var p := Vector3(way.x * rho * sin(turn), rho * (1.0 - cos(turn)), way.y * rho * sin(turn))
		if r > 0.0 and k > 0.0:
			var d := Vector3(way.x * sin(turn), -cos(turn), way.y * sin(turn))
			var out := _bump(d) * (0.05 + 0.13 * crush) * k * ball
			out += alive * k * ball * 0.20 * maxf(0.0, sin(d.x * 4.0 + _t * 17.0) * sin(d.y * 5.0 - _t * 13.0 + d.z * 3.0))
			p += d * out
			p.x += sin(atan2(way.y, way.x) * 9.0 + r * 6.0) * 7.0 * k * (1.0 - crush) # pleats where it is gathered
		pos[j * (N + 1) + i] = p
	_back.lay(self, pos, false)
	_front.lay(self, pos, true)

func _place(p: Vector3) -> Vector2:
	var q := Vector2(p.x, p.z * LIE - p.y)
	if tilt != 0.0 or squash != Vector2.ONE:
		var c := Vector2(0, -ball)
		q = c + ((q - c).rotated(-tilt) * squash).rotated(tilt)
	return foot + q

class Half extends Node2D:
	var _m := Vfx.shade("leaf", {"page": Db.tex("fx/page")})
	var _pts := PackedVector2Array()
	var _uvs := PackedVector2Array()
	var _cols := PackedColorArray()
	var _ids := PackedInt32Array()
	func _init() -> void:
		material = _m
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	func lay(o: Leaf, pos: PackedVector3Array, fore: bool) -> void:
		var pts := PackedVector2Array()
		var uvs := PackedVector2Array()
		var cols := PackedColorArray()
		var ids := PackedInt32Array()
		var order := PackedInt64Array()
		var n := N + 1
		for j in N: for i in N:
			var z := pos[j * n + i].z + pos[(j + 1) * n + i + 1].z
			if (z > 0.0) == fore: order.append(int((z + 4000.0) * 8.0) * 1024 + j * N + i)
		order.sort() # far to near
		var sun := Vector3(-0.42, 0.78, 0.46).normalized()
		for key in order:
			var id := int(key % 1024)
			var j := id / N
			var i := id % N
			var c := [pos[j * n + i], pos[j * n + i + 1], pos[(j + 1) * n + i + 1], pos[(j + 1) * n + i]]
			var nor: Vector3 = ((c[2] - c[0]) as Vector3).cross(c[3] - c[1]).normalized()
			var seen := nor.z * 0.94 + nor.y * 0.34 # which side of the paper is turned to us
			if seen < 0.0: nor = -nor
			var light := 0.42 + 0.50 * nor.dot(sun)
			var tight := clampf(o.close * 0.4 + o.crush * 0.6, 0.0, 1.0)
			light = lerpf(0.56, light, clampf(o.close * 2.0, 0.0, 1.0)) * (0.72 if not fore else 1.0)
			var move := Vector2.ZERO
			var spin := 0.0
			var hub := Vector2.ZERO
			var fade := 1.0
			if o.burst > 0.0:
				var f: Vector3 = o._fly[(j / PATCH) * (N / PATCH) + i / PATCH]
				var q := pos[clampi((j / PATCH) * PATCH + PATCH / 2, 0, N) * n + clampi((i / PATCH) * PATCH + PATCH / 2, 0, N)]
				hub = o._place(q)
				var away := (hub - o.heart()).normalized() * Vector2(1.0, 0.7)
				var far := 1.0 - exp(-o.burst * 5.0)
				move = away * 330.0 * f.x * far + Vector2(f.y * 60.0 * far, -90.0 * far + 330.0 * o.burst * o.burst)
				spin = f.z * far
				fade = 1.0 - smoothstep(0.35, 0.75, o.burst)
			var at := pts.size()
			for k in 4:
				var p := o._place(c[k])
				if o.burst > 0.0: p = hub + (p - hub).rotated(spin) + move
				pts.append(p - position)
				var s := Vector2(i + (1 if k == 1 or k == 2 else 0), j + (1 if k > 1 else 0)) / N
				uvs.append(o._uv.position + o._uv.size * s)
				cols.append(Color(clampf(light, 0.0, 1.0), tight, s.x, s.y))
			ids.append_array([at, at + 1, at + 2, at, at + 2, at + 3])
			_m.set_shader_parameter("fade", fade)
		_pts = pts
		_uvs = uvs
		_cols = cols
		_ids = ids
		queue_redraw()
	func _draw() -> void:
		if not _ids.is_empty(): RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _ids, _pts, _cols, _uvs)

## Which way its muzzle points: the two marks on its head are the tip of its nose and a place above it.
static func muzzle(low: Vector2, high: Vector2, side: float) -> Vector2: return (high - low).normalized().rotated(PI / 2.0 * side)

## What of its own body belongs in front of the ball: its upper jaw with the teeth, or its claws. The same picture again, cut out.
class Over extends Node2D:
	var of: UnitSprite
	var way := 1.0 # where it looks, on the screen
	var jaw := false
	var claws := false
	func _init() -> void: process_priority = 51
	func _process(_dt: float) -> void: queue_redraw() # it stays in front, so it does not move itself
	func _draw() -> void:
		if of.anim != "big" or not (jaw or claws): return
		draw_set_transform_matrix(global_transform.affine_inverse() * of.global_transform * Transform2D(0.0, Vector2(-1 if of.flip else 1, 1), 0.0, Vector2.ZERO))
		var m := float(of.sheet.ppm)
		if jaw:
			var a := of._blade(of._at(of._t), 0)
			var side := way * signf(of.global_transform.x.x) * (-1.0 if of.flip else 1.0)
			var fwd := Leaf.muzzle(a, of._blade(of._at(of._t), 2), side)
			var up := fwd.rotated(-PI / 2.0 * side)
			_piece(PackedVector2Array([a - fwd * m * 0.95 - up * m * 0.16, a + fwd * m * 0.25 - up * m * 0.34, a + fwd * m * 0.25 + up * m * 0.5, a - fwd * m * 0.95 + up * m * 0.5]))
		if claws: for o in [4, 8]:
			var c := of._blade(of._at(of._t), o)
			var ring := PackedVector2Array()
			for i in 12: ring.append(c + Vector2.from_angle(i * TAU / 12.0) * m * 0.42)
			_piece(ring)
	func _piece(shape: PackedVector2Array) -> void:
		var r := of.region()
		if not r[0].has_area(): return
		var to: Rect2 = r[1]
		var tex := of.page()
		for q in Geometry2D.intersect_polygons(shape, PackedVector2Array([to.position, Vector2(to.end.x, to.position.y), to.end, Vector2(to.position.x, to.end.y)])):
			if q.size() < 3: continue
			var uv := PackedVector2Array()
			for p in q: uv.append((p - to.position + r[0].position) / tex.get_size())
			draw_colored_polygon(q, Color.WHITE, uv, tex)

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
