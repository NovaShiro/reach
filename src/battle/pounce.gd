class_name Pounce
## The Great Devourer, Remembered, Starless Morning. Before it was the end of anything it was a beast that was hungry.
## It leaps on them, and holds them down with both fore feet; it bites, and shakes; and it tears itself loose, and takes the light with it.

const STAR := Color("a99cff")

static func leaps(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("04030c"), 0.44, Color(0.75, 0.70, 1.0))
	var line := Bosses._lined(foes, d)
	b.cam(v.home + Vector2(50 * d, -one * 1.5), 1.16)
	Sound.sfx("roar", 0.25, -9.0)
	await Bodies._till(b, v, 0.50)
	if b.skipping: return
	Sound.sfx("rock", 0.0, -2.0) # its claws take hold of the floor
	b.shake(6)
	Blow.guard(b, line, "brace", 0.03)
	b.fx.burst("smoke", v.position, Color(0.42, 0.40, 0.52, 0.55), 6, 200, 0.4, 0.7, -10, true, 30, false)
	await Bodies._till(b, v, 1.05)
	if b.skipping: return
	# through the air
	var land := Vector2(Bodies._front(foes, d) - one * 1.30 * d, f.y + 12.0)
	var from := v.position
	Sound.sfx("roar", 0.0, 7.0)
	Sound.sfx("wind", 0.0, 6.0)
	Grand.dust(b, from, one * 2.4, 7, 0.4, Color(0.46, 0.44, 0.52), 0.8)
	Grand.crater(b, from + Vector2(0, 8), one * 2.2, Color(STAR, 0.2), 0.8, Color(0.60, 0.58, 0.66))
	b.shake(16)
	b.cam(f.lerp(land, 0.42) + Vector2(0, -180), 1.02)
	var shade := FallingWall._shadow(b, land.lerp(f, 0.5), w)
	v.z_index = 2
	v._mv = v.create_tween()
	v._mv.tween_method(func(u: float): v.position = from.lerp(land, u) + Vector2(0, -one * 1.5 * sin(u * PI)), 0.0, 1.0, 0.40)
	await Bodies._till(b, v, 1.46)
	shade.queue_free()
	if b.skipping: return
	v.position = land
	v.z_index = 0
	Blow.quake(b, f.lerp(land, 0.35) + Vector2(0, 6), w + 60.0, STAR, 1.0)
	b.tick(0)
	for x: UnitView in line: if not x.dead: # under its feet
		x.flash()
		x._poses("guard", [[3, 0.05], [4, 0.45], [3, 0.10], [4, 0.9]])
		Bodies._pass(x, x.home + Vector2(18 * d, 0), 0.12, Tween.TRANS_EXPO, Tween.EASE_OUT)
	await Bodies._till(b, v, 1.80)
	if b.skipping: return
	b.cam(f.lerp(land, 0.35) + Vector2(0, -one * 0.75), 1.24)
	await Bodies._till(b, v, 1.94)
	if b.skipping: return
	# the jaws
	Sound.sfx("chew", 0.0, 10.0)
	Sound.sfx("break", 0.0, 4.0)
	Sound.sfx("hit", 0.0, 5.0)
	b.shake(26)
	b.tick(1)
	var jaw := func() -> Vector2: return Blow.at(v, 6)
	_bite(b, f + Vector2(-20 * d, -80), d)
	for x: UnitView in line: if not x.dead: x.flash()
	for i in 4: b._later(0.10 + i * 0.15, func(): # and it shakes what it holds
		if b.skipping: return
		var way := 1.0 if i % 2 else -1.0
		Sound.sfx("chew", 0.15, 5.0)
		Sound.sfx("swing", 0.2, 1.0)
		b.shake(15)
		b.fx.burst("spark", jaw.call(), STAR.lightened(0.4), 9, 700, 0.6, 0.45, 600, true, 18)
		Grand.rocks(b, f + Vector2(60 * way, 4), 60.0, 2, 200.0)
		for x: UnitView in line: if not x.dead:
			Bodies._pass(x, x.home + Vector2((18 + 34.0 * way) * d, 0), 0.13, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
			b._scrape(x.position, way * d, 0.5))
	await Bodies._till(b, v, 2.76)
	if b.skipping: return
	Legends.veil(b, Color("010106"), 0.34, 0.25)
	b.cam(f.lerp(land, 0.40) + Vector2(0, -one * 1.35), 1.0)
	await Bodies._till(b, v, 2.88)
	if b.skipping: return
	# loose
	Sound.sfx("roar", 0.0, 9.0)
	Sound.sfx("rip", 0.0, 7.0)
	Sound.sfx("land_dark", 0.0, 6.0)
	Sound.sfx("crit", 0.0, 4.0)
	Legends.blink(b, Color("d8d0ff"), 0.24, 0.12)
	Blow.quake(b, f, w + 170.0, STAR, 1.25)
	var mouth: Vector2 = Blow.at(v, 6, 3.05)
	for i in 11: # torn up out of the floor, after its jaws
		var k := (i - 5) / 5.0
		Blow.claws(b, f + Vector2(k * (w * 0.5 + 60.0), 10.0 - 26.0 * (i % 2)), mouth + Vector2(k * 46.0, 60.0 + 30.0 * absf(k)), 1, 0.0, Color(STAR.lightened(0.15), 0.9), 15.0 - 6.0 * absf(k), 0.16 * k, 0.42 + 0.02 * (i % 3))
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "root"
		for k in 4: _star(b, x.chest(), mouth, 0.06 * k)
	await b.wait(0.04)
	_after(b, v, mouth)

## Where the teeth went in: the upper jaw rakes down, the lower one up, and they cross.
static func _bite(b: Control, p: Vector2, d: float) -> void:
	for s in [-1.0, 1.0]: for k in 5:
		var x := (k - 2) * 54.0
		Blow.claws(b, p + Vector2((x - 46.0) * d, s * (128.0 - 9.0 * absf(k - 2.0))), p + Vector2((x + 40.0) * d, s * -26.0), 1, 0.0, Color(0.86, 0.80, 1.0, 1.0), 19.0 - 2.5 * absf(k - 2.0), 0.20 * s * d, 0.30)

## The light of one of them, that goes down its throat.
static func _star(b: Control, a: Vector2, z: Vector2, wait: float) -> void:
	b._later(0.001 + wait, func():
		if b.skipping: return
		var s: Sprite2D = b.fx.spr("spark", a, Color(STAR.lightened(0.5), 1.0), Vector2(0.22, 0.22), Vector2(0.10, 0.10), 0.62)
		var side := Vector2(randf_range(-120, 120), randf_range(-160, 20))
		s.create_tween().tween_method(func(u: float): s.position = a.lerp(z, u) + side * sin(u * PI), 0.0, 1.0, 0.58).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))

static func _after(b: Control, v: UnitView, mouth: Vector2) -> void:
	await b.wait(0.2)
	v.sprite.trailing = false
	b._later(0.36, func(): if not b.skipping: b.fx.spr("glow", mouth, Color(STAR, 0.9), Vector2(0.9, 0.9), Vector2(0.1, 0.1), 0.35))
	await Bodies._till(b, v, 3.75)
	if not b.skipping and not v.dead: Bodies._pass(v, v.home, 0.90, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	await Blow.close(b, v, 4.96)
