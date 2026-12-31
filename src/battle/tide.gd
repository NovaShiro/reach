class_name Tide
## The Wave That Eats the Stars, Every Light at Once. The sea goes out before it comes in: the floor runs away from under their feet towards it. It draws itself up, higher than it
## ever stands, and hangs there; it breaks over them, goes on over them, and what comes back out takes every star it has eaten with it.

const DEEP := Color("4a3cb0")
const FOAM := Color("d8d0ff")

static func breaks(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("03030c"), 0.40, Color(0.75, 0.70, 1.0))
	var line := Bosses._lined(foes, d)
	var field := Rect2(f.x - 1050, f.y - 210, 2100, 400)
	var sea := SpiritStrike.light(b.back, "flood", field, DEEP, 4.4, {"source": Vector2((v.home.x - field.position.x) / field.size.x, 0.5), "moon": -4.0, "opening": 0.20})
	b.cam(v.home.lerp(f, 0.35) + Vector2(0, -one * 1.9), 1.02)
	Sound.sfx("water", 0.0, 0.0)
	Sound.sfx("wind", 0.0, 2.0)
	# out
	for i in 14: b._later(0.20 + i * 0.075, func():
		if b.skipping: return
		var from := f + Vector2(randf_range(-0.7, 0.6) * w, randf_range(-60, 70))
		var s: Sprite2D = b.fx.spr("spark", from, Color(FOAM, 0.7), Vector2(0.55, 0.06), Vector2(0.9, 0.02), 0.6)
		s.create_tween().tween_property(s, "position:x", from.x - 360.0 * d, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		b._scrape(from, -d, 0.4))
	for i in line.size(): b._later(0.30 + i * 0.05, func():
		var x: UnitView = line[i]
		if b.skipping or x.dead: return
		x.guard("root")
		Bodies._pass(x, x.home + Vector2(-74.0 * d, 0), 1.15, Tween.TRANS_SINE, Tween.EASE_IN_OUT)) # it takes them along, heels and all
	await Bodies._till(b, v, 1.12)
	if b.skipping: return
	# up
	b.cam(v.home.lerp(f, 0.42) + Vector2(0, -one * 2.3), 0.94)
	Sound.sfx("roar", 0.0, 5.0)
	Sound.sfx("ult", 0.0, -2.0)
	Sound.sfx("water", 0.0, 5.0)
	for i in 10: b._later(i * 0.05, func():
		if b.skipping: return
		b.shake(5 + i)
		b.fx.burst("smoke", v.position + Vector2(randf_range(-1.2, 1.2) * one, -20), Color(0.55, 0.50, 0.85, 0.5), 3, 260, 0.6, 0.6, 420, true, 40, false)
		var star := v.position + Vector2(randf_range(-0.8, 0.9) * one, -randf_range(1.0, 3.6) * one) # the ones it has swallowed
		b.fx.spr("spark", star, Color(1.0, 0.86, 0.6, 0.95), Vector2(0.05, 0.05), Vector2(0.34, 0.34), 0.9))
	for x: UnitView in line: b._later(0.20 + randf() * 0.12, func(): if not b.skipping and not x.dead: x.guard("guard"))
	await Bodies._till(b, v, 1.90)
	if b.skipping: return
	# and over
	var over := Vector2(Bodies._front(foes, d) - one * 1.25 * d, f.y + 10.0)
	Bodies._pass(v, over, 0.45, Tween.TRANS_QUAD, Tween.EASE_IN)
	b.cam(f + Vector2(-60 * d, -185), 1.06)
	Sound.sfx("wind", 0.0, 7.0)
	v.z_index = 1
	await Bodies._till(b, v, 2.33)
	if b.skipping: return
	Sound.sfx("water", 0.0, 10.0)
	Sound.sfx("heavy", 0.0, 8.0)
	b.shake(44)
	_sheets(b, f, w, d, 1.0)
	Blow.land(b, line, 0, d, 0.8, "guard", 0.05, 90.0)
	# it goes on over them
	await Bodies._till(b, v, 2.40)
	if b.skipping: return
	Bodies._pass(v, over + Vector2((w * 0.42 + 40.0) * d, 0), 0.36, Tween.TRANS_QUAD, Tween.EASE_OUT)
	for i in 6: b._later(i * 0.045, func(): if not b.skipping: _sheet(b, f + Vector2((-0.4 + i * 0.2) * w * d + 60.0 * d, 14.0), 0.62 + randf() * 0.3))
	await Bodies._till(b, v, 2.62)
	if b.skipping: return
	Sound.sfx("water", 0.0, 6.0)
	b.shake(26)
	Blow.land(b, line, 1, d, 0.9, "brace", 0.04, 120.0)
	# back out, with everything it has eaten
	await Bodies._till(b, v, 2.78)
	if b.skipping: return
	Legends.veil(b, Color("02020a"), 0.30, 0.18)
	Bodies._pass(v, over + Vector2(-80.0 * d, 0), 0.55, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	var stars: Array = []
	for i in 16: stars.append(f + Vector2(randf_range(-0.62, 0.62) * w, -randf_range(0, 260)))
	for p: Vector2 in stars: b._later(randf() * 0.12, func(): if not b.skipping: b.fx.spr("spark", p, Color(1.0, 0.88, 0.62, 1.0), Vector2(0.1, 0.1), Vector2(0.6, 0.6), 0.24))
	await Bodies._till(b, v, 2.98)
	if b.skipping: return
	Legends.blink(b, Color("fff0d8"), 0.30, 0.16)
	for p: Vector2 in stars: Legends.light(b.fx, "starhit", p, Vector2.ONE * randf_range(130, 260), Color("c8b8ff"), 0.45, {"air": 1.0, "strength": 0.8})
	Blow.quake(b, f, w + 160.0, Color("b8a8ff"), 1.15)
	_sheets(b, f, w, d, 1.25)
	Sound.sfx("crit", 0.0, 4.0)
	Sound.sfx("land_light", 0.0, 6.0)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "guard"
	if is_instance_valid(sea): sea.create_tween().tween_property(sea, "modulate:a", 0.0, 1.0)
	_leaves(b, v)

static func _sheet(b: Control, p: Vector2, k: float) -> void:
	var s := Vector2(260.0, 420.0) * k
	Legends.light(b.fx, "spout", p - Vector2(0, s.y * 0.5 - 6), s, DEEP.lightened(0.1), 0.85)
	b.fx.burst("spark", p + Vector2(0, -20), FOAM, 6, 700 * k, 0.45, 0.5, 1300, true, 60 * k)

static func _sheets(b: Control, f: Vector2, w: float, d: float, k: float) -> void:
	for i in 5: b._later(i * 0.025, func(): if not b.skipping: _sheet(b, f + Vector2((i - 2) * (w * 0.24 + 30.0) * d, randf_range(-14, 22)), k * randf_range(0.75, 1.15)))
	b.fx.burst("smoke", f, Color(0.60, 0.56, 0.90, 0.5), int(9 * k), 460, 0.7, 1.0, 260, true, w * 0.5, false)

static func _leaves(b: Control, v: UnitView) -> void:
	await Bodies._till(b, v, 3.36)
	v.z_index = 0
	if not b.skipping and not v.dead:
		Bodies._pass(v, v.home, 0.80, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		Sound.sfx("water", 0.0, -2.0)
	await Blow.close(b, v, 4.96)
