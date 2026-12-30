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
	if x.thrown: return
	Bosses._nudge(x, Vector2.ZERO, 0.01, 0.01) # whatever moved them before ends here
	Legends.lift(x, h, up, hold, down)
	if x.falls(): x.sprite.hold(2, "fall") # off their feet
	var t := x.sprite.create_tween()
	x.loose.append(t)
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

# ---- The Forged Dragon: Somebody Else's Fire ----
## It never leaves its place. It digs in its claws and breathes the fire of the whole hall into one ball in front of its teeth, four pulls, each deeper;
## it presses it together, takes it into its mouth, shuts its teeth on it, and lets it go through all of them. Then it draws itself together and gives them the rest.
static func breath(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ff6a1e")
	var d: float = b._dir
	var one := _start(b, v, Color("0b0301"), 0.42, Color(1.0, 0.50, 0.16))
	var stand := v.home
	# between its jaws: the sheets know the line of the upper jaw, the opening lies under it
	var jaws := func(drop: float, out := 0.5, when := -1.0) -> Vector2: # when: at that moment of the movement, not now
		var root := v.sprite.point(0, when)
		var along := v.sprite.point(2, when) - root
		return v.position + root + along * out - along.normalized().orthogonal() * d * drop * one
	b.cam(f.lerp(v.home, 0.52) + Vector2(0, -290), 0.85)
	Sound.sfx("roar", 0.0, -5.0)
	# a spark catches on the tip of its nose
	await _till(b, v, 0.42)
	if b.skipping: return
	# it gathers
	Sound.sfx("dark", 0.0, 2.0)
	var full := one * 1.05 # half the width of the ball at its largest
	var ball: ColorRect = Legends.light(b.fx, "bombcore", v.chest(), Vector2(4, 4), c, 3.75)
	var now := {"p": Vector2.ZERO, "r": 0.0, "ball": ball}
	var nose := func() -> Vector2: return jaws.call(0.0, 1.25)
	var hold := func() -> Vector2: # it is born on the nose and moves away as it grows: there is always air between it and the face
		var s: float = v.sprite._t / 24.0
		return (nose.call() as Vector2) + Vector2(d, -0.42).normalized() * (now.r * 1.12 + one * 0.75 * smoothstep(0.70, 2.90, s))
	now.p = hold.call()
	var grow := v.create_tween()
	grow.tween_method(func(_u: float):
		var s: float = v.sprite._t / 24.0
		var press := smoothstep(3.10, 3.78, s)
		var g := 0.05 * smoothstep(0.42, 0.75, s)
		g += 0.95 * pow(smoothstep(0.75, 3.10, s), 0.85) # without a pause, and never smaller again until it is pressed
		now.r = maxf(1.0, full * g * (1.0 + 0.03 * sin(s * 44.0) * g) * lerpf(1.0, 0.27, press) * (1.0 + 0.10 * sin(s * 70.0) * press))
		if s < 3.12: now.p = (now.p as Vector2).lerp(hold.call(), 0.35)
		var mouth: Vector2 = jaws.call(0.42)
		# it stays up there and shrinks to the very place where the jaws are going to close; from then on it is in the mouth
		var at: Vector2 = (now.p as Vector2).lerp(jaws.call(0.62, 0.12, 3.88 * 24.0), press).lerp(jaws.call(0.62, 0.12), smoothstep(3.80, 3.88, s))
		if not is_instance_valid(now.ball): return
		now.ball.size = Vector2.ONE * now.r / 0.44 * 2.0
		now.ball.pivot_offset = now.ball.size / 2.0
		now.ball.position = at - now.ball.size / 2.0
		now.ball.modulate.a = 1.0 - smoothstep(3.90, 3.95, s)
		now.ball.material.set_shader_parameter("crush", press), 0.0, 1.0, 3.75)
	Legends.light(b.fx, "innerfire", nose.call(), Vector2.ONE * one * 1.6, c, 0.4)
	await _till(b, v, 0.78)
	if b.skipping: return
	for x: UnitView in foes: # it draws them a little way in, and lets them go
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_property(x, "position", x.home + Vector2(-34 * d, 0), 2.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		x._mv.tween_property(x, "position", x.home, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in 4: # one breath, stronger and stronger
		Legends.soon(b, i * 0.56, func():
			Sound.sfx("wind", 0.0, -2.0 + i * 2)
			if i % 2: Sound.sfx("roar", 0.0, -8.0)
			for q in 34 + i * 4: Legends.soon(b, q * 0.56 / (34 + i * 4), func():
				var from: Vector2
				match q % 3:
					0: from = v.position + v.sprite.point(8) + Vector2(randf_range(-30, 30), randf_range(-24, 24))
					1: from = Vector2(f.x + randf_range(-0.65, 0.65) * w, f.y + randf_range(-20, 34))
					_: from = (now.p as Vector2) + Vector2.from_angle(randf() * TAU) * randf_range(170, 330)
				_falls_in(b, from, now, c, q % 4 == 1, one))
			for q in 3 + i: _joins(b, now, c, one * randf_range(0.13, 0.24), TAU * (q + randf() * 0.5) / (3 + i), one * randf_range(2.0, 3.0))
			var p: Vector2 = now.p
			for q in 1 + i / 2: Legends.soon(b, 0.06 + q * 0.09, func(): Legends.arc(b, now.p + Vector2(0, now.r * 0.96), Vector2(p.x + randf_range(-1.6, 1.6) * one, stand.y + randf_range(-10, 24)), Color("ff8a3a"), 120.0 + i * 20.0, 0.2))
			Grand.rocks(b, Vector2(p.x, stand.y + 10), one * 3.4, 2 + i, 120)
			var lit := Legends.light(b.back, "innerfire", Vector2(p.x, stand.y + 6), Vector2(one * (3.0 + i * 0.9), one * (0.8 + i * 0.1)), c, 0.60, {"power": 0.45 + 0.12 * i})
			lit.create_tween().tween_property(lit, "modulate:a", 0.0, 0.60))
	await _till(b, v, 3.12)
	if b.skipping: return
	# it shrinks, and he stretches up to it with his jaws wide
	var bite: Vector2 = jaws.call(0.62, 0.12, 3.88 * 24.0)
	Sound.sfx("wind", 0.0, 6.0)
	Sound.sfx("dark", 0.0, 5.0)
	for i in 3: Legends.soon(b, i * 0.13, func():
		var q := Legends.light(b.fx, "innerfire", (now.p as Vector2).lerp(bite, 0.4 + i * 0.25), Vector2.ONE * one * (5.8 - i), c, 0.42, {"power": 0.32})
		q.scale = Vector2.ONE * 1.25
		q.create_tween().tween_property(q, "scale", Vector2.ONE * 0.15, 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))
	b.cam(bite.lerp(f, 0.36) + Vector2(0, 10), 0.94)
	# into its mouth, and the teeth shut on it: nothing more is seen of it but what hisses out between them
	await _till(b, v, 3.95)
	if b.skipping: return
	Sound.sfx("hit", 0.0, 3.0)
	Sound.sfx("rock", 0.0, 2.0)
	Sound.sfx("wind", 0.0, 2.0)
	b.shake(18)
	var snout := func() -> Vector2: return (v.sprite.point(2) - v.sprite.point(0)).normalized()
	for i in 5: _vent(b, jaws.call(0.30, 0.1 + i * 0.28), (snout.call() as Vector2).rotated((i - 2) * 0.55), 0.8, one)
	for i in 40: Legends.soon(b, 0.03 + i * 0.023, func():
		var full_ := smoothstep(12.0, 38.0, i) # it can hardly hold it
		var side := randf_range(-0.9, 0.9)
		_vent(b, jaws.call(0.28, randf_range(0.05, 1.15), v.sprite._t + 2.2), (snout.call() as Vector2).rotated(side), 0.45 + 0.40 * full_, one)
		if i % 6 == 0: b.shake(3 + full_ * 14)
		if i % 11 == 5: Sound.sfx("wind", 0.1, -5.0 + full_ * 5.0))
	await _till(b, v, 5.05)
	if b.skipping: return
	# out: first a needle, then all of it
	Sound.sfx("roar", 0.0, 6.0)
	Sound.sfx("fire", 0.0, 4.0)
	b.cam(f.lerp(v.home, 0.40) + Vector2(0, -215), 0.91)
	var pour := 1.72
	var thick := one * 4.3
	now.flare = Legends.light(b.fx, "innerfire", v.position + v.sprite.point(0), Vector2.ONE * one * 3.6, c, pour, {"power": 0.85})
	now.beam = Legends.light(b.fx, "bombbeam", f, Vector2(10, 10), c, pour)
	var under: ColorRect = Legends.light(b.back, "innerfire", f + Vector2(w * 0.2 * d, 14), Vector2(w * 3.0, one * 2.4), c, pour + 0.6, {"power": 0.75})
	under.create_tween().tween_property(under, "modulate:a", 0.0, 0.7).set_delay(pour - 0.1)
	var pierce := v.create_tween()
	pierce.tween_method(func(u: float):
		if not is_instance_valid(now.beam): return
		var s: float = v.sprite._t / 24.0
		var m: Vector2 = jaws.call(0.34, 0.3)
		# it comes in along the floor and climbs into them
		var aimed := Vector2(f.x, f.y - lerpf(8.0, 96.0, smoothstep(5.10, 5.60, s)) - 10.0 * sin(u * TAU))
		var to := m + (aimed - m).normalized() * (absf(f.x - m.x) + w * 0.5 + 760.0)
		var push := exp(-pow((s - 6.12) / 0.17, 2.0)) # the second push
		var slack := smoothstep(5.50, 5.85, s) * (1.0 - smoothstep(5.90, 6.04, s))
		var k := thick * lerpf(0.20, 1.0, smoothstep(5.18, 5.28, s)) * (1.0 + 0.40 * push - 0.24 * slack)
		Legends.aim(now.beam, m, to, k)
		now.beam.material.set_shader_parameter("ratio", now.beam.size.x / k)
		if is_instance_valid(now.flare):
			now.flare.size = Vector2.ONE * one * (3.4 + 2.2 * push) * (1.0 - smoothstep(0.8, 1.0, u))
			now.flare.pivot_offset = now.flare.size / 2.0
			now.flare.position = m - now.flare.size / 2.0, 0.0, 1.0, pour)
	var line := Bosses._lined(foes, d)
	for i in 5: Legends.soon(b, 0.24 + i * 0.28, func(): b.tick(i)) # it hurts for as long as it burns; the sixth hit is the end of it
	var burnt := {"on": true}
	for i in 19: Legends.soon(b, 0.16 + i * 0.082, func():
		if not burnt.on: return
		b.shake(16)
		if i % 3 == 0: Sound.sfx("fire", 0.1, 1.0)
		if i % 3 == 1: Sound.sfx("heavy", 0.1, -4.0)
		for q in line.size():
			var x: UnitView = line[q]
			if x.dead: continue
			x.flash()
			x.position.x = x.home.x + (14 + i * 4.8) * d + randf_range(-6, 6)
			b.fx.burst("flame", Vector2(x.position.x, f.y + 8), c, 4, 560, 0.9, 0.5, -240, true, 60)
			if (q + i) % 3 == 0: b.fx.burst("spark", x.chest(), Color("ffd890"), 6, 900, 0.7, 0.4, 500, true, 44))
	for i in 2: # the blow, and the second push: each drives it back through the stone
		await _till(b, v, [5.21, 6.06][i])
		if b.skipping: return
		Sound.sfx("heavy", 0.0, 6.0)
		Sound.sfx("fire", 0.0, 6.0)
		if i: Sound.sfx("roar", 0.0, 4.0)
		b.shake(34 + i * 6)
		SpiritStrike.shock(b, v.position, one * (8 + i * 2), c, 0.6)
		Grand.dust(b, v.position + Vector2(-one * d, 0), one * 6, 5, 0.34, Color(0.60, 0.46, 0.40), 0.8)
		Bosses._break(b, v.position, one * 4, 6)
		_go(v, stand + Vector2(-one * [0.34, 0.66][i] * d, 0), 0.62, Tween.TRANS_QUAD, Tween.EASE_OUT)
	await _till(b, v, 6.70)
	if b.skipping: return
	# and what it went through goes up, one after the other
	burnt.on = false
	for q in line.size():
		var x: UnitView = line[q]
		Legends.soon(b, q * 0.035, func():
			Legends.light(b.fx, "blast", x.home + Vector2(20 * d, -100), Vector2(400, 440), c, 0.7)
			if x.dead: return
			_toss(x, d, 80, 0.12, 0.03, 0.2)
			Bosses._nudge(x, Vector2(96 * d, 0), 0.12, 0.5)
			b.fx.burst("smoke", x.home, Color(0.32, 0.25, 0.25, 0.7), 5, 260, 0.9, 1.0, -120, true, 60, false))
	for i in 7: Legends.soon(b, 0.16 + i * 0.09, func():
		b.fx.burst("smoke", v.position + v.sprite.point(0), Color(0.34, 0.28, 0.28, 0.7), 2, 90, 0.5, 0.9, -190, true, 12, false))
	await b.wait(0.12)
	if b.skipping: return
	Bosses._strike(b, foes, f, c, "land_fire")

## Steam in a hard jet from between its teeth, and smoke that hangs behind and climbs.
static func _vent(b: Control, p: Vector2, way: Vector2, k: float, one: float) -> void:
	for steam in [false, true]:
		var c := CPUParticles2D.new()
		c.texture = Db.tex("fx/smoke")
		c.position = p
		c.amount = 7 if steam else 2
		c.one_shot = true
		c.explosiveness = 0.85
		c.lifetime = 0.40 if steam else 0.90
		c.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		c.emission_sphere_radius = one * 0.06
		c.direction = way
		c.spread = 9.0 if steam else 40.0
		var v := one * (5.2 if steam else 1.3) * (0.6 + 0.6 * k)
		c.initial_velocity_min = v * 0.6
		c.initial_velocity_max = v
		c.damping_min = v * 2.2
		c.damping_max = v * 3.0
		c.gravity = Vector2(0, -one * (1.4 if steam else 4.6))
		c.angle_max = 360.0
		c.angular_velocity_min = -50.0
		c.angular_velocity_max = 50.0
		var s := (0.50 if steam else 0.95) * (0.7 + 0.5 * k)
		c.scale_amount_min = s * 0.55
		c.scale_amount_max = s
		var grow := Curve.new()
		grow.add_point(Vector2(0, 0.22))
		grow.add_point(Vector2(1, 1))
		c.scale_amount_curve = grow
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.07, 1.0])
		g.colors = PackedColorArray([Color(1.0, 0.72, 0.45, 0.0), Color(0.86, 0.76, 0.70, 0.42), Color(0.60, 0.57, 0.58, 0.0)] if steam else [Color(0.50, 0.36, 0.28, 0.0), Color(0.44, 0.38, 0.36, 0.34), Color(0.34, 0.31, 0.32, 0.0)])
		c.color_ramp = g
		b.fx.add_child(c)
		c.emitting = true
		var t := c.create_tween()
		t.tween_interval(c.lifetime * 1.6 + 0.2)
		t.tween_callback(c.queue_free)

## A small ball of the same stuff winds its way in and is swallowed by the large one.
static func _joins(b: Control, now: Dictionary, c: Color, r: float, turn: float, far: float) -> void:
	var o := {"q": Legends.light(b.back, "bombcore", now.p, Vector2.ONE * r * 4.5, c, 0.62, {"cells": 2.6, "hot": 1.0})}
	var go: Tween = o.q.create_tween()
	go.tween_method(func(u: float):
		var k := u * u
		var at: Vector2 = (now.p as Vector2) + Vector2.from_angle(turn + 2.6 * k) * Vector2(1.0, 0.72) * far * (1.0 - k)
		var s := Vector2.ONE * r * 4.5 * smoothstep(0.0, 0.3, u) * (1.0 - 0.35 * k)
		o.q.size = s
		o.q.position = at - s / 2.0, 0.0, 1.0, 0.60)

## One spark of it, dark or burning, on its way down the spiral into the ball.
static func _falls_in(b: Control, from: Vector2, now: Dictionary, c: Color, dark: bool, one: float) -> void:
	var tail := Line2D.new()
	tail.width = one * (0.12 if dark else 0.065) * randf_range(0.7, 1.3)
	tail.width_curve = Curve.new()
	tail.width_curve.add_point(Vector2(0, 0))
	tail.width_curve.add_point(Vector2(0.85, 1))
	tail.width_curve.add_point(Vector2(1, 0.2))
	tail.gradient = Gradient.new()
	tail.gradient.set_color(0, Color(0.55, 0.05, 0.01, 0.0))
	tail.gradient.set_color(1, Color(0.95, 0.26, 0.05, 0.9) if dark else Color(1.0, 0.72, 0.34, 0.95))
	tail.material = CanvasItemMaterial.new()
	tail.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	b.fx.add_child(tail)
	var arm := from - (now.p as Vector2)
	var turn := randf_range(0.9, 1.6)
	var go := tail.create_tween()
	go.tween_method(func(u: float):
		var line := PackedVector2Array()
		for i in 13: # drawn whole every time, so that it stays a curve however fast it goes
			var q := maxf(0.0, u - 0.17 * (1.0 - i / 12.0))
			var k := q * q
			line.append((now.p as Vector2) + arm.rotated(turn * k) * (1.0 - k * 0.98))
		tail.points = line
		tail.modulate.a = smoothstep(0.0, 0.25, u), 0.0, 1.0, randf_range(0.50, 0.72))
	go.tween_callback(tail.queue_free)

## Waits until its movement has reached this moment, so that what happens never drifts from what is drawn.
static func _till(b: Control, v: UnitView, t: float) -> void:
	var rest := t - v.sprite._t / 24.0
	if rest > 0.0 and not b.skipping: await b.wait(rest)

# ---- The Guardian: The Silence Answers ----
## It paws the ground and runs at them, heaves the whole line up on its antlers, wheels, and kicks them out of the air with both hind legs.
## Then it turns, stands to its full height and calls; and when its hooves come down the dead herd answers.
static func gallop(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	await _gallop(b, v, foes, f, w)
	v.sprite.trailing = false

static func _gallop(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("b48cff")
	var d: float = b._dir
	var one := _start(b, v, Color("05060a"), 0.36, Color(0.72, 0.55, 1.0))
	var lane := f.y + 26
	var near := Vector2(f.x - (w * 0.5 + one * 1.5) * d, lane)
	var deep := Vector2(f.x - (w * 0.10 + one * 1.0) * d, lane + 6)
	b.cam(f.lerp(v.home, 0.5) + Vector2(0, -185), 0.96)
	Sound.sfx("wind", 0.0, -4.0)
	# the hoof scrapes, twice
	for i in 2: Legends.soon(b, [0.24, 0.52][i], func():
		var hoof := v.home + Vector2(one * 0.62 * d, 8)
		Sound.sfx("rock", 0.1, -2.0)
		b.shake(5)
		b.fx.burst("smoke", hoof, Color(0.5, 0.46, 0.6, 0.7), 7, 260, 0.7, 0.8, -50, true, 46, false)
		b.fx.burst("spark", hoof, c, 8, 480, 0.6, 0.45, 600, true, 24)
		Grand.rocks(b, hoof + Vector2(-60 * d, 0), 70, 2, 70))
	await _till(b, v, 0.78)
	if b.skipping: return
	# at them
	Sound.sfx("roar", 0.0, 1.0)
	Sound.sfx("heavy", 0.0, -2.0)
	b.shake(12)
	Bosses._break(b, v.home + Vector2(-30 * d, 6), 190, 4)
	_go(v, near, 0.70, Tween.TRANS_QUAD, Tween.EASE_IN)
	b.cam(f + Vector2(-70 * d, -165), 1.0)
	_hooves(b, v, 0.68, c)
	await _till(b, v, 1.48)
	if b.skipping: return
	# under them
	_go(v, deep, 0.24, Tween.TRANS_QUAD, Tween.EASE_OUT)
	Grand.dust(b, v.position + Vector2(one * 0.9 * d, 8), 380, 5, 0.34, Color(0.6, 0.55, 0.75), 0.7)
	await _till(b, v, 1.62)
	if b.skipping: return
	# and up
	v.sprite.trailing = true
	Sound.sfx("wind", 0.0, 4.0)
	Sound.sfx("crit", 0.0, 0.0)
	b.shake(22)
	var line := Bosses._lined(foes, d)
	for i in line.size():
		Legends.soon(b, i * 0.018, func():
			var x: UnitView = line[i]
			x.flash()
			if i % 2 == 0: Bosses._cut(b, x, c, -1.15 * d)
			x._stop()
			x._mv = x.create_tween()
			x._mv.tween_property(x, "position", x.home + Vector2((16 - i * 6) * d, 0), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			var up := x.sprite.create_tween()
			up.tween_property(x.sprite, "position:y", x.base_y - 205 - (i % 3) * 34, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			up.tween_property(x.sprite, "position:y", x.base_y - 165 - (i % 3) * 30, 0.44).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			var over := x.sprite.create_tween()
			over.tween_property(x.sprite, "rotation", (1.0 + 0.16 * (i % 3)) * d * (-1.0 if x.sprite.scale.x < 0 else 1.0), 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT))
	b.cam(f + Vector2(-20 * d, -225), 0.99)
	await _till(b, v, 1.98)
	if b.skipping: return
	# it wheels
	v.sprite.trailing = false
	Sound.sfx("rock", 0.0, -3.0)
	_go(v, deep + Vector2(-one * 0.35 * d, 0), 0.24)
	Grand.dust(b, v.position, 300, 4, 0.3, Color(0.6, 0.55, 0.75), 0.6)
	await _till(b, v, 2.40)
	if b.skipping: return
	# both hind legs
	var kick := v.position + Vector2(one * 1.75 * d, -one * 1.65)
	Sound.sfx("hit", 0.0, 4.0)
	Sound.sfx("heavy", 0.0, 5.0)
	b.shake(30)
	Legends.light(b.back, "nova", kick, Vector2(560, 560), c, 0.4, {"strength": 0.6}) # behind them, so that the kick itself is seen
	b.fx.burst("spark", kick, Color(0.88, 0.8, 1.0), 26, 900, 0.8, 0.5, 500, true, 46)
	v.sprite.frozen = 0.05
	for i in line.size():
		var x: UnitView = line[i]
		x.flash()
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_property(x, "position", x.home + Vector2((120 + 14 * i) * d, 0), 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		x._mv.tween_interval(0.42)
		x._mv.tween_property(x, "position", x.home, 0.44).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var fall := x.sprite.create_tween()
		fall.tween_property(x.sprite, "position:y", x.base_y, 0.26 + 0.02 * i).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fall.parallel().tween_property(x.sprite, "rotation", TAU * d * (-1.0 if x.sprite.scale.x < 0 else 1.0), 0.26 + 0.02 * i)
		fall.tween_callback(func():
			x.sprite.rotation = 0.0
			b.fx.burst("smoke", x.position, Color(0.5, 0.46, 0.6, 0.7), 6, 260, 0.7, 0.7, -40, true, 50, false)
			Sound.sfx("rock", 0.15, -7.0))
	await _till(b, v, 2.74)
	if b.skipping: return
	# it turns to face them, and calls
	_go(v, near.lerp(deep, 0.15), 0.34)
	b.cam(f.lerp(near, 0.55) + Vector2(0, -250), 0.90)
	Legends.veil(b, Color("05060a"), 0.14)
	await _till(b, v, 3.18)
	if b.skipping: return
	Sound.sfx("roar", 0.0, 4.0)
	Sound.sfx("bell", 0.0, -2.0)
	for i in 3: Legends.soon(b, i * 0.10, func(): SpiritStrike.shock(b, v.position + Vector2(0, 6), one * (4.0 + i * 2.2), c, 0.55))
	await _till(b, v, 3.58)
	if b.skipping: return
	# down
	var hoof := v.position + Vector2(one * 0.8 * d, 8)
	Sound.sfx("heavy", 0.0, 6.0)
	Sound.sfx("dark", 0.0, 3.0)
	b.shake(28)
	Bosses._break(b, hoof, 300, 7)
	SpiritStrike.shock(b, hoof, one * 7, c, 0.7)
	b.cam(f + Vector2(-40 * d, -160), 0.98)
	# the herd
	for i in 8:
		var y: float = [-70, 40, -30, 66, 4, -88, 52, -48][i]
		Legends.soon(b, 0.02 + i * 0.055, func():
			var from := Vector2(f.x - (980 + (i % 3) * 60) * d, f.y + y)
			var e := Legends.double(b, v, from + Vector2(0, v.base_y), Color(0.86, 0.76, 1.22, 0.0))
			e.scale = v.sprite.scale * [0.66, 0.8, 0.72, 0.86, 0.76, 0.62, 0.82, 0.70][i]
			e.z_index = 1 if y > 0 else 0
			e.play("big", 24.0, false, 21)
			var run := e.create_tween().set_parallel()
			run.tween_property(e, "position:x", f.x + 1050 * d, 0.66)
			run.tween_property(e, "modulate:a", 0.72, 0.08)
			run.tween_property(e, "modulate:a", 0.0, 0.12).set_delay(0.54)
			run.chain().tween_callback(e.queue_free)
			for q in 5: Legends.soon(b, 0.08 + q * 0.1, func():
				if is_instance_valid(e): b.fx.burst("smoke", Vector2(e.position.x, f.y + y), Color(0.5, 0.42, 0.72, 0.6), 3, 190, 0.7, 0.6, -50, true, 60, false))
			if i % 2 == 0: Sound.sfx("rock", 0.15, -3.0))
	for i in line.size(): for k in 2:
		Legends.soon(b, 0.32 + i * 0.03 + k * 0.17, func():
			var x: UnitView = line[i]
			b.shake(9)
			Bosses._cut(b, x, c, (0.5 if k else -0.5) * d)
			_toss(x, d, 66, 0.07, 0.01, 0.09))
	await _till(b, v, 4.26)
	if b.skipping: return
	for x: UnitView in foes:
		Bosses._nudge(x, Vector2(52 * d, 0), 0.1, 0.45)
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

# ---- The Bell That Walks: Every House in Greyhaven ----
## It stands up, throws its roof back and rocks until the bell inside it speaks: three times, each louder.
## Then it whips the bell out over its teeth on the chain, down on its mouth in front of them, and that toll goes through everyone.
static func tolls(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("d9a45c")
	var d: float = b._dir
	var one := _start(b, v, Color("05040a"), 0.40, c)
	b._tail = 5.75 # it drags the bell home and shuts its mouth before anybody else moves
	var line := Bosses._lined(foes, -d) # the nearest first
	var rim := func(when := -1.0) -> Vector2: return v.position + v.sprite.point(0, when)
	b.cam(f.lerp(v.home, 0.55) + Vector2(0, -250), 0.90)
	# one sheet for every wave there will be
	var px := Vector2(2700, 1500)
	var corner := f.lerp(v.home, 0.5) + Vector2(0, -260) - px / 2.0
	var air: ColorRect = SpiritStrike.light(b.fx, "toll", Rect2(corner, px), c, 7.0, {"px": px})
	var speak := func(n: int, at: Vector2, k: float, far: float, dur: float):
		if not is_instance_valid(air): return
		b.fx.move_child(air, -1)
		var g := air.create_tween()
		g.tween_method(func(u: float): (air.material as ShaderMaterial).set_shader_parameter("w%d" % n, Vector4(at.x - corner.x, at.y - corner.y, 30.0 + far * u, k * (1.0 - smoothstep(0.55, 1.0, u)))), 0.0, 1.0, dur)
	Sound.sfx("rock", 0.0, 0.0)
	b.shake(6)
	Grand.dust(b, v.position, one * 4.0, 4, 0.22, Color(0.46, 0.42, 0.48), 0.7)
	await _till(b, v, 0.80)
	if b.skipping: return
	Sound.sfx("roar", 0.0, -3.0)
	b.shake(9)
	for i in 3: # three tolls
		await _till(b, v, [1.50, 2.30, 3.10][i])
		if b.skipping: return
		var k: float = [0.55, 0.85, 1.2][i]
		var at: Vector2 = rim.call()
		Sound.sfx("bell", 0.0, -5.0 + i * 4.0)
		Sound.sfx("heavy", 0.0, -9.0 + i * 4.0)
		b.shake(8 + i * 7)
		speak.call(i, at, k, 1500.0, 0.95)
		var glow: ColorRect = Legends.light(b.fx, "innerfire", at, Vector2.ONE * one * (1.8 + i * 0.5), c, 0.30, {"power": 0.40 + 0.10 * i})
		glow.create_tween().tween_method(func(u: float): # it stays with the bell, and dies as the bell swings back
			glow.position = (rim.call() as Vector2) - glow.size / 2.0
			glow.modulate.a = 1.0 - u, 0.0, 1.0, 0.28)
		for q in 5 + i * 3: b.fx.burst("spark", at + Vector2(randf_range(-0.4, 0.4) * one, 0), Color("ffd9a0"), 1, 380 + i * 90, 0.6, 0.5, 700, true, 14)
		for q in line.size(): # it reaches the nearest first
			var x: UnitView = line[q]
			Legends.soon(b, clampf(at.distance_to(x.chest()) / 1580.0, 0.0, 0.5), func():
				_reel(b, x, d, k)
				if (q + i) % 2 == 0: Grand.rocks(b, x.home + Vector2(0, 8), 190.0, 1 + i, 60.0 + 50.0 * i)
				b.fx.burst("smoke", x.home + Vector2(0, 8), Color(0.42, 0.38, 0.42, 0.45), 1 + i, 150, 0.6, 0.7, -30, true, 40, false))
	await _till(b, v, 3.40)
	if b.skipping: return
	# right back, with a groan
	Sound.sfx("wind", 0.0, 2.0)
	Sound.sfx("rock", 0.0, 2.0)
	b.cam(f.lerp(v.home, 0.48) + Vector2(0, -210), 0.94)
	await _till(b, v, 3.84)
	if b.skipping: return
	Sound.sfx("swing", 0.0, 4.0)
	Sound.sfx("roar", 0.0, 3.0)
	await _till(b, v, 4.10)
	if b.skipping: return
	# down on its mouth
	var foot := Vector2((rim.call(4.14 * 24.0) as Vector2).x, v.position.y + 26.0)
	Sound.sfx("bell", 0.0, 6.0)
	Sound.sfx("heavy", 0.0, 6.0)
	Sound.sfx("rock", 0.0, 4.0)
	b.shake(38)
	Bosses._break(b, foot, one * 3.0, 9)
	Grand.dust(b, foot, one * 5.0, 7, 0.34, Color(0.55, 0.47, 0.42), 0.9)
	SpiritStrike.shock(b, foot, one * 6.5, c, 0.5)
	for i in 3: Legends.soon(b, i * 0.05, func(): # the stones jump, further out each time
		Grand.rocks(b, foot, one * (2.6 + i * 1.8), 6, 150.0 - i * 30.0)
		Grand.dust(b, foot, one * (3.4 + i * 2.2), 4, 0.26, Color(0.50, 0.44, 0.42), 0.8))
	speak.call(3, foot + Vector2(0, -one * 0.4), 2.1, 1700.0, 0.80)
	Legends.soon(b, 0.16, func(): speak.call(0, foot + Vector2(0, -one * 0.4), 1.3, 1600.0, 0.85))
	Legends.soon(b, 0.34, func(): speak.call(1, foot + Vector2(0, -one * 0.4), 0.8, 1500.0, 0.90))
	var lit: ColorRect = Legends.light(b.back, "innerfire", foot, Vector2(one * 5.0, one * 1.5), c, 0.9, {"power": 0.9})
	lit.create_tween().tween_property(lit, "modulate:a", 0.0, 0.9)
	for x: UnitView in line: # off their feet, one after the other as it passes under them
		Legends.soon(b, clampf(foot.distance_to(x.home) / 2100.0, 0.03, 0.34), func():
			b.shake(20)
			Bosses._break(b, x.home, 220.0, 3)
			SpiritStrike.shock(b, x.home, 300.0, c, 0.5)
			if x.dead: return
			_toss(x, d, 118.0, 0.15, 0.05, 0.24)
			Bosses._nudge(x, Vector2(10.0 * d, 0), 0.16, 0.6))
	await _till(b, v, 4.10 + clampf(foot.distance_to(f) / 2100.0, 0.05, 0.34) + 0.10)
	if b.skipping: return
	Bosses._strike(b, foes, f, c, "land_rock")
	Legends.soon(b, 0.62, func(): Sound.sfx("rock", 0.0, -2.0))
	Legends.soon(b, 1.05, func():
		Sound.sfx("hit", 0.0, 2.0)
		b.shake(10))

## The sound goes through them: they are driven back, bend under it and shudder until it has passed.
static func _reel(b: Control, x: UnitView, d: float, k: float) -> void:
	if x.dead or b.skipping: return
	x._stop()
	x._mv = x.create_tween()
	x._mv.tween_method(func(u: float):
		var gone := 1.0 - pow(1.0 - minf(1.0, u * 4.0), 2.0)
		var come := smoothstep(0.45, 1.0, u)
		x.position = x.home + Vector2(d * (62.0 if x.coming == "brace" else 14.0) * k * gone * (1.0 - come) + sin(u * 74.0) * 7.0 * k * (1.0 - u), 0.0), 0.0, 1.0, 0.62)
	x._mv.tween_callback(func(): x.position = x.home)
	x.block(d, minf(1.0, k), false)
	var s := -1.0 if x.sprite.scale.x < 0 else 1.0
	var t := x.sprite.create_tween()
	t.tween_property(x.sprite, "rotation", 0.13 * k * d * s, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(x.sprite, "rotation", 0.0, 0.50).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

# ---- The Great Devourer: Starless Night ----
## It opens its jaws and swallows: the light of the room, the stars, and nearly all of them, down its throat and into its belly. It shuts its mouth, and there is nothing left to see but it.
## Its head rises from the first breath to the last; from up there it throws all of it straight into the sky, and it rains down on them.
static func devour(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("8a7cf0")
	var cold := [Color("2a1c70"), Color("6a58d8"), Color("dfe2ff")]
	var warm := [Color("5a2c14"), Color("c07838"), Color("ffe2b0")]
	var d: float = b._dir # the way it strikes
	var one := _start(b, v, Color("04030c"), 0.35, c)
	b._tail = 8.45 # and until they are back on their feet
	# the sheets know the line of its upper jaw; the way in lies under it
	var under := func(out: float, drop: float) -> Vector2:
		var root := v.sprite.point(4)
		var along := v.sprite.point(6) - root
		var shut := smoothstep(3.12, 3.30, v.sprite._t / 24.0) * (1.0 - smoothstep(4.06, 4.16, v.sprite._t / 24.0))
		return v.position + root + along * out - along.normalized().orthogonal() * d * drop * one * (1.0 - 0.6 * shut)
	var throat := func() -> Vector2: return under.call(-0.08, 0.36)
	var lips := func() -> Vector2: return under.call(0.92, 0.66)
	b.cam(f.lerp(v.home, 0.52) + Vector2(0, -295), 0.82)
	Sound.sfx("roar", 0.0, -6.0)
	await _till(b, v, 0.86)
	if b.skipping: return
	Sound.sfx("roar", 0.0, 1.0)
	b.shake(8)
	Legends.veil(b, Color("010007"), 0.9, 2.2) # the light goes first
	# they are dragged towards it, digging in their heels; it never lets up
	var held := {"on": true}
	for x: UnitView in foes:
		if x.dead: continue
		x._stop()
		var slow := randf_range(0.8, 1.15)
		var lean := -1.0 if x.sprite.scale.x < 0 else 1.0
		x._mv = x.create_tween()
		x._mv.tween_method(func(_u: float):
			if not held.on: return
			var s: float = v.sprite._t / 24.0
			var tug := smoothstep(1.0, 1.4, s)
			x.position = x.home + Vector2(-d * 190.0 * slow * pow(clampf((s - 1.0) / 2.3, 0.0, 1.0), 1.5) + sin(s * 57.0 + x.home.y) * 1.6 * tug, 0)
			x.sprite.rotation = d * lean * (0.11 + 0.02 * sin(s * 6.0 + x.home.x)) * tug, 0.0, 1.0, 2.5)
	await _till(b, v, 0.98)
	if b.skipping: return
	var n := 230
	for q in n: # the stars off the walls, and what lies on the floor, in one unbroken stream
		Legends.soon(b, 1.95 * pow(float(q) / n, 0.8), func():
			var from := Vector2(f.x + randf_range(-0.7, 0.7) * w + d * randf_range(-120, 520), f.y - randf_range(170, 660))
			if q % 4 == 0: from = Vector2(f.x + randf_range(-0.6, 0.6) * w, f.y + randf_range(-10, 40))
			_swallowed(b, from, lips, throat, one, warm if q % 5 == 0 else cold, q % 3 == 1)
			if q % 6 == 0: b.fx.spr("spark", from, Color(0.86, 0.88, 1.0), b.fx.one(0.9), b.fx.one(0.2), 0.3))
	for i in 12: Legends.soon(b, i * 0.18, func():
		if i % 3 == 0: Sound.sfx("wind", 0.0, 0.0 + i * 0.6)
		if i % 4 == 2: Sound.sfx("dark", 0.0, -4.0 + i * 0.6)
		for x: UnitView in foes: if not x.dead:
			b.fx.burst("smoke", Vector2(x.position.x + d * 26.0, x.home.y + 10), Color(0.40, 0.38, 0.50, 0.5), 2, 170, 0.5, 0.6, -20, true, 16, false)
			b.fx.burst("spark", Vector2(x.position.x + d * 14.0, x.home.y + 8), Color("cfc8ff"), 2, 300, 0.5, 0.35, 500, true, 8))
	await _till(b, v, 3.30)
	if b.skipping: return
	# shut
	Sound.sfx("hit", 0.0, 6.0)
	Sound.hush(0.85)
	b.shake(16)
	held.on = false
	for x: UnitView in foes: # nothing holds them any more, they stumble; and there is no light left to see them by
		x.sprite.create_tween().tween_property(x.sprite, "modulate", Color(0.10, 0.09, 0.16), 0.12)
		if x.dead: continue
		var here := x.position
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_property(x, "position", here.lerp(x.home, 0.35), 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		x.sprite.create_tween().tween_property(x.sprite, "rotation", 0.0, 0.3)
	Legends.veil(b, Color("010007"), 0.97, 0.08)
	await _till(b, v, 3.44)
	if b.skipping: return
	Sound.sfx("heavy", 0.0, -6.0) # down it goes
	for i in 2: # and its heart, twice: only its own belly lights up
		Legends.soon(b, 0.32 + i * 0.22, func():
			Sound.sfx("heavy", 0.0, -8.0 + i * 5.0)
			b.shake(4 + i * 6))
	await _till(b, v, 4.17)
	if b.skipping: return
	# it is looking straight up, and so that is where it all goes
	Sound.sfx("ult", 0.0, 3.0)
	Sound.sfx("roar", 0.0, 6.0)
	Sound.sfx("fire", 0.0, 0.0)
	b.shake(30)
	b.cam(f.lerp(v.home, 0.52) + Vector2(0, -430), 0.70)
	SpiritStrike.shock(b, v.position, one * 5.5, c, 0.6)
	Bosses._break(b, v.position, one * 2.6, 5)
	for x: UnitView in foes:
		x.sprite.create_tween().tween_property(x.sprite, "modulate", x._tint(), 0.25) # by the light of it they can see one another again
		if not x.dead: x.move_to(x.home, 0.7, Tween.TRANS_SINE)
	var tones := [Color("8a7cf0"), Color("b9b4ff"), Color("7f9cff"), Color("ffb878")]
	for i in 120:
		Legends.soon(b, i * 0.0062, func():
			var from: Vector2 = (throat.call() as Vector2).lerp(lips.call(), randf_range(0.1, 0.8))
			var way := ((lips.call() as Vector2) - (throat.call() as Vector2)).normalized().lerp(Vector2.UP, 0.55).normalized().rotated(randfn(0.0, 0.13))
			_falling(b, from, from + way * 1250.0, tones[i % 4], one * randf_range(0.55, 1.25), 0.32 + randf() * 0.20, Callable()))
	for i in 4: Legends.soon(b, i * 0.19, func(): b.shake(12))
	await _till(b, v, 4.98)
	if b.skipping: return
	# nothing. Then, very high up, they turn
	Sound.hush(0.45)
	b.cam(f.lerp(v.home, 0.34) + Vector2(0, -350), 0.80)
	for i in 34: Legends.soon(b, 0.05 + randf() * 0.5, func():
		var p := Vector2(f.x - d * 190.0 + randf_range(-0.8, 0.8) * w, f.y - randf_range(600, 800))
		b.fx.spr("spark", p, tones[i % 4].lightened(0.45), b.fx.one(0.1), b.fx.one(randf_range(0.5, 1.0)), 0.45))
	Legends.soon(b, 0.30, func(): Sound.sfx("wind", 0.0, 5.0))
	for x: UnitView in foes: # they see it, and up go their guards
		Legends.soon(b, 0.16 + randf() * 0.20, func(): if not x.dead: x.guard("guard"))
	await _till(b, v, 5.55)
	if b.skipping: return
	b.cam(f.lerp(v.home, 0.22) + Vector2(0, -235), 0.92)
	# the first few one by one, then all of them
	var alive := foes.filter(func(x: UnitView): return not x.dead)
	if alive.is_empty(): alive = foes
	var fall := func(to: Vector2, k: float, i: int, heavy: bool):
		var tone: Color = tones[i % 4]
		var from := to + Vector2(-d * randf_range(300, 350), -1120)
		_falling(b, from, to, tone, one * k * (1.5 if heavy else 1.25), 0.24, func():
			_starfall(b, to, tone, one * k, f, heavy)
			for x: UnitView in alive: # what strikes the ground beside them pushes at them, too
				var gap := ((x.position - to) * Vector2(1.0, 1.7)).length()
				if heavy and gap < 120.0: x.block(d, 0.35))
	const N := 54
	var turn := 0
	for i in N:
		var at := 1.02 * pow(float(i) / N, 0.62)
		if i % 4 == 1: # straight at one of them: it breaks on the raised weapon
			var x: UnitView = alive[turn % alive.size()]
			turn += 1
			Legends.soon(b, at, func():
				var to := x.shield()
				var tone: Color = tones[turn % 4]
				var k := one * randf_range(0.62, 0.78)
				_falling(b, to + Vector2(-d * 325.0, -1120), to, tone, k * 1.4, 0.24, func():
					if b.skipping: return
					var p := x.shield()
					x.block(d, 1.0)
					Legends.light(b.fx, "starhit", p - Vector2(0, k * 0.9), Vector2.ONE * k * 3.6, tone, 0.42, {"air": 1.0, "strength": 0.9})
					b.fx.burst("spark", p, tone.lightened(0.5), 9, 620, 0.55, 0.34, 700, true, 10)
					b.fx.burst("smoke", x.position + Vector2(0, 6), Color(0.40, 0.37, 0.48, 0.5), 2, 150, 0.45, 0.5, -10, true, 20, false)
					Sound.sfx("tap", 0.14, 3.0)
					b.shake(9)))
			continue
		Legends.soon(b, at, func():
			var to := Vector2(f.x + randf_range(-0.62, 0.62) * w, f.y + randf_range(-125, 62))
			var heavy := i % 9 == 0
			fall.call(to, randf_range(0.62, 0.80) if heavy else randf_range(0.30, 0.50), i, heavy))
	await _till(b, v, 6.78)
	if b.skipping: return
	# and the last one is the largest
	Sound.sfx("wind", 0.0, 8.0)
	var mid := f + Vector2(0, 16)
	_falling(b, mid + Vector2(-d * 330.0, -1120), mid, Color("9c90ff"), one * 3.4, 0.30, Callable())
	await b.wait(0.29)
	if b.skipping: return
	Legends.light(b.fx, "starhit", mid + Vector2(0, -one * 1.55), Vector2(one * 6.6, one * 6.2), Color("a89cff"), 0.85)
	SpiritStrike.shock(b, mid, one * 9.0, c, 0.75)
	Grand.crater(b, mid, w * 1.15, c, 1.2)
	Grand.rocks(b, mid, w * 0.9, 16, 300)
	Grand.dust(b, mid, w * 1.2, 8, 0.9, Color(0.36, 0.33, 0.48), 1.0, false)
	b.fx.burst("spark", mid, Color("dcd6ff"), 34, 900, 1.5, 0.45, 520, true, 130)
	for x: UnitView in foes: # it breaks through every guard
		x.knock(signf(x.home.x - mid.x) if absf(x.home.x - mid.x) > 70.0 and x.home.x * d > mid.x * d else d, randf_range(84.0, 120.0), b.fell)
	Bosses._strike(b, foes, f, c, "land_dark", 260.0)

## A star on its way from one point to another. k: how thick its light is.
static func _falling(b: Control, from: Vector2, to: Vector2, c: Color, k: float, dur: float, land: Callable) -> void:
	var s := Vector2(minf(k * 8.0, 900.0), k)
	var q := SpiritStrike.light(b.fx, "starfall", Rect2(from, s), c, dur + 0.12, {"long": s.x / s.y})
	q.pivot_offset = Vector2(s.x * 0.9, s.y / 2)
	q.rotation = (to - from).angle()
	q.position = from - q.pivot_offset
	q.scale.x = 0.05
	var t := q.create_tween()
	t.tween_property(q, "position", to - q.pivot_offset, dur)
	t.parallel().tween_property(q, "scale:x", 1.0, dur * 0.45) # it draws its wake out behind it
	if land.is_valid(): t.tween_callback(land)
	t.tween_property(q, "scale", Vector2(0.0, 0.5), 0.10) # and the wake runs into the ground after it

## One star comes down: how the ground takes it. What falls behind the fighters stays behind them.
static func _starfall(b: Control, p: Vector2, c: Color, k: float, f: Vector2, heavy: bool) -> void:
	if b.skipping: return
	var host: Node = Bosses._near(b, p, f + Vector2(0, 12))
	var s := k * (5.0 if heavy else 4.2)
	Legends.light(host, "starhit", p - Vector2(0, s * 0.25), Vector2(s, s), c, 0.62 if heavy else 0.48, {"strength": 1.0 if heavy else 0.85})
	var ember: Sprite2D = b.fx.spr("glow", p, Color(c, 0.55), Vector2(k / 60.0, k / 190.0), Vector2(k / 34.0, k / 110.0), 1.5) # the floor goes on glowing
	ember.reparent(b.back)
	b.fx.burst("smoke", p, Color(0.34, 0.31, 0.44, 0.45), 2, 130, 0.6, 0.6, -30, true, 14, false)
	b.fx.burst("spark", p, c.lightened(0.5), 3, 420, 0.9, 0.28, 620, true, 8)
	Sound.sfx("land_fire" if heavy else "hit", 0.14, -1.0 if heavy else -9.0)
	if not heavy: return
	b.shake(13)
	Grand.crater(b, p, 250.0, c, 0.9)
	Grand.rocks(b, p, 110.0, 4, 150)

## One of the things it swallows: it bends towards the open jaws, goes in between the teeth and thins to nothing down the throat.
static func _swallowed(b: Control, from: Vector2, lips: Callable, throat: Callable, one: float, hues: Array, thick: bool) -> void:
	var l := Line2D.new()
	l.width = one * (0.10 if thick else 0.055) * randf_range(0.7, 1.3)
	l.width_curve = Curve.new()
	l.width_curve.add_point(Vector2(0, 0))
	l.width_curve.add_point(Vector2(0.8, 1))
	l.width_curve.add_point(Vector2(1, 0.3))
	l.gradient = Gradient.new()
	l.gradient.set_color(0, Color(hues[0] as Color, 0.0))
	l.gradient.set_color(1, Color(hues[1] if thick else hues[2], 0.95))
	l.material = CanvasItemMaterial.new()
	l.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	b.fx.add_child(l)
	var side := randf_range(-1.0, 1.0)
	var t := l.create_tween()
	t.tween_method(func(u: float):
		var lip: Vector2 = lips.call()
		var deep: Vector2 = throat.call()
		var out := (lip - deep).normalized()
		var gate := lip + out.orthogonal() * side * one * 0.16 # between the teeth, not through them
		var front := gate + out * one * 1.5 + out.orthogonal() * side * one * 0.7 # it turns into line with the mouth first
		var pts := PackedVector2Array()
		for i in 15:
			var q := maxf(0.0, u * 1.22 - 0.22 * (1.0 - i / 14.0))
			q = minf(1.0, q)
			q = q * q
			if q < 0.80:
				var k := q / 0.80
				pts.append(from.lerp(front, k).lerp(front.lerp(gate, k), k))
			else: pts.append(gate.lerp(deep, (q - 0.80) / 0.20))
		l.points = pts
		l.modulate.a = smoothstep(0.0, 0.2, u) * (1.0 - smoothstep(0.90, 1.0, u)), 0.0, 1.0, randf_range(0.55, 0.78))
	t.tween_callback(l.queue_free)

# ---- Severin: Sentence Passed ----
## An execution, and all of it is him and the axe. He sinks, the axe goes into the ground behind him, and he runs, tearing a glowing furrow.
## He rips it up through them and they leave the ground. The swing goes on over his head; it comes down as they fall, and the ground splits under them.
static func sentence(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ff3a22")
	var d: float = b._dir
	Legends.veil(b, Color("140406"), 0.34, 0.4)
	v._stop()
	v.aura.visible = false # no fire about him, only what the axe strikes out of the ground
	v.pulled = true
	v.z_index = 1
	v.sprite.trail_color = Color(1.0, 0.24, 0.15)
	b._moved = true
	b._walks = true
	var show := func(q: float): if not b.skipping and v.sprite.anim != "defeat": v.sprite.hold(int(q), "big")
	var tip := func() -> Vector2: return v.position + v.sprite.point(2)
	b.cam(f.lerp(v.home, 0.72) + Vector2(0, -150), 1.10)
	# he sinks, and the axe bites
	v.sprite.create_tween().tween_method(show, 0.0, 7.9, 0.36)
	Sound.sfx("wind", 0.0, -6.0)
	await b.wait(0.29)
	if b.skipping: return
	Sound.sfx("heavy", 0.0, -3.0)
	Sound.sfx("rock", 0.1, -6.0)
	b.shake(7)
	var bite := Vector2(tip.call().x, v.position.y + 6)
	Grand.rocks(b, bite, 60, 3, 70)
	b.fx.burst("spark", bite, Color("ffb070"), 9, 460, 0.6, 0.35, 800, true, 16)
	await b.wait(0.20)
	if b.skipping: return
	# he runs
	var from := v.position
	var stand := Vector2(_front(foes, d) - 170.0 * d, f.y + 22.0)
	var run := 0.50
	Sound.sfx("roar", 0.0, -5.0)
	b.cam(f.lerp(stand, 0.5) + Vector2(0, -160), 1.06)
	v._mv = v.create_tween()
	v._mv.tween_property(v, "position", stand, run).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	v.sprite.create_tween().tween_method(func(q: float): show.call(8.0 + fmod(q, 12.0)), 0.0, 17.9, run)
	var scar := _scar(b, 0.75)
	var cut := func(): # what the edge leaves behind it
		var p := Vector2(tip.call().x, v.position.y + 6 + randf_range(-3, 3))
		for l: Line2D in scar: l.add_point(p)
		return p
	cut.call()
	var steps := int(run / 0.035)
	for i in steps: b._later((i + 1) * 0.035, func():
		if b.skipping: return
		var p: Vector2 = cut.call()
		b.fx.burst("spark", p, Color("ffc080"), 3, 380 + i * 22, 0.55, 0.32, 760, true, 8)
		if i % 2 == 0: b.fx.burst("smoke", p, Color(0.44, 0.36, 0.36, 0.5), 1, 90, 0.5, 0.5, -26, true, 10, false)
		if i % 4 == 1: Grand.rocks(b, p, 34, 1, 80)
		if i % 6 == 2:
			Sound.sfx("tap", 0.08, 4.0)
			Sound.sfx("rock", 0.15, -10.0)
			b.shake(5))
	await b.wait(run)
	if b.skipping: return
	# torn up through them
	v.sprite.play("big", 40.0, false, 20)
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 4.0)
	b.fx.burst("smoke", v.position + Vector2(30 * d, 4), Color(0.44, 0.38, 0.38, 0.6), 5, 260, 0.5, 0.8, -30, true, 30, false)
	await b.wait(0.085)
	if b.skipping: return
	cut.call()
	Sound.sfx("slash", 0.0, 3.0)
	Sound.sfx("land_cut", 0.0, 0.0)
	b.shake(16)
	b.cam(f + Vector2(-30 * d, -250), 1.0)
	_crescent(b, stand + Vector2(70 * d, -v.tall * 0.45), f + Vector2(40 * d, -330), d)
	var line := Bosses._lined(foes, d)
	for q in line.size():
		var x: UnitView = line[q]
		var late := q * 0.022
		b._later(late, func():
			if b.skipping or x.dead: return
			x.coming = "guard" # they will be driven down where they stand, not thrown back
			x.flash()
			_toss(x, d, 175.0 + (q % 3) * 34.0, 0.24, 0.31 - late, 0.11)
			b.fx.burst("spark", x.chest(), Color("ffc0a0"), 9, 620, 0.6, 0.4, 800, true, 22)
			Grand.rocks(b, x.home + Vector2(0, 6), 60, 2, 230))
	Grand.dust(b, f + Vector2(0, 16), w, 3, 0.26, Color(0.62, 0.50, 0.50), 0.8)
	await b.wait(0.14)
	if b.skipping: return
	# over his head, and it turns in his hands
	v.sprite.trailing = false
	v.sprite.create_tween().tween_method(show, 29.0, 33.4, 0.30)
	Sound.sfx("wind", 0.1, -5.0)
	await b.wait(0.31)
	if b.skipping: return
	# down
	v.sprite.play("big", 46.0, false, 33)
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 5.0)
	b.cam(f + Vector2(-40 * d, -120), 1.12)
	await b.wait(0.095)
	if b.skipping: return
	v.sprite.trailing = false
	show.call(38.0)
	var at := Vector2(tip.call().x, stand.y + 8)
	Sound.sfx("heavy", 0.0, 5.0)
	Sound.sfx("break", 0.0, 3.0)
	b.shake(30)
	b.fx.spr("glow", at, Color(1.0, 0.70, 0.48, 1.0), b.fx.one(0.5), b.fx.one(1.5), 0.16)
	Grand.crater(b, at, 430, c, 1.1)
	Grand.rocks(b, at, 150, 7, 250)
	b.fx.burst("spark", at, Color("ffc890"), 22, 900, 0.8, 0.5, 900, true, 26)
	var ends := _split(b, at, f + Vector2((w * 0.5 + 90) * d, 4), w)
	await b.wait(0.10)
	if b.skipping: return
	# it opens under them just as they strike it
	for i in ends.size(): b._later(i * 0.022, func():
		if b.skipping: return
		var p: Vector2 = ends[i]
		var s := Vector2(250.0, 330.0 + 90.0 * (i % 2))
		Legends.light(b.back if i % 2 else b.fx, "magma", p - Vector2(0, s.y * 0.5 - 8), s, Color("d8281a"), 0.66)
		Grand.rocks(b, p, 90, 3, 300)
		b.fx.burst("spark", p, Color("ff9a60"), 8, 760, 0.8, 0.5, 620, true, 24)
		if i % 2 == 0: b.fx.burst("smoke", p, Color(0.40, 0.30, 0.30, 0.7), 3, 220, 0.8, 1.0, -60, true, 40, false))
	Grand.dust(b, f + Vector2(0, 20), w * 1.2, 5, 0.36, Color(0.58, 0.44, 0.44), 0.95)
	Bosses._strike(b, foes, f, c, "land_rock", 300)
	_wrench(b, v, show)

## The axe stays where it struck; then he wrenches it free, and only then goes home.
static func _wrench(b: Control, v: UnitView, show: Callable) -> void:
	v.sprite.create_tween().tween_method(show, 38.0, 46.0, 0.50)
	await b.wait(0.56)
	if not b.skipping and not v.dead:
		v.sprite.create_tween().tween_method(show, 46.0, 57.0, 0.34)
		Sound.sfx("rock", 0.1, -8.0)
		await b.wait(0.36)
	if b.skipping and not v.dead: # skipped while he was at it
		v.settle()
		v.idle()
	v.z_index = 0
	b._walks = false

## A wound in the ground: black, red in the middle, and a thread of white heat. It cools and closes.
static func _scar(b: Control, k: float, stay := 1.9, glow := Color(0.92, 0.12, 0.05, 0.85), hot := Color(1.0, 0.80, 0.55, 1.0)) -> Array[Line2D]:
	var o: Array[Line2D] = []
	for q in [[26.0, Color(0.03, 0.01, 0.02, 0.92), false], [15.0, glow, true], [4.5, hot, true]]:
		var l := Line2D.new()
		l.width = q[0] * k
		l.default_color = q[1]
		l.joint_mode = Line2D.LINE_JOINT_BEVEL
		var thin := Curve.new()
		for e in [[0.0, 0.1], [0.12, 1.0], [0.85, 0.8], [1.0, 0.1]]: thin.add_point(Vector2(e[0], e[1]))
		l.width_curve = thin
		if q[2]:
			l.material = CanvasItemMaterial.new()
			l.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		b.back.add_child(l)
		o.append(l)
		var t := l.create_tween()
		t.tween_interval(stay * (0.55 if q[2] else 0.8))
		t.tween_property(l, "modulate:a", 0.0, 0.5)
		t.tween_callback(l.queue_free)
	return o

## The ground splits from one point to another, jagged, with side cracks. Returns the places where it is widest.
static func _split(b: Control, a: Vector2, z: Vector2, w: float) -> Array[Vector2]:
	var way := PackedVector2Array()
	for i in 15:
		var u := i / 14.0
		way.append(a.lerp(z, u) + Vector2(randf_range(-9, 9), (13.0 if i % 2 else -13.0) * randf_range(0.5, 1.2) * sin(minf(1.0, u * 4.0) * PI * 0.5)))
	var grow := func(line: PackedVector2Array, k: float, wait: float, dur: float) -> void:
		for l: Line2D in _scar(b, k):
			var t := l.create_tween()
			t.tween_interval(maxf(wait, 0.001))
			t.tween_method(func(u: float): l.points = line.slice(0, maxi(2, int(ceilf(u * line.size())))), 0.0, 1.0, dur)
	grow.call(way, 1.45, 0.0, 0.10)
	for i in range(2, 13):
		var side := -1.0 if i % 2 else 1.0
		var s := PackedVector2Array([way[i]])
		for k in 4: s.append(s[-1] + Vector2(signf(z.x - a.x) * randf_range(14, 40), side * randf_range(5, 17)))
		grow.call(s, 0.62, 0.02 + i * 0.007, 0.08)
	var o: Array[Vector2] = []
	for i in [2, 4, 6, 8, 10, 12]: o.append(way[i])
	return o

## What the rising edge throws ahead of it.
static func _crescent(b: Control, a: Vector2, z: Vector2, d: float) -> void:
	for i in 2:
		var q := Legends.light(b.fx, "slash", a, Vector2(620 - i * 130, 300 - i * 90), Color("ff3420") if i == 0 else Color("ffb090"), 0.34, {"bend": 0.9})
		q.rotation = (-0.95 if d > 0 else 0.95) + (PI if d < 0 else 0.0)
		q.create_tween().tween_property(q, "position", q.position + (z - a) * 0.8, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

static func _front(foes: Array, d: float) -> float:
	var x: float = foes[0].home.x
	for q: UnitView in foes: if q.home.x * d < x * d: x = q.home.x
	return x

# ---- The Lamp Carrier: The Road That Ends ----
## He is a guide, he does not fight. He lifts the lantern and there is no other light in the world. In the dark behind them
## black smoke boils up out of the ground, and as he draws the light down something crawls out of it for each of them and takes hold. Then his hand closes over the light.
static func lamp(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	v._stop()
	v.pulled = true
	b._walks = true
	v.aura.visible = false
	var show := func(q: float): if not b.skipping and v.sprite.anim != "defeat": v.sprite.hold(int(q), "big")
	var light := func() -> Vector2: return v.position + v.sprite.point(2)
	b.cam(f.lerp(v.home, 0.46) + Vector2(0, -205), 1.0)
	# he lifts it
	v.sprite.create_tween().tween_method(show, 0.0, 9.9, 0.52).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Sound.sfx("light", 0.0, -8.0)
	Legends.veil(b, Color("05030a"), 0.80, 0.55)
	var others: Array = b.views.filter(func(x): return x != v and not x in foes and not x.dead)
	for x: UnitView in others: x.sprite.create_tween().tween_property(x.sprite, "modulate", Color(0.24, 0.22, 0.34), 0.5)
	for x: UnitView in foes: x.sprite.create_tween().tween_property(x.sprite, "modulate", Color(1.12, 0.98, 0.80), 0.5)
	# the only light there is: about the lantern, on the ground, and on the air behind them
	var glow: Array[Sprite2D] = []
	for q in [["glow", b.fx, 0.55, Color(1.0, 0.72, 0.36, 0.75)], ["glow", b.back, 2.6, Color(1.0, 0.46, 0.14, 0.26)]]:
		var s := _light(q[1], q[0], q[3])
		s.scale = b.fx.one(q[2])
		glow.append(s)
	var pool := _light(b.back, "glow", Color(1.0, 0.56, 0.22, 0.62))
	pool.position = f + Vector2(-20 * d, 12)
	pool.scale = Vector2((w + 620.0) / 210.0, 1.1)
	var air := _light(b.back, "glow", Color(1.0, 0.46, 0.16, 0.46))
	air.position = f + Vector2(30 * d, -120)
	air.scale = Vector2((w + 520.0) / 210.0, 2.5)
	for s: Sprite2D in glow + [pool, air]: s.create_tween().tween_property(s, "modulate:a", s.modulate.a, 0.5).from(0.0)
	var sway := glow[0].create_tween().set_loops() # the light goes where the lantern goes
	sway.tween_callback(func():
		var p: Vector2 = light.call()
		for s in glow: s.position = p).set_delay(0.001)
	await b.wait(0.34)
	if b.skipping: return
	# and behind them, thick and black, it comes up out of the ground
	b._later(0.20, func(): if not b.skipping: v.sprite.create_tween().tween_method(show, 10.0, 41.0, 1.72).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT))
	Sound.sfx("dark", 0.0, 2.0)
	air.create_tween().tween_property(air, "modulate", Color(1.0, 0.56, 0.24, 1.0), 0.9)
	air.create_tween().tween_property(air, "position:y", f.y - 170, 0.9)
	var smokes: Array[ColorRect] = []
	var bank := _fume(b.back, f + Vector2(110 * d, 0), Vector2(w + 700, 420), d, 0.8)
	smokes.append(bank)
	bank.create_tween().tween_method(func(q: float): bank.material.set_shader_parameter("up", q), 0.0, 0.62, 1.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var crawlers: Array[Crawler] = []
	for i in foes.size():
		var x: UnitView = foes[i]
		var late := 0.045 * ((i * 4) % 6) # not in step
		var c := Crawler.new()
		c.kind = i % 2
		c.side = -signf(d)
		c.size = clampf(x.tall, 120.0, 260.0) * 0.86
		c.position = x.home + Vector2(0, -1)
		b.ground.add_child(c)
		crawlers.append(c)
		c.create_tween().tween_property(c, "frame", Crawler.RISES, 1.66 - late).set_delay(0.30 + late)
		# a thick knot of it where each comes out, before and behind
		var hole := x.home - Crawler.REACH * Vector2(-signf(d), 1.0) * c.size
		for q in [[-3.0, Vector2(330, 250), 0.66, 0.85], [3.0, Vector2(300, 110), 0.55, 0.85]]:
			var stand := Node2D.new() # so that it is sorted among them by where it stands
			stand.position = hole + Vector2(0, q[0])
			b.ground.add_child(stand)
			var m := _fume(stand, Vector2(-34 * d, 16 + q[0]), q[1], d, q[3])
			smokes.append(m)
			m.create_tween().tween_method(func(u: float): m.material.set_shader_parameter("up", u), 0.0, q[2], 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).set_delay(late * 0.6)
		Legends.soon(b, 0.62 + late, func():
			b.shake(3)
			b.fx.burst("rock", hole + Vector2(-60 * d, 0), Color(0.16, 0.12, 0.14), 3, 150, 0.5, 0.10, 500, true, 10, false))
	b._later(0.55, func(): if not b.skipping: Sound.sfx("wind", 0.0, 0.0))
	Legends.soon(b, 0.30, func(): b.cam(f.lerp(v.home, 0.26) + Vector2(0, -160), 1.16))
	# they hear it behind them
	for i in foes.size():
		var x: UnitView = foes[i]
		Legends.soon(b, 1.02 + 0.05 * ((i * 4) % 6), func():
			if x.dead: return
			x.sprite.flip = not x.turned()
			x.sprite.queue_redraw())
	await b.wait(1.98)
	if b.skipping: return
	# they have hold of them. His hand closes
	v.sprite.create_tween().tween_method(show, 41.0, 46.0, 0.46)
	for i in crawlers.size():
		var c := crawlers[i]
		var x: UnitView = foes[i]
		c.position.y = x.home.y + 1 # its arms are over them now
		c.create_tween().tween_property(c, "frame", Crawler.END, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		x.coming = "guard" # dragged down where they stand
		Legends.soon(b, 0.24, func(): Later._press(x, 0.55, 0.18))
		var over := _fume(b.fx, x.home + Vector2(0, 26), Vector2(330, 250), d, 0.95) # and it closes over both
		smokes.append(over)
		over.create_tween().tween_method(func(u: float): over.material.set_shader_parameter("up", u), 0.0, 0.85, 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.08)
	Sound.sfx("swing", 0.0, 2.0)
	await b.wait(0.38)
	if b.skipping: return
	for s: Sprite2D in glow + [pool, air]: s.create_tween().tween_property(s, "modulate:a", 0.0, 0.08)
	var night := ColorRect.new()
	night.color = Color(0.008, 0.004, 0.016, 0.0)
	night.size = Vector2(5000, 2600)
	night.position = Vector2(-2400, -1000)
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	night.z_index = 2
	b.fx.add_child(night)
	night.create_tween().tween_property(night, "color:a", 0.965, 0.09)
	var head := v.position + Vector2(18 * d, -v.tall * 0.95)
	for i in 5: b.fx.burst("smoke", head + Vector2(randf_range(-22, 22), 0), Color(0.5, 0.46, 0.44, 0.5), 1, 40, 0.9, 0.28, -60, true, 4, false)
	await b.wait(0.10)
	if b.skipping: return
	sway.kill()
	for c in crawlers: c.queue_free()
	for x: UnitView in foes: x.sprite.flip = x.turned()
	# for a moment there is nothing, only his eyes, and the sound of them going down
	for e in [-1.0, 1.0]:
		var s := _light(b.fx, "glow", Color(1.0, 0.74, 0.30, 0.95))
		s.position = v.position + Vector2(17.0 * d + e * 9.0, -v.tall * 0.84 - e * 1.5 * d)
		s.scale = Vector2(0.075, 0.05)
		s.z_index = 3
		var t := s.create_tween()
		t.tween_interval(0.30)
		t.tween_property(s, "modulate:a", 0.0, 0.2)
		t.tween_callback(s.queue_free)
	Sound.sfx("heavy", 0.0, 4.0)
	await b.wait(0.20)
	if b.skipping: return
	Sound.sfx("land_dark", 0.0, 3.0)
	var t := night.create_tween()
	t.tween_property(night, "color:a", 0.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(night.queue_free)
	b.shake(24)
	for m in smokes: # it sinks back where it came from
		var q := m.create_tween()
		q.tween_property(m, "modulate:a", 0.0, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		q.tween_callback((m.get_parent() if m.get_parent().get_parent() == b.ground else m).queue_free)
	for s in glow: s.queue_free()
	pool.queue_free()
	air.queue_free()
	_relight(b, v, others, show)

## The lights come back: first the lantern, then the candles.
static func _relight(b: Control, v: UnitView, others: Array, show: Callable) -> void:
	await b.wait(0.30)
	if not b.skipping and not v.dead:
		for x: UnitView in others: if not x.dead: x.sprite.create_tween().tween_property(x.sprite, "modulate", x._tint(), 0.5)
		v.sprite.create_tween().tween_method(show, 47.0, 57.9, 0.60)
		await b.wait(0.62)
	if not v.dead:
		v.settle()
		v.idle()
	if b.skipping: for x: UnitView in others: if not x.dead: x.sprite.create_tween().tween_property(x.sprite, "modulate", x._tint(), 0.1)
	b._walks = false

static func _light(host: Node, n: String, c: Color) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Db.tex("fx/" + n)
	s.modulate = c
	s.material = CanvasItemMaterial.new()
	s.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	host.add_child(s)
	return s

## Black smoke standing on foot.
static func _fume(host: Node, foot: Vector2, s: Vector2, d: float, dens: float) -> ColorRect:
	var q := Vfx.quad(Vfx.shade("blacksmoke", {"seed": randf(), "wide": s.x / s.y, "lamp": -signf(d), "dens": dens, "up": 0.0}), s)
	q.position = foot - Vector2(s.x / 2, s.y)
	q.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(q)
	return q

# ---- Kael: One of My Deaths ----
## Two cuts and no more. Out: one long level stroke through all of them. He skids round on the far side, and comes back through them with a falling one.
## Both hang in the air, and nobody has moved. He stands with his back to them; when he lowers the blade, both open at once.
static func heartbeat(b: Control, v: UnitView, foes: Array, f: Vector2, _w: float) -> void:
	var d: float = b._dir
	v._stop()
	v.pulled = true
	v.aura.visible = false
	v.z_index = 1
	v.sprite.trail_color = Color(0.22, 0.42, 0.52)
	b._walks = true
	var show := func(q: float): if not b.skipping and v.sprite.anim != "defeat": v.sprite.hold(int(q), "big")
	var line := Bosses._lined(foes, d)
	var held := {"on": true}
	_thaw(b, v, line, held)
	b.cam(f.lerp(v.home, 0.62) + Vector2(0, -150), 1.12)
	Legends.veil(b, Color("0a0c1a"), 0.44, 0.45)
	v.sprite.create_tween().tween_property(v.sprite, "modulate", Color(1.4, 1.45, 1.6), 0.3) # the cold light finds him
	v.sprite.create_tween().tween_method(show, 0.0, 9.0, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	Sound.sfx("wind", 0.0, -8.0)
	await b.wait(0.48)
	if b.skipping: return
	Sound.sfx("heavy", 0.0, -2.0) # the heart beats once
	b.shake(4)
	await b.wait(0.10)
	if b.skipping: return
	# he runs
	var y := f.y + 14.0
	var near := Vector2(line[0].home.x - 170.0 * d, y)
	var far := Vector2(line[-1].home.x + 120.0 * d, y)
	b.cam(f.lerp(near, 0.35) + Vector2(0, -150), 1.13)
	b.fx.burst("smoke", v.position + Vector2(-20 * d, 2), Color(0.34, 0.36, 0.44, 0.6), 5, 240, 0.5, 0.6, -20, true, 20, false)
	_pass(v, near, 0.30, Tween.TRANS_QUAD, Tween.EASE_IN)
	v.sprite.create_tween().tween_method(show, 10.0, 21.9, 0.30)
	Sound.sfx("wind", 0.0, -3.0)
	for i in 4: b._later(0.10 + i * 0.05, func(): if not b.skipping: _ghost(b, v, Color(0.30, 0.42, 0.62, 0.4), 0.24))
	await b.wait(0.30)
	if b.skipping: return
	# the first: level, through all of them
	var cuts: Array[Wound] = []
	var half := absf(far.x - near.x) * 0.5 + 30.0
	var mid := Vector2((near.x + far.x) * 0.5, y)
	var top := 0.0
	for x: UnitView in line: top = maxf(top, x.tall)
	_pass(v, far, 0.72, Tween.TRANS_LINEAR, Tween.EASE_IN)
	v.sprite.play("big", 26.5, false, 22)
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 3.0)
	b._later(0.10, func():
		if b.skipping: return
		cuts.append(_wound(b, mid, [Vector2(-half, -top * 0.66), Vector2(0, -top * 0.34), Vector2(half, -top * 0.16)], d, v))
		Sound.sfx("slash", 0.0, 1.0)
		b.shake(6))
	for x: UnitView in line: b._later(0.72 * clampf((absf(x.home.x - near.x) - 60.0) / absf(far.x - near.x), 0.0, 0.9), func():
		if b.skipping or x.dead: return
		if x.sprite.guards(): x.sprite.hold(1, "brace") # they see him; too late
		x.sprite.frozen = 9.0 # it has not reached them yet
		x.sprite.create_tween().tween_property(x.sprite, "modulate", Color(0.56, 0.64, 0.80), 0.12)
		Sound.sfx("slash", 0.10, -10.0))
	for i in 10: b._later(0.06 + i * 0.065, func(): if not b.skipping: _ghost(b, v, Color(0.42, 0.62, 0.84, 0.42), 0.26))
	await b.wait(0.72)
	if b.skipping: return
	v.sprite.trailing = false
	# he skids round, low
	var turn := far + Vector2(96.0 * d, 0)
	_pass(v, turn, 0.42, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	v.sprite.play("big", 36.0, false, 41)
	b.cam(f.lerp(turn, 0.60) + Vector2(0, -150), 1.17)
	Sound.sfx("rock", 0.1, -9.0)
	for i in 6: b._later(i * 0.045, func():
		if b.skipping: return
		b.fx.burst("smoke", v.position + Vector2(26 * d, 2), Color(0.36, 0.38, 0.46, 0.6), 2, 150, 0.5, 0.6, -20, true, 14, false)
		b.fx.burst("spark", v.position + Vector2(20 * d, 2), Color("bfefff"), 1, 300, 0.5, 0.25, 700, true, 8))
	await b.wait(0.50)
	if b.skipping: return
	# the second: falling, back through all of them
	v.sprite.trailing = true
	v.sprite.play("big", 29.0, false, 59)
	_pass(v, near, 0.62, Tween.TRANS_SINE, Tween.EASE_IN)
	Sound.sfx("swing", 0.0, 5.0)
	b._later(0.16, func():
		if b.skipping: return
		cuts.append(_wound(b, mid, [Vector2(-half, -top * 1.30), Vector2(0, -top * 0.94), Vector2(half, -top * 0.02)], -d, v))
		Sound.sfx("slash", 0.0, 3.0)
		b.shake(8))
	for i in 9: b._later(0.10 + i * 0.058, func(): if not b.skipping: _ghost(b, v, Color(0.42, 0.62, 0.84, 0.42), 0.26))
	await b.wait(0.62)
	if b.skipping: return
	# and slides to a stand, his back to them
	var stand := near + Vector2(-120.0 * d, 0)
	_pass(v, stand, 0.42, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	b.cam(f.lerp(stand, 0.45) + Vector2(0, -150), 1.13)
	Sound.sfx("wind", 0.0, -4.0)
	for i in 5: b._later(i * 0.05, func(): if not b.skipping: b.fx.burst("smoke", v.position + Vector2(-24 * d, 2), Color(0.36, 0.38, 0.46, 0.55), 1, 110, 0.5, 0.55, -20, true, 12, false))
	await b.wait(0.10)
	if b.skipping: return
	v.sprite.trailing = false
	v.sprite.create_tween().tween_method(show, 79.0, 86.0, 0.30)
	await b.wait(0.50)
	if b.skipping: return
	# nothing moves. He rises
	v.sprite.create_tween().tween_method(show, 86.0, 92.9, 0.32)
	await b.wait(0.46)
	if b.skipping: return
	# and lowers the blade
	v.sprite.create_tween().tween_method(show, 93.0, 98.9, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(0.28)
	if b.skipping: return
	for q in cuts: q.open()
	Sound.sfx("blades", 0.0, 4.0)
	await b.wait(0.05)
	if b.skipping: return
	Sound.sfx("heavy", 0.0, 5.0) # the heart beats again
	Sound.sfx("land_cut", 0.0, 3.0)
	b.shake(26)
	held.on = false # and they feel it
	for x: UnitView in line:
		x.flash()
		b.fx.burst("spark", x.chest(), Color("c81e30"), 16, 640, 0.6, 0.5, 900, true, 24)
		b.fx.burst("spark", x.chest(), Color("d8f6ff"), 8, 820, 0.7, 0.3, 200, true, 16)
	_return(b, v, show)

static func _pass(v: UnitView, to: Vector2, dur: float, how: int, end: int) -> void:
	if v._mv: v._mv.kill()
	v._mv = v.create_tween()
	v._mv.tween_property(v, "position", to, dur).set_trans(how).set_ease(end)

## They hang between two moments until the blade is lowered, or until the attack is skipped.
static func _thaw(b: Control, v: UnitView, line: Array, held: Dictionary) -> void:
	while held.on and not b.skipping: await b.get_tree().process_frame
	for x: UnitView in line:
		x.sprite.frozen = 0.0
		x.sprite.create_tween().tween_property(x.sprite, "modulate", x._tint(), 0.12)
	if held.on: # skipped
		v.sprite.modulate = v._tint()
		v.sprite.trailing = false
		v.z_index = 0

## He turns round, and steps back to his place while he does.
static func _return(b: Control, v: UnitView, show: Callable) -> void:
	await b.wait(0.60)
	if not b.skipping and not v.dead:
		v.sprite.create_tween().tween_method(show, 99.0, 108.0, 0.40)
		_pass(v, v.home, 0.40, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		await b.wait(0.42)
	if not v.dead:
		v.settle()
		v.idle()
	v.sprite.modulate = v._tint()
	v.z_index = 0
	b._walks = false

## What the eye still sees of someone who has already gone.
static func _ghost(b: Control, v: UnitView, c: Color, dur: float) -> void:
	var r := v.sprite.region()
	var s := Sprite2D.new()
	s.texture = v.sprite.page()
	s.region_enabled = true
	s.region_rect = r[0]
	s.centered = false
	s.offset = r[1].position
	s.scale = v.sprite.scale * Vector2(-1.0 if v.sprite.flip else 1.0, 1.0)
	s.position = v.position + v.sprite.position
	s.modulate = c
	b.back.add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "modulate:a", 0.0, dur)
	t.tween_callback(s.queue_free)

## The line a blade has drawn through them all, bent through three points; dir -1: drawn from the last to the first.
static func _wound(b: Control, at: Vector2, by: Array, d: float, by_whom: UnitView) -> Wound:
	var s := Wound.new()
	s.draw_as(by, d, by_whom)
	s.position = at
	b.fx.add_child(s)
	return s

# ---- Captain Aldric: The King's Peace ----
## Nobody gets past him. The fire behind the gate in his breast runs down into the axe. He levels it and runs, and the air piles up burning in front
## of the point; it meets their guard and he goes on walking, all of them before it, the floor breaking under him. He plants his foot, tears it free,
## draws all the fire into the edge, and one low sweep opens the ground under the whole line and throws them off their feet.
static func peace(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var fire := Color("ff7a2c")
	Legends.veil(b, Color("0c0504"), 0.46, 0.5)
	v._stop()
	v.aura.visible = false
	v.pulled = true
	v.z_index = 1
	v.sprite.trail_color = Color(1.0, 0.50, 0.20)
	b._moved = true
	b._walks = true
	b.plain = true # what lands is steel, stone and his own fire; no rings of light
	var show := func(q: float): if not b.skipping and v.sprite.anim != "defeat": v.sprite.hold(int(q), "big")
	var tip := func() -> Vector2: return v.position + v.sprite.point(2)
	var gate := func() -> Vector2: return v.position + Vector2(26 * d, -v.tall * 0.66)
	var line := Bosses._lined(foes, d)
	var brand := Brand.light(b, v, fire)
	b.cam(v.home + Vector2(90 * d, -190), 1.24)
	# the gate in him opens, and the fire goes down into the axe
	Sound.sfx("rock", 0.0, -4.0)
	Sound.sfx("wind", 0.0, -5.0)
	b.shake(5)
	b.fx.spr("glow", gate.call(), Color(1.0, 0.55, 0.22, 0.9), b.fx.one(0.3), b.fx.one(1.5), 0.55)
	for i in 9: b._later(0.03 + i * 0.045, func(): if not b.skipping: _run_down(b, gate.call(), v.position + v.sprite.point(0 if i % 2 else 2), fire))
	brand.create_tween().tween_property(brand, "heat", 1.0, 0.5)
	await b.wait(0.34)
	if b.skipping: return
	# he lowers it, and sets his feet
	v.sprite.create_tween().tween_method(show, 0.0, 8.9, 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	Sound.sfx("swing", 0.0, -3.0)
	await b.wait(0.30)
	if b.skipping: return
	_tread(b, v.position + Vector2(-20 * d, 6), 210, fire, 1.0)
	b.shake(11)
	for x: UnitView in foes: if not x.dead: x.guard("brace")
	await b.wait(0.26)
	if b.skipping: return
	# he runs. The point stops where the first of them stands
	v.sprite.hold(23, "big")
	var reach := absf(v.sprite.point(2).x)
	show.call(9.0)
	var stand := Vector2(_front(foes, d) - (reach + 112.0) * d, f.y + 16.0)
	var run := 0.48
	var ram := _ram(b, v, d, fire)
	ram.power = 0.0
	ram.create_tween().tween_property(ram, "power", 1.0, run)
	Sound.sfx("roar", 0.0, -1.0)
	Sound.sfx("ult", 0.0, -8.0)
	b.cam(f.lerp(stand, 0.42) + Vector2(0, -150), 1.08)
	_pass(v, stand, run, Tween.TRANS_QUAD, Tween.EASE_IN)
	v.sprite.create_tween().tween_method(func(q: float): show.call(9.0 + fmod(q, 12.0)), 0.0, 14.9, run)
	for i in 4: b._later(0.05 + i * 0.12, func():
		if b.skipping: return
		Sound.sfx("rock", 0.10, -5.0 + i * 2.0)
		b.shake(6 + i * 3)
		_tread(b, v.position + Vector2(18 * d, 6), 170 + i * 26, fire, 0.7))
	await b.wait(run - 0.03)
	if b.skipping: return
	# steel on steel
	v.sprite.create_tween().tween_method(show, 21.0, 24.9, 0.07)
	await b.wait(0.045)
	if b.skipping: return
	Sound.sfx("block", 0.0, 7.0)
	Sound.sfx("heavy", 0.0, 6.0)
	Sound.sfx("break", 0.0, 0.0)
	b.shake(32)
	var hit: Vector2 = tip.call()
	SpiritStrike.great_blow(b, hit, Color("ffc080"), 26.0)
	b._clash(hit, d, 1.0)
	b.fx.spr("glow", hit, Color(1.0, 0.72, 0.42, 1.0), b.fx.one(0.6), b.fx.one(2.6), 0.20)
	Legends.light(b.back, "blast", hit + Vector2(30 * d, -20), Vector2(620, 560), fire, 0.62)
	b.fx.burst("spark", hit, Color("ffe2b0"), 34, 1150, 0.8, 0.46, 700, true, 24)
	Grand.crater(b, Vector2(hit.x, f.y + 18), 460, fire, 1.6)
	Grand.rocks(b, Vector2(hit.x, f.y + 14), 260, 9, 300)
	for x: UnitView in line: if not x.dead: x.pulled = true # from here on he moves them
	b.tick(0)
	ram.create_tween().tween_property(ram, "power", 1.35, 0.10)
	await b.wait(0.12) # for a moment nothing gives
	if b.skipping: return
	# and he goes on walking
	var push := 1.10
	var far := 190.0
	b.cam(f + Vector2(10 * d, -145), 1.09) # it stays where it is: they are the ones who move
	var at := v.position
	var from := {}
	for x: UnitView in line: from[x] = x.position.x
	if v._mv: v._mv.kill()
	v._mv = v.create_tween()
	v._mv.tween_method(func(u: float):
		if b.skipping: return
		var gone := far * (0.72 * u + 0.28 * (1.0 - pow(1.0 - u, 3.0))) + 5.0 * sin(u * TAU * 2.0) # it goes step by step
		v.position.x = at.x + gone * d
		for i in line.size():
			var x: UnitView = line[i]
			if x.dead or x.thrown: continue
			var late := clampf(gone - i * 15.0, 0.0, far) # the first runs into the second, and so on
			x.position = Vector2(from[x] + late * d + randf_range(-2.0, 2.0), x.home.y), 0.0, 1.0, push)
	v.sprite.create_tween().tween_method(func(q: float): show.call(27.0 + fmod(q, 12.0)), 0.0, 23.9, push)
	var scar := _scar(b, 0.9, 1.6) # what the fire under the point does to the floor
	for i in 26: b._later(i * push / 26.0, func():
		if b.skipping: return
		var p := Vector2(tip.call().x - 20.0 * d, f.y + 20 + randf_range(-4, 4))
		for l: Line2D in scar: l.add_point(p)
		b.fx.burst("spark", tip.call(), Color("ffd49a"), 3, 640, 0.6, 0.30, 800, true, 14))
	for i in 9: b._later(0.03 + i * 0.115, func():
		if b.skipping: return
		b.shake(9 + i)
		if i % 2 == 0:
			Sound.sfx("rock", 0.12, -2.0)
			_tread(b, v.position + Vector2(-34 * d, 6), 190, fire, 0.7)
		else: # the floor comes up in front of the point
			Sound.sfx("block", 0.12, -5.0)
			var p := Vector2(tip.call().x + 40.0 * d, f.y + 14)
			Legends.light(b.back, "magma", p + Vector2(0, -96), Vector2(230, 230 + i * 14), Color("d8401a"), 0.5)
			Grand.rocks(b, p, 130, 3, 170 + i * 12)
		for x: UnitView in line: if not x.dead and not x.thrown: b._scrape(x.position, d, 0.8))
	for i in 2: b._later(0.36 + i * 0.40, func(): if not b.skipping:
		b.tick(1 + i)
		Sound.sfx("heavy", 0.0, 1.0)
		b.shake(16)
		b._clash(tip.call(), d, 0.8)
		Legends.light(b.fx, "blast", tip.call() + Vector2(20 * d, -10), Vector2(330, 310), fire, 0.42))
	ram.create_tween().tween_property(ram, "power", 1.7, push)
	await b.wait(push)
	if b.skipping: return
	# his foot comes down, and everything stops
	v.sprite.create_tween().tween_method(show, 39.0, 43.0, 0.09)
	Sound.sfx("heavy", 0.0, 4.0)
	b.shake(20)
	_tread(b, v.position + Vector2(44 * d, 8), 330, fire, 1.2)
	ram.out(0.16)
	await b.wait(0.17)
	if b.skipping: return
	# torn free, and back; all the fire there is goes into the edge
	Sound.sfx("blades", 0.0, 4.0)
	b.fx.burst("spark", tip.call(), Color("ffe2b0"), 18, 820, 0.7, 0.36, 800, true, 16)
	v.sprite.create_tween().tween_method(show, 44.0, 52.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	b.cam(f + Vector2(far * 0.42 * d, -135), 1.15)
	for x: UnitView in line: if not x.dead and not x.thrown: # what they were leaning on is gone
		x.guarding = false
		x._poses("brace", [[1, 0.08], [0, 0.5]])
		_pass(x, x.position + Vector2(-16 * d, 0), 0.16, Tween.TRANS_QUAD, Tween.EASE_OUT)
	brand.create_tween().tween_property(brand, "heat", 2.0, 0.42)
	Legends.veil(b, Color("080202"), 0.34, 0.3)
	Sound.sfx("ult", 0.0, -3.0)
	for i in 12: b._later(0.10 + i * 0.030, func(): if not b.skipping: _run_down(b, gate.call(), v.position + v.sprite.point(2), Color("ffb060")))
	for i in 3: b._later(0.20 + i * 0.11, func(): if not b.skipping: b.fx.spr("glow", v.position + v.sprite.point(2), Color(1.0, 0.62, 0.30, 0.9), b.fx.one(1.1 + i * 0.2), b.fx.one(0.25), 0.16))
	await b.wait(0.62)
	if b.skipping: return
	# low, and all the way round
	v.sprite.play("big", 34.0, false, 52)
	v.sprite.trailing = true
	_pass(v, v.position + Vector2(minf(w * 0.42, 150.0) * d, 6), 0.30, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
	Sound.sfx("swing", 0.0, 8.0)
	await b.wait(0.20)
	if b.skipping: return
	_scythed(b, v, d, w, fire)
	await b.wait(0.03)
	if b.skipping: return
	var ground := f + Vector2((far - 10.0) * d, 12)
	Sound.sfx("slash", 0.0, 6.0)
	Sound.sfx("heavy", 0.0, 8.0)
	Sound.sfx("break", 0.0, 4.0)
	b.shake(44)
	Legends.blink(b, Color("ffa050"), 0.14, 0.12)
	SpiritStrike.great_blow(b, ground + Vector2(0, -80), Color("ffb070"), 34.0)
	# the ground opens along the way the axe went, one after another
	var ends := _split(b, Vector2(v.position.x + 60.0 * d, ground.y + 10), ground + Vector2((w * 0.5 + 120.0) * d, 2), w)
	for i in ends.size(): b._later(0.02 + i * 0.030, func():
		if b.skipping: return
		var p: Vector2 = ends[i]
		var z := Vector2(290.0, 380.0 + 110.0 * (i % 2))
		Legends.light(b.back if i % 2 else b.fx, "magma", p - Vector2(0, z.y * 0.5 - 8), z, Color("e04a1c"), 0.80)
		Grand.rocks(b, p, 110, 4, 340)
		Sound.sfx("rock", 0.12, -3.0)
		b.fx.burst("spark", p, Color("ffb070"), 9, 860, 0.8, 0.55, 640, true, 26)
		if i % 2 == 0: b.fx.burst("smoke", p, Color(0.34, 0.26, 0.26, 0.7), 3, 240, 0.8, 1.1, -60, true, 40, false))
	Grand.dust(b, ground + Vector2(0, 10), w * 1.3, 5, 0.36, Color(0.52, 0.40, 0.38), 1.0)
	for x: UnitView in line: if not x.dead:
		x.flash()
		b.fx.burst("spark", x.position + Vector2(0, -30), Color("ffe0b0"), 12, 760, 0.7, 0.40, 800, true, 20)
	brand.out(0.7)
	_at_ease(b, v, show)

## A drop of his fire on its way from the gate in his breast to the axe.
static func _run_down(b: Control, from: Vector2, to: Vector2, c: Color) -> void:
	var s: Sprite2D = b.fx.spr("glow", from, Color(c, 0.95), b.fx.one(0.30), b.fx.one(0.10), 0.26)
	var side := (to - from).orthogonal() * randf_range(-0.22, 0.22)
	s.create_tween().tween_method(func(u: float): s.position = from.lerp(to, u) + side * sin(u * PI), 0.0, 1.0, 0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)

## One step of someone too heavy for the floor.
static func _tread(b: Control, p: Vector2, wide: float, c: Color, k: float) -> void:
	Grand.crater(b, p, wide, c, 0.8 * k)
	Grand.rocks(b, p, wide * 0.5, 2 + int(2.0 * k), 90.0 + 60.0 * k)
	b.fx.burst("smoke", p, Color(0.44, 0.36, 0.34, 0.6), 4, 210, 0.5, 0.7, -24, true, 22, false)
	b.fx.burst("spark", p, Color("ffa860"), 5, 380, 0.7, 0.42, 700, true, 16)

static func _ram(b: Control, v: UnitView, d: float, c: Color) -> Ram:
	var q := Ram.new()
	q.start(b, v, d, c)
	return q

## The way the axe went: a burning arc just over the ground, as wide as all of them together, and what it throws ahead of it.
static func _scythed(b: Control, v: UnitView, d: float, w: float, c: Color) -> void:
	var at := v.position + Vector2((70 + w * 0.22) * d, -52)
	var wide := 760.0 + w
	for i in 3:
		var q := Legends.light(b.fx if i else b.back, "slash", at + Vector2(0, -6 * i), Vector2(wide - i * 110, 430 - i * 100), [Color("b02410"), c, Color("ffe0b0")][i], [0.62, 0.48, 0.32][i], {"bend": 0.9})
		q.rotation = 0.07 * d + (PI if d < 0 else 0.0)

## The swing runs out; he straightens and sets the halberd down beside him. Then he goes back to his door.
static func _at_ease(b: Control, v: UnitView, show: Callable) -> void:
	await b.wait(0.28)
	if not b.skipping and not v.dead:
		v.sprite.trailing = false
		v.sprite.create_tween().tween_method(show, 68.0, 75.0, 0.34)
		await b.wait(0.46)
	if not b.skipping and not v.dead:
		v.sprite.create_tween().tween_method(show, 75.0, 87.0, 0.46).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await b.wait(0.40)
	if not b.skipping and not v.dead:
		Sound.sfx("tap", 0.0, 5.0)
		await b.wait(0.16)
	if b.skipping and not v.dead:
		v.settle()
		v.idle()
	v.sprite.trailing = false
	v.z_index = 0
	b._walks = false

# ---- The Judge of the Dead: Nobody Leaves With That Story ----
## One blow, and it is not meant for them. He strikes the air in front of him as if there were a door; the seal that locks it lights up under the gavel,
## cracks, and falls out like glass. What was kept behind it comes out, straight through them, the greatest of them last. Then he shuts it again.
static func verdict(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("8ff0d0")
	var d: float = b._dir
	v._stop()
	v.pulled = true
	v.aura.visible = false
	b._walks = true
	var show := func(q: float): if not b.skipping and v.sprite.anim != "defeat": v.sprite.hold(int(q), "big")
	var move := func(from: float, to: float, dur: float, how := Tween.TRANS_SINE, end := Tween.EASE_IN_OUT): v.sprite.create_tween().tween_method(show, from, to + 0.9, dur).set_trans(how).set_ease(end)
	var look := f.lerp(v.home, 0.50) + Vector2(0, -185)
	b.cam(look, 0.98)
	Legends.veil(b, Color("060a10"), 0.50, 0.6)
	var state := {"on": true}
	_shut(b, v, foes, state)
	# the gavel comes off his shoulder, goes all the way round, and stands over his head
	move.call(0.0, 25.0, 0.86)
	Sound.sfx("wind", 0.0, -5.0)
	await b.wait(0.90)
	if b.skipping: return
	move.call(26.0, 35.0, 0.34)
	await b.wait(0.38)
	if b.skipping: return
	move.call(36.0, 40.0, 0.12, Tween.TRANS_QUAD, Tween.EASE_IN)
	Sound.sfx("swing", 0.0, 6.0)
	await b.wait(0.115)
	if b.skipping: return
	# the air holds
	var at: Vector2 = v.position + v.sprite.point(2)
	var high := maxf(440.0, v.tall * 1.55)
	var gate := Gate.new(high, d)
	gate.position = Vector2(at.x + 34.0 * d, v.home.y - high * 0.47)
	gate.strike(at)
	b.back.add_child(gate) # the gavel rests on it
	Sound.sfx("heavy", 0.0, 5.0)
	Sound.sfx("bell", 0.0, 0.0)
	b.shake(20)
	b.fx.spr("glow", at, Color(0.80, 1.0, 0.92, 0.95), b.fx.one(0.4), b.fx.one(1.5), 0.14)
	b.fx.burst("spark", at, c.lightened(0.5), 14, 620, 0.9, 0.4, 500, true, 14)
	b.cam(f.lerp(gate.position, 0.58) + Vector2(0, -20 if gate.position.y > -200 else 0), 1.03)
	move.call(41.0, 46.0, 0.26, Tween.TRANS_QUAD, Tween.EASE_OUT)
	gate.light(0.30)
	await b.wait(0.36)
	if b.skipping: return
	# it cracks
	for i in 3: b._later(i * 0.11, func():
		if b.skipping: return
		Sound.sfx("ice", 0.0, -3.0 + i * 3.0)
		b.shake(5 + i * 4)
		gate.crack([0.30, 0.62, 1.2][i]))
	for x: UnitView in foes: b._later(0.10 + randf() * 0.14, func(): if not b.skipping and not x.dead: x.guard("brace"))
	await b.wait(0.42)
	if b.skipping: return
	# it falls out
	Sound.sfx("break", 0.0, 6.0)
	Sound.sfx("dark", 0.0, 3.0)
	b.shake(26)
	gate.burst(b)
	await b.wait(0.10)
	if b.skipping: return
	# and they come
	Sound.sfx("roar", 0.0, 4.0)
	Sound.sfx("wind", 0.0, 4.0)
	_lean(v, show, b, state)
	b.cam(f.lerp(gate.position, 0.40) + Vector2(0, -6), 1.0)
	var mouth := gate.position
	var far := f.x + (w * 0.5 + 620.0) * d
	var long := absf(far - mouth.x)
	var winds: Array = []
	for i in 2:
		var tall: float = [high * 1.25, high * 1.05][i]
		var q := Vfx.quad(Vfx.shade("deadwind", {"seed": randf(), "dens": [0.95, 0.34][i], "mouth": 0.36}), Vector2(long, tall))
		var hold := Node2D.new()
		hold.position = mouth + Vector2(0, [6.0, 60.0][i])
		hold.scale.x = d
		q.position = Vector2(0, -tall * 0.5)
		hold.add_child(q)
		(b.back if i == 0 else b.fx).add_child(hold)
		hold.add_to_group("deadwind")
		winds.append(hold)
		hold.create_tween().tween_method(func(u: float): q.material.set_shader_parameter("head", u), 0.0, 1.35, 0.42)
	for i in 34: b._later(0.02 + i * 0.043 + randf() * 0.03, func(): if not b.skipping: _soul(b, mouth, far, f, high, i))
	var reach := func(x: UnitView) -> float: return 0.10 + 0.30 * absf(x.home.x - mouth.x) / long
	for x: UnitView in foes:
		for i in 5: b._later(reach.call(x) + i * 0.27 + randf() * 0.05, func():
			if b.skipping or x.dead: return
			x.coming = "brace"
			x.block(d, 0.22 + i * 0.10)
			b.fx.burst("spark", x.shield(), c.lightened(0.4), 3, 380, 0.5, 0.25, 200, true, 10))
	for i in 12: b._later(i * 0.13, func():
		if b.skipping: return
		b.shake(9)
		b.fx.burst("smoke", f + Vector2(randf_range(-0.5, 0.5) * w, 10), Color(0.30, 0.42, 0.40, 0.45), 2, 330, 0.4, 0.5, -20, true, 26, false))
	await b.wait(1.36)
	if b.skipping: return
	# the greatest of them last
	Sound.sfx("roar", 0.0, 7.0)
	var king := Wraith.new()
	king.kind = 2
	king.size = high * 0.78
	var goal := Vector2(far, f.y - 118.0)
	king.way = func(u: float) -> Vector2: return mouth.lerp(goal, u) + Vector2(0, sin(u * PI * 1.2) * 24.0)
	b.fx.add_child(king)
	king.fly(0.62)
	b.cam(f + Vector2(-40.0 * d, -150), 1.05)
	await b.wait(0.62 * clampf(absf(f.x - mouth.x) / long, 0.1, 0.8))
	if b.skipping: return
	b.shake(32)
	Sound.sfx("heavy", 0.0, 6.0)
	Sound.sfx("land_dark", 0.0, 3.0)
	for x: UnitView in foes:
		x.coming = "brace"
		x.flash()
		b.fx.burst("spark", x.chest(), c.lightened(0.4), 12, 760, 0.6, 0.45, 500, true, 24)
		b.fx.burst("smoke", x.home + Vector2(0, 4), Color(0.30, 0.42, 0.40, 0.6), 4, 360, 0.5, 0.7, -30, true, 30, false)
	for q: Node2D in winds:
		var m: ShaderMaterial = q.get_child(0).material
		var t := q.create_tween()
		t.tween_method(func(u: float): m.set_shader_parameter("tail", u), 0.0, 1.5, 0.75)
		t.tween_callback(q.queue_free)
	_close(b, v, show, gate, state)

## One of the many: out of the gate, a bend or two, through them and gone.
static func _soul(b: Control, mouth: Vector2, far: float, f: Vector2, high: float, i: int) -> void:
	var s := Wraith.new()
	s.kind = i % 3
	var low := i % 5 == 4 # these pass in front of them
	s.size = high * (randf_range(0.31, 0.40) if not low else randf_range(0.36, 0.43))
	var a := mouth + Vector2(0, randf_range(-0.24, 0.22) * high)
	var e := Vector2(far, f.y + (randf_range(-300.0, -40.0) if not low else randf_range(-6.0, 34.0)))
	var bend := randf_range(-60.0, 60.0)
	var beat := randf_range(0.8, 1.5)
	s.way = func(u: float) -> Vector2: return Vector2(lerpf(a.x, e.x, u), lerpf(a.y, e.y, smoothstep(0.0, 0.8, u)) + sin(u * PI * beat) * bend)
	s.modulate = Color.WHITE if low else Color(0.86, 0.90, 0.90)
	(b.fx if low or i % 2 else b.back).add_child(s)
	s.fly(randf_range(0.62, 0.82))
	if i % 4 == 0: Sound.sfx("wind", 0.3, -4.0)

## He leans against what comes past him; his robe tears at him.
static func _lean(v: UnitView, show: Callable, b: Control, state: Dictionary) -> void:
	var q := 0.0
	while state.on and not b.skipping and not v.dead:
		show.call(47.0 + fmod(q, 16.0))
		await b.get_tree().process_frame
		q += v.get_process_delta_time() * 22.0

static func _close(b: Control, v: UnitView, show: Callable, gate: Gate, state: Dictionary) -> void:
	await b.wait(0.62)
	if not b.skipping:
		state.on = false
		Sound.sfx("dark", 0.0, -2.0)
		if is_instance_valid(gate): gate.shut()
		if not v.dead: v.sprite.create_tween().tween_method(show, 63.0, 77.9, 0.70)
		b._later(0.26, func(): if not b.skipping: Sound.sfx("bell", 0.0, -5.0))
		await b.wait(0.72)
	state.on = false
	if not v.dead:
		v.settle()
		v.idle()
	b._walks = false

## If he is interrupted, nothing of it stays.
static func _shut(b: Control, _v: UnitView, foes: Array, state: Dictionary) -> void:
	while state.on and not b.skipping: await b.get_tree().process_frame
	if not b.skipping: return
	for host: Node in [b.fx, b.back]: for q in host.get_children(): if q is Gate or q is Wraith or q.is_in_group("deadwind"): q.queue_free()
	for x: UnitView in foes: if not x.dead: x.lower()

# ---- The Page Eater: There Was Never Such a Place ----
## A bookworm in a book. It dives into the floor and the floor is a page; the page heaves where it swims. It comes up under them, every arm takes hold of somebody,
## and the two great ones tear out the page they stood on and stuff it in its mouth. What was written there is gone. It swallows, and lets them drop.
static func leaf(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	v._stop()
	v.pulled = true
	v.aura.visible = false
	b._walks = true
	Legends.veil(b, Color("070406"), 0.58, 0.5)
	v.sprite.play("big", 24.0, false)
	var one: float = v.sprite.scale.y * float(v.sprite.sheet.ppm)
	var rows := [INF, -INF]
	for x: UnitView in foes: rows = [minf(rows[0], x.home.y), maxf(rows[1], x.home.y)]
	var hole := v.home + Vector2(one * 1.25 * d, 8)
	var lair := Vector2(f.x - (w * 0.10 + 40.0) * d, rows[0] - 34.0) # behind them, where it will come up
	# the floor
	var mid := Vector2((hole.x + f.x) / 2.0 + 60.0 * d, (rows[0] + rows[1]) / 2.0 + 14.0)
	var area := Vector2(absf(hole.x - f.x) + w + 980.0, rows[1] - rows[0] + 300.0)
	var corner := mid - area / 2.0
	var piece := Rect2(f.x - w * 0.5 - 118.0, rows[0] - 26.0, w + 236.0, rows[1] - rows[0] + 66.0)
	var page_w := maxf(piece.size.x * 1.12, 760.0)
	var page_at := piece.get_center()
	var paper := Vfx.shade("paperfloor", {"page": Db.tex("fx/page"), "size": area, "from": hole - corner, "hump": hole - corner, "page_w": page_w, "page_at": page_at - corner,
		"torn": Vector4(piece.get_center().x - corner.x, piece.get_center().y - corner.y, piece.size.x / 2.0, piece.size.y / 2.0)})
	var sheet := Vfx.quad(paper, area)
	sheet.position = corner
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.back.add_child(sheet)
	var made := [sheet]
	var state := {"on": true}
	_blot(b, v, foes, made, state)
	var to := func(k: String, from: Variant, end: Variant, dur: float, how := Tween.TRANS_QUAD, e := Tween.EASE_OUT): sheet.create_tween().tween_method(func(u: Variant): paper.set_shader_parameter(k, u), from, end, dur).set_trans(how).set_ease(e)
	b.cam(f.lerp(v.home, 0.72) + Vector2(0, -170), 0.98)
	Sound.sfx("roar", 0.0, -2.0)
	await _till(b, v, 0.40)
	if b.skipping: return
	Sound.sfx("wind", 0.0, 0.0)
	await _till(b, v, 0.68)
	if b.skipping: return
	# in, head first; where it touches the floor the floor is paper
	Sound.sfx("rip", 0.0, 1.0)
	Sound.sfx("heavy", 0.0, 2.0)
	b.shake(18)
	to.call("spread", 1.0, 420.0, 0.34)
	paper.set_shader_parameter("holes", PackedVector3Array([Vector3(hole.x - corner.x, hole.y - corner.y, one * 0.72), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]))
	_scraps(b, hole, 16, 420.0, hole.y + 10)
	for i in 3: b._later(0.10 + i * 0.09, func(): if not b.skipping: _scraps(b, hole + Vector2(randf_range(-60, 60), 0), 5, 300.0, hole.y + 10))
	await _till(b, v, 1.02)
	if b.skipping: return
	b.cam(f.lerp(v.home, 0.35) + Vector2(0, -120), 1.02)
	to.call("spread", 420.0, area.x + 500.0, 0.95, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	Sound.sfx("paper", 0.0, 2.0)
	for x: UnitView in foes: b._later(randf() * 0.12, func(): if not b.skipping and not x.dead: x.guard("root"))
	await _till(b, v, 1.14)
	if b.skipping: return
	# it swims towards them, once under the whole of them, and back to its place behind
	to.call("high", 0.0, 1.0, 0.2)
	var way := [hole, hole.lerp(f, 0.30) + Vector2(0, 44), f + Vector2(w * 0.42 * d, 18), lair]
	var swim := sheet.create_tween()
	swim.tween_method(func(u: float):
		var p: Vector2 = (way[0] as Vector2).bezier_interpolate(way[1], way[2] + Vector2(120.0 * d, 30), way[3], u)
		paper.set_shader_parameter("hump", p - corner), 0.0, 1.0, 1.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in 5: b._later(0.10 + i * 0.19, func():
		if b.skipping: return
		b.shake(4 + i)
		if i % 2 == 0: Sound.sfx("paper", 0.1, 0.0)
		else: Sound.sfx("rock", 0.1, -10.0))
	for x: UnitView in foes: # it lifts them as it goes by beneath
		var far := absf(x.home.x - hole.x) / maxf(1.0, absf(f.x - hole.x) + w * 0.5)
		b._later(0.30 + 0.40 * far, func():
			if b.skipping or x.dead: return
			Legends.lift(x, 13, 0.10, 0.0, 0.14))
	await _till(b, v, 2.26)
	if b.skipping: return
	# for a moment the paper lies still
	to.call("high", 1.0, 0.25, 0.14)
	b.cam(f + Vector2(0, -170), 1.06)
	await _till(b, v, 2.46)
	if b.skipping: return
	# hands
	var hands: Array[Grip] = []
	var pits := PackedVector3Array([Vector3(hole.x - corner.x, hole.y - corner.y, one * 0.72)])
	for i in foes.size():
		var x: UnitView = foes[i]
		var late := 0.055 * ((i * 4) % 6) / 1.4
		var g := Grip.new()
		hands.append(g)
		g.frame = 0.0
		g.up = -90.0
		g.reach(b, x, -signf(d) if i % 2 == 0 else signf(d))
		var waist := x.tall * 0.44
		b._later(late, func():
			if b.skipping: return
			Sound.sfx("rip", 0.12, -7.0)
			pits.append(Vector3(x.home.x - corner.x, x.home.y - corner.y, 30.0))
			var all := pits.duplicate()
			all.resize(7)
			paper.set_shader_parameter("holes", all)
			_scraps(b, x.home, 5, 300.0, x.home.y + 8)
			b.shake(5)
			var t := g.create_tween()
			t.tween_property(g, "up", waist, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(g, "frame", Grip.SHUT, 0.21).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_callback(func(): _seized(b, x, g, waist, d)))
	# and it comes itself: 2.62 of its own time
	v.position = lair
	await _till(b, v, 2.55)
	if b.skipping: return
	Sound.sfx("heavy", 0.0, 5.0)
	Sound.sfx("rip", 0.0, 3.0)
	b.shake(26)
	to.call("high", 0.25, 0.0, 0.1)
	_scraps(b, lair, 22, 620.0, lair.y + 14)
	b.cam(f + Vector2(-20.0 * d, -205), 0.98)
	await _till(b, v, 2.78)
	if b.skipping: return
	Sound.sfx("roar", 0.0, 6.0)
	await _till(b, v, 3.34)
	if b.skipping: return
	# it takes the page by its edge
	Sound.sfx("paper", 0.0, 4.0)
	for i in 3: b._later(i * 0.12, func(): if not b.skipping: b.shake(5 + i * 3); Sound.sfx("paper", 0.15, 1.0))
	await _till(b, v, 3.74)
	if b.skipping: return
	# and tears it out with them on it: the edges come up round them and meet over their heads
	Sound.sfx("rip", 0.0, 7.0)
	Sound.sfx("swing", 0.0, 2.0)
	b.shake(28)
	var page := Leaf.new()
	b.ground.add_child(page)
	page.cut(piece, page_at, page_w, minf(rows[0] - 3.0, lair.y + 3.0), rows[1] + 5.0)
	page.ball = clampf(w * 0.36, one * 0.72, one * 1.05)
	made.append(page)
	var over := Leaf.Over.new()
	over.of = v.sprite
	over.way = d
	over.position.y = rows[1] + 6.0
	b.ground.add_child(over)
	made.append(over)
	to.call("took", 0.002, 1.0, 0.24, Tween.TRANS_QUAD, Tween.EASE_IN)
	_scraps(b, piece.get_center() - Vector2(0, piece.size.y * 0.4), 12, 520.0, f.y + 30, piece.size.x * 0.45)
	var small := one * 0.50 # what is left of it between those hands
	var held := {"hands": 0.0, "mouth": 0.0, "on": true, "top": f}
	var low := page.foot
	page.create_tween().tween_property(page, "close", 1.0, 0.50).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	page.create_tween().tween_property(page, "alive", 1.0, 0.3).set_delay(0.3)
	page.create_tween().tween_method(func(u: float): held.hands = u, 0.0, 1.0, 0.44).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_delay(0.14)
	page.follow = func(): # it goes where the hands go, and then where the teeth go
		if not held.on or v.sprite.anim != "big" or b.skipping: return
		var fists: Vector2 = v.position + (v.sprite.point(4) + v.sprite.point(8)) / 2.0 + Vector2(0, one * 0.34)
		var fwd := Leaf.muzzle(v.sprite.point(0), v.sprite.point(2), d)
		var deep := 0.34 if v.sprite._t > 5.38 * 24.0 else 0.34 * smoothstep(0.05, 0.60, v.sprite.point(0).x * d / one) # when it looks at us there is no length to its muzzle
		var bite: Vector2 = v.position + v.sprite.point(0) - fwd * one * deep + fwd.orthogonal() * -d * (one * 0.13 + page.ball * 0.62)
		var c: Vector2 = fists.lerp(bite, held.mouth)
		page.foot = low.lerp(c + Vector2(0, page.ball), held.hands)
		page.tilt = lerp_angle(0.0, (fwd * d).angle(), held.mouth)
		var fall := clampf((v.sprite._t / 24.0 - 5.645) / 0.085, 0.0, 1.0) # dashed down in front of its own head, on the same beat
		if fall <= 0.0: held.top = page.foot
		else: page.foot = (held.top as Vector2).lerp(f + Vector2(0, 8), fall)
	for i in hands.size(): # the arms have done their part
		var g := hands[i]
		var x: UnitView = foes[i]
		for t in x.loose: if t: t.kill()
		x.loose.clear()
		x.sprite.rotation = 0.0
		var t := g.create_tween()
		t.tween_interval(0.10)
		t.tween_callback(func(): g.frame = 5.0)
		t.tween_property(g, "up", -130.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(g.let_go)
	for x: UnitView in foes: # thrown together, all of them
		if x.dead: continue
		var at := x.position
		var into := f + (x.home - f) * Vector2(0.42, 0.42)
		x.create_tween().tween_method(func(u: float): if not b.skipping: x.position = at.lerp(into, u), 0.0, 1.0, 0.36).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		x.create_tween().tween_property(x.sprite, "rotation", randf_range(-0.45, 0.45), 0.36)
	b.cam(f + Vector2(-20.0 * d, -215), 1.04)
	await _till(b, v, 4.16)
	if b.skipping: return
	for x: UnitView in foes: if not x.dead: x.modulate.a = 0.0 # the page has closed
	b.shut_in = true
	for x: UnitView in foes: if not x.dead: x.pulled = true # what happens to them is shown where the ball is
	b.cam(lair.lerp(f, 0.4) + Vector2(0, -one * 1.7), 1.12)
	await _till(b, v, 4.41)
	if b.skipping: return
	# crushed
	var gather := func() -> void: for x: UnitView in foes: if not x.dead: x.position += page.heart() + Vector2((x.home.x - f.x) * 0.95, 24.0 + (x.home.y - f.y) * 1.25) - x.chest()
	gather.call()
	page.create_tween().tween_property(page, "ball", small, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	page.create_tween().tween_property(page, "crush", 1.0, 0.09)
	Sound.sfx("chew", 0.0, 7.0)
	Sound.sfx("heavy", 0.0, 2.0)
	b.shake(22)
	_scraps(b, page.heart(), 12, 460.0, lair.y + 60, one * 0.5)
	b.tick(0)
	b._later(0.12, func(): if not b.skipping: Sound.sfx("paper", 0.1, 3.0))
	await _till(b, v, 4.70)
	if b.skipping: return
	page.create_tween().tween_method(func(u: float): held.mouth = u, 0.0, 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	Sound.sfx("roar", 0.0, 2.0)
	await _till(b, v, 4.86)
	if b.skipping: return
	over.jaw = true
	await _till(b, v, 4.93)
	if b.skipping: return
	# bitten
	gather.call()
	page.create_tween().tween_property(page, "squash", Vector2(1.10, 0.80), 0.06)
	page.create_tween().tween_property(page, "ball", one * 0.43, 0.06)
	Sound.sfx("chew", 0.0, 8.0)
	Sound.sfx("crit", 0.0, 2.0)
	b.shake(26)
	b.fx.burst("shard", page.heart(), Color(0.86, 0.78, 0.60), 16, 620, 0.6, 0.35, 600)
	_scraps(b, page.heart(), 14, 560.0, lair.y + 60, one * 0.4)
	b.tick(1)
	# and shaken
	for i in 4: b._later(0.07 + i * 0.104, func():
		if b.skipping or not is_instance_valid(page): return
		b.shake(10)
		Sound.sfx("swing", 0.15, -2.0)
		_scraps(b, page.heart(), 5, 520.0, lair.y + 60, one * 0.3))
	await _till(b, v, 5.38)
	if b.skipping: return
	b.cam(f + Vector2(0, -290), 0.94)
	Sound.sfx("wind", 0.0, 2.0)
	await _till(b, v, 5.62)
	if b.skipping: return
	# down
	Sound.sfx("swing", 0.0, 6.0)
	await _till(b, v, 5.755)
	if b.skipping: return
	# it breaks open, and they are flung out of it
	held.on = false
	over.queue_free()
	page.foot = f + Vector2(0, 8)
	page.squash = Vector2(1.3, 0.6)
	page.tilt = 0.0
	page.alive = 0.0
	page.burst = 0.001
	var end := page.create_tween()
	end.tween_interval(0.8)
	end.tween_callback(page.let_go)
	Sound.sfx("heavy", 0.0, 8.0)
	Sound.sfx("rip", 0.0, 5.0)
	Sound.sfx("land_dark", 0.0, 4.0)
	b.shake(44)
	Grand.crater(b, f + Vector2(0, 6), w * 0.95 + 60.0, Color(0.50, 0.42, 0.30, 0.6), 1.0, Color(0.80, 0.72, 0.60))
	Grand.dust(b, f, w + 200.0, 7, 0.46, Color(0.50, 0.44, 0.35), 1.0)
	_scraps(b, f - Vector2(0, 30), 34, 980.0, f.y + 40, w * 0.25)
	for x: UnitView in foes:
		x.modulate.a = 1.0
		x.sprite.rotation = 0.0
		if x.dead: continue
		x.position = f + (x.home - f) * 0.50
		x.sprite.position.y = x.base_y - 26.0
		x.coming = "root" # flung up and outwards, each to their own place
		x.pulled = false
		_drop(x, 0.2)
		x.flash()
	b.shut_in = false
	for x: UnitView in b.fallen: x.die()
	b.fallen = []
	_shelve(b, v, paper, sheet, state)

## Somebody has been caught: the fist lifts them off the floor, and they hang in it.
static func _seized(b: Control, x: UnitView, g: Grip, waist: float, d: float) -> void:
	if b.skipping or x.dead: return
	Sound.sfx("block", 0.1, 0.0)
	x.flash()
	var high := x.tall * 0.42
	x._stop()
	x.guarding = false
	if x._pose: x._pose.kill()
	if x.falls(): x.sprite.hold(2, "fall")
	else: x.sprite.play("hurt", 0.01, false, 1)
	var y := x.base_y
	var t := g.create_tween()
	x.loose.append(t)
	t.tween_method(func(u: float):
		g.up = waist + high * u
		x.sprite.position.y = y - high * u, 0.0, 1.0, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var beat := randf_range(0.20, 0.27) # they struggle; it does not care
	for i in 16:
		var k := (1.0 if i % 2 == 0 else -1.0) * (1.0 - i * 0.04)
		t.tween_method(func(u: float):
			var q := sin(u * PI) * k
			x.sprite.position.y = y - high - q * 4.0
			g.up = waist + high + q * 4.0
			x.sprite.rotation = 0.045 * q, 0.0, 1.0, beat)

static func _drop(x: UnitView, dur: float) -> void:
	for t in x.loose: if t: t.kill()
	x.loose.clear()
	x.sprite.rotation = 0.0
	var t := x.sprite.create_tween()
	x.loose.append(t)
	t.tween_property(x.sprite, "position:y", x.base_y, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

static func _scraps(b: Control, p: Vector2, n: int, hard: float, down: float, wide := 24.0) -> void:
	for i in n:
		var s := Leaf.Scrap.new(13.0)
		s.position = p + Vector2(randf_range(-wide, wide), randf_range(-8, 4))
		b.fx.add_child(s)
		s.throw(Vector2(randf_range(-0.75, 0.75), -randf_range(0.5, 1.3)) * hard, randf_range(0.9, 1.7), down + randf_range(-14, 14))

## It goes down where it came up, the paper crumbles, and it is back in its corner as if nothing had happened.
static func _shelve(b: Control, v: UnitView, paper: ShaderMaterial, sheet: ColorRect, state: Dictionary) -> void:
	await _till(b, v, 6.08)
	if not b.skipping:
		Sound.sfx("paper", 0.0, 0.0)
		_scraps(b, v.position, 8, 260.0, v.position.y + 10)
	while v.sprite.anim == "big" and v.sprite._t < 6.28 * 24.0 and not b.skipping: await b.get_tree().process_frame # until it is under the floor, also if the blow held it still
	if not b.skipping:
		if not v.dead: v.position = v.home
	await _till(b, v, 6.38)
	if not b.skipping:
		_scraps(b, v.home, 12, 420.0, v.home.y + 12)
		Sound.sfx("rip", 0.0, -4.0)
		b.shake(9)
		sheet.create_tween().tween_method(func(u: float): paper.set_shader_parameter("gone", u), 0.0, 1.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		await _till(b, v, 6.98)
	state.on = false
	if not v.dead:
		v.settle()
		v.idle()
		v.aura.visible = v._burns
	b._walks = false
	if not b.skipping: b._later(0.25, func(): if is_instance_valid(sheet): sheet.queue_free())

## If it is interrupted, there is no paper, and nobody hangs in the air.
static func _blot(b: Control, v: UnitView, foes: Array, made: Array, state: Dictionary) -> void:
	while state.on and not b.skipping: await b.get_tree().process_frame
	for q in b.ground.get_children(): if q.is_in_group("grip"): q.queue_free()
	if not b.skipping: return
	for q in made: if is_instance_valid(q):
		if q is Leaf: q.let_go()
		else: q.queue_free()
	b.shut_in = false
	for x: UnitView in foes:
		x.sprite.rotation = 0.0
		if not x.dead: x.modulate.a = 1.0
		x.pulled = false
		if not x.dead:
			_drop(x, 0.01)
			x.lower()
	if not v.dead: v.aura.visible = v._burns

# ---- Number Forty-One: I Was a Person ----
## The arm wants, and he does not. It wakes, he holds on to it with everything he has, and it breaks loose and drags him in: across them, back up through them,
## and then it hauls him up by his own shoulder and comes down. The light they shut in him breaks out wherever it has torn. In the end he forces it down with his other hand.
static func person(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var c := Color("ffd488")
	Legends.veil(b, Color("07050c"), 0.52, 0.45)
	v._stop()
	v.aura.visible = false
	v.pulled = true
	v.z_index = 1
	b._moved = true
	b._walks = true
	b.plain = true
	var show := func(q: float): if not b.skipping and v.sprite.anim != "defeat": v.sprite.hold(int(q), "big")
	var go := func(from: float, to: float, dur: float, how := Tween.TRANS_LINEAR, end := Tween.EASE_IN_OUT): v.sprite.create_tween().tween_method(show, from, to + 0.9, dur).set_trans(how).set_ease(end)
	var tip := func() -> Vector2: return v.position + v.sprite.point(2)
	var heart := func() -> Vector2: return v.position + Vector2(24 * d, -v.tall * 0.70)
	var line := Bosses._lined(foes, d)
	var rake := Rake.wake(b, v, c)
	b.cam(v.home + Vector2(80 * d, -190), 1.26)
	# it wakes, and wrenches at him
	Sound.sfx("ice", 0.0, 0.0)
	Sound.sfx("rock", 0.0, -5.0)
	go.call(0.0, 6.0, 0.24, Tween.TRANS_QUAD, Tween.EASE_IN)
	rake.create_tween().tween_property(rake, "heat", 0.7, 0.3)
	b.shake(7)
	await b.wait(0.24)
	if b.skipping: return
	b.fx.burst("spark", heart.call(), Color("fff0c8"), 10, 420, 0.8, 0.4, 300, true, 30)
	# he throws his other hand on it and holds on
	go.call(6.0, 12.0, 0.30, Tween.TRANS_QUAD, Tween.EASE_OUT)
	Sound.sfx("heavy", 0.0, -6.0)
	_shiver(b, v, 0.52, 3.0)
	for i in 5: b._later(0.06 + i * 0.09, func():
		if b.skipping: return
		Sound.sfx("ice", 0.15, -7.0 + i * 2.0)
		b.shake(4 + i * 2)
		b.fx.burst("spark", (v.position + v.sprite.point(0)).lerp(heart.call(), randf()), Color("fff0c8"), 5, 360, 1.0, 0.35, 300, true, 26))
	rake.create_tween().tween_property(rake, "heat", 1.3, 0.5)
	await b.wait(0.56)
	if b.skipping: return
	# it breaks loose
	go.call(13.0, 17.0, 0.13, Tween.TRANS_QUAD, Tween.EASE_IN)
	await b.wait(0.10)
	if b.skipping: return
	Sound.sfx("roar", 0.0, 4.0)
	Sound.sfx("break", 0.0, 2.0)
	Sound.sfx("light", 0.0, 0.0)
	b.shake(26)
	var burst: Vector2 = heart.call()
	for i in 2:
		var g: Sprite2D = b.fx.spr("glow", burst, Color(1.0, 0.84, 0.54, 0.95), b.fx.one(1.0 + i), b.fx.one(3.4 - i), 0.34 + 0.12 * i)
		if i == 0: g.reparent(b.back)
	b.fx.spr("rays", burst, Color(1.0, 0.92, 0.72, 0.7), b.fx.one(0.3), b.fx.one(1.5), 0.40, 0.3)
	_shards(b, burst, 14, 760.0)
	_tread(b, v.position + Vector2(0, 6), 330, c, 1.2)
	Grand.dust(b, v.position + Vector2(0, 8), 320, 4, 0.30, Color(0.50, 0.46, 0.52), 0.8)
	for x: UnitView in foes: if not x.dead: x.guard("brace")
	_shiver(b, v, 0.26, 4.0)
	await b.wait(0.30)
	if b.skipping: return
	# and he goes where it goes
	v.sprite.hold(37, "big")
	var reach := absf(v.sprite.point(2).x)
	show.call(18.0)
	var stand := Vector2(_front(foes, d) - (reach * 0.62 + 40.0) * d, f.y + 16.0)
	var run := 0.44
	b.cam(f.lerp(stand, 0.40) + Vector2(0, -150), 1.09)
	_pass(v, stand, run, Tween.TRANS_QUAD, Tween.EASE_IN)
	v.sprite.create_tween().tween_method(func(q: float): show.call(18.0 + fmod(q, 11.0)), 0.0, 10.9, run)
	Sound.sfx("wind", 0.0, 2.0)
	Sound.sfx("roar", 0.0, -4.0)
	var furrows: Array = []
	for i in 3: furrows.append(_scar(b, 0.42, 1.5, Color(0.62, 0.46, 0.20, 0.8), Color(1.0, 0.94, 0.78)))
	for i in 15: b._later(0.05 + i * run / 16.0, func():
		if b.skipping: return
		var p: Vector2 = Vector2(tip.call().x, v.position.y)
		for k in 3: for l: Line2D in furrows[k]: l.add_point(p + Vector2(0, -8 + k * 13 + randf_range(-3, 3)))
		b.fx.burst("spark", p, Color("ffe6ac"), 4, 560, 0.9, 0.36, 700, true, 16)
		if i % 3 == 0:
			Sound.sfx("rock", 0.12, -6.0 + i * 0.3)
			b.shake(5 + i)
			Grand.rocks(b, p, 60, 2, 150))
	await b.wait(run - 0.05)
	if b.skipping: return
	# across them
	go.call(29.0, 33.0, 0.10)
	await b.wait(0.10)
	if b.skipping: return
	rake.create_tween().tween_property(rake, "cutting", true, 0.0).set_delay(0.055)
	Sound.sfx("swing", 0.0, 7.0)
	_pass(v, v.position + Vector2(60 * d, 0), 0.16, Tween.TRANS_QUAD, Tween.EASE_OUT)
	go.call(34.0, 40.0, 0.17)
	await b.wait(0.07)
	if b.skipping: return
	Sound.sfx("slash", 0.0, 5.0)
	Sound.sfx("block", 0.0, 5.0)
	Sound.sfx("ice", 0.0, 2.0)
	b.shake(26)
	var one := _rent(b, v.position.x + 105.0 * d, f + Vector2((w * 0.5 + 190.0) * d, -96), 330, 0.10, d, c, 0.62)
	for x: UnitView in line: if not x.dead:
		b._clash(x.shield(), d, 0.8)
		x.block(d, 0.9)
	b.tick(0)
	b._later(0.17, func(): _give(b, one, foes, 0.7))
	await b.wait(0.30)
	if b.skipping: return
	# back up through them; it all but takes him off his feet
	Sound.sfx("roar", 0.0, 0.0)
	Sound.sfx("swing", 0.0, 9.0)
	go.call(42.0, 50.0, 0.21)
	await b.wait(0.09)
	if b.skipping: return
	Sound.sfx("slash", 0.0, 7.0)
	Sound.sfx("heavy", 0.0, 4.0)
	Sound.sfx("ice", 0.0, 3.0)
	b.shake(34)
	var two := _rent(b, v.position.x + 95.0 * d, f + Vector2((w * 0.5 + 170.0) * d, -150), 390, -0.36, d, c, 0.85)
	for x: UnitView in line: if not x.dead: # their guard is torn open
		b._clash(x.shield(), -d, 1.0)
		x.flash()
		x.guarding = false
		x._poses("brace", [[1, 0.10], [0, 0.9]])
		_pass(x, x.position + Vector2(46 * d, 0), 0.24, Tween.TRANS_QUAD, Tween.EASE_OUT)
		b._scrape(x.position, d, 0.9)
	b.tick(1)
	b._later(0.20, func(): _give(b, two, foes, 1.0))
	await b.wait(0.16)
	if b.skipping: return
	rake.cutting = false
	await b.wait(0.12)
	if b.skipping: return
	# it hauls him up by the shoulder, and everything they shut in him runs into it
	Legends.veil(b, Color("040208"), 0.34, 0.4)
	go.call(51.0, 68.0, 0.60, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	_pass(v, v.position + Vector2(20 * d, 0), 0.5, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	b.cam(f.lerp(v.position, 0.5) + Vector2(0, -215), 1.03)
	rake.create_tween().tween_property(rake, "heat", 2.4, 0.7)
	Sound.sfx("ult", 0.0, -1.0)
	Sound.sfx("wind", 0.0, 2.0)
	for i in 20: b._later(0.12 + i * 0.032, func():
		if b.skipping: return
		var p: Vector2 = [f + Vector2(randf_range(-0.6, 0.6) * w, -randf_range(0, 60)), v.position + Vector2(randf_range(-260, 200), -randf_range(0, 40)), heart.call()][i % 3]
		_drawn(b, v, p, c))
	await b.wait(0.62)
	if b.skipping: return
	_shiver(b, v, 0.22, 3.5)
	b.fx.spr("glow", tip.call(), Color(1.0, 0.92, 0.72, 1.0), b.fx.one(2.6), b.fx.one(0.5), 0.22)
	b.fx.spr("rays", tip.call(), Color(1.0, 0.90, 0.66, 0.8), b.fx.one(0.2), b.fx.one(1.0), 0.30, 0.6)
	Sound.sfx("light", 0.0, 3.0)
	b.shake(9)
	await b.wait(0.24)
	if b.skipping: return
	# down
	rake.cutting = true
	Sound.sfx("swing", 0.0, 10.0)
	go.call(69.0, 75.0, 0.16, Tween.TRANS_QUAD, Tween.EASE_IN)
	_pass(v, v.position + Vector2(70 * d, 4), 0.13, Tween.TRANS_QUAD, Tween.EASE_IN)
	b.cam(f + Vector2(-20 * d, -165), 1.10)
	await b.wait(0.125)
	if b.skipping: return
	var at := Vector2(tip.call().x, f.y + 14)
	Sound.sfx("heavy", 0.0, 9.0)
	Sound.sfx("break", 0.0, 7.0)
	Sound.sfx("rock", 0.0, 4.0)
	Sound.sfx("light", 0.0, 5.0)
	b.shake(52)
	Legends.blink(b, Color("fff0d0"), 0.26, 0.16)
	SpiritStrike.great_blow(b, at + Vector2(0, -30), Color("ffe0a8"), 30.0)
	Grand.crater(b, at, 620, c, 2.0)
	Grand.rocks(b, at, 340, 12, 420)
	_shards(b, at + Vector2(0, -40), 20, 980.0)
	# five tears run on through the floor, under all of them, and the light stands up out of them
	var far := absf(f.x + (w * 0.5 + 190.0) * d - v.position.x)
	_fanned(b, at, far, d)
	for i in 2:
		var m := Vfx.shade("risen", {"col": c, "seed": randf(), "power": [1.0, 0.62][i]})
		var size := Vector2(w + [760.0, 620.0][i], [660.0, 260.0][i])
		var q := Vfx.quad(m, size)
		q.position = Vector2(f.x + 20.0 * d - size.x * 0.5, f.y + [26.0, 74.0][i] - size.y)
		(b.back if i == 0 else b.fx).add_child(q)
		var t := q.create_tween()
		t.tween_method(func(u: float):
			m.set_shader_parameter("up", u)
			m.set_shader_parameter("t", u * 0.3), 0.0, 1.0, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_method(func(u: float): m.set_shader_parameter("t", u), 0.3, 1.1, 0.70)
		q.create_tween().tween_method(func(u: float): m.set_shader_parameter("power", u), [1.0, 0.62][i], 0.0, 0.55).set_delay(0.38)
		q.create_tween().tween_callback(q.queue_free).set_delay(0.95)
	for i in 7: b._later(0.03 + i * 0.035, func():
		if b.skipping: return
		var p := Vector2(at.x + (0.12 + i / 6.5) * far * 0.8 * d, f.y + 14 + (14 if i % 2 else -10))
		Grand.rocks(b, p, 110, 4, 380)
		b.shake(30 - i * 2)
		Sound.sfx("rock", 0.12, -2.0)
		_shards(b, p, 4, 700.0)
		b.fx.burst("spark", p, Color("fff0c4"), 10, 940, 0.6, 0.6, 520, true, 30))
	Grand.dust(b, f + Vector2(0, 14), w * 1.4, 6, 0.38, Color(0.50, 0.46, 0.54), 1.0)
	for x: UnitView in line: if not x.dead: x.flash()
	_held_down(b, v, show, go, rake)

## A place where the claws went through. It opens as they pass, and stays.
static func _rent(b: Control, near: float, end: Vector2, tall: float, slope: float, d: float, c: Color, wide: float) -> Node2D:
	var p := Vector2((near + end.x) * 0.5, end.y)
	var s := Vector2(absf(end.x - near) / cos(slope), tall)
	var m := Vfx.shade("rents", {"col": c, "seed": randf() * 9.0, "bend": 0.17, "dark": 0.55, "fan": 0.13})
	var hold := Node2D.new()
	hold.position = p
	hold.scale.x = d
	hold.rotation = slope * d
	var q := Vfx.quad(m, s)
	q.position = -s * 0.5
	hold.add_child(q)
	hold.set_meta("m", m)
	hold.set_meta("size", s)
	b.fx.add_child(hold)
	hold.create_tween().tween_method(func(u: float): m.set_shader_parameter("head", u), 0.0, 1.25, 0.10)
	hold.create_tween().tween_method(func(u: float): m.set_shader_parameter("open", u), 0.25, wide, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hold.create_tween().tween_method(func(u: float): m.set_shader_parameter("t", u), 0.0, 3.0, 3.0)
	return hold

## Five tears in the floor, from under the claw and out beneath all of them.
static func _fanned(b: Control, from: Vector2, far: float, d: float) -> void:
	for i in 5:
		var way := PackedVector2Array()
		var k := i - 2.0
		var long: float = far * [0.84, 0.97, 1.0, 0.94, 0.80][i] - 60.0
		for n in 13:
			var u := n / 12.0
			way.append(from + Vector2((-70.0 + long * u) * d + randf_range(-8, 8), k * lerpf(5.0, 34.0, pow(u, 0.7)) + randf_range(-4.5, 4.5) * minf(1.0, u * 5.0)))
		for l: Line2D in _scar(b, 0.95 - 0.14 * absf(k), 2.0, Color(0.80, 0.58, 0.24, 0.9), Color(1.0, 0.95, 0.80)):
			l.create_tween().tween_method(func(u: float): l.points = way.slice(0, maxi(2, int(ceilf(u * way.size())))), 0.0, 1.0, 0.10 + 0.02 * absf(k))

## What was torn gives way: the light pushes it open and is gone.
static func _give(b: Control, hold: Node2D, foes: Array, k: float) -> void:
	if not is_instance_valid(hold): return
	if b.skipping:
		hold.queue_free()
		return
	var m: ShaderMaterial = hold.get_meta("m")
	var s: Vector2 = hold.get_meta("size")
	hold.create_tween().tween_method(func(u: float): m.set_shader_parameter("open", u), 0.8, 2.4 * k, 0.12).set_ease(Tween.EASE_OUT)
	var t := hold.create_tween()
	t.tween_interval(0.09)
	t.tween_property(hold, "modulate:a", 0.0, 0.20)
	t.tween_callback(hold.queue_free)
	Sound.sfx("light", 0.05, -2.0 + 3.0 * k)
	b.shake(14 * k)
	for i in 6:
		var p: Vector2 = hold.to_global(Vector2((i / 5.0 - 0.5) * s.x * 0.66, randf_range(-0.2, 0.2) * s.y))
		p = b.fx.to_local(p)
		b.fx.burst("spark", p, Color("fff0c4"), 7, 620 * k + 200, 1.6, 0.45, 260, true, 20)
	for x: UnitView in foes: if not x.dead: b.fx.spr("glow", x.position + Vector2(0, -x.tall * 0.45), Color(1.0, 0.86, 0.56, 0.4 * k), b.fx.one(0.4), b.fx.one(1.1), 0.18)

## Black glass, thrown.
static func _shards(b: Control, p: Vector2, n: int, speed: float) -> void:
	for i in n:
		var way := Vector2.UP.rotated(randf_range(-1.35, 1.35))
		var far := way * speed * randf_range(0.25, 0.55) + Vector2(0, randf_range(60, 200))
		var s: Sprite2D = b.fx.spr("shard", p + way * 20.0, Color(0.36, 0.30, 0.50, 1.0), b.fx.one(randf_range(0.14, 0.34)), b.fx.one(0.05), 0.55, way.angle(), randf_range(-6, 6), 0.0, false)
		s.create_tween().tween_property(s, "position", p + far, 0.55).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)

## A thread of light on its way into the raised claw.
static func _drawn(b: Control, v: UnitView, from: Vector2, c: Color) -> void:
	var s: Sprite2D = b.fx.spr("glow", from, Color(c.lightened(0.3), 0.95), b.fx.one(0.26), b.fx.one(0.08), 0.34)
	var side := Vector2(randf_range(-90, 90), -40)
	s.create_tween().tween_method(func(u: float): s.position = from.lerp(v.position + v.sprite.point(2), u) + side * sin(u * PI), 0.0, 1.0, 0.33).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)

## He shakes with it: the feet stay, the body does not.
static func _shiver(b: Control, v: UnitView, dur: float, far: float) -> void:
	var x := v.sprite.position.x
	var t := v.sprite.create_tween()
	t.tween_method(func(u: float): v.sprite.position.x = x + (0.0 if u >= 1.0 or b.skipping else sin(u * dur * 95.0) * far * (0.5 + 0.5 * u)), 0.0, 1.0, dur)

## It has not had enough: it heaves in the floor. He takes hold of it with the hand that is still his, and puts it down. For a moment there is only a man on his knees.
static func _held_down(b: Control, v: UnitView, show: Callable, go: Callable, rake: Rake) -> void:
	await b.wait(0.34)
	if not b.skipping and not v.dead:
		rake.cutting = false
		go.call(76.0, 80.0, 0.14, Tween.TRANS_QUAD, Tween.EASE_OUT)
		_pass(v, v.position - Vector2(170 * b._dir, 0), 0.42, Tween.TRANS_QUAD, Tween.EASE_OUT) # he drags it back off them
		for i in 4: b._later(i * 0.09, func(): if not b.skipping: b._scrape(v.position, -b._dir, 0.8))
		Sound.sfx("roar", 0.0, -5.0)
		Sound.sfx("rock", 0.0, -4.0)
		b.shake(9)
		await b.wait(0.20)
	if not b.skipping and not v.dead:
		go.call(80.0, 86.0, 0.20, Tween.TRANS_QUAD, Tween.EASE_IN)
		await b.wait(0.19)
	if not b.skipping and not v.dead:
		Sound.sfx("heavy", 0.0, 0.0)
		b.shake(12)
		_tread(b, Vector2((v.position + v.sprite.point(2)).x, v.position.y + 4), 200, Color("ffd488"), 0.6)
		go.call(87.0, 95.0, 0.62)
		_shiver(b, v, 0.62, 3.0)
		rake.out(0.75)
		for i in 4: b._later(i * 0.13, func(): if not b.skipping: Sound.sfx("ice", 0.15, -7.0 - i * 2.0))
		await b.wait(0.66)
	if not b.skipping and not v.dead:
		go.call(96.0, 103.0, 0.34, Tween.TRANS_SINE)
		await b.wait(0.56)
	if not b.skipping and not v.dead:
		go.call(103.0, 113.0, 0.42, Tween.TRANS_SINE)
		await b.wait(0.44)
	if is_instance_valid(rake): rake.queue_free()
	if b.skipping and not v.dead:
		v.settle()
		v.idle()
	v.z_index = 0
	b._walks = false
