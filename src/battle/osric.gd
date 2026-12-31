class_name Osric
extends Node2D
## King Osric of Aurelion, Perfect Order. He does not run and he does not shout; he expects to be obeyed. With every step he takes, straight lines go out over
## the floor under them. The back of his hand puts their weapons aside. Then his sword is as long as his word, and where it comes down the whole square of floor goes down with it.
## He has turned his back before the dust has settled.
## (This node is the light on his sword: one straight line, and the plane it leaves behind when it moves.)

const LAST := 0.16
var long := 0.0 # how far the light reaches beyond the hand, in px
var power := 0.0
var shine := 0.0 # the line itself; without it only the plane
var _v: UnitView
var _b: Control
var _c: Color
var _was: Array = [] # [time, hand, angle, length]
var _t := 0.0
var _set := false # it lies where it fell
var _lie: Array = []

static func order(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var gold := Color("ffcf78")
	Legends.veil(b, Color("060409"), 0.50, 0.6)
	v._stop()
	v.aura.visible = false
	v.pulled = true
	v.z_index = 1
	v.sprite.trail_color = Color(1.0, 0.86, 0.56)
	b._moved = true
	b._walks = true
	b.plain = true
	var show := func(q: float): if not b.skipping and v.sprite.anim != "defeat": v.sprite.hold(int(q), "big")
	var move := func(from: float, to: float, dur: float, how := Tween.TRANS_LINEAR, end := Tween.EASE_IN_OUT): v.sprite.create_tween().tween_method(show, from, to + 0.9, dur).set_trans(how).set_ease(end)
	var tip := func() -> Vector2: return v.position + v.sprite.point(2)
	var line := Bosses._lined(foes, d)
	b.cam(v.home + Vector2(110 * d, -190), 1.22)
	# he takes the sword off his shoulder
	move.call(0.0, 8.0, 0.34, Tween.TRANS_SINE)
	Sound.sfx("swing", 0.0, -8.0)
	await b.wait(0.36)
	if b.skipping: return
	# the square they stand in, though they do not know it yet
	var size := Vector2(w + 430.0, 262.0)
	var m := Vfx.shade("decree", {"col": gold, "seed": randf(), "glow": 0.75})
	var hold := Node2D.new()
	hold.position = Vector2(f.x + 14.0 * d, f.y + 26.0)
	hold.scale.x = d
	var q := Vfx.quad(m, size)
	q.position = -size * 0.5
	hold.add_child(q)
	b.back.add_child(hold)
	hold.create_tween().tween_method(func(u: float): m.set_shader_parameter("t", u), 0.0, 9.0, 9.0)
	# he walks
	v.sprite.hold(36, "big")
	var reach := absf(v.sprite.point(2).x)
	show.call(9.0)
	var stand := Vector2(Bodies._front(foes, d) - (reach * 0.55 + 40.0) * d, f.y + 14.0)
	var one: float = v.sprite.scale.y * float(v.sprite.sheet.ppm)
	var steps := clampi(int(round(absf(stand.x - v.home.x) / (0.80 * one))), 3, 5)
	var beat := 0.37
	var walk := steps * beat
	v.sprite.create_tween().tween_method(func(u: float): show.call(9.0 + fmod(u, 16.0)), 0.0, steps * 8.0 - 0.1, walk)
	Bodies._pass(v, stand, walk, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	b.cam(f.lerp(stand, 0.45) + Vector2(0, -165), 1.10)
	for i in steps: b._later(beat * (i + 0.5), func():
		if b.skipping: return
		var k := (i + 1.0) / steps
		Sound.sfx("heavy", 0.0, -7.0 + 7.0 * k)
		Sound.sfx("bell", 0.0, -16.0 + 5.0 * k)
		b.shake(4 + 9 * k)
		b.fx.burst("smoke", v.position + Vector2(26 * d, 4), Color(0.50, 0.46, 0.44, 0.5), 4, 190, 0.35, 0.6, -14, true, 26, false)
		_ruled(b, v.position + Vector2(20 * d, 4), 260.0 + 60.0 * i, d, gold)
		hold.create_tween().tween_method(func(u: float): m.set_shader_parameter("head", u), 1.3 * (k - 1.0 / steps), 1.3 * k, 0.26).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		for x: UnitView in foes: if not x.dead: # and it weighs on them
			if i == 0: x.guard("brace")
			else:
				x.block(d, 0.15 + 0.35 * k, false)
				b.fx.burst("smoke", x.position + Vector2(0, 4), Color(0.50, 0.46, 0.44, 0.4), 2, 120, 0.3, 0.45, -8, true, 20, false))
	await b.wait(walk)
	if b.skipping: return
	# the back of his hand
	move.call(25.0, 32.0, 0.24, Tween.TRANS_SINE, Tween.EASE_OUT)
	await b.wait(0.27)
	if b.skipping: return
	var word := Osric.new()
	word._v = v
	word._b = b
	word._c = gold
	word.process_priority = 5
	word.material = CanvasItemMaterial.new()
	(word.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	b.fx.add_child(word)
	word.create_tween().set_loops().tween_callback(word.queue_redraw).set_delay(0.001) # drawn after everyone has moved, not before
	Sound.sfx("swing", 0.0, 7.0)
	_sweep(b, v, w, d, gold)
	move.call(32.0, 39.0, 0.20)
	await b.wait(0.085)
	if b.skipping: return
	Sound.sfx("block", 0.0, 7.0)
	Sound.sfx("blades", 0.0, 4.0)
	b.shake(24)
	for i in line.size(): b._later(i * 0.024, func(): # one after another, as they stand
		var x: UnitView = line[i]
		if b.skipping or x.dead: return
		b._clash(x.shield(), d, 1.0)
		x.flash()
		x.guarding = false
		x._poses("brace", [[4, 0.05], [1, 0.10], [0, 1.6]])
		Bodies._pass(x, x.position + Vector2(38 * d, 0), 0.20, Tween.TRANS_QUAD, Tween.EASE_OUT)
		b._scrape(x.position, d, 0.7))
	b.tick(0)
	await b.wait(0.26)
	if b.skipping: return
	word._was.clear()
	# both hands; and the sword is as long as his word
	Legends.veil(b, Color("030206"), 0.30, 0.45)
	move.call(41.0, 57.0, 0.54, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	b.cam(f.lerp(v.position, 0.42) + Vector2(0, -262), 0.98)
	word.create_tween().tween_property(word, "power", 1.0, 0.30).set_delay(0.20)
	word.create_tween().tween_property(word, "shine", 1.0, 0.46).set_delay(0.22)
	word.create_tween().tween_property(word, "long", maxf(absf(f.x + (w * 0.5 + 170.0) * d - stand.x), 520.0), 0.34).set_delay(0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	Sound.sfx("ult", 0.0, -3.0)
	Sound.sfx("light", 0.0, -3.0)
	hold.create_tween().tween_method(func(u: float): m.set_shader_parameter("glow", u), 1.7, 0.45, 0.66).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN) # the floor goes dark as the sword takes its light
	for i in 20: b._later(0.02 + i * 0.020, func():
		if b.skipping: return
		var k := 0.26 + 0.74 * (0.5 + i % 10) / 10.0 # from the far end of every line and the near one in turn
		var p := hold.position + Vector2((k - 0.5) * d * size.x * (0.76 if i % 2 == 0 else 0.96), size.y * (randf_range(-0.40, -0.1) if i % 2 == 0 else randf_range(0.1, 0.42)))
		_drawn_up(b, v, p, gold))
	for x: UnitView in line: b._later(0.30, func(): if not b.skipping and not x.dead: x.guard("guard"))
	await b.wait(0.76)
	if b.skipping: return
	# from the shoulder to the hip
	Sound.sfx("swing", 0.0, 10.0)
	move.call(58.0, 65.0, 0.20)
	b.cam(f + Vector2(-20 * d, -160), 1.09)
	await b.wait(0.118)
	if b.skipping: return
	word._lay(Vector2(f.x + (w * 0.5 + 150.0) * d, f.y + 22.0))
	Sound.sfx("heavy", 0.0, 10.0)
	Sound.sfx("rock", 0.0, 6.0)
	Sound.sfx("bell", 0.0, 3.0)
	b.shake(56)
	Legends.blink(b, Color("ffe9b8"), 0.22, 0.14)
	# the square goes down as one stone
	m.set_shader_parameter("head", 1.3)
	hold.create_tween().tween_method(func(u: float): m.set_shader_parameter("sunk", u), 0.0, 1.0, 0.07)
	hold.create_tween().tween_method(func(u: float): m.set_shader_parameter("glow", u), 2.4, 0.25, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hold.create_tween().tween_method(func(u: float): m.set_shader_parameter("fade", u), 1.0, 0.0, 0.6).set_delay(2.0)
	hold.create_tween().tween_callback(hold.queue_free).set_delay(2.7)
	_walls(b, hold.position, size, d, gold)
	for i in 12: # along its edges, and only there, the floor gives
		var u := i / 11.0
		var far := i % 2 == 0
		var p := hold.position + Vector2((u - 0.5) * size.x * (0.76 if far else 0.98), size.y * (-0.48 if far else 0.48))
		Grand.rocks(b, p, 50, 2, 190)
		b.fx.burst("smoke", p, Color(0.52, 0.47, 0.44, 0.6), 3, 260, 0.5, 0.8, -20, true, 24, false)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "guard" # it drives them down where they stand
		b.fx.burst("spark", x.position + Vector2(0, -20), Color("ffe6ac"), 9, 620, 0.5, 0.4, 900, true, 24)
	_leaves(b, v, show, move, word, one)

## Straight lines that go out from under his foot.
static func _ruled(b: Control, p: Vector2, far: float, d: float, c: Color) -> void:
	for i in 3:
		var l := Line2D.new()
		l.width = [3.0, 5.0, 3.0][i]
		l.default_color = Color(c.lightened(0.3), 0.9)
		l.material = CanvasItemMaterial.new()
		(l.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		var thin := Curve.new()
		thin.add_point(Vector2(0, 1))
		thin.add_point(Vector2(1, 0))
		l.width_curve = thin
		b.back.add_child(l)
		var end := Vector2(far * d, (i - 1) * far * 0.16)
		l.create_tween().tween_method(func(u: float): l.points = [p, p + end * u], 0.02, 1.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		var t := l.create_tween()
		t.tween_property(l, "modulate:a", 0.0, 0.34).set_delay(0.14)
		t.tween_callback(l.queue_free)

## The plane his blade cut: a crescent that starts at the steel and opens out over all of them, from the near side to the far.
static func _sweep(b: Control, v: UnitView, w: float, d: float, c: Color) -> void:
	var n := Node2D.new()
	n.material = CanvasItemMaterial.new()
	(n.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	n.position = v.position + Vector2(-20 * d, -196)
	n.scale.x = -d
	b.fx.add_child(n)
	var far := w + 330.0
	n.draw.connect(func():
		var u: float = n.get_meta("u", 0.0)
		var head := lerpf(48.0, 214.0, 1.0 - pow(1.0 - minf(u / 0.45, 1.0), 2.0))
		var tail := lerpf(48.0, 205.0, pow(clampf((u - 0.12) / 0.88, 0.0, 1.0), 0.9))
		var out := lerpf(210.0, far, 1.0 - pow(1.0 - minf(u / 0.6, 1.0), 2.4))
		var dim := 1.0 - smoothstep(0.55, 1.0, u)
		var last: Array = []
		for i in 41:
			var k := i / 40.0
			var a := deg_to_rad(lerpf(tail, head, k))
			var fat := pow(maxf(sin(PI * pow(k, 1.5)), 0.0), 0.75) # pointed at both ends
			var e := Vector2(cos(a), sin(a) * 0.36) * out
			var now := [e * (1.0 - 0.36 * fat), e * (1.0 - 0.10 * fat), e * (1.0 - 0.022 * fat), e]
			var lit := dim * pow(k, 0.5) * minf(fat * 1.5, 1.0)
			var hue := [Color(c, 0.0), Color(c, 0.60 * lit), Color(1.0, 0.97, 0.88, lit), Color(c, 0.0)]
			now.append(hue)
			if i > 0:
				for j in 3: _quad(n, [last[j], now[j], now[j + 1], last[j + 1]], [last[4][j], hue[j], hue[j + 1], last[4][j + 1]])
			last = now)
	var t := n.create_tween()
	t.tween_method(func(u: float):
		n.set_meta("u", u)
		n.queue_redraw(), 0.02, 1.0, 0.40)
	t.tween_callback(n.queue_free)

## Four corners as two triangles; the points of a crescent are too thin for draw_polygon.
static func _quad(n: CanvasItem, p: Array, c: Array) -> void:
	var o := [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
	n.draw_primitive([p[0], p[1], p[2]], [c[0], c[1], c[2]], o)
	n.draw_primitive([p[0], p[2], p[3]], [c[0], c[2], c[3]], o)

## A thread of light leaves the floor and runs up into his sword.
static func _drawn_up(b: Control, v: UnitView, p: Vector2, c: Color) -> void:
	var l := Line2D.new()
	l.width = randf_range(7.0, 11.0)
	l.default_color = Color(c, 0.95)
	l.material = CanvasItemMaterial.new()
	(l.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var thin := Curve.new()
	thin.add_point(Vector2(0, 0))
	thin.add_point(Vector2(0.85, 1))
	thin.add_point(Vector2(1, 0.2))
	l.width_curve = thin
	b.fx.add_child(l)
	var up := p + Vector2(0, -randf_range(150, 330)) # first straight up, as everything here is straight, then to him
	var t := l.create_tween()
	t.tween_method(func(u: float):
		if not is_instance_valid(v): return
		var z: Vector2 = v.position + v.sprite.point(0).lerp(v.sprite.point(2), 0.35)
		var pts := PackedVector2Array()
		for i in 13:
			var k := clampf(u * 1.45 - 0.45 + 0.45 * i / 12.0, 0.0, 1.0)
			pts.append(p.lerp(up, k).lerp(up.lerp(z, k), k))
		l.points = pts, 0.0, 1.0, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(l.queue_free)

## Light stands up on the four edges of the square, straight as rulers.
static func _walls(b: Control, at: Vector2, s: Vector2, d: float, c: Color) -> void:
	var tl := Vector2(-0.375 * s.x, -0.49 * s.y)
	var tr := Vector2(0.375 * s.x, -0.49 * s.y)
	var bl := Vector2(-0.5 * s.x, 0.49 * s.y)
	var br := Vector2(0.5 * s.x, 0.49 * s.y)
	for e in [[tl, tr, 380.0, 0.20, true], [tl, tr, 120.0, 0.75, true], [tl, bl, 340.0, 0.14, true], [tl, bl, 100.0, 0.45, true], [tr, br, 340.0, 0.14, true], [tr, br, 100.0, 0.45, true], [bl, br, 66.0, 0.5, false]]:
		var p := Polygon2D.new()
		var tall: float = e[2]
		var a: Vector2 = e[0]
		var z: Vector2 = e[1]
		p.position = at
		p.scale.x = d
		p.material = CanvasItemMaterial.new()
		(p.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		p.color = Color.WHITE
		p.vertex_colors = PackedColorArray([Color(c, e[3]), Color(c, e[3]), Color(c, 0.0), Color(c, 0.0)])
		(b.back if e[4] else b.fx).add_child(p)
		p.create_tween().tween_method(func(u: float): p.polygon = PackedVector2Array([a, z, z - Vector2(0, tall * u), a - Vector2(0, tall * u)]), 0.02, 1.0, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		var t := p.create_tween()
		t.tween_property(p, "modulate:a", 0.0, 0.55).set_delay(0.30)
		t.tween_callback(p.queue_free)
	for e in [tl, tr, bl, br]: # and at the corners
		var s2: Sprite2D = b.fx.spr("beam", at + Vector2(e.x * d, e.y - 170.0), Color(1.0, 0.93, 0.74, 0.95), Vector2(1.5, 0.16), Vector2(1.7, 0.02), 0.6, -PI / 2)
		s2.z_index = 0

## He straightens, turns his back on them and walks home. He does not look round.
static func _leaves(b: Control, v: UnitView, show: Callable, move: Callable, word: Osric, one: float) -> void:
	var d: float = b._dir
	await b.wait(0.30)
	if not b.skipping and not v.dead:
		b.cam(v.position.lerp(v.home, 0.45) + Vector2(70 * d, -190), 1.24)
		move.call(66.0, 80.0, 0.42, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		await b.wait(0.42)
	if not b.skipping and not v.dead:
		var gone := absf(v.home.x - v.position.x)
		var steps := clampi(int(round(gone / (0.98 * one))), 2, 4)
		var beat := 0.27
		Bodies._pass(v, v.home, steps * beat, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
		v.sprite.create_tween().tween_method(func(u: float): show.call(81.0 + fmod(u, 16.0)), 0.0, steps * 8.0 - 0.1, steps * beat)
		for i in steps: b._later(beat * (i + 0.5), func(): if not b.skipping: Sound.sfx("heavy", 0.0, -11.0))
		await b.wait(steps * beat)
	if not b.skipping and not v.dead:
		move.call(97.0, 103.0, 0.20)
		await b.wait(0.20)
	if not b.skipping and not v.dead:
		Sound.sfx("tap", 0.0, 6.0)
		b.shake(4)
		b.fx.burst("spark", v.position + v.sprite.point(2), Color("ffe6ac"), 5, 260, 0.6, 0.3, 700, true, 6)
		await b.wait(0.22)
	if not b.skipping and not v.dead:
		move.call(104.0, 114.0, 0.36, Tween.TRANS_SINE)
		await b.wait(0.37)
	if is_instance_valid(word): word.queue_free()
	if b.skipping and not v.dead:
		v.settle()
		v.idle()
	v.sprite.trailing = false
	v.z_index = 0
	b._walks = false

# ---- the light on his sword ----

## It has come down: from here on it lies on the floor, and goes out.
func _lay(to: Vector2) -> void:
	_set = true
	var a := _v.position + _v.sprite.point(0)
	_lie = [Vector2(a.x, to.y - 6.0), to]
	var t := create_tween()
	t.tween_property(self, "power", 0.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(queue_free)

func _process(dt: float) -> void:
	if _b.skipping or not is_instance_valid(_v) or _v.dead:
		queue_free()
		return
	_t += dt
	while _was.size() > 1 and _t - float(_was[-1][0]) > LAST: _was.pop_back()

func _beam(a: Vector2, z: Vector2, wide: float, k: float) -> void:
	var far := a.distance_to(z)
	draw_set_transform(a, (z - a).angle())
	for l in [[4.4, Color(_c, 0.16)], [2.2, Color(_c, 0.34)], [1.0, Color(_c.lightened(0.25), 0.8)], [0.42, Color(1.0, 0.98, 0.90, 1.0)]]:
		var h: float = wide * l[0]
		var full := Color(l[1] as Color, (l[1] as Color).a * k)
		var no := Color(full, 0.0)
		var at := [-h * 0.25, far * 0.07, far * 0.86, far] # soft at both ends, and to both sides
		for i in 3:
			var ca := no if i == 0 else full
			var cz := no if i == 2 else full
			for e in [-h, h]:
				_quad(self, [Vector2(at[i], 0), Vector2(at[i + 1], 0), Vector2(at[i + 1], e), Vector2(at[i], e)], [ca, cz, no, no])
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if is_instance_valid(_v) and not _set: # only now does everyone stand where this picture shows them
		var a := _v.position + _v.sprite.point(0)
		var z := _v.position + _v.sprite.point(2)
		_was.push_front([_t, a, (z - a).angle(), a.distance_to(z) + long])
	if power <= 0.01: return
	if _set:
		_beam(_lie[0], _lie[1], 30.0 * power + 5.0, power)
		return
	for i in range(1, _was.size()): # the plane it leaves standing
		var p: Array = _was[i - 1]
		var q: Array = _was[i]
		var turn := angle_difference(p[2], q[2])
		if absf(turn) < 0.03: continue
		var u := 1.0 - (_t - float(p[0])) / LAST
		var w := 1.0 - (_t - float(q[0])) / LAST
		var n := maxi(1, int(absf(turn) / 0.10))
		for k in n:
			var x := float(k) / n
			var y := float(k + 1) / n
			var hx := (p[1] as Vector2).lerp(q[1], x)
			var hy := (p[1] as Vector2).lerp(q[1], y)
			var ex := hx + Vector2.from_angle(p[2] + turn * x) * lerpf(p[3], q[3], x)
			var ey := hy + Vector2.from_angle(p[2] + turn * y) * lerpf(p[3], q[3], y)
			var cx := Color(_c, 0.55 * power * clampf(lerpf(u, w, x), 0.0, 1.0))
			var cy := Color(_c, 0.55 * power * clampf(lerpf(u, w, y), 0.0, 1.0))
			draw_primitive([hx, ex, ey], [Color(cx, 0.0), cx, cy], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
			draw_primitive([hx, ey, hy], [Color(cx, 0.0), cy, Color(cy, 0.0)], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	if shine > 0.0 and not _was.is_empty():
		var s: Array = _was[0]
		var flick := 0.94 + 0.06 * sin(_t * 41.0)
		_beam(s[1], s[1] + Vector2.from_angle(s[2]) * float(s[3]), 40.0 * flick * (0.4 + 0.6 * shine), power * shine)
