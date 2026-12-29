class_name Awaken
## The skills of the new story: Seraphine, who carries half a halo, and the Great Devourer, which eats light.
## Every function ends at the moment the numbers should appear.

# ---- Seraphine: Judgement Withdrawn ----
const HALO := Color("ffcf70")

## Her halo was struck in two on the day they branded her. She sends the half she kept over the enemy, and for one breath the lost half burns
## there again. Swords slide out of the ring, one for each verdict she refused to pass. She lowers her blade: they fall, and the ring falls after them.
static func judgement(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var d: float = b._dir
	Legends.veil(b, Color("0a0820"), 0.62)
	b.cam(v.home.lerp(f, 0.4) + Vector2(0, -190), 1.0)
	v.sprite.play("cast", 12.0, false)
	Sound.sfx("light")
	# the ring is a flat circle seen from the side once it lies over them, so everything in it hangs from one squeezed node
	var tilt := Node2D.new()
	var ring := Node2D.new()
	tilt.add_child(ring)
	var from := v.home + Vector2(-6 * d, -v.tall * 0.86)
	var over := f + Vector2(0, -345)
	tilt.position = from
	b.fx.add_child(tilt)
	var kept := Legends.put(ring, "halo_a", Vector2.ZERO)
	var lost := Legends.put(ring, "halo_b", Vector2.ZERO, Vector2.ONE, true)
	lost.modulate.a = 0.0
	tilt.scale = Vector2(0.20, 0.20)
	b.fx.spr("rays", from, HALO, b.fx.one(0.3), b.fx.one(1.7), 0.4, randf())
	kept.modulate = Color(1.6, 1.4, 1.1)
	var big := clampf(wide / 640.0, 0.95, 1.5)
	var fly := 0.55
	var go := tilt.create_tween()
	go.tween_interval(0.16)
	go.tween_method(func(q: float):
		var k := q * q * (3.0 - 2.0 * q)
		tilt.position = from.lerp(over, k) + Vector2(0, -150.0 * sin(k * PI))
		tilt.scale = Vector2(lerpf(0.20, big, k), lerpf(0.20, big * 0.34, k))
		ring.rotation = TAU * 1.25 * k * d
		if randf() < 0.6: b.fx.spr("spark", tilt.position, Color(HALO, 0.8), b.fx.one(0.5), b.fx.one(0.1), 0.4), 0.0, 1.0, fly)
	await b.wait(0.16 + fly)
	if b.skipping: return
	# the lost half comes back
	Sound.sfx("crit")
	Sound.sfx("light", 0.0)
	b.shake(9)
	lost.modulate = Color(2.4, 2.2, 1.9, 1.0)
	lost.create_tween().tween_property(lost, "modulate", Color(1.15, 1.05, 0.9, 1.0), 0.35)
	kept.create_tween().tween_property(kept, "modulate", Color(1.2, 1.12, 1.0), 0.3)
	Legends.light(b.back, "blast", over, Vector2(900, 420) * big, HALO, 0.6)
	b.fx.burst("spark", over, HALO, 30, 760, 0.8, 0.6, 500, true, 180)
	var turning := ring.create_tween().set_loops()
	turning.tween_property(ring, "rotation", TAU * d, 3.4).as_relative()
	# the swords slide out of it, points down
	var n := 10
	var swords := []
	for i in n:
		var a := (i + 0.5) / n * TAU
		var p := over + Vector2(cos(a) * 250 * big, sin(a) * 250 * big * 0.34)
		var s := Legends.put(b.back if sin(a) < 0 else b.fx, "lance", p, Vector2.ZERO)
		s.offset = Vector2(0, 40)
		s.modulate = Color(1.9, 1.7, 1.4)
		swords.append([s, a, p])
		var t := s.create_tween()
		t.tween_interval(0.05 + i * 0.045)
		t.tween_property(s, "scale", Vector2(0.35, 0.35) * (0.88 if sin(a) < 0 else 1.0), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(s, "modulate", Color.WHITE, 0.3)
		Legends.soon(b, 0.05 + i * 0.045, func(): Sound.sfx("tick", 0.12, -6.0))
	b.cam(f + Vector2(0, -200), 1.02)
	await b.wait(0.62)
	if b.skipping: return
	# everything holds its breath; then her blade comes down
	Sound.hush(0.18)
	var hit: float = v.swing("attack", 26.0)
	for q in swords: q[0].create_tween().tween_property(q[0], "position:y", q[2].y - 46, hit).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await b.wait(hit)
	if b.skipping: return
	Sound.sfx("ult")
	var order := swords.duplicate()
	order.sort_custom(func(x, y): return x[2].x * d < y[2].x * d) # from the front of their line to the back
	for i in n:
		var s: Painted = order[i][0]
		var a: float = order[i][1]
		var foot := f + Vector2(cos(a) * wide * 0.40, 26 + sin(a) * wide * 0.12)
		var t := s.create_tween()
		t.tween_interval(maxf(0.001, i * 0.038))
		t.tween_property(s, "position", foot + Vector2(0, -132), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(func():
			if b.skipping: return
			Sound.sfx("slash", 0.1, -5.0)
			b.shake(7)
			b.fx.dust(foot, d)
			b.fx.burst("spark", foot, HALO, 8, 560, 0.6, 0.35, 900, true, 14)
			SpiritStrike.shock(b, foot, 260, HALO, 0.4)
			for x: UnitView in foes: if absf(x.home.x - foot.x) < 90: x.flash())
		t.tween_interval(0.62 - i * 0.02)
		t.tween_property(s, "modulate:a", 0.0, 0.3)
		t.tween_callback(s.queue_free)
	await b.wait(0.13 + n * 0.038)
	if b.skipping: return
	# the ring follows
	turning.kill()
	var down := tilt.create_tween()
	down.tween_property(tilt, "position", f + Vector2(0, 6), 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	down.parallel().tween_property(tilt, "scale", Vector2(wide / 460.0, wide / 460.0 * 0.30), 0.15)
	await b.wait(0.15)
	if b.skipping: return
	Sound.sfx("break")
	Sound.sfx("land_fire", 0.0, -3.0)
	b.shake(28)
	SpiritStrike.great_blow(b, f + Vector2(0, -80), HALO, 24)
	SpiritStrike.shock(b, f + Vector2(0, 8), wide + 360, HALO, 0.8)
	for x: UnitView in foes:
		x.flash()
		Legends.lift(x, 70, 0.12, 0.05, 0.2)
		var q := Legends.light(b.back, "skylance", x.home + Vector2(0, -430), Vector2(250, 900), HALO, 0.85, {"ratio": 3.6})
		q.modulate.a = 0.85
	tilt.create_tween().tween_property(lost, "modulate", Color(2.0, 1.8, 1.5, 0.0), 0.4)
	SpiritStrike.fade(tilt, 0.45, 0.12)
	# what is left of it goes home and stands guard over her side
	for x: UnitView in b.views:
		if x.dead or x.u.side != v.u.side: continue
		for i in 4:
			var s: Sprite2D = b.fx.spr("glow", f + Vector2(randf_range(-0.4, 0.4) * wide, randf_range(-30, 20)), Color(HALO, 0.9), b.fx.one(0.5), b.fx.one(0.14), 0.6, 0, 0, 0.12 + i * 0.03)
			s.create_tween().tween_property(s, "position", x.chest(), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

## Oathless Blade. Behind the cut a single sword slides out of the ring over her head and follows it down.
static func oath(b: Control, x: UnitView, d: float) -> void:
	var c := x.chest()
	var q := Legends.light(b.fx, "crescent", c, Vector2(330, 330), HALO, 0.36, {"fat": 0.22})
	if d < 0: q.scale.x = -1.0
	var s := Legends.put(b.fx, "lance", x.home + Vector2(-70 * d, -520), Vector2(0.34, 0.34))
	s.rotation = -0.16 * d
	s.modulate = Color(1.7, 1.5, 1.2, 0.0)
	var foot := x.home + Vector2(-6 * d, -112)
	var t := s.create_tween()
	t.tween_property(s, "modulate:a", 1.0, 0.06)
	t.tween_property(s, "position", foot, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func():
		if b.skipping: return
		Sound.sfx("slash", 0.1, -4.0)
		SpiritStrike.shock(b, x.home + Vector2(0, 6), 240, HALO, 0.4)
		b.fx.burst("spark", x.home, HALO, 10, 520, 0.6, 0.35, 900, true, 12)
		b.shake(5))
	t.tween_interval(0.16)
	t.tween_property(s, "modulate:a", 0.0, 0.2)
	t.tween_callback(s.queue_free)

# ---- The Great Devourer ----
const VOID := Color("7a5cff")

## Where its jaws are.
static func _maw(v: UnitView, d: float) -> Vector2: return v.home + Vector2(150 * d, -v.tall * 0.62)

## Three rents in the air, a hand's breadth apart, across everyone it can reach.
static func rend(b: Control, x: UnitView, d: float) -> void:
	var c := x.chest()
	for i in 3:
		var off := Vector2((i - 1) * 46, (i - 1) * 8)
		var q := Legends.light(b.fx, "slash", c + off, Vector2(300, 74), VOID, 0.42, {"bend": 0.42})
		q.rotation = PI * 0.5 + 0.42 * d
		var l := Line2D.new() # the dark inside each rent
		var way := Vector2(-0.36 * d, 1.0).normalized()
		l.points = PackedVector2Array([c + off - way * 120, c + off + Vector2(10 * d, 0), c + off + way * 120])
		l.width_curve = Curve.new()
		for k in [[0.0, 0.0], [0.45, 1.0], [1.0, 0.0]]: l.width_curve.add_point(Vector2(k[0], k[1]))
		l.width = 17
		l.default_color = Color(0.02, 0.0, 0.07)
		b.fx.add_child(l)
		var t := l.create_tween()
		t.tween_property(l, "width", 0.0, 0.34).set_delay(0.08)
		t.tween_callback(l.queue_free)
	b.fx.burst("spark", c, VOID.lightened(0.4), 10, 620, 0.6, 0.4, 800, true, 20)

## Swallow the Light. It opens its jaws, and what shines in every one of them runs into it in long threads. They go grey while it feeds.
static func swallow(b: Control, v: UnitView, foes: Array) -> void:
	var d: float = b._dir
	var maw := _maw(v, d)
	Legends.veil(b, Color("040210"), 0.66)
	b.cam(v.home.lerp(b._middle(foes), 0.5) + Vector2(0, -170), 0.98)
	v.sprite.play("cast", 11.0, false)
	Sound.sfx("roar")
	await b.wait(0.3)
	if b.skipping: return
	Sound.sfx("dark")
	var feed := 0.95
	Legends.light(b.fx, "inhale", maw, Vector2(520, 520), Color("c8b4ff"), feed + 0.1, {"power": 0.9})
	for x: UnitView in foes:
		var tone: Color = Db.TONE_COLOR.get(x.u.tone, Color.WHITE).lightened(0.3)
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_method(func(q: float): # leaning toward it, heels dug in
			x.position = x.home + Vector2(-30.0 * d * sin(q * PI) + sin(q * 60.0) * 2.0, 0), 0.0, 1.0, feed)
		x._mv.tween_callback(func(): x.position = x.home)
		var pale := x.sprite.create_tween()
		pale.tween_property(x.sprite, "modulate", Color(0.42, 0.40, 0.56), feed * 0.7)
		pale.tween_property(x.sprite, "modulate", x._tint(), 0.5)
		for i in 3:
			var c := x.chest() + Vector2(randf_range(-26, 26), randf_range(-50, 50))
			var up := randf_range(-150, 40)
			Legends.soon(b, i * 0.16, func(): Legends._ribbon(b.fx, func(u: float): return c.lerp(maw, u) + Vector2(0, up * sin(u * PI)), 26, tone, 0.55, 0.0, 0.4))
		for i in 9:
			var s: Sprite2D = b.fx.spr("spark", x.chest() + Vector2(randf_range(-40, 40), randf_range(-70, 60)), tone, b.fx.one(0.55), b.fx.one(0.15), 0.42, 0, 0, i * 0.07)
			s.create_tween().tween_property(s, "position", maw, 0.42 + i * 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(feed)
	if b.skipping: return
	# the jaws close
	Sound.sfx("heavy")
	b.shake(16)
	b.fx.spr("ring", maw, VOID.lightened(0.4), b.fx.one(0.3), b.fx.one(3.2), 0.4)
	b.fx.burst("spark", maw, Color("c8b4ff"), 22, 700, 0.8, 0.5, 300, true, 30)

