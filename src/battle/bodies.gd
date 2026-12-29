class_name Bodies
## Great blows fought with the whole body: the pictures come from tools/models/big.js, and the times below are the moments of that movement.
## No two may be built alike. One shears, one goes under the floor, one takes to the air, one runs straight through.

## It begins to move. Returns how large one measure of its body is on the field.
static func _start(b: Control, v: UnitView, dark: Color, a: float, trail: Color) -> float:
	Legends.veil(b, dark, a)
	v._stop()
	v.pulled = true
	b._moved = true # so it goes home afterwards
	v.sprite.trail_color = trail
	v.sprite.play("big", 24.0, false)
	return v.sprite.scale.y * float(v.sprite.sheet.ppm)

static func _go(v: UnitView, to: Vector2, dur: float, trans := Tween.TRANS_SINE, ease := Tween.EASE_IN_OUT) -> void:
	v._stop()
	v._mv = v.create_tween()
	v._mv.tween_property(v, "position", to, dur).set_trans(trans).set_ease(ease)

## Thrown off their feet, turning over once a little.
static func _toss(x: UnitView, d: float, h: float, up: float, hold: float, down: float) -> void:
	Legends.lift(x, h, up, hold, down)
	var t := x.sprite.create_tween()
	t.tween_property(x.sprite, "rotation", 0.5 * d * (-1.0 if x.sprite.scale.x < 0 else 1.0), up).set_ease(Tween.EASE_OUT)
	t.tween_interval(maxf(0.001, hold))
	t.tween_property(x.sprite, "rotation", 0.0, down)

# ---- The Harvester: Harvest Home ----
## A rush on four legs, four cuts from either side as it goes through the rows, and then both blades shut on the whole field like shears.
static func shears(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ffc050")
	var d: float = b._dir
	var one := _start(b, v, Color("0c0702"), 0.5, Color(1.0, 0.72, 0.28))
	var edge := Vector2(f.x - (w * 0.5 + one * 1.5) * d, f.y + 34)
	var deep := Vector2(f.x - one * 1.25 * d, f.y + 44)
	b.cam(f.lerp(v.home, 0.35) + Vector2(0, -170), 0.97)
	Sound.sfx("roar", 0.0, -4.0)
	await b.wait(0.26)
	if b.skipping: return
	_go(v, edge, 0.34, Tween.TRANS_QUAD, Tween.EASE_IN)
	for i in 5: Legends.soon(b, i * 0.07, func():
		Sound.sfx("tap", 0.12, 2.0)
		Bosses._break(b, v.position + Vector2(randf_range(-90, 90), 8), 90, 1))
	await b.wait(0.30)
	if b.skipping: return
	v.sprite.trailing = true
	var line := Bosses._lined(foes, d)
	b.cam(f + Vector2(-60 * d, -150), 1.03)
	for i in 4: # right, left, and both ways back up
		if b.skipping: return
		Sound.sfx("slash", 0.1, 2.0)
		Sound.sfx("wind", 0.0, -5.0)
		b.shake(8 + i * 2)
		_go(v, edge.lerp(deep, (i + 1) / 4.0), 0.2, Tween.TRANS_QUAD, Tween.EASE_OUT)
		for q in line.size():
			if (q + i) % 2 == 1 and line.size() > 2: continue
			var x: UnitView = line[q]
			Legends.soon(b, q * 0.02, func():
				Bosses._cut(b, x, c, [0.5, -0.5, -0.8, 0.8][i])
				b.fx.burst("petal", x.chest(), Color("e8b850"), 9, 420, 0.9, 0.7, 420, true, 50)
				Bosses._nudge(x, Vector2(18 * d, 0), 0.06, 0.14))
		await b.wait(0.23)
	if b.skipping: return
	# it stands up on its hind legs, blades wide, and what is burning in its belly climbs into them
	v.sprite.trailing = false
	Sound.sfx("roar", 0.0, 1.0)
	b.cam(f.lerp(v.position, 0.5) + Vector2(0, -200), 0.95)
	b.fx.gather(v.position + Vector2(0, -one * 1.9), v.position, c, 0.34)
	for x: UnitView in foes: Bosses._nudge(x, Vector2((f.x - x.home.x) * 0.3, 0), 0.4, 0.5) # the stalks are drawn together
	await b.wait(0.29)
	if b.skipping: return
	v.sprite.trailing = true
	await b.wait(0.05)
	# shut
	b.cam(f + Vector2(0, -150), 1.08)
	Sound.sfx("blades", 0.0, 4.0)
	Sound.sfx("heavy", 0.0, 0.0)
	b.shake(22)
	for s: float in [-1.0, 1.0]:
		var q := Legends.light(b.fx, "slash", f + Vector2(0, -95), Vector2(w * 1.3 + 320, 400), c, 0.5)
		q.rotation = 0.42 * s
		if s < 0: q.scale.x = -1
	for x: UnitView in foes:
		x.flash()
		Later._press(x, 0.8, 0.05)
	Grand.dust(b, f + Vector2(0, 20), w * 1.2, 5, 0.34, Color(0.8, 0.68, 0.45), 0.8)
	await b.wait(0.12)
	if b.skipping: return
	v.sprite.trailing = false
	for i in 2: # and it grinds them together
		Sound.sfx("blades", 0.1, -4.0)
		b.shake(9)
		for x: UnitView in foes: b.fx.burst("spark", x.chest(), c.lightened(0.4), 5, 420, 0.6, 0.3, 700, true, 30)
		await b.wait(0.11)
		if b.skipping: return
	v.sprite.trailing = true
	Legends.soon(b, 0.2, func(): v.sprite.trailing = false)
	for x: UnitView in foes:
		var side := signf(x.home.x - f.x) if absf(x.home.x - f.x) > 12 else d
		Bosses._nudge(x, Vector2(58 * side, 0), 0.1, 0.4)
		b.fx.burst("petal", x.chest(), Color("f0c050"), 22, 760, 1.0, 1.0, 460, true, 60)
	Bosses._strike(b, foes, f, c, "land_cut", 380)

## Sea water thrown up: a dark sheet of it, white only where it breaks.
static func _wash(b: Control, p: Vector2, wide: float, high: float, up := 0.13, down := 0.3, host: Node = null) -> void:
	var s := Vector2(wide * 1750.0, high * 1150.0)
	Legends.light(host if host else b.back, "spout", p - Vector2(0, s.y * 0.5 - 6), s, Color("3a98a8"), (up + down) * 2.0)
	b.fx.burst("smoke", p + Vector2(0, -20), Color(0.55, 0.78, 0.82, 0.55), 4, 300, wide * 3.4, 0.6, 420, true, wide * 240, false)
	b.fx.burst("spark", p + Vector2(0, -20), Color("c8f0f4"), 7, 900 * high + 240, 0.4, 0.7, 1300, true, wide * 260)

# ---- The Harbour Swallower: Three Harbours Deep ----
## It goes down through the floor. Two masts come across the stone. Then it is under them with its mouth open; it shuts, falls back where it came from, and spits them out.
static func swallow(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	await _swallow(b, v, foes, f, w)
	for x: UnitView in foes: if not x.dead: x.modulate.a = 1.0

static func _swallow(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("3fa8c8")
	var d: float = b._dir
	var one := _start(b, v, Color("00060c"), 0.6, Color(0.4, 0.9, 1.0))
	var pool := v.home + Vector2(one * 1.4 * d, 6)
	var under := f + Vector2(0, 46)
	b.cam(f.lerp(v.home, 0.5) + Vector2(0, -170), 0.94)
	Sound.sfx("roar", 0.0, -2.0)
	await b.wait(0.42)
	if b.skipping: return
	Legends.light(b.back, "whirl", pool, Vector2(one * 5.4, one * 1.9), c, 1.0)
	await b.wait(0.36)
	if b.skipping: return
	# in
	Sound.sfx("water", 0.0, 4.0)
	b.shake(18)
	for i in 5: _wash(b, pool + Vector2((i - 2) * one * 0.75, 10), 0.24, 0.52 - 0.08 * absf(i - 2), 0.12, 0.36)
	_wash(b, pool + Vector2(0, 26), 0.42, 0.34, 0.12, 0.4, b.fx)
	for x: UnitView in foes: Legends.soon(b, 0.1, func(): Legends.lift(x, 16, 0.06, 0.0, 0.12))
	await b.wait(0.36)
	if b.skipping: return
	# the masts come across the floor
	b.cam(f.lerp(v.home, 0.25) + Vector2(0, -130), 1.0)
	v.position = pool + Vector2(-one * 0.6 * d, 20)
	_go(v, under, 0.52, Tween.TRANS_QUAD, Tween.EASE_IN)
	Legends.soon(b, 0.18, func(): Legends.light(b.back, "whirl", f + Vector2(0, 12), Vector2(w * 1.25 + 220, w * 0.42 + 80), c, 1.5))
	for i in 7: Legends.soon(b, 0.04 + i * 0.065, func():
		_wash(b, v.position + Vector2(-one * 0.5 * d, 12), 0.16, 0.16 + i * 0.015, 0.08, 0.3, b.fx)
		b.shake(3 + i)
		if i % 2 == 0: Sound.sfx("water", 0.1, -8.0))
	for x: UnitView in foes: # the floor pulls them in
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_interval(0.22)
		x._mv.tween_property(x, "position", x.home.lerp(f, 0.62) + Vector2(0, 8), 0.44).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(0.62)
	if b.skipping: return
	# up
	Sound.sfx("roar", 0.0, 4.0)
	Sound.sfx("water", 0.0, 4.0)
	b.shake(26)
	b.cam(f + Vector2(0, -230), 0.95)
	for i in 7: _wash(b, f + Vector2((i - 3) * w * 0.16, 14), 0.26, 0.62 - 0.09 * absf(i - 3), 0.14, 0.45)
	Bosses._break(b, under, w * 0.9, 7)
	for x: UnitView in foes:
		x.flash()
		Legends.lift(x, one * 2.6, 0.24, 0.6, 0.05)
	await b.wait(0.17)
	if b.skipping: return
	for x: UnitView in foes: x.create_tween().tween_property(x, "modulate:a", 0.0, 0.12)
	await b.wait(0.19)
	if b.skipping: return
	# shut
	Sound.sfx("heavy", 0.0, 5.0)
	b.shake(30)
	SpiritStrike.shock(b, under, w * 1.5, c, 0.6)
	b.fx.burst("spark", under + Vector2(0, -one * 3.4), Color("d8fff8"), 26, 820, 0.8, 0.5, 900, true, 90)
	for i in 2:
		await b.wait(0.15)
		if b.skipping: return
		Sound.sfx("heavy", 0.1, -5.0)
		b.shake(12)
	# back into its own water
	await b.wait(0.04)
	b.cam(f.lerp(v.home, 0.62) + Vector2(0, -190), 0.95)
	Sound.sfx("wind", 0.0, 2.0)
	_go(v, v.home, 0.52, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	Legends.lift(v, 64, 0.26, 0.02, 0.24)
	for x: UnitView in foes: x._stop()
	await b.wait(0.52)
	if b.skipping: return
	Sound.sfx("water", 0.0, 3.0)
	Sound.sfx("rock")
	b.shake(24)
	for i in 5: _wash(b, v.home + Vector2((i - 2) * one * 0.9, 12), 0.26, 0.4 - 0.05 * absf(i - 2), 0.1, 0.4)
	Grand.dust(b, v.home, one * 5, 5, 0.36, Color(0.55, 0.7, 0.76), 0.8)
	await b.wait(0.12)
	if b.skipping: return
	# and out with all of it
	Sound.sfx("roar", 0.0, 3.0)
	b.cam(f.lerp(v.home, 0.3) + Vector2(0, -150), 1.0)
	var hot := [Legends.light(b.fx, "torrent", f, Vector2(10, 10), Color("3a98a8"), 0.74)]
	var land := f + Vector2(w * 0.3 * d, -50)
	b.create_tween().tween_method(func(_u: float): if is_instance_valid(hot[0]): Legends.aim(hot[0], v.position + v.sprite.point(0), land, 430.0), 0.0, 1.0, 0.72)
	for i in 12: Legends.soon(b, i * 0.045, func(): # it is a flood, not a beam: it throws spray all the way
		var p := (v.position + v.sprite.point(0)).lerp(land, randf_range(0.1, 1.0))
		b.fx.burst("smoke", p, Color(0.5, 0.78, 0.86, 0.6), 4, 260, 0.9, 0.5, 500, true, 50, false)
		b.fx.burst("spark", p, Color("c8f4ff"), 6, 420, 0.4, 0.5, 900, true, 60))
	var lips := v.position + v.sprite.point(0)
	var line := Bosses._lined(foes, d)
	for i in line.size():
		var x: UnitView = line[i]
		var go := 0.03 + (line.size() - 1 - i) * 0.03
		x.position = lips + Vector2(0, x.tall * 0.4)
		Legends.soon(b, go, func():
			x.modulate.a = 1.0
			x._stop()
			x._mv = x.create_tween()
			x._mv.tween_property(x, "position", x.home, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			_toss(x, d, 46, 0.12, 0.0, 0.12))
	await b.wait(0.3 + line.size() * 0.02)
	if b.skipping: return
	for i in 5: _wash(b, f + Vector2((i - 2) * w * 0.22, 18), 0.3, 0.42 - 0.05 * absf(i - 2), 0.1, 0.4)
	Bosses._strike(b, foes, f, c.lightened(0.3), "land_ice", 400)

# ---- The Forge Dragon: Somebody Else's Fire ----
## It takes off, hangs in the air before them, and draws one long breath across the whole line. It lands, and everything it lit goes up.
static func breath(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ff6a1e")
	var d: float = b._dir
	var one := _start(b, v, Color("0c0301"), 0.5, c)
	var hang := Vector2(f.x - (w * 0.5 + one * 2.6) * d, lerpf(v.home.y, f.y, 0.5) + 10)
	if (hang.x - v.home.x) * d < 0.0: hang.x = v.home.x
	var down := hang + Vector2(one * 0.8 * d, 10)
	b.cam(f.lerp(v.home, 0.45) + Vector2(0, -200), 0.95)
	Sound.sfx("roar", 0.0, -4.0)
	await b.wait(0.44)
	if b.skipping: return
	# off the ground
	Sound.sfx("wind", 0.0, 4.0)
	b.shake(14)
	Grand.dust(b, v.home, one * 6, 7, 0.4, Color(0.62, 0.52, 0.48), 0.9)
	Bosses._break(b, v.home, one * 3, 4)
	var own: Vector2 = v.sprite.scale
	var far := v.sprite.create_tween() # further off while it flies, so that all of it stays in sight
	far.tween_property(v.sprite, "scale", own * 0.76, 0.5).set_trans(Tween.TRANS_SINE)
	far.tween_interval(1.86)
	far.tween_property(v.sprite, "scale", own, 0.13)
	Legends.lift(v, 66, 0.5, 1.7, 0.17)
	_go(v, hang, 0.9)
	for i in 3: Legends.soon(b, 0.36 + i * 0.57, func():
		Sound.sfx("wind", 0.0, -2.0)
		for x: UnitView in foes: Bosses._nudge(x, Vector2(9 * d, 0), 0.12, 0.3))
	await b.wait(0.62)
	if b.skipping: return
	# in
	for i in 24: # sparks run into its mouth
		Legends.soon(b, i * 0.015, func():
			var maw := v.position + v.sprite.point(0)
			var s: Sprite2D = b.fx.spr("spark", maw + Vector2.from_angle(randf() * TAU) * randf_range(120, 230), Color(1.0, 0.6, 0.22), b.fx.one(0.2), b.fx.one(0.6), 0.2)
			s.create_tween().tween_property(s, "position", maw, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))
	await b.wait(0.45)
	if b.skipping: return
	# out: from the nearest of them to the furthest
	Sound.sfx("fire", 0.0, 4.0)
	Sound.sfx("roar", 0.0, 3.0)
	b.cam(f + Vector2(-40 * d, -150), 1.0)
	var pour := 0.9
	var jets := [Legends.light(b.fx, "stream", f, Vector2(10, 10), c, pour + 0.12, {"solid": 0.8, "spread": 0.22, "white": 0.25}), Legends.light(b.fx, "stream", f, Vector2(10, 10), Color("ffc860"), pour + 0.08, {"solid": 0.35, "spread": 0.16, "white": 0.8})]
	var near := f.x - w * 0.62 * d
	var wide := w * 1.24 * d
	var state := {"n": 0, "hit": {}}
	b.create_tween().tween_method(func(u: float):
		var e := u * u * (3.0 - 2.0 * u)
		var p := Vector2(near + wide * e, f.y + 16 * sin(u * 9.0))
		for i in 2: if is_instance_valid(jets[i]): Legends.aim(jets[i], v.position + v.sprite.point(2), p + Vector2(20 * d, 6), 210.0 - i * 95.0)
		if int(u * 16) > int(state.n):
			state.n = int(u * 16)
			b.fx.burst("flame", p, c, 9, 460, 0.9, 0.7, -160, true, 46)
			b.fx.burst("spark", p, Color("ffd890"), 6, 640, 0.6, 0.5, 700, true, 30)
			b.shake(7)
			var ember: Sprite2D = b.fx.spr("glow", p + Vector2(0, 10), Color(c, 0.85), Vector2(1.6, 0.5), Vector2(3.4, 0.9), 1.5) # the floor stays alight
			ember.reparent(b.back)
			for k in 3: Legends.soon(b, 0.15 + k * 0.2, func(): b.fx.burst("flame", p + Vector2(randf_range(-30, 30), 6), c, 3, 170, 0.6, 0.6, -220, true, 30))
			if int(state.n) % 4 == 0: Sound.sfx("fire", 0.1, -4.0)
		for x: UnitView in foes:
			if state.hit.has(x) or (p.x - x.home.x) * d < 0.0: continue
			state.hit[x] = true
			x.flash()
			Bosses._nudge(x, Vector2(44 * d, 0), 0.12, 0.4)
			Legends.boom(b, x.chest(), 260, c, 0.5)
			b.fx.burst("flame", x.chest(), c, 14, 520, 1.0, 0.8, -120, true, 50), 0.0, 1.0, pour)
	for q in jets: q.create_tween().tween_property(q, "modulate:a", 0.0, 0.09).set_delay(pour - 0.06)
	await b.wait(pour - 0.34)
	if b.skipping: return
	_go(v, v.position + Vector2(0, 70), 0.38, Tween.TRANS_SINE, Tween.EASE_IN_OUT) # sinks as the breath runs out, so its head stays in the picture
	await b.wait(0.38)
	if b.skipping: return
	# it folds its wings and drops
	b.cam(f.lerp(v.position, 0.4) + Vector2(0, -225), 0.95)
	_go(v, down, 0.32, Tween.TRANS_QUAD, Tween.EASE_IN)
	await b.wait(0.24)
	if b.skipping: return
	Sound.sfx("wind", 0.0, 3.0)
	await b.wait(0.13)
	if b.skipping: return
	Sound.sfx("heavy", 0.0, 5.0)
	b.shake(28)
	Bosses._break(b, down, one * 4, 7)
	SpiritStrike.shock(b, down, one * 8, c, 0.6)
	Grand.dust(b, down, one * 6, 6, 0.44, Color(0.68, 0.52, 0.45), 0.9)
	for x: UnitView in foes: Legends.lift(x, 26, 0.07, 0.0, 0.12)
	# what it lit goes up, one after another
	var line := Bosses._lined(foes, d)
	for i in line.size():
		Legends.soon(b, 0.1 + i * 0.045, func():
			var x: UnitView = line[i]
			Legends.light(b.fx, "blast", x.home + Vector2(0, -90), Vector2(380, 420), c, 0.6)
			b.fx.burst("flame", x.home, c, 16, 700, 1.2, 0.8, -300, true, 40)
			Sound.sfx("fire", 0.1, -3.0)
			_toss(x, d, 62, 0.12, 0.04, 0.16))
	await b.wait(0.16 + line.size() * 0.045)
	if b.skipping: return
	Bosses._strike(b, foes, f, c, "land_fire", 380)

# ---- The Guardian: The Silence Answers ----
## It rears, runs through them and out of sight. It comes back the other way with its head down and the dead herd beside it. Then it stands still, and puts down one hoof.
static func gallop(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	await _gallop(b, v, foes, f, w)
	v.modulate.a = 1.0

static func _gallop(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("b48cff")
	var d: float = b._dir
	var one := _start(b, v, Color("05060a"), 0.62, Color(0.72, 0.55, 1.0))
	var lane := f.y + 30
	var out := Vector2(f.x + (w * 0.5 + one * 5.0) * d, lane)
	b.cam(f.lerp(v.home, 0.4) + Vector2(0, -190), 0.95)
	Sound.sfx("wind", 0.0, -3.0)
	b.fx.gather(v.chest(), v.home, c, 0.4)
	await b.wait(0.54)
	if b.skipping: return
	Sound.sfx("roar", 0.0, 0.0)
	await b.wait(0.2)
	if b.skipping: return
	Sound.sfx("heavy", 0.0, 0.0)
	b.shake(16)
	Bosses._break(b, v.home + Vector2(one * d, 6), 220, 4)
	# through them
	_go(v, out, 0.78, Tween.TRANS_QUAD, Tween.EASE_IN)
	v.sprite.trailing = true
	_hooves(b, v, 0.74, c)
	_ridden(b, v, foes, v.home.x, out.x, 0.78, true, func(x: UnitView):
		Bosses._cut(b, x, c, -0.7 * d)
		_toss(x, d, 84, 0.16, 0.05, 0.2)
		Bosses._nudge(x, Vector2(40 * d, 0), 0.16, 0.36)
		b.shake(10)
		Sound.sfx("hit", 0.1, 2.0))
	await b.wait(0.76)
	if b.skipping: return
	v.sprite.trailing = false
	v.modulate.a = 0.0
	await b.wait(0.14)
	if b.skipping: return
	# and back, not alone
	var turn := Vector2(out.x, lane + 8)
	v._stop()
	v.position = turn
	v.create_tween().tween_property(v, "modulate:a", 1.0, 0.08)
	b.cam(f + Vector2(0, -160), 1.0)
	Sound.sfx("dark", 0.0, 2.0)
	for i in 4:
		var y: float = [-62, 52, -34, 24][i]
		var e := Legends.double(b, v, turn + Vector2((90 + i * 95) * d, y + v.sprite.position.y), Color(0.9, 0.75, 2.0, 0.0))
		e.scale = v.sprite.scale * [0.74, 0.8, 0.7, 0.84][i]
		e.z_index = 1 if y > 0 else 0
		e.play("big", 24.0, false, 40 + i * 2)
		var t := e.create_tween().set_parallel()
		t.tween_property(e, "modulate:a", 0.62, 0.1)
		t.tween_property(e, "position:x", v.home.x + 40 * d, 0.66).set_delay(i * 0.03)
		t.tween_property(e, "modulate:a", 0.0, 0.16).set_delay(0.5)
		t.chain().tween_callback(e.queue_free)
	v._mv = v.create_tween()
	v._mv.tween_property(v, "position", v.home.lerp(turn, 0.12), 0.72)
	v._mv.tween_property(v, "position", v.home, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	v.sprite.trailing = true
	_hooves(b, v, 0.7, c)
	_ridden(b, v, foes, turn.x, v.home.lerp(turn, 0.12).x, 0.72, false, func(x: UnitView):
		Bosses._cut(b, x, c, 0.6 * d)
		_toss(x, -d, 120, 0.2, 0.1, 0.22)
		Bosses._nudge(x, Vector2(-46 * d, 0), 0.2, 0.4)
		b.shake(14)
		Sound.sfx("crit", 0.1, 0.0))
	await b.wait(0.74)
	if b.skipping: return
	v.sprite.trailing = false
	Sound.sfx("rock", 0.0, -4.0)
	Grand.dust(b, v.home + Vector2(-40 * d, 6), 420, 5, 0.36, Color(0.6, 0.55, 0.75), 0.9)
	b.cam(f.lerp(v.home, 0.4) + Vector2(0, -170), 0.96)
	await b.wait(0.6)
	if b.skipping: return
	# nothing at all, and then one hoof
	var hush := ColorRect.new()
	hush.color = Color(0.02, 0.01, 0.05, 0.0)
	hush.size = Vector2(4000, 2000)
	hush.position = Vector2(-2000, -600)
	hush.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.back.add_child(hush)
	var h := hush.create_tween()
	h.tween_property(hush, "color:a", 0.6, 0.22)
	h.tween_interval(0.14)
	h.tween_property(hush, "color:a", 0.0, 0.3)
	h.tween_callback(hush.queue_free)
	await b.wait(0.42)
	if b.skipping: return
	var hoof := v.home + Vector2(one * 1.0 * d, 8)
	SpiritStrike.shock(b, hoof, w * 2.6, c, 0.8)
	Bosses._break(b, hoof, 200, 4)
	Sound.sfx("heavy", 0.0, 4.0)
	b.shake(14)
	await b.wait(0.12)
	if b.skipping: return
	for x: UnitView in foes: # every wound opens
		var at := x.home + Vector2(0, -x.tall * 0.42)
		for s: float in [-1.0, 1.0]: Legends._scar(b, at - Vector2(120 * s, 80), at + Vector2(120 * s, 80), 7, 0.3)
		Legends.light(b.back, "plume", x.home + Vector2(0, -130), Vector2(220, 340), c, 0.7)
	Bosses._strike(b, foes, f, c, "land_dark")

## Dust under every beat of a gallop.
static func _hooves(b: Control, v: UnitView, dur: float, c: Color) -> void:
	for i in int(dur / 0.09):
		Legends.soon(b, i * 0.09, func():
			Bosses._break(b, v.position + Vector2(randf_range(-50, 50), 6), 110, 1)
			if i % 2 == 0:
				Sound.sfx("rock", 0.15, -9.0)
				v.sprite.ghost(Color(c, 0.5), 0.2))

## Calls hit for everyone at the moment it reaches them.
static func _ridden(b: Control, _v: UnitView, foes: Array, from: float, to: float, dur: float, gaining: bool, hit: Callable) -> void:
	for x: UnitView in foes:
		var u := clampf((x.home.x - from) / (to - from), 0.0, 1.0)
		Legends.soon(b, maxf(0.0, dur * (sqrt(u) if gaining else u) - 0.05), func(): if not b.skipping: hit.call(x))
