class_name Vfx
extends Node2D
## Glowing skill effects, redrawn every frame so they stay smooth at any speed. Each frees itself.
## They sit around the fighters and are see-through: the fight is always visible.
## kind: crescent (sword arc), cut (a glowing line left by a blade), crystals, bolt (lightning), fissure (glowing cracks), orbit (spinning rings),
## charms (a storm of paper slips), dome (a bell of light), sun, wave (a flying sword arc)
var kind := ""
var life := 0.6
var age := 0.0
var col := Color.WHITE
var size := 1.0
var dir := 1.0
var _d: Array = []
static var _add: CanvasItemMaterial
static var gain := 1.0 # see Fx.gain

static func shade(file: String, o: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://src/battle/shaders/%s.gdshader" % file)
	m.set_shader_parameter("noise", Db.tex("fx/noise"))
	for k in o: m.set_shader_parameter(k, o[k])
	return m

static func quad(mat: ShaderMaterial, s: Vector2) -> ColorRect:
	var r := ColorRect.new()
	r.size = s
	r.material = mat
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

## A spinning surge of energy standing on foot.
static func energy(host: Node, foot: Vector2, s: Vector2, c: Color, dur := 0.8, twist := 1.0, strength := 1.0) -> void:
	var m := shade("energy", {"col": c, "seed": randf(), "twist": twist, "strength": strength * gain})
	var r := quad(m, s)
	r.position = foot - Vector2(s.x / 2, s.y - 22)
	host.add_child(r)
	var t := r.create_tween()
	t.tween_method(func(k: float):
		m.set_shader_parameter("prog", k)
		m.set_shader_parameter("t", k * dur), 0.0, 1.0, dur)
	t.tween_callback(r.queue_free)

static func make(host: Node, what: String, p: Vector2, c: Color, k := 1.0, d := 1.0, dur := 0.6) -> Vfx:
	if _add == null:
		_add = CanvasItemMaterial.new()
		_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var v := Vfx.new()
	v.kind = what
	v.position = p
	v.col = c
	v.size = k
	v.dir = d
	v.life = dur
	if not what in ["crystals", "charms"]: v.material = _add
	if v.material: v.modulate = Color(gain, gain, gain)
	else: v.modulate.a = lerpf(gain, 1.0, 0.45)
	v._setup()
	host.add_child(v)
	return v

func _setup() -> void:
	match kind:
		"crystals":
			for i in 9:
				var x := (i - 4) / 4.0
				_d.append([x * 78 + randf_range(-7, 7), x * 0.55 + randf_range(-0.1, 0.1), (1.0 - absf(x) * 0.5) * randf_range(110, 165), randf_range(11, 19), randf() * 0.1])
			_d.sort_custom(func(a, b): return absf(a[0]) > absf(b[0]))
		"charms":
			for i in int(56 * gain): _d.append([randf() * TAU, randf_range(0.35, 1.0), randf(), randf_range(7.0, 11.0), randf() * TAU])
		"fissure":
			for i in 8:
				var a := TAU * i / 8 + randf_range(-0.25, 0.25)
				var q := Vector2.ZERO
				var pts := [q]
				for j in 5:
					q += Vector2.from_angle(a + randf_range(-0.6, 0.6)) * randf_range(24, 46)
					pts.append(q)
				_d.append(pts)

func _process(dt: float) -> void:
	age += dt
	if age >= life: queue_free()
	else: queue_redraw()

func _poly(p: PackedVector2Array, c: Color) -> void:
	# Thin shapes can collapse to nothing for a frame; those cannot be triangulated.
	var area := 0.0
	for i in p.size(): area += p[i].cross(p[(i + 1) % p.size()])
	if absf(area) > 6.0 and not Geometry2D.triangulate_polygon(p).is_empty(): draw_colored_polygon(p, c)

func _draw() -> void:
	var k := age / life
	match kind:
		"crescent": _crescent(k)
		"cut": _cut(k)
		"crystals": _crystals(k)
		"bolt": _bolt(k)
		"fissure": _fissure(k)
		"orbit": _orbit(k)
		"charms": _charms(k)
		"dome": _dome(k)
		"sun": _sun(k)
		"wave": _wave(k)

## A sword arc: sweeps open fast, then thins away from its tail. Built from strips so its edge can glow softly.
func _crescent(k: float) -> void:
	var head := 1.0 - pow(1.0 - clampf(k / 0.4, 0, 1), 3)
	var tail := smoothstep(0.25, 1.0, k)
	var n := 34
	var r := 150.0 * size
	var fade := 1.0 - smoothstep(0.6, 1.0, k)
	for layer in 3:
		var th: float = [74.0, 40.0, 13.0][layer] * size
		var c: Color = [Color(col, 0.45), Color(col.lightened(0.35), 0.9), Color.WHITE][layer]
		for i in n:
			var f0 := lerpf(tail, head, float(i) / n)
			var f1 := lerpf(tail, head, float(i + 1) / n)
			var w0 := sin(PI * i / n) * th
			var w1 := sin(PI * (i + 1) / n) * th
			var u0 := _arc(f0)
			var u1 := _arc(f1)
			var out: float = [10.0, 3.0, 0.0][layer]
			var c0 := Color(c, c.a * fade * sqrt(float(i) / n))
			var c1 := Color(c, c.a * fade * sqrt(float(i + 1) / n))
			var z := Color(c, 0)
			# bright at the outer edge, melting inwards
			draw_primitive([u0 * r, u1 * r, u1 * (r - w1)], [c0, c1, z], [])
			draw_primitive([u0 * r, u1 * (r - w1), u0 * (r - w0)], [c0, z, z], [])
			draw_primitive([u0 * r, u1 * r, u1 * (r + out * w1 / th)], [c0, c1, z], [])

func _arc(f: float) -> Vector2:
	var a := lerpf(-1.85, 1.4, f)
	return Vector2(cos(a) * dir * 1.15, sin(a))

func _line(a: Vector2, b: Vector2, w: float, al: float) -> void:
	draw_line(a, b, Color(col, 0.22 * al), w * 5.0)
	draw_line(a, b, Color(col, 0.6 * al), w * 2.4)
	draw_line(a, b, Color(1, 1, 1, al), w)

func _cut(k: float) -> void:
	var g := 1.0 - pow(1.0 - clampf(k / 0.2, 0, 1), 3)
	var w := (1.0 - smoothstep(0.2, 1.0, k)) * 11.0 * size
	var l := 210.0 * size
	var o := Vector2(0, w)
	var a := Vector2(-l, 0)
	var b := Vector2(lerpf(-l, l, g), 0)
	var m := a.lerp(b, 0.5)
	for q in [[3.4, 0.25], [1.8, 0.6]]:
		_poly([a, m + o * q[0], b, m - o * q[0]], Color(col, q[1]))
	_poly([a, m + o, b, m - o], Color.WHITE)

func _crystals(k: float) -> void:
	var out := smoothstep(0.6, 1.0, k)
	var hot := clampf(1.0 - age / 0.14, 0, 1)
	for s in _d:
		var g := clampf((age - s[4]) / 0.1, 0, 1)
		g = 1.0 - pow(1.0 - g, 3)
		if g <= 0: continue
		var h: float = s[2] * size * g
		var w: float = s[3] * size
		var up := Vector2.UP.rotated(s[1])
		var side := up.orthogonal()
		var b := Vector2(s[0] * size, 0)
		var tip := b + up * h
		var knee := b + up * h * 0.35
		var al := (1.0 - out) * 0.88
		var base := col.lerp(Color.WHITE, hot)
		_poly([b - side * w * 1.1, knee - side * w * 1.7, tip + up * 16, knee + side * w * 1.7, b + side * w * 1.1], Color(col, 0.22 * al))
		_poly([b - side * w * 0.6, knee - side * w, tip, b], Color(base.lerp(Color.WHITE, 0.6), al))
		_poly([b, tip, knee + side * w, b + side * w * 0.6], Color(base, al))
		draw_line(knee - side * w, tip, Color(1, 1, 1, al), 2.5)

## Lightning from the sky, a new shape about 22 times a second.
func _bolt(k: float) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(age * 22) * 7919 + get_instance_id() % 1000
	var al := 1.0 - smoothstep(0.55, 1.0, k)
	for j in 2:
		var p := Vector2(r.randf_range(-90, 90), -430) * size
		var from := p
		for i in range(1, 9):
			var q := from.lerp(Vector2.ZERO, i / 8.0) + (Vector2(r.randf_range(-34, 34), 0) * size if i < 8 else Vector2.ZERO)
			_line(p, q, (6.5 if j == 0 else 3.0) * size, al)
			if i in [3, 5]: _line(q, q + Vector2(r.randf_range(-80, 80), r.randf_range(30, 80)) * size, 2.4 * size, al)
			p = q

func _fissure(k: float) -> void:
	var g := clampf(age / 0.14, 0, 1)
	var al := 1.0 - smoothstep(0.45, 1.0, k)
	for pts in _d:
		for i in int(ceil(g * (pts.size() - 1))):
			var a: Vector2 = pts[i] * size * Vector2(1, 0.36)
			var b: Vector2 = pts[i + 1] * size * Vector2(1, 0.36)
			_line(a, b, (3.6 - i * 0.65) * size, al)

## Rings of light circling a body. Only the near half is drawn by the front copy, so they pass behind.
func _orbit(k: float) -> void:
	var al := sin(PI * clampf(k * 1.05, 0, 1))
	for j in 3:
		var rr := (74.0 + j * 9) * size * (1.35 - 0.35 * smoothstep(0, 0.4, k))
		var y := (-30.0 - j * 62 - 40 * k) * size
		var a0 := age * (9.0 + j * 1.5) + j * 2.1
		var p := Vector2.ZERO
		for i in 27:
			var a := a0 - i * 0.11
			var q := Vector2(cos(a) * rr, y + sin(a) * rr * 0.28)
			if i > 0: _line(p, q, 5.0 * size * (1.0 - i / 27.0), al * (1.0 - i / 27.0))
			p = q

## Black paper slips with glowing edges: they spiral in, tighten, then burst outward.
func _charms(k: float) -> void:
	var pull := 1.0 - 0.5 * smoothstep(0.1, 0.62, k) + 1.7 * smoothstep(0.62, 1.0, k)
	var al := smoothstep(0.0, 0.08, k) * (1.0 - smoothstep(0.75, 1.0, k))
	for s in _d:
		var a: float = s[0] + age * s[3] * dir
		var r: float = s[1] * 170 * size * pull
		var p := Vector2(cos(a) * r, -s[2] * 210 * size + sin(a) * r * 0.32)
		var v := Vector2(-sin(a), cos(a) * 0.32).normalized() * 15 * size
		var o := v.orthogonal() * 0.42 * (0.35 + absf(cos(age * 13 + s[4]))) # tumbling
		var near := 0.6 + 0.4 * sin(a)
		draw_line(p - v * 3.2, p, Color(col, 0.3 * al * near), 4 * size)
		_poly([p - v * 1.25 - o * 1.5, p + v * 1.25 - o * 1.5, p + v * 1.25 + o * 1.5, p - v * 1.25 + o * 1.5], Color(col.lightened(0.2), 0.75 * al * near))
		_poly([p - v - o, p + v - o, p + v + o, p - v + o], Color(0.07, 0.03, 0.12, al))
		draw_line(p - v * 0.55, p + v * 0.55, Color(col.lightened(0.5), al), 1.6 * size)

## A see-through bell closes over an ally, rings once and melts into rising light.
func _dome(k: float) -> void:
	var g := 1.0 - pow(1.0 - clampf(k / 0.25, 0, 1), 3)
	var al := (1.0 - smoothstep(0.55, 1.0, k)) * g
	var ringing := sin(age * 34) * 5 * exp(-age * 4) * size
	var pts: Array = []
	for i in 21: # one side of a bell, crown to lip
		var f := i / 20.0
		var w := 30 + 34 * sin(f * PI * 0.5) + 30 * pow(f, 5)
		pts.append(Vector2(w * size * 1.15, (-236 + 240 * f) * size - (1.0 - g) * 120 * size))
	for i in 20:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		for sd in [-1.0, 1.0]:
			var x := Vector2(sd, 1)
			var sh := Vector2(ringing * i / 20.0, 0)
			draw_primitive([a * x + sh, b * x + sh, b * x * Vector2(0.45, 1) + sh], [Color(col, 0.55 * al), Color(col, 0.55 * al), Color(col, 0)], [])
			draw_primitive([a * x + sh, b * x * Vector2(0.45, 1) + sh, a * x * Vector2(0.45, 1) + sh], [Color(col, 0.55 * al), Color(col, 0), Color(col, 0)], [])
			_line(a * x + sh, b * x + sh, 2.6 * size, al)
	for f in [5, 14, 20]: # bands
		var c: Vector2 = pts[f]
		var last := Vector2.ZERO
		for i in 25:
			var t := PI * i / 24.0
			var q := Vector2(cos(t) * c.x + ringing * f / 20.0, c.y + sin(t) * c.x * 0.22)
			if i > 0: _line(last, q, 2.2 * size, al)
			last = q
	for i in 3: # the sound itself
		var h := clampf((k - 0.2 - i * 0.12) / 0.5, 0, 1)
		if h > 0 and h < 1:
			draw_set_transform(Vector2(0, -6), 0, Vector2(1, 0.32))
			draw_arc(Vector2.ZERO, (90 + 130 * h) * size, 0, TAU, 48, Color(col.lightened(0.3), 1 - h), 7 * (1 - h) + 1)
			draw_set_transform(Vector2.ZERO)

## A small sun with a living rim.
func _sun(k: float) -> void:
	var g := smoothstep(0.0, 0.3, k)
	var r := 58.0 * size * g
	for i in 4: draw_circle(Vector2.ZERO, r * (2.4 - i * 0.36), Color(col, 0.10 + i * 0.05))
	for i in 18:
		var a := TAU * i / 18 + age * 2.2
		var l := r * (1.45 + 0.4 * sin(age * 21 + i * 2.4))
		var o := Vector2.from_angle(a)
		_poly([o.rotated(-0.16) * r * 0.9, o * l, o.rotated(0.16) * r * 0.9], Color(col.lightened(0.2), 0.8))
	draw_circle(Vector2.ZERO, r, Color(1.0, 0.86, 0.5))
	draw_circle(Vector2.ZERO, r * 0.82, Color.WHITE)

## A crescent of energy flying point first, with streaks peeling off behind it.
func _wave(k: float) -> void:
	var g := 1.0 - pow(1.0 - clampf(k / 0.25, 0, 1), 3)
	var al := 1.0 - smoothstep(0.7, 1.0, k)
	var hgt := 135.0 * size * g
	for layer in 3:
		var c: Color = [Color(col, 0.4 * al), Color(col.lightened(0.35), 0.9 * al), Color(1, 1, 1, al)][layer]
		var th: float = [92.0, 52.0, 20.0][layer] * size
		for i in 24:
			var a := -1.0 + i / 12.0
			var b := -1.0 + (i + 1) / 12.0
			var pa := Vector2((1.0 - a * a) * 62 * size * dir, a * hgt)
			var pb := Vector2((1.0 - b * b) * 62 * size * dir, b * hgt)
			var wa := Vector2((1.0 - a * a) * th * dir, 0)
			var wb := Vector2((1.0 - b * b) * th * dir, 0)
			draw_primitive([pa, pb, pb - wb], [c, c, Color(c, 0)], [])
			draw_primitive([pa, pb - wb, pa - wa], [c, Color(c, 0), Color(c, 0)], [])
	for i in 7:
		var y := (i - 3) / 3.4 * hgt
		var l := (110 + 60 * sin(age * 30 + i * 2.0)) * size
		draw_polyline_colors([Vector2(0, y), Vector2(-l * dir, y * 1.08)], [Color(col.lightened(0.2), 0.45 * al), Color(col, 0)], 4 * size)
