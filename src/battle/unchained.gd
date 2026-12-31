class_name Unchained
## The Prisoner, Come Home, Little Piece. The floor is what holds it. It pulls until the floor gives, and then that is what it hits them with: a block of stone on the end of
## each chain, over its head and down on them, the right one, the left one, and with everything that is locked up in its breast, both.

const HITS := [1.575, 2.335]

static func swings(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var blue := Color("7fb4ff")
	var one := Blow.open(b, v, Color("03060e"), 0.40, Color(0.6, 0.8, 1.0))
	var line := Bosses._lined(foes, d)
	b.cam(v.home + Vector2(40 * d, -one * 1.6), 1.14)
	Sound.sfx("rock", 0.0, 2.0)
	Sound.sfx("roar", 0.0, -6.0)
	Blow.guard(b, line, "guard", 0.05)
	for i in 9: b._later(0.42 + i * 0.065, func(): # the floor round the iron begins to give
		if b.skipping: return
		var p := Blow.at(v, 0, 0.9)
		b.fx.burst("smoke", p + Vector2(randf_range(-36, 36), 2), Color(0.46, 0.46, 0.54, 0.55), 2, 120, 0.4, 0.55, -10, true, 26, false)
		if i % 3 == 0:
			Sound.sfx("rock", 0.0, -5.0 + i)
			b.shake(5 + i))
	await Bodies._till(b, v, 1.0)
	if b.skipping: return
	_torn(b, v, 0, one)
	Sound.sfx("roar", 0.0, 3.0)
	# so that the end of its chain reaches the middle of them
	var stand := Vector2(f.x - (absf(v.sprite.point(0, 1.58 * 24.0).x) - 24.0) * d, lerpf(v.home.y, f.y, 0.6))
	if (stand.x - v.home.x) * d < 0.0: stand.x = v.home.x
	b._later(0.06, func():
		if b.skipping: return
		Bodies._pass(v, stand, 0.62, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		b.cam(f.lerp(stand, 0.40) + Vector2(0, -205), 1.0))
	for n in 2:
		if n == 1:
			await Bodies._till(b, v, 1.90)
			if b.skipping: return
			_torn(b, v, 4, one)
		await Bodies._till(b, v, HITS[n] - 0.16)
		if b.skipping: return
		v.sprite.trailing = true
		Sound.sfx("swing", 0.05, 9.0)
		for x: UnitView in line: if not x.dead: x._poses("guard", [[1, 0.04], [2, 1.0]])
		await Bodies._till(b, v, HITS[n])
		if b.skipping: return
		var p := Vector2(Blow.at(v, [0, 4][n]).x, f.y + 6.0)
		Blow.quake(b, p, 330.0 + 40.0 * n, blue, 0.75 + 0.15 * n)
		_burst(b, p, one, 0.6 + 0.2 * n, blue)
		Blow.land(b, line, n, d, 0.7 + 0.2 * n, "guard", 0.06)
		b._later(0.12, func(): if not b.skipping: v.sprite.trailing = false)
	# both, and the light with them
	await Bodies._till(b, v, 2.56)
	if b.skipping: return
	Legends.veil(b, Color("01040c"), 0.34, 0.4)
	b.cam(f.lerp(stand, 0.45) + Vector2(0, -one * 1.75), 0.96)
	Sound.sfx("roar", 0.0, 6.0)
	Sound.sfx("ult", 0.0, -2.0)
	_runs(b, v, one, blue)
	for x: UnitView in line: b._later(0.10 + randf() * 0.1, func(): if not b.skipping and not x.dead: x.guard("guard"))
	await Bodies._till(b, v, 3.12)
	if b.skipping: return
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 11.0)
	b.cam(f + Vector2(-20 * d, -165), 1.12)
	await Bodies._till(b, v, 3.315)
	if b.skipping: return
	Legends.blink(b, Color("bcd8ff"), 0.24, 0.14)
	for o in [0, 4]:
		var p := Vector2(Blow.at(v, o).x, f.y + (-16.0 if o else 14.0))
		_burst(b, p, one, 1.0, blue)
	Blow.quake(b, f, w + 140.0, blue, 1.25)
	Sound.sfx("crit", 0.0, 4.0)
	Sound.sfx("water", 0.0, 5.0)
	for i in 5: # what it was locked up for goes up out of the cracks
		var p := f + Vector2((i - 2) * (w * 0.22 + 26.0), randf_range(-14, 22))
		var s: Sprite2D = b.fx.spr("glow", p, Color(0.50, 0.72, 1.0, 0.75), Vector2(0.5, 0.2), Vector2(0.30, 3.2 - absf(i - 2) * 0.5), 0.42)
		s.offset.y = -70
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "guard"
	_leaves(b, v)

## The floor gives. o: which chain.
static func _torn(b: Control, v: UnitView, o: int, one: float) -> void:
	var p := Blow.at(v, o)
	p.y = v.position.y + 6.0
	b.shake(16)
	Sound.sfx("rock", 0.0, 7.0)
	Sound.sfx("clash", 0.0, 2.0)
	Grand.crater(b, p, one * 1.1, Color(0.5, 0.7, 1.0, 0.25), 1.6, Color(0.55, 0.55, 0.62))
	Grand.rocks(b, p, one * 0.5, 8, 260.0)
	Grand.dust(b, p, one * 0.9, 4, 0.34, Color(0.44, 0.44, 0.52), 0.8)

## Stone breaks on stone, and what is in the chain comes out of it.
static func _burst(b: Control, p: Vector2, one: float, k: float, c: Color) -> void:
	Legends.light(b.fx, "starhit", p + Vector2(0, -one * 0.35), Vector2(one * 3.0, one * 2.6) * k, c, 0.6, {"air": 1.0, "strength": 0.9})
	b.fx.burst("spark", p + Vector2(0, -14), Color("d8eaff"), int(16 * k), 760 * k, 0.5, 0.42, 1100, true, 30)
	b.fx.burst("rock", p, Color(0.42, 0.43, 0.52), int(12 * k), 560 * k, 0.75, 0.5, 1500, true, 30, false)

## The light runs from its breast down both chains into the stones.
static func _runs(b: Control, v: UnitView, one: float, c: Color) -> void:
	for i in 16: b._later(0.10 + i * 0.030, func():
		if b.skipping: return
		var o: int = [0, 4][i % 2]
		var s: Sprite2D = b.fx.spr("glow", Blow.at(v, 8), Color(c, 0.9), Vector2(0.30, 0.30), Vector2(0.16, 0.16), 0.26)
		s.create_tween().tween_method(func(u: float): s.position = Blow.at(v, 8).lerp(Blow.at(v, o), u), 0.0, 1.0, 0.24))
	for o in [0, 4]:
		var g := Sprite2D.new()
		g.texture = Db.tex("fx/glow")
		g.material = b.fx._add
		g.scale = Vector2.ONE * one * 1.9 / g.texture.get_width()
		g.modulate = Color(c, 0.0)
		g.process_priority = 60
		b.fx.add_child(g)
		var t := g.create_tween()
		t.tween_method(func(u: float):
			g.position = Blow.at(v, o)
			g.modulate.a = 0.8 * smoothstep(0.15, 0.6, u), 0.0, 1.0, 0.74)
		t.tween_callback(g.queue_free)

static func _leaves(b: Control, v: UnitView) -> void:
	await Bodies._till(b, v, 3.85)
	v.sprite.trailing = false
	if not b.skipping and not v.dead:
		Bodies._pass(v, v.home, 0.75, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		Sound.sfx("rock", 0.0, -4.0)
	await Blow.close(b, v, 5.16)
