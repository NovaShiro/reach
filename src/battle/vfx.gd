class_name Vfx
extends Node2D
## Glowing skill effects, redrawn every frame so they stay smooth at any speed. Each frees itself.
## They sit around the fighters and are see-through: the fight is always visible.
## kind: crescent (sword arc), cut (a glowing line left by a blade), crystals, bolt (lightning), fissure (glowing cracks), orbit (spinning rings),
## charms (a storm of paper slips), dome (a bell of light), sun, wave (a flying sword arc),
## and the gods' own: beam, moon, dragon, birds, drums, lotus, swords, foxfire, hush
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
		"birds":
			for i in 7: _d.append([randf_range(-230, 60), randf_range(-120, 60), randf_range(0.7, 1.25), randf() * TAU])
		"swords":
			for i in 7: _d.append([(i - 3) * 27 + randf_range(-6, 6), (i % 3) * 13 - 8, absf(i - 3) * 0.045 + randf() * 0.02, (i - 3) * 0.07])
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
		"beam": _beam(k)
		"moon": _moon(k)
		"dragon": _dragon(k)
		"birds": _birds(k)
		"drums": _drums(k)
		"lotus": _lotus(k)
		"swords": _swords(k)
		"foxfire": _foxfire(k)
		"hush": _hush(k)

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

## A lance of sunlight, thick at the start and narrowing as it fades.
func _beam(k: float) -> void:
	var g := 1.0 - pow(1.0 - clampf(k / 0.18, 0, 1), 3)
	var al := 1.0 - smoothstep(0.55, 1.0, k)
	var l := 980.0 * size * g * dir
	for q in [[96.0, 0.2], [56.0, 0.42], [28.0, 0.85]]:
		var w: float = q[0] * size * (0.35 + 0.65 * al) * (1.0 + 0.08 * sin(age * 60))
		var c := Color(col.lightened(0.2), q[1] * al)
		draw_primitive([Vector2(0, -w * 0.5), Vector2(l, -w), Vector2(l, w), Vector2(0, w * 0.5)], [c, Color(c, 0), Color(c, 0), c], [])
	draw_polyline_colors([Vector2.ZERO, Vector2(l * 0.8, 0), Vector2(l, 0)], [Color(1, 1, 1, al), Color(1, 1, 1, al * 0.8), Color(1, 1, 1, 0)], 13 * size * al + 1)
	for i in 9: # flares peeling off the beam
		var x := fposmod(i * 0.37 + age * 2.3, 1.0) * l
		var h := 46 * size * sin(i * 4.1 + age * 16)
		_poly([Vector2(x - 26, 0), Vector2(x + 40 * dir, h), Vector2(x + 14, 0)], Color(col, 0.5 * al))

## A pale moon with its seas, and a ring of light around it.
func _moon(k: float) -> void:
	var g := smoothstep(0.0, 0.25, k)
	var al := g * (1.0 - smoothstep(0.7, 1.0, k))
	var r := 74.0 * size * (0.7 + 0.3 * g)
	for i in 4: draw_circle(Vector2.ZERO, r * (1.9 - i * 0.24), Color(col, 0.09 * al))
	draw_circle(Vector2.ZERO, r, Color(col.lightened(0.45), 0.75 * al))
	for c in [[-0.3, -0.25, 0.26], [0.28, 0.1, 0.2], [-0.1, 0.42, 0.17], [0.34, -0.42, 0.12]]: draw_circle(Vector2(c[0], c[1]) * r, r * c[2], Color(col, 0.35 * al))
	draw_arc(Vector2.ZERO, r * 1.28, age * 3, age * 3 + TAU * 0.8, 60, Color(1, 1, 1, 0.8 * al), 2.5)

## A dragon of light and water, coiling forward through the enemy line.
func _dragon(k: float) -> void:
	var al := smoothstep(0.0, 0.08, k) * (1.0 - smoothstep(0.78, 1.0, k))
	var at := func(f: float) -> Vector2: return Vector2(lerpf(-330, 470, f) * dir, -70 - 95 * sin(f * 7.0) - 60 * f) * size
	var head := k * 1.25
	var n := 44
	for i in range(n, 0, -1):
		var f := head - i * 0.017
		if f < -0.1: continue
		var p: Vector2 = at.call(f)
		var q: Vector2 = at.call(f + 0.017)
		var v := (q - p).normalized()
		var o := v.orthogonal()
		if o.y > 0: o = -o
		var w := 31.0 * size * minf(1.0, (n - i) / 16.0) * (1.0 - 0.15 * float(i < 5)) * clampf((f + 0.1) / 0.16, 0.0, 1.0)
		draw_circle(p, w * 1.5, Color(col, 0.09 * al))
		_poly([p - o * w, q - o * w, q + o * w, p + o * w], Color(col, 0.75 * al))
		_poly([p - o * w, q - o * w, q - o * w * 0.35, p - o * w * 0.35], Color(col.lightened(0.65), 0.7 * al)) # belly
		draw_arc(p, w * 0.8, v.angle() - 1.2, v.angle() + 1.2, 8, Color(1, 1, 1, 0.4 * al), 2)
		if i % 2 == 0: _poly([p + o * w, p + o * w * 1.75 - v * 14 * size, q + o * w], Color(1, 1, 1, 0.75 * al)) # fins
	var h: Vector2 = at.call(head)
	var d: Vector2 = (at.call(head + 0.01) - h).normalized()
	var u := d.orthogonal()
	if u.y > 0: u = -u
	var z := 34.0 * size
	var t := func(x: float, y: float) -> Vector2: return h + d * x * z + u * y * z
	var jaw := 0.3 + 0.25 * sin(age * 20)
	_poly([t.call(-0.6, 0.9), t.call(0.7, 1.05), t.call(1.3, 0.55), t.call(2.5, 0.45), t.call(2.6, 0.05), t.call(0.8, -0.1), t.call(-0.6, -0.3)], Color(col.lightened(0.35), 0.95 * al))
	_poly([t.call(-0.4, -0.3), t.call(0.8, -0.2), t.call(2.2, -0.35 - jaw), t.call(2.0, -0.65 - jaw), t.call(0.2, -0.95)], Color(col, 0.95 * al))
	for s in [0.0, 0.45]: draw_polyline([t.call(0.2 - s, 0.95), t.call(-0.9 - s, 1.75), t.call(-1.9 - s, 1.8), t.call(-2.4 - s, 2.4)], Color(1, 1, 1, al), 5 * size) # horns
	for s in 5: _poly([t.call(-0.5, 0.7 - s * 0.35), t.call(-2.1 - 0.3 * sin(age * 12 + s), 1.1 - s * 0.55), t.call(-0.5, 0.4 - s * 0.35)], Color(col.lightened(0.6), 0.8 * al)) # mane
	draw_polyline([t.call(2.4, 0.3), t.call(3.1, 0.9 + 0.3 * sin(age * 14)), t.call(2.2, 1.7), t.call(1.0, 1.9)], Color(1, 1, 1, 0.8 * al), 2.5 * size) # whisker
	draw_circle(t.call(1.05, 0.6), 4.5 * size, Color(1, 1, 0.75, al))

## Fire birds crossing the field together.
func _birds(k: float) -> void:
	var al := smoothstep(0.0, 0.12, k) * (1.0 - smoothstep(0.72, 1.0, k))
	for b in _d:
		var p := Vector2((b[0] + 620 * k * k + 160 * k) * dir, b[1] - 40 * k + 10 * sin(age * 9 + b[3])) * size
		var z: float = 30.0 * size * b[2]
		var f := sin(age * 19 + b[3])
		var x := Vector2(dir, 1)
		for sd in [1.0, 0.72]: # far wing first
			var c := Color(col.lightened(0.15 if sd < 1 else 0.35), 0.8 * al)
			var tip := Vector2(-0.9, -1.9 * f * sd - 0.3)
			_poly([p + Vector2(0.55, 0) * z * x, p + (tip + Vector2(0.75, 0.15)) * z * x, p + (tip + Vector2(-0.35, -0.1)) * z * x, p + Vector2(-0.55, 0.1) * z * x], c)
			for j in 3: _poly([p + tip.lerp(Vector2.ZERO, j * 0.27) * z * x, p + (tip.lerp(Vector2.ZERO, j * 0.27) + Vector2(-0.95, 0.12)) * z * x, p + tip.lerp(Vector2.ZERO, 0.24 + j * 0.27) * z * x], Color(col, 0.75 * al))
		_poly([p + Vector2(1.5, -0.1) * z * x, p + Vector2(0.6, -0.34) * z * x, p + Vector2(-0.8, 0) * z * x, p + Vector2(0.6, 0.28) * z * x], Color(1, 0.95, 0.7, al))
		for j in 3: _poly([p + Vector2(-0.6, -0.12) * z * x, p + Vector2(-2.9 - 0.3 * j, (j - 1) * 0.55 + 0.25 * sin(age * 12 + j + b[3])) * z * x, p + Vector2(-0.6, 0.14) * z * x], Color(col, 0.6 * al))

## A wheel of drums spinning overhead. Each lights up in turn as it is struck.
func _drums(k: float) -> void:
	var al := smoothstep(0.0, 0.15, k) * (1.0 - smoothstep(0.7, 1.0, k))
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.42))
	for w in [[14.0, 0.2], [4.0, 0.9]]: draw_arc(Vector2.ZERO, 150 * size, 0, TAU, 64, Color(col, w[1] * al), w[0])
	draw_set_transform(Vector2.ZERO)
	for i in 8:
		var a := TAU * i / 8 + age * 2.6
		var p := Vector2(cos(a) * 150, sin(a) * 63) * size
		var hot := pow(maxf(0, sin(age * 22 - i * 1.7)), 3)
		var r := (24 + 7 * hot) * size
		draw_circle(p, r * 1.5, Color(col, (0.12 + 0.4 * hot) * al))
		draw_circle(p, r, Color(col.lerp(Color.WHITE, hot), 0.8 * al))
		draw_circle(p, r * 0.78, Color(1, 0.96, 0.85, 0.55 * al))
		for j in 3: draw_arc(p + Vector2.from_angle(TAU * j / 3 + age * 5) * r * 0.3, r * 0.22, 0, TAU, 12, Color(col.darkened(0.3), al), 4 * size)

## A lotus opening flat on the ground: outer petals first, each with a bright rim.
func _lotus(k: float) -> void:
	var al := 1.0 - smoothstep(0.65, 1.0, k)
	for ring in 3:
		var g := 1.0 - pow(1.0 - clampf((k - ring * 0.06) / 0.35, 0, 1), 3)
		if g <= 0: continue
		var n: int = [12, 10, 7][ring]
		var l: float = [118.0, 88.0, 56.0][ring] * size * g
		var lift: float = [8.0, 34.0, 58.0][ring] * size * g
		for i in n:
			var a := TAU * (i + ring * 0.5) / n + age * 0.35 - PI / 2
			var v := Vector2(cos(a), sin(a) * 0.4)
			var o := Vector2(-sin(a), cos(a) * 0.4) * l * 0.24
			var up := Vector2(0, -lift)
			var b := v * l * 0.18
			var m := v * l * 0.62 + up * 0.45
			var tip := v * l + up
			var c := col.lightened(0.12 + ring * 0.18)
			_poly([b - o * 0.4, m - o, tip, m + o, b + o * 0.4], Color(c, 0.42 * al))
			draw_polyline([b - o * 0.4, m - o, tip, m + o, b + o * 0.4], Color(c.lightened(0.6), 0.85 * al), 2.2 * size)
			draw_line(b, tip, Color(1, 1, 1, 0.25 * al), 1.5 * size)

## Swords drop out of the air one after another and stay standing until they fade.
func _swords(k: float) -> void:
	var al := 1.0 - smoothstep(0.7, 1.0, k)
	for s in _d:
		var g := clampf((age - s[2]) / 0.11, 0, 1)
		if g <= 0: continue
		var tilt := Vector2.UP.rotated(s[3])
		var foot := Vector2(s[0], s[1]) * size + tilt * 520 * size * (1.0 - g * g)
		var o := tilt.orthogonal()
		var z := size
		if g < 1: draw_polyline_colors([foot, foot + tilt * 420 * z], [Color(col, 0.7 * al), Color(col, 0)], 16 * z)
		var hot := clampf(1.0 - (age - s[2] - 0.11) / 0.12, 0, 1) if g >= 1 else 0.0
		_poly([foot, foot + tilt * 16 * z + o * 9 * z, foot + tilt * 118 * z + o * 10 * z, foot + tilt * 118 * z - o * 10 * z, foot + tilt * 16 * z - o * 9 * z], Color(col, 0.35 * al))
		_poly([foot, foot + tilt * 14 * z + o * 5.5 * z, foot + tilt * 116 * z + o * 6 * z, foot + tilt * 116 * z - o * 6 * z, foot + tilt * 14 * z - o * 5.5 * z], Color(Color(0.86, 0.9, 1).lerp(Color.WHITE, hot), al))
		draw_line(foot + tilt * 10 * z, foot + tilt * 112 * z, Color(col, 0.9 * al), 2.4 * z)
		draw_line(foot + tilt * 118 * z - o * 17 * z, foot + tilt * 118 * z + o * 17 * z, Color(0.95, 0.75, 0.35, al), 6 * z)
		draw_line(foot + tilt * 120 * z, foot + tilt * 152 * z, Color(col.darkened(0.2), al), 6 * z)
		if hot > 0: draw_circle(foot, 26 * hot * z, Color(1, 1, 1, 0.5 * hot))

## Nine small fox flames circling a body.
func _foxfire(k: float) -> void:
	var al := smoothstep(0.0, 0.12, k) * (1.0 - smoothstep(0.75, 1.0, k))
	for i in 9:
		var a := TAU * i / 9 + age * 3.4 * dir
		var r := (104 - 34 * smoothstep(0.35, 0.8, k)) * size
		var p := Vector2(cos(a) * r, -104 * size + sin(a) * r * 0.36 + 14 * sin(age * 5 + i * 1.9))
		var z := (15 + 4 * sin(age * 17 + i * 2.3)) * size * (0.8 + 0.25 * sin(a))
		draw_circle(p, z * 2.1, Color(col, 0.13 * al))
		for q in [[1.0, col, 0.75], [0.55, Color(1, 0.9, 1), 0.95]]:
			var w: float = z * q[0]
			var sway := sin(age * 13 + i) * 0.5
			_poly([p + Vector2(-w * 0.75, 0), p + Vector2(-w * 0.55 + sway * w * 0.3, -w * 1.1), p + Vector2(sway * w, -w * 2.7), p + Vector2(w * 0.6 + sway * w * 0.3, -w), p + Vector2(w * 0.75, 0), p + Vector2(0, w * 0.75)], Color(q[1], q[2] * al))

## Silence made visible: slow ripples and the pieces of a broken halo turning without a sound.
func _hush(k: float) -> void:
	for i in 4:
		var h := clampf((k - i * 0.13) / 0.6, 0, 1)
		if h <= 0 or h >= 1: continue
		draw_set_transform(Vector2(0, -90 * size), 0, Vector2(1, 0.8))
		draw_arc(Vector2.ZERO, (20 + 150 * h) * size, 0, TAU, 56, Color(col, 0.25 * (1 - h)), 22 * size * (1 - h) + 2)
		draw_arc(Vector2.ZERO, (20 + 150 * h) * size, 0, TAU, 56, Color(1, 1, 1, 0.8 * (1 - h)), 2.5)
	draw_set_transform(Vector2.ZERO)
	var al := smoothstep(0.0, 0.2, k) * (1.0 - smoothstep(0.6, 1.0, k))
	for i in 7:
		var a := TAU * i / 7 - age * 1.1
		var c := Vector2(0, -90 * size)
		var r0 := (88 + 40 * smoothstep(0.5, 1.0, k)) * size
		var pts := PackedVector2Array()
		for j in 5: pts.append(c + Vector2.from_angle(a + j * 0.14) * (r0 + 22 * size))
		for j in 5: pts.append(c + Vector2.from_angle(a + (4 - j) * 0.14) * r0)
		_poly(pts, Color(col, 0.55 * al))
		pts.append(pts[0])
		draw_polyline(pts, Color(col.lightened(0.6), 0.9 * al), 2)
