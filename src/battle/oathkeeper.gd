class_name Oathkeeper
## Ysolde, The Oath You Broke. She salutes them first, the sword upright before her face, because she still keeps the forms. Then she fences as she was taught:
## from the hip, from the shoulder, and then with the hilt beside her cheek and all of her behind the point. A sword that is only ever thrust.

const SKY := Color("b8dcff")

static func thrusts(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("050814"), 0.44, Color(0.80, 0.90, 1.0))
	var line := Bosses._lined(foes, d)
	b.cam(v.home + Vector2(50 * d, -one * 1.15), 1.42)
	Sound.sfx("wind", 0.0, -4.0)
	# the light goes up the blade from the hand to the point
	await Bodies._till(b, v, 0.42)
	if b.skipping: return
	Sound.sfx("bell", 0.0, -4.0)
	Sound.sfx("light", 0.0, -5.0)
	for i in 12: b._later(i * 0.022, func():
		if b.skipping: return
		b.fx.spr("glow", Blow.at(v, 0).lerp(Blow.at(v, 2), i / 11.0), Color(SKY, 0.75), Vector2(0.10, 0.18), Vector2(0.22, 0.05), 0.32))
	b._later(0.27, func(): if not b.skipping: b.fx.spr("spark", Blow.at(v, 2), Color.WHITE, Vector2(0.10, 0.10), Vector2(0.72, 0.72), 0.36))
	Blow.guard(b, line, "brace", 0.03)
	await Bodies._till(b, v, 0.84)
	if b.skipping: return
	var stand := Vector2(Bodies._front(foes, d) - one * 1.75 * d, f.y + 10.0)
	b.cam(f.lerp(stand, 0.42) + Vector2(0, -155), 1.18)
	await Bodies._till(b, v, 0.96)
	if b.skipping: return
	Bodies._pass(v, stand, 0.235, Tween.TRANS_QUAD, Tween.EASE_IN)
	Sound.sfx("wind", 0.0, 4.0)
	for i in 5: b._later(i * 0.045, func():
		if b.skipping: return
		b.fx.burst("smoke", v.position + Vector2(-20 * d, 0), Color(0.62, 0.64, 0.74, 0.5), 2, 130, 0.4, 0.5, -10, true, 14, false)
		b._scrape(v.position + Vector2(-10 * d, 4), d, 0.4))
	for n in 2:
		await Bodies._till(b, v, [1.19, 1.605][n])
		if b.skipping: return
		Sound.sfx("swing", 0.05, 6.0)
		_point(b, Blow.at(v, 2, [1.23, 1.64][n], stand + Vector2(34.0 * n * d, 0)), d, w + 150.0 + 60.0 * n, 70.0 + 20.0 * n, [0.0, -0.045][n])
		await b.wait(0.03)
		if b.skipping: return
		Sound.sfx("clash", 0.05, 4.0)
		Sound.sfx("blades", 0.05, 1.0)
		b.shake(15 + 5 * n)
		Blow.land(b, line, n, d, 0.50 + 0.2 * n, "brace", 0.05, 46.0 + 18.0 * n)
		for i in line.size(): b._later(0.05 * i / maxf(1.0, line.size() - 1.0), func():
			var x: UnitView = line[i]
			if b.skipping or x.dead: return
			b.fx.spr("spark", x.shield(), Color(0.9, 0.96, 1.0), Vector2(0.12, 0.12), Vector2(0.52, 0.52), 0.18)
			b.fx.burst("spark", x.shield(), SKY, 6, 560, 0.35, 0.36, 600, true, 14))
		if n == 0: b._later(0.22, func(): if not b.skipping: Bodies._pass(v, stand + Vector2(34 * d, 0), 0.20, Tween.TRANS_SINE, Tween.EASE_IN_OUT))
	# back, as far as she goes, and she waits until it is still
	await Bodies._till(b, v, 1.80)
	if b.skipping: return
	var far := stand - Vector2(one * 0.95 * d, 0)
	Bodies._pass(v, far, 0.42, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	b._scrape(v.position, -d, 0.7)
	b.cam(far.lerp(f, 0.28) + Vector2(0, -one * 1.05), 1.30)
	await Bodies._till(b, v, 2.12)
	if b.skipping: return
	Legends.veil(b, Color("02040c"), 0.30, 0.3)
	Sound.sfx("light", 0.0, 1.0)
	for x: UnitView in line: if not x.dead: x.guard("brace")
	for i in 26: b._later(i * 0.022, func(): # it is all drawn into the point
		if b.skipping: return
		var tip := Blow.at(v, 2)
		var s: Sprite2D = b.fx.spr("spark", tip + Vector2.from_angle(randf() * TAU) * randf_range(60, 190), Color(SKY, 0.9), Vector2(0.05, 0.05), Vector2(0.16, 0.16), 0.24)
		s.create_tween().tween_property(s, "position", tip, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))
	await Bodies._till(b, v, 2.72)
	if b.skipping: return
	Sound.sfx("ult", 0.0, 0.0)
	v.sprite.trailing = true
	Bodies._pass(v, stand + Vector2(one * 0.30 * d, 0), 0.155, Tween.TRANS_EXPO, Tween.EASE_IN)
	b.cam(f.lerp(stand, 0.30) + Vector2(20 * d, -150), 1.08)
	await Bodies._till(b, v, 2.86)
	if b.skipping: return
	var tip := Blow.at(v, 2, 2.92, stand + Vector2(one * 0.30 * d, 0))
	Sound.sfx("swing", 0.0, 10.0)
	Sound.sfx("land_light", 0.0, 7.0)
	Legends.blink(b, Color("e8f4ff"), 0.30, 0.16)
	b.shake(44)
	_wing(b, tip, d, w)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "brace"
		b.fx.burst("spark", x.chest(), Color("eaf6ff"), 12, 900, 0.4, 0.5, 500, true, 24)
	# the floor under it is opened from end to end
	for i in 9: b._later(i * 0.018, func():
		if b.skipping: return
		var p := Vector2(stand.x + (one * 1.0 + i * (w + 300.0) / 8.0) * d, f.y + 12)
		Grand.crater(b, p, 170.0 - 6.0 * i, Color(SKY, 0.3), 0.8, Color(0.66, 0.66, 0.72))
		Grand.rocks(b, p, 40.0, 2, 170.0)
		if i % 3 == 0: Sound.sfx("rock", 0.12, 4.0))
	_leaves(b, v, d)

## One thrust: the length of it, thin at both ends, and gone.
static func _point(b: Control, tip: Vector2, d: float, l: float, thick: float, lean: float) -> void:
	var a := tip - Vector2(150 * d, 0)
	var z := tip + Vector2(l * d, l * lean)
	Blow.claws(b, a, z, 1, 0.0, Color(SKY, 1.0), thick, 0.0, 0.20)
	for i in 3: Blow.claws(b, a + Vector2(40 * d, (i - 1) * 24.0), z + Vector2(-80 * d, (i - 1) * 40.0), 1, 0.0, Color(SKY, 0.6), 9.0, 0.0, 0.24)

## The last: a lance of light through every one of them, and off it, to both sides, long feathers, like the guard of her sword.
static func _wing(b: Control, tip: Vector2, d: float, w: float) -> void:
	var l := w + 520.0
	Blow.claws(b, tip - Vector2(230 * d, 0), tip + Vector2(l * d, 0), 1, 0.0, Color(SKY, 1.0), 210.0, 0.0, 0.46)
	Blow.claws(b, tip - Vector2(160 * d, 0), tip + Vector2(l * 1.1 * d, 0), 1, 0.0, Color(1, 1, 1, 1.0), 96.0, 0.0, 0.52)
	for i in 7: for s in [-1.0, 1.0]: b._later(0.02 + i * 0.016, func():
		if b.skipping: return
		var from := tip + Vector2((i / 7.0) * l * 0.62 * d, 14.0 * s)
		Blow.claws(b, from, from + Vector2((250.0 - 14.0 * i) * d, (150.0 - 13.0 * i) * s * (1.0 if s < 0 else 0.42)), 1, 0.0, Color(SKY, 0.95), 36.0 - 2.0 * i, -0.13 * s * d, 0.44))

static func _leaves(b: Control, v: UnitView, d: float) -> void:
	await b.wait(0.10)
	v.sprite.trailing = false
	await Bodies._till(b, v, 3.62)
	if not b.skipping and not v.dead: Bodies._pass(v, v.home, 0.72, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	await Blow.close(b, v, 4.46)
