class_name Vorgath
## Vorgath, The Fire I Kept From You. The fire he has held in his breast all these years goes down his arm into the blade.
## He walks to them, brings the saw edge down among them, and hauls it back: the teeth tear the floor open and the fire comes up under all of them.

static func saw(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var fire := Color("ff6a1e")
	var pale := Color("ffc07a")
	Legends.veil(b, Color("0c0302"), 0.46, 0.5)
	v._stop()
	v.aura.visible = false
	v.pulled = true
	v.z_index = 1
	v.sprite.trail_color = Color(1.0, 0.42, 0.12)
	b._moved = true
	b._walks = true
	b.plain = true # steel, stone and his own fire; no rings of light
	var show := func(q: float): if not b.skipping and v.sprite.anim != "defeat": v.sprite.hold(int(q), "big")
	var move := func(from: float, to: float, dur: float, how := Tween.TRANS_SINE, end := Tween.EASE_IN_OUT): v.sprite.create_tween().tween_method(show, from, to + 0.9, dur).set_trans(how).set_ease(end)
	var tip := func() -> Vector2: return v.position + v.sprite.point(2)
	var chest := func() -> Vector2: return v.position + Vector2(30 * d, -v.tall * 0.62)
	b.cam(v.home + Vector2(100 * d, -200), 1.24)
	# it beats in him, twice, and he holds it down
	move.call(0.0, 23.0, 0.95, Tween.TRANS_LINEAR)
	for i in 2: b._later(0.12 + i * 0.34, func():
		if b.skipping: return
		Sound.sfx("heavy", 0.0, -8.0 + i * 4.0)
		b.shake(4 + i * 4)
		_flame(b, chest.call(), Color(1.0, 0.45, 0.12, 0.95), Vector2.ONE * 0.5, Vector2.ONE * (1.7 + i * 0.7), 0.0, 0.40)
		b.fx.burst("spark", chest.call(), pale, 7 + i * 5, 340, 0.7, 0.34, -260, true, 20)
		b.fx.burst("smoke", chest.call(), Color(0.30, 0.22, 0.22, 0.55), 3, 90, 0.7, 0.6, -60, true, 16, false))
	# embers are drawn in to him from all round, and the floor splits under his feet
	for i in 34: b._later(i * 0.022, func():
		if b.skipping: return
		var c: Vector2 = chest.call()
		var from := c + Vector2.from_angle(randf() * TAU) * randf_range(150.0, 300.0)
		var s: Sprite2D = b.fx.spr("glow", from, Color(1.0, randf_range(0.4, 0.7), 0.12, 0.9), b.fx.one(0.10), b.fx.one(0.24), 0.30)
		s.z_index = 3
		s.create_tween().tween_property(s, "position", c, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))
	for i in 2: b._later(0.30 + i * 0.28, func():
		if b.skipping: return
		Sound.sfx("rock", 0.1, -5.0 + i * 3.0)
		Bodies._tread(b, v.position + Vector2(20 * d, 8), 170 + i * 60, fire, 0.45 + i * 0.2))
	await b.wait(0.72)
	if b.skipping: return
	# and lets it go, into the steel
	Sound.sfx("ult", 0.0, -6.0)
	for i in 14: b._later(i * 0.028, func(): if not b.skipping: Bodies._run_down(b, chest.call(), v.position + v.sprite.point(0).lerp(v.sprite.point(2), randf()), pale))
	# from here to the end of the stroke the whole edge burns, hotter as it goes, and lights his face and wings
	var brand := Brand.light(b, v, fire)
	brand.z_index = 3
	brand.create_tween().tween_property(brand, "heat", 1.0, 0.45)
	brand.create_tween().tween_property(brand, "heat", 1.7, 1.2).set_delay(0.9)
	for i in 42: b._later(i * 0.08, func():
		if b.skipping or v.dead: return
		var mid: Vector2 = (v.position + v.sprite.point(0)).lerp(tip.call(), 0.55)
		_flame(b, mid, Color(1.0, 0.36, 0.06, 0.30), Vector2(2.2, 2.2), Vector2(1.6, 2.6), 30.0, 0.22)
		_flame(b, chest.call() + Vector2(14 * d, -v.tall * 0.14), Color(1.0, 0.42, 0.08, 0.34), Vector2(1.3, 1.3), Vector2(1.0, 1.5), 20.0, 0.22))
	await b.wait(0.30)
	if b.skipping: return
	# two strides, and the floor gives under each
	var line := Bosses._lined(foes, d)
	var stand := Vector2(Bodies._front(foes, d) - 215.0 * d, f.y + 18.0)
	b.cam(f.lerp(stand, 0.5) + Vector2(0, -175), 1.04)
	move.call(24.0, 43.0, 0.84, Tween.TRANS_LINEAR)
	var from := v.position
	Bodies._pass(v, from.lerp(stand, 0.52), 0.36, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
	await b.wait(0.36)
	if b.skipping: return
	Sound.sfx("rock", 0.08, 0.0)
	b.shake(13)
	Bodies._tread(b, v.position + Vector2(40 * d, 8), 240, fire, 0.8)
	Bodies._pass(v, stand, 0.40, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
	await b.wait(0.42)
	if b.skipping: return
	Sound.sfx("rock", 0.05, 3.0)
	b.shake(18)
	Bodies._tread(b, v.position + Vector2(48 * d, 8), 300, fire, 1.0)
	for x: UnitView in line: if not x.dead: x.guard("brace")
	# up, over his head, wings and all
	Sound.sfx("wind", 0.0, -2.0)
	move.call(44.0, 53.0, 0.46, Tween.TRANS_QUAD, Tween.EASE_OUT)
	b.cam(f.lerp(stand, 0.5) + Vector2(0, -215), 1.0)
	for i in 6: b._later(0.10 + i * 0.07, func(): if not b.skipping: b.fx.burst("spark", tip.call(), pale, 5, 260, 0.6, 0.30, -200, true, 14))
	await b.wait(0.66)
	if b.skipping: return
	# down among them
	v.sprite.trailing = true
	v.sprite.play("big", 44.0, false, 53)
	Sound.sfx("swing", 0.0, 7.0)
	await b.wait(0.10)
	if b.skipping: return
	v.sprite.trailing = false
	show.call(57.0)
	var bite := Vector2(maxf(tip.call().x * d, (Bodies._front(foes, d) + 40.0 * d) * d) * d, f.y + 16)
	Sound.sfx("heavy", 0.0, 6.0)
	Sound.sfx("break", 0.0, 1.0)
	b.shake(30)
	b._clash(bite + Vector2(0, -40), d, 1.6)
	b.tick(0) # the edge itself is the first number
	Grand.crater(b, bite, 430, fire, 2.0)
	Grand.rocks(b, bite, 190, 9, 280)
	b.fx.burst("spark", bite, Color("ffe0b0"), 26, 940, 0.8, 0.46, 800, true, 24)
	for x: UnitView in line: if not x.dead:
		x.flash()
		_stagger(x, d, 46.0, 0.0)
		b._scrape(x.position, d, 0.6)
	b.cam(f + Vector2(-20 * d, -135), 1.13)
	move.call(57.0, 63.0, 0.34)
	# the teeth are in. He takes hold, and for a moment nothing gives
	for i in 4: b._later(0.10 + i * 0.09, func():
		if b.skipping: return
		b.shake(6 + i * 2)
		Sound.sfx("block", 0.14, -2.0)
		b.fx.burst("spark", bite + Vector2(randf_range(-24, 24), 0), pale, 7, 620, 0.5, 0.30, 900, true, 16))
	await b.wait(0.56)
	if b.skipping: return
	# he saws it back
	Sound.sfx("blades", 0.0, 6.0)
	Sound.sfx("slash", 0.0, 4.0)
	Sound.sfx("roar", 0.0, 2.0)
	Legends.veil(b, Color("080101"), 0.30, 0.2)
	v.sprite.trailing = true
	move.call(64.0, 73.0, 0.42, Tween.TRANS_QUAD, Tween.EASE_IN)
	Bodies._pass(v, stand - Vector2(58 * d, 0), 0.46, Tween.TRANS_QUAD, Tween.EASE_IN)
	var far := Vector2(bite.x + (w * 0.5 + 170.0) * d, f.y + 14)
	var ends := Bodies._split(b, Vector2(stand.x + 40.0 * d, f.y + 26), far, w)
	for x: UnitView in line: if not x.dead:
		_stagger(x, d, 24.0, 0.04)
		_stagger(x, -d, 18.0, 0.22)
	for i in 12: b._later(i * 0.034, func():
		if b.skipping: return
		b.shake(10 + i)
		var p := far.lerp(Vector2(stand.x + 80.0 * d, f.y + 20), i / 11.0)
		b.fx.burst("spark", p, pale, 9, 760, 0.6, 0.36, 800, true, 18)
		Grand.rocks(b, p, 70, 2, 130 + i * 9)
		if i % 3 == 0: Sound.sfx("rock", 0.14, -4.0))
	await b.wait(0.44)
	if b.skipping: return
	# and the fire comes up out of the wound, under all of them at once
	v.sprite.trailing = false
	brand.out(0.5)
	Sound.sfx("heavy", 0.0, 8.0)
	Sound.sfx("break", 0.0, 5.0)
	Sound.sfx("ult", 0.0, 0.0)
	b.shake(46)
	Legends.blink(b, Color("ff8a30"), 0.18, 0.14)
	SpiritStrike.great_blow(b, f + Vector2(0, -90), pale, 34.0)
	for i in ends.size(): b._later(i * 0.016, func():
		if b.skipping: return
		var p: Vector2 = ends[i]
		var s := Vector2(280.0, 400.0 + 150.0 * (i % 2))
		Legends.light(b.back if i % 2 else b.fx, "magma", p - Vector2(0, s.y * 0.5 - 8), s, Color("e8481a"), 0.90)
		Grand.rocks(b, p, 100, 3, 340)
		b.fx.burst("spark", p, Color("ffb060"), 10, 860, 0.9, 0.52, 560, true, 26)
		if i % 2 == 0: b.fx.burst("smoke", p, Color(0.34, 0.24, 0.22, 0.7), 3, 240, 0.9, 1.1, -70, true, 42, false))
	Grand.dust(b, f + Vector2(0, 20), w * 1.3, 5, 0.36, Color(0.50, 0.36, 0.32), 1.0)
	Bosses._strike(b, foes, f, fire, "land_rock", 320)
	_after(b, v, show)

## Rocked off their feet and back again.
static func _stagger(x: UnitView, way: float, far: float, delay: float) -> void:
	var at := x.home
	var t := x.create_tween()
	t.tween_interval(delay + randf() * 0.06)
	t.tween_property(x, "position", at + Vector2(far * way, randf_range(-6.0, 6.0)), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(x, "position", at, 0.12).set_trans(Tween.TRANS_SINE)

## One tongue of fire, drawn over him: it lifts off and thins away.
static func _flame(b: Control, p: Vector2, c: Color, from: Vector2, to: Vector2, rise: float, dur := 0.24) -> void:
	var s: Sprite2D = b.fx.spr("glow", p, c, b.fx.one(1.0) * from, b.fx.one(1.0) * to, dur)
	s.z_index = 3
	s.create_tween().tween_property(s, "position:y", p.y - rise, dur)

## He stands over what he did, breathing, and only then goes back.
static func _after(b: Control, v: UnitView, show: Callable) -> void:
	await b.wait(0.55)
	if not b.skipping and not v.dead:
		v.sprite.create_tween().tween_method(show, 73.0, 81.9, 0.46)
		await b.wait(0.80)
	if not b.skipping and not v.dead:
		v.sprite.create_tween().tween_method(show, 81.0, 87.9, 0.40)
		await b.wait(0.42)
	if b.skipping and not v.dead:
		v.settle()
		v.idle()
	v.sprite.trailing = false
	v.z_index = 0
	b._walks = false
