class_name GreatWheel
## The Celestial Authority, By the Throne, Which Is Empty. Its wheels turn into one another until they are one wheel, and that goes over whoever is in its way: through them,
## round, and through them again, and then down on them with all of its weight. The face in the middle never turns.

static func rolls(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var gold := Color("ffd070")
	var one := Blow.open(b, v, Color("0a0603"), 0.38, Color(1.0, 0.86, 0.55))
	var line := Bosses._lined(foes, d)
	b.cam(v.home + Vector2(60 * d, -one * 2.0), 1.12)
	Sound.sfx("ult", 0.0, -3.0)
	Sound.sfx("rock", 0.0, 2.0)
	for i in 3: b._later(0.40 + i * 0.24, func(): # one wheel locks into the other
		if b.skipping: return
		Sound.sfx("block", 0.0, -2.0 + 3.0 * i)
		b.shake(8 + 5 * i)
		var hub := v.position + Vector2(0, -one * 2.2)
		b.fx.spr("spark", hub, Color(gold, 0.9), Vector2(0.3, 0.3), Vector2(1.1 + 0.4 * i, 1.1 + 0.4 * i), 0.24)
		for k in 10: b.fx.burst("spark", hub + Vector2.from_angle(TAU * k / 10.0) * Vector2(0.75, 1.15) * one * (1.0 + 0.45 * i), Color("ffe0a0"), 3, 300, 0.35, 0.45, 900, true, 12))
	Blow.guard(b, line, "brace", 0.05)
	await Bodies._till(b, v, 1.08)
	if b.skipping: return
	# through them
	var road := f.y + 12.0
	var past := Vector2(f.x + (w * 0.5 + one * 1.1) * d, road)
	var wake := _wake(b, v, one, gold)
	b.cam(f + Vector2(-90 * d, -185), 1.0)
	Sound.sfx("roar", 0.0, 0.0)
	_pass(b, v, past, 0.86, Tween.TRANS_QUAD, Tween.EASE_IN, line, 0, one, d)
	await Bodies._till(b, v, 1.98)
	if b.skipping: return
	Sound.sfx("rock", 0.0, 5.0)
	Bodies._pass(v, past + Vector2(20 * d, 10), 0.16, Tween.TRANS_QUAD, Tween.EASE_OUT)
	for i in 6: b._later(i * 0.05, func(): # it digs itself in before it comes back
		if b.skipping: return
		b.shake(9)
		Grand.rocks(b, v.position, 60, 2, 190))
	for x: UnitView in line: if not x.dead: b._later(0.18, func(): if not b.skipping and not x.dead: x.guard("root"))
	await Bodies._till(b, v, 2.30)
	if b.skipping: return
	# and again, the other way
	var back := Vector2(f.x - (w * 0.30) * d, road)
	_pass(b, v, back, 0.60, Tween.TRANS_QUAD, Tween.EASE_IN, line, 1, one, -d)
	await Bodies._till(b, v, 2.92)
	if b.skipping: return
	# what it has gathered on the way takes it off the floor, and it comes down in the middle of them
	Sound.sfx("wind", 0.0, 5.0)
	Bodies._pass(v, Vector2(f.x - w * 0.12 * d, road), 0.36, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	b.cam(f + Vector2(0, -one * 1.9), 1.0)
	for x: UnitView in line: if not x.dead: x.guard("guard")
	await Bodies._till(b, v, 3.20)
	if b.skipping: return
	Sound.sfx("swing", 0.0, 10.0)
	b.cam(f + Vector2(0, -170), 1.12)
	await Bodies._till(b, v, 3.315)
	if b.skipping: return
	v.sprite.trailing = false
	wake.kill()
	Legends.blink(b, Color("fff0c0"), 0.26, 0.14)
	Blow.quake(b, Vector2(v.position.x, road), w + 170.0, gold, 1.3)
	_looks(b, v, one, gold)
	_brand(b, Vector2(v.position.x, road), w * 0.5 + 150.0, gold)
	Sound.sfx("crit", 0.0, 4.0)
	Sound.sfx("land_light", 0.0, 6.0)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "guard"
	_leaves(b, v, one)

## Rolls there, and whoever it comes to is run over just then.
static func _pass(b: Control, v: UnitView, to: Vector2, dur: float, trans: int, ease: int, line: Array, n: int, one: float, d: float) -> void:
	var from := v.position
	var hit := {}
	var state := {"told": false}
	var t := v.create_tween()
	t.tween_method(func(u: float):
		if b.skipping or v.dead: return
		v.position = from.lerp(to, u)
		for x: UnitView in line:
			if hit.has(x) or (v.position.x + one * 0.9 * d - x.position.x) * d < 0.0: continue
			hit[x] = true
			if not state.told:
				state.told = true
				b.tick(n)
			if x.dead or x.thrown: continue
			Sound.sfx("block", 0.1, 3.0)
			Sound.sfx("heavy", 0.1, 0.0)
			b.shake(22)
			x.flash()
			x._poses("root", [[3, 0.03], [4, 0.24], [5, 0.08], [2, 1.2]])
			var shoved := x.home + Vector2(clampf(x.position.x - x.home.x + 62.0 * d, -90.0, 90.0), 0)
			Bodies._pass(x, shoved, 0.24, Tween.TRANS_EXPO, Tween.EASE_OUT)
			b._scrape(x.position, d, 1.0)
			b.fx.burst("spark", x.position + Vector2(0, -30), Color("ffe9b0"), 10, 620, 0.4, 0.45, 900, true, 22), 0.0, 1.0, dur).set_trans(trans).set_ease(ease)

## The rim cuts a glowing rut, and throws sparks and stone behind it.
static func _wake(b: Control, v: UnitView, one: float, c: Color) -> Tween:
	var last := [v.position.x]
	var t := v.create_tween().set_loops()
	t.tween_callback(func():
		var gone: float = v.position.x - last[0]
		if b.skipping or absf(gone) < 16.0: return
		last[0] = v.position.x
		var p := v.position + Vector2(0, 5)
		var go := signf(gone)
		b._scrape(p, go, 1.0)
		var s: Sprite2D = b.fx.spr("glow", p, Color(c, 0.8), Vector2(0.55, 0.07), Vector2(0.40, 0.02), 0.8)
		s.get_parent().move_child(s, 0)
		b.fx.burst("spark", p, Color("ffe0a0"), 3, 520, 0.35, 0.42, 1100, true, 10)
		b.fx.burst("rock", p - Vector2(20 * go, 0), Color(0.40, 0.36, 0.34), 2, 260, 0.55, 0.35, 1300, true, 10, false)
		b.shake(6)).set_delay(0.016)
	return t

## Its rim, burnt into the floor: three rings and the eyes on them.
static func _brand(b: Control, p: Vector2, r: float, c: Color) -> void:
	for k in 3:
		var l := Line2D.new()
		l.width = [13.0, 7.0, 5.0][k]
		l.closed = true
		l.default_color = c
		l.material = b.fx._add
		for i in 72: l.add_point(Vector2.from_angle(TAU * i / 72.0) * Vector2(1.0, 0.30) * r * [1.0, 0.80, 0.52][k])
		l.position = p
		b.back.add_child(l)
		var t := l.create_tween()
		t.tween_property(l, "scale", Vector2.ONE, 0.16).from(Vector2.ONE * 0.35).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		t.tween_property(l, "modulate:a", 0.0, 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(l.queue_free)
	for i in 14: b.fx.spr("glow", p + Vector2.from_angle(TAU * i / 14.0) * Vector2(1.0, 0.30) * r * 0.9, Color(c, 0.9), Vector2(0.30, 0.13), Vector2(0.16, 0.05), 1.0)

## Every eye on the rim opens at once.
static func _looks(b: Control, v: UnitView, one: float, c: Color) -> void:
	var m := v.position + Vector2(0, -one * 2.2)
	b.fx.spr("glow", m, Color(c, 0.6), Vector2(3.0, 3.0), Vector2(one * 0.05, one * 0.05), 0.4)
	for i in 14:
		var a := TAU * i / 14.0 + 0.1
		var s: Sprite2D = b.fx.spr("beam", m + Vector2(cos(a) * 0.62, sin(a)) * one * 1.9, Color(c, 0.75), Vector2(0.2, 0.12), Vector2(0.9, 0.04), 0.42, Vector2(cos(a) * 0.62, sin(a)).angle())
		s.create_tween().tween_property(s, "position", m + Vector2(cos(a) * 0.62, sin(a)) * one * 3.4, 0.42).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

static func _leaves(b: Control, v: UnitView, one: float) -> void:
	await Bodies._till(b, v, 3.72)
	if not b.skipping and not v.dead:
		Bodies._pass(v, v.home, 0.95, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		Sound.sfx("rock", 0.0, 0.0)
	await Blow.close(b, v, 5.36)
