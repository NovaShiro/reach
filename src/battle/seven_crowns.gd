class_name SevenCrowns
## The Schism, The Thousand-Year War. Six swords stolen from one another, in six hands that have never agreed on anything. They come at them as a mill does,
## one cut before the last is through, each in the colour of its own crown; and then for once all seven want the same thing.

const TIMES := [1.26, 1.43, 1.59, 1.74, 1.88, 2.01]
const CROWNS := [Color("88c8d8"), Color("e06878"), Color("b090ff"), Color("8cd89c"), Color("d8d8f0"), Color("ff9c60"), Color("ffe08a")]
## Which way each of them cuts: from, to (in shares of their line and px above the floor), and how far it bends.
const CUTS := [[-0.42, -300, 0.36, -30, -0.20], [0.50, -290, -0.40, -40, 0.20], [-0.62, -150, 0.62, -90, -0.14], [0.62, -170, -0.62, -70, 0.14], [-0.66, -50, 0.58, -150, 0.12], [0.62, -44, -0.60, -160, -0.12]]

static func war(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var pale := Color("cbbcff")
	var one := Blow.open(b, v, Color("06040e"), 0.42, Color(0.85, 0.80, 1.0))
	var line := Bosses._lined(foes, d)
	b.cam(v.home + Vector2(60 * d, -one * 1.9), 1.12)
	Sound.sfx("rock", 0.0, 0.0)
	await Bodies._till(b, v, 0.36)
	if b.skipping: return
	for i in 3: b._later(i * 0.09, func(): if not b.skipping: Sound.sfx("roar", 0.25, -3.0 + i * 2.0)) # not even that together
	b.shake(14)
	Legends.light(b.back, "shock", v.position + Vector2(0, 4), Vector2(one * 5.6, one * 1.6), pale, 0.6)
	for x: UnitView in line: x.guard("brace")
	await Bodies._till(b, v, 0.90)
	if b.skipping: return
	var stand := Vector2(Bodies._front(foes, d) - one * 1.55 * d, f.y + 4.0)
	Bodies._pass(v, stand, 0.36, Tween.TRANS_QUAD, Tween.EASE_IN)
	b.cam(f.lerp(stand, 0.40) + Vector2(0, -190), 1.10)
	Sound.sfx("rock", 0.0, 3.0)
	for i in 7: b._later(i * 0.05, func():
		if b.skipping: return
		b.shake(5)
		b._scrape(v.position + Vector2(randf_range(-0.8, 0.8) * one, 6), d, 0.8)
		b.fx.burst("smoke", v.position + Vector2(randf_range(-0.9, 0.9) * one, 4), Color(0.44, 0.42, 0.52, 0.55), 2, 190, 0.4, 0.7, -16, true, 30, false))
	await Bodies._till(b, v, 1.16)
	if b.skipping: return
	v.sprite.trailing = true
	for n in 6:
		await Bodies._till(b, v, TIMES[n] - 0.05)
		if b.skipping: return
		var q: Array = CUTS[n]
		var far := w * 0.5 + 95.0
		var push := 13.0 * n * d # it drives them before it
		var a := f + Vector2(q[0] * far * 1.7 * d + push, q[1])
		var z := f + Vector2(q[2] * far * 1.7 * d + push, q[3])
		_cut(b, a, z, CROWNS[n], 46.0 + 3.0 * n, q[4])
		Sound.sfx("swing", 0.12, 4.0)
		await Bodies._till(b, v, TIMES[n])
		if b.skipping: return
		Sound.sfx("clash", 0.12, 3.0)
		Sound.sfx("blades", 0.10, -1.0)
		b.shake(15 + 2 * n)
		Bodies._pass(v, stand + Vector2(13.0 * (n + 1) * d, 0), 0.10, Tween.TRANS_QUAD, Tween.EASE_OUT)
		Blow.land(b, line, n, d, 0.30 + 0.09 * n, "brace", 0.03, 40.0 + 14.0 * n)
		for x: UnitView in line: if not x.dead and randf() < 0.7: b.fx.burst("spark", x.shield(), CROWNS[n].lerp(Color.WHITE, 0.5), 6, 560, 0.32, 0.4, 700, true, 14)
	await Bodies._till(b, v, 2.12)
	if b.skipping: return
	v.sprite.trailing = false
	# all at once
	await Bodies._till(b, v, 2.40)
	if b.skipping: return
	b.cam(f.lerp(v.position, 0.5) + Vector2(0, -one * 1.75), 1.0)
	Legends.veil(b, Color("04020a"), 0.26, 0.4)
	Sound.sfx("roar", 0.0, 7.0)
	Sound.sfx("roar", 0.3, 5.0)
	Sound.sfx("ult", 0.0, -1.0)
	b.shake(16)
	for i in 7: b._later(0.03 * i, func(): # seven crowns, one light
		if b.skipping: return
		var p := Blow.at(v, 8) + Vector2.from_angle(TAU * i / 7.0) * one * 1.5
		var s: Sprite2D = b.fx.spr("glow", p, Color(CROWNS[i], 0.9), Vector2(0.34, 0.34), Vector2(0.18, 0.18), 0.36)
		s.create_tween().tween_property(s, "position", Blow.at(v, 8, 2.76) + Vector2(0, one * 0.9), 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))
	for x: UnitView in line: if not x.dead: x.guard("brace")
	await Bodies._till(b, v, 2.79)
	if b.skipping: return
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 11.0)
	Bodies._pass(v, v.position + Vector2(56 * d, 0), 0.12, Tween.TRANS_EXPO, Tween.EASE_IN)
	for n in 6:
		var up := n < 3
		var lean := (n % 3 - 1) * 90.0
		var sgn := 1.0 if n % 2 else -1.0
		_cut(b, f + Vector2((-w * 0.45 * sgn + lean) * d + 60.0 * d, -330 + 20 * n), f + Vector2((w * 0.45 * sgn + lean) * d + 60.0 * d, 4), CROWNS[n], 64.0, 0.10 * sgn, 0.015 * n, 0.42)
	b.cam(f + Vector2(20 * d, -165), 1.16)
	await Bodies._till(b, v, 2.905)
	if b.skipping: return
	Legends.blink(b, Color("e4d8ff"), 0.22, 0.12)
	Blow.quake(b, f + Vector2(20 * d, 0), w + 130.0, pale, 1.2)
	_furrow(b, f, w, d)
	Sound.sfx("crit", 0.0, 4.0)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "brace"
		b.fx.burst("spark", x.chest(), Color("efe6ff"), 9, 720, 0.45, 0.45, 800, true, 24)
	_leaves(b, v)

static func _cut(b: Control, a: Vector2, z: Vector2, c: Color, thick: float, bend: float, wait := 0.0, dur := 0.26) -> void:
	b._later(0.001 + wait, func():
		if b.skipping: return
		Blow.claws(b, a, z, 1, 0.0, Color(c, 1.0), thick, bend, dur))

## Six cuts go on past them through the floor.
static func _furrow(b: Control, f: Vector2, w: float, d: float) -> void:
	for n in 6: b._later(0.02 + n * 0.02, func():
		if b.skipping: return
		var y := f.y - 26.0 + n * 14.0
		var from := Vector2(f.x + w * 0.1 * d, y)
		Blow.claws(b, from, Vector2(f.x + (w * 0.6 + 260.0 + 20.0 * (n % 3)) * d, y + (n - 2.5) * 12.0), 1, 0.0, Color(CROWNS[n], 0.95), 22.0, 0.0, 0.5, b.back)
		b._scrape(from + Vector2(140 * d, 0), d, 1.0))

static func _leaves(b: Control, v: UnitView) -> void:
	await Bodies._till(b, v, 3.10)
	v.sprite.trailing = false
	await Bodies._till(b, v, 3.42)
	if not b.skipping and not v.dead: Bodies._pass(v, v.home, 0.80, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	await Blow.close(b, v, 4.56)
