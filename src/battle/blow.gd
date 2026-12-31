class_name Blow
## What the great blows of the later bosses have in common, so that each of their files only holds what is its own.

## The stage is theirs. Returns the size of a metre of them, in px.
static func open(b: Control, v: UnitView, dark: Color, a: float, trail := Color.WHITE) -> float:
	v._stop()
	v.pulled = true
	v.aura.visible = false
	v.z_index = 0
	v.sprite.trail_color = trail
	b._walks = true
	b._moved = true
	b.plain = true
	Legends.veil(b, dark, a, 0.5)
	v.sprite.play("big", 24.0, false)
	return v.sprite.scale.y * float(v.sprite.sheet.ppm)

## Where a marked part of it is, or will be at t seconds of its own time, with it standing at p.
static func at(v: UnitView, o: int, t := -1.0, p := Vector2.INF) -> Vector2: return (v.position if p == Vector2.INF else p) + v.sprite.point(o, t * 24.0 if t >= 0.0 else -1.0)

## Everything over: it breathes again. t: when, in its own time.
static func close(b: Control, v: UnitView, t: float) -> void:
	await Bodies._till(b, v, t)
	rest(b, v)

static func rest(b: Control, v: UnitView) -> void:
	v.sprite.trailing = false
	v.z_index = 0
	if not v.dead:
		v.settle()
		v.idle()
		v.aura.visible = v._burns
	b._walks = false

## Skipped: out of sight at once, and gone when nobody can still be asking for it.
static func over(n: Node2D) -> void:
	n.visible = false
	n.set_process(false)
	var t := n.create_tween()
	t.tween_interval(1.5)
	t.tween_callback(n.queue_free)

## An early blow lands: numbers, and everyone is pushed the way it goes. how: the guard they take it on; k: 0..1; late: from the first to the last of them.
static func land(b: Control, line: Array, n: int, d: float, k: float, how := "brace", late := 0.0, far := 34.0) -> void:
	b.tick(n)
	for i in line.size():
		var x: UnitView = line[i]
		if x.dead or x.thrown: continue
		b._later(0.001 + late * i / maxf(1.0, line.size() - 1.0), func():
			if b.skipping or x.dead or x.thrown: return
			x.flash()
			x._poses(how, [[3, 0.03], [4, 0.08 + 0.10 * k], [5, 0.07], [2, 1.2]])
			if far != 0.0:
				var to := x.home + Vector2(clampf(x.position.x - x.home.x + far * k * d, -110.0, 110.0), 0)
				Bodies._pass(x, to, 0.16 + 0.08 * k, Tween.TRANS_EXPO, Tween.EASE_OUT)
				b._scrape(x.position, d, k))

static func guard(b: Control, line: Array, how := "brace", late := 0.0) -> void:
	for i in line.size():
		var x: UnitView = line[i]
		b._later(0.001 + late * i, func(): if not b.skipping and not x.dead: x.guard(how))

## What is torn open by claws: n bright furrows side by side, from a to z.
static func claws(b: Control, a: Vector2, z: Vector2, n: int, gap: float, c: Color, thick := 9.0, bend := 0.16, dur := 0.30, host: Node = null) -> void:
	var side := (z - a).orthogonal().normalized()
	if thick > 20.0 and n == 1:
		cut(b, a, z, thick * 1.7, c, bend, dur * 1.25, host)
		return
	for i in n:
		var l := Line2D.new()
		l.width = thick * (1.0 - 0.16 * absf(i - (n - 1) / 2.0))
		l.default_color = c
		l.joint_mode = Line2D.LINE_JOINT_ROUND
		l.material = CanvasItemMaterial.new()
		(l.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		var thin := Curve.new()
		for q in [[0.0, 0.0], [0.65, 1.0], [1.0, 0.0]]: thin.add_point(Vector2(q[0], q[1]))
		l.width_curve = thin
		var core := l.duplicate() as Line2D
		core.width = l.width * 0.34
		core.default_color = Color(1, 1, 1, c.a)
		l.add_child(core)
		(host if host else b.fx).add_child(l)
		var o := side * (i - (n - 1) / 2.0) * gap + (z - a).normalized() * randf_range(-14, 14)
		var put := func(u: float):
			var pts := PackedVector2Array()
			for q in 17:
				var k := lerpf(maxf(0.0, u * 1.7 - 0.7), minf(1.0, u * 1.7), q / 16.0)
				pts.append(a.lerp(z, k) + o + side * -sin(k * PI) * a.distance_to(z) * bend)
			l.points = pts
			core.points = pts
			l.modulate.a = 1.0 - smoothstep(0.55, 1.0, u)
		put.call(0.02)
		var t := l.create_tween()
		t.tween_interval(0.012 * i)
		t.tween_method(put, 0.02, 1.0, dur)
		t.tween_callback(l.queue_free)

## Where a great blade has been, from a to z. bend: how far the way bows; the edge is on the outside of the bow.
static func cut(b: Control, a: Vector2, z: Vector2, thick: float, c: Color, bend := 0.0, dur := 0.4, host: Node = null) -> void:
	var l := Line2D.new()
	l.width = thick
	l.texture = Db.tex("fx/noise")
	l.texture_mode = Line2D.LINE_TEXTURE_STRETCH
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	var m := Vfx.shade("cut", {"col": c, "seed": randf(), "lead": 0.0 if absf(bend) < 0.02 else 0.55 * (-1.0 if bend > 0.0 else 1.0)})
	l.material = m
	var side := (z - a).orthogonal().normalized()
	for q in 33:
		var k := q / 32.0
		l.add_point(a.lerp(z, k) + side * -sin(k * PI) * a.distance_to(z) * bend)
	(host if host else b.fx).add_child(l)
	var t := l.create_tween()
	t.tween_method(func(u: float): m.set_shader_parameter("prog", u), 0.0, 1.0, dur)
	t.tween_callback(l.queue_free)

## Something enormous comes down here.
static func quake(b: Control, p: Vector2, wide: float, c: Color, k := 1.0, disc := false) -> void:
	b.shake(46.0 * k)
	Grand.crater(b, p + Vector2(0, 8), wide, Color(c, 0.4), 1.1, Color(0.66, 0.62, 0.60))
	Grand.rocks(b, p, wide * 0.55, int(10 * k), 230.0 * k)
	Grand.dust(b, p, wide * 1.1, int(6 * k), 0.40 * k, Color(0.50, 0.46, 0.44), 0.95)
	if disc: Legends.light(b.back, "shock", p + Vector2(0, 4), Vector2(wide * 2.1, wide * 0.62), c, 0.5) # each of them ends in its own way; only one has this
	Sound.sfx("heavy", 0.0, 9.0 * k)
	Sound.sfx("rock", 0.0, 6.0 * k)
