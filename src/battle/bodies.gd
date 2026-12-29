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

# ---- The Forged Dragon: Somebody Else's Fire ----
## It never leaves its place. It digs in its claws and breathes the fire of the whole hall into one ball in front of its teeth, four pulls, each deeper;
## it presses it together, eats it, can hardly hold it, and lets it go through all of them. Then it draws itself together and gives them the rest.
static func breath(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ff6a1e")
	var d: float = b._dir
	var one := _start(b, v, Color("0b0301"), 0.42, Color(1.0, 0.50, 0.16))
	var stand := v.home
	b.cam(f.lerp(v.home, 0.52) + Vector2(0, -258), 0.87)
	Sound.sfx("roar", 0.0, -5.0)
	for i in 2: # one claw into the floor, and the other
		await _till(b, v, [0.38, 0.61][i])
		if b.skipping: return
		var claw := stand + Vector2(one * [1.5, 0.75][i] * d, 10)
		Sound.sfx("heavy", 0.0, -1.0 + i * 3)
		Sound.sfx("rock", 0.1, -2.0)
		b.shake(9 + i * 5)
		Bosses._break(b, claw, one * 1.5, 4)
		SpiritStrike.shock(b, claw, one * (3.0 + i * 1.2), c, 0.45)
	await _till(b, v, 0.76)
	if b.skipping: return
	# it gathers
	Sound.sfx("dark", 0.0, 2.0)
	var full := one * 1.05 # half the width of the ball at its largest
	var ball: ColorRect = Legends.light(b.fx, "bombcore", v.chest(), Vector2(4, 4), c, 1.90)
	var now := {"p": Vector2.ZERO, "r": 0.0, "ball": ball}
	var hold := func() -> Vector2:
		var m := v.position + v.sprite.point(0)
		return m + (v.position + v.sprite.point(2) - m).normalized() * (now.r * 0.80 + one * 0.42)
	now.p = hold.call()
	var grow := v.create_tween()
	grow.tween_method(func(_u: float):
		var s: float = v.sprite._t / 24.0
		var press := smoothstep(2.24, 2.40, s)
		var g := 0.0
		for i in 4: # it grows when the dragon pulls, overshoots, and settles
			var k := clampf((s - 0.80 - i * 0.36) / 0.34, 0.0, 1.0)
			g += [0.20, 0.23, 0.27, 0.30][i] * (1.0 - pow(1.0 - k, 3.0) * cos(k * 5.0))
		now.r = maxf(1.0, full * g * (1.0 + 0.03 * sin(s * 44.0) * g) * lerpf(1.0, 0.25, press) * (1.0 + 0.10 * sin(s * 70.0) * press))
		if s < 2.44: now.p = (now.p as Vector2).lerp(hold.call(), 0.35)
		var mouth: Vector2 = v.position + (v.sprite.point(0) + v.sprite.point(2)) / 2.0
		var at: Vector2 = (now.p as Vector2).lerp(mouth, smoothstep(2.53, 2.62, s))
		if not is_instance_valid(now.ball): return
		now.ball.size = Vector2.ONE * now.r / 0.44 * 2.0
		now.ball.pivot_offset = now.ball.size / 2.0
		now.ball.position = at - now.ball.size / 2.0
		now.ball.visible = s < 2.64
		now.ball.material.set_shader_parameter("crush", press), 0.0, 1.0, 1.9)
	for i in 4: # the four pulls
		Legends.soon(b, i * 0.36, func():
			b.shake(6 + i * 4)
			Sound.sfx("wind", 0.0, -2.0 + i * 2)
			if i % 2: Sound.sfx("roar", 0.0, -8.0)
			for q in 26: Legends.soon(b, q * 0.008, func():
				var from: Vector2
				match q % 3:
					0: from = v.position + v.sprite.point(8) + Vector2(randf_range(-30, 30), randf_range(-24, 24))
					1: from = Vector2(f.x + randf_range(-0.65, 0.65) * w, f.y + randf_range(-20, 34))
					_: from = (now.p as Vector2) + Vector2.from_angle(randf() * TAU) * randf_range(170, 330)
				_falls_in(b, from, now, c, q % 4 == 1, one))
			for q in 3 + i: _joins(b, now, c, one * randf_range(0.13, 0.24), TAU * (q + randf() * 0.5) / (3 + i), one * randf_range(2.0, 3.0))
			var p: Vector2 = now.p
			for q in 1 + i / 2: Legends.soon(b, 0.06 + q * 0.09, func(): Legends.arc(b, now.p + Vector2(0, now.r * 0.96), Vector2(p.x + randf_range(-1.6, 1.6) * one, stand.y + randf_range(-10, 24)), Color("ff8a3a"), 120.0 + i * 20.0, 0.2))
			Grand.rocks(b, Vector2(p.x, stand.y + 10), one * 3.4, 2 + i, 120, 60.0)
			var lit := Legends.light(b.back, "innerfire", Vector2(p.x, stand.y + 6), Vector2(one * (3.0 + i * 0.9), one * (0.8 + i * 0.1)), c, 0.42, {"power": 0.45 + 0.12 * i})
			lit.create_tween().tween_property(lit, "modulate:a", 0.0, 0.42)
			for x: UnitView in foes: Bosses._nudge(x, Vector2((-10 - i * 7) * d, 0), 0.10, 0.24))
	await _till(b, v, 2.25)
	if b.skipping: return
	# the wings clap shut on it, and it is pressed together
	Sound.sfx("wind", 0.0, 6.0)
	Sound.sfx("dark", 0.0, 5.0)
	for i in 3: Legends.soon(b, i * 0.04, func():
		var q := Legends.light(b.fx, "innerfire", now.p, Vector2.ONE * one * (5.8 - i), c, 0.2, {"power": 0.32})
		q.scale = Vector2.ONE * 1.25
		q.create_tween().tween_property(q, "scale", Vector2.ONE * 0.15, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))
	b.cam((now.p as Vector2).lerp(f, 0.30) + Vector2(0, 30), 0.96)
	await _till(b, v, 2.63)
	if b.skipping: return
	# and eaten
	if is_instance_valid(now.ball): now.ball.visible = false
	var jaws := v.position + (v.sprite.point(0) + v.sprite.point(2)) / 2.0
	Sound.sfx("hit", 0.0, 5.0)
	Sound.sfx("rock", 0.0, 3.0)
	b.shake(20)
	var snap := Legends.light(b.fx, "innerfire", jaws, Vector2.ONE * one * 4.0, c, 0.16)
	snap.create_tween().tween_property(snap, "scale", Vector2.ONE * 0.3, 0.15).from(Vector2.ONE * 1.1)
	# it goes down: one light behind the teeth, in the throat, in the breast
	now.lump = Legends.light(b.fx, "innerfire", jaws, Vector2.ONE * one * 1.6, c, 1.02, {"power": 0.0})
	var down := v.create_tween()
	down.tween_method(func(_u: float):
		if not is_instance_valid(now.lump): return
		var s: float = v.sprite._t / 24.0
		var mouth := v.sprite.point(0)
		var throat := v.sprite.point(10)
		var breast := v.sprite.point(8)
		var k := smoothstep(2.66, 2.91, s)
		var p := mouth.lerp(throat, k).lerp(throat.lerp(breast, smoothstep(2.89, 3.02, s)), k)
		var up := smoothstep(3.47, 3.61, s) # and up again
		p = p.lerp(throat, minf(up * 2.0, 1.0)).lerp(mouth, maxf(up * 2.0 - 1.0, 0.0))
		var full_ := smoothstep(3.00, 3.42, s)
		var big := (lerpf(1.35, 3.5, full_) + 0.9 * exp(-pow((s - 3.03) / 0.05, 2.0))) * (1.0 + 0.08 * sin(s * 58.0) * full_) * lerpf(1.0, 0.62, up)
		now.lump.size = Vector2.ONE * one * big
		now.lump.pivot_offset = now.lump.size / 2.0
		now.lump.position = v.position + p - now.lump.size / 2.0
		now.lump.material.set_shader_parameter("power", smoothstep(2.63, 2.72, s) * lerpf(0.75, 1.0, full_)), 0.0, 1.0, 1.02)
	await _till(b, v, 3.02)
	if b.skipping: return
	Sound.sfx("heavy", 0.0, 3.0) # its weight lands in the furnace, and through it in the floor
	b.shake(16)
	Bosses._break(b, stand, one * 3.4, 5)
	SpiritStrike.shock(b, stand, one * 4.5, c, 0.4)
	await _till(b, v, 3.14)
	if b.skipping: return
	# it can hardly hold it: smoke between its teeth, sparks out of its ribs
	Sound.sfx("dark", 0.0, 0.0)
	for i in 6: Legends.soon(b, i * 0.07, func():
		var m := v.position + v.sprite.point(0)
		b.shake(5 + i * 3)
		b.fx.burst("smoke", m, Color(0.30, 0.24, 0.24, 0.75), 3, 240, 0.55, 0.6, -160, true, 22, false)
		b.fx.burst("spark", v.position + v.sprite.point(8), Color("ffb050"), 6, 420, 0.5, 0.35, -200, true, 60)
		if i % 2: Bosses._break(b, stand + Vector2(randf_range(-1, 1) * one, 4), one * 2, 3))
	await _till(b, v, 3.60)
	if b.skipping: return
	# out: first a needle, then all of it
	Sound.sfx("roar", 0.0, 6.0)
	Sound.sfx("fire", 0.0, 4.0)
	b.cam(f.lerp(v.home, 0.40) + Vector2(0, -215), 0.91)
	var pour := 1.16
	var thick := one * 4.3
	now.flare = Legends.light(b.fx, "innerfire", v.position + v.sprite.point(0), Vector2.ONE * one * 3.6, c, pour, {"power": 0.85})
	now.beam = Legends.light(b.fx, "bombbeam", f, Vector2(10, 10), c, pour)
	var under: ColorRect = Legends.light(b.back, "innerfire", f + Vector2(w * 0.2 * d, 14), Vector2(w * 3.0, one * 2.4), c, pour + 0.6, {"power": 0.75})
	under.create_tween().tween_property(under, "modulate:a", 0.0, 0.7).set_delay(pour - 0.1)
	var pierce := v.create_tween()
	pierce.tween_method(func(u: float):
		if not is_instance_valid(now.beam): return
		var s: float = v.sprite._t / 24.0
		var m := v.position + v.sprite.point(0)
		# it comes in along the floor and climbs into them
		var aimed := Vector2(f.x, f.y - lerpf(8.0, 96.0, smoothstep(3.62, 3.92, s)) - 10.0 * sin(u * TAU))
		var to := m + (aimed - m).normalized() * (absf(f.x - m.x) + w * 0.5 + 760.0)
		var push := exp(-pow((s - 4.27) / 0.11, 2.0)) # the second push
		var slack := smoothstep(3.90, 4.10, s) * (1.0 - smoothstep(4.12, 4.22, s))
		var k := thick * lerpf(0.20, 1.0, smoothstep(3.67, 3.74, s)) * (1.0 + 0.40 * push - 0.24 * slack)
		Legends.aim(now.beam, m, to, k)
		now.beam.material.set_shader_parameter("ratio", now.beam.size.x / k)
		if is_instance_valid(now.flare):
			now.flare.size = Vector2.ONE * one * (3.4 + 2.2 * push) * (1.0 - smoothstep(0.8, 1.0, u))
			now.flare.pivot_offset = now.flare.size / 2.0
			now.flare.position = m - now.flare.size / 2.0, 0.0, 1.0, pour)
	var line := Bosses._lined(foes, d)
	var burnt := {"on": true}
	for i in 14: Legends.soon(b, 0.12 + i * 0.072, func():
		if not burnt.on: return
		b.shake(16)
		if i % 3 == 0: Sound.sfx("fire", 0.1, 1.0)
		if i % 3 == 1: Sound.sfx("heavy", 0.1, -4.0)
		for q in line.size():
			var x: UnitView = line[q]
			x.flash()
			x.position.x = x.home.x + (14 + i * 6.5) * d + randf_range(-6, 6)
			b.fx.burst("flame", Vector2(x.position.x, f.y + 8), c, 4, 560, 0.9, 0.5, -240, true, 60)
			if (q + i) % 3 == 0: b.fx.burst("spark", x.chest(), Color("ffd890"), 6, 900, 0.7, 0.4, 500, true, 44))
	for i in 2: # the blow, and the second push: each drives it back through the stone
		await _till(b, v, [3.70, 4.23][i])
		if b.skipping: return
		Sound.sfx("heavy", 0.0, 6.0)
		Sound.sfx("fire", 0.0, 6.0)
		if i: Sound.sfx("roar", 0.0, 4.0)
		b.shake(34 + i * 6)
		SpiritStrike.shock(b, v.position, one * (8 + i * 2), c, 0.6)
		Grand.dust(b, v.position + Vector2(-one * d, 0), one * 6, 5, 0.34, Color(0.60, 0.46, 0.40), 0.8)
		Bosses._break(b, v.position, one * 4, 6)
		_go(v, stand + Vector2(-one * [0.34, 0.66][i] * d, 0), 0.42, Tween.TRANS_QUAD, Tween.EASE_OUT)
	await _till(b, v, 4.68)
	if b.skipping: return
	# and what it went through goes up, one after the other
	burnt.on = false
	for q in line.size():
		var x: UnitView = line[q]
		Legends.soon(b, q * 0.035, func():
			Legends.light(b.fx, "blast", x.home + Vector2(20 * d, -100), Vector2(400, 440), c, 0.7)
			_toss(x, d, 80, 0.12, 0.03, 0.2)
			Bosses._nudge(x, Vector2(96 * d, 0), 0.12, 0.5)
			b.fx.burst("smoke", x.home, Color(0.32, 0.25, 0.25, 0.7), 5, 260, 0.9, 1.0, -120, true, 60, false))
	for i in 7: Legends.soon(b, 0.16 + i * 0.09, func():
		b.fx.burst("smoke", v.position + v.sprite.point(0), Color(0.34, 0.28, 0.28, 0.7), 2, 90, 0.5, 0.9, -190, true, 12, false))
	await b.wait(0.12)
	if b.skipping: return
	Bosses._strike(b, foes, f, c, "land_fire")

## A small ball of the same stuff winds its way in and is swallowed by the large one.
static func _joins(b: Control, now: Dictionary, c: Color, r: float, turn: float, far: float) -> void:
	var o := {"q": Legends.light(b.fx, "bombcore", now.p, Vector2.ONE * r * 4.5, c, 0.40, {"cells": 2.6, "hot": 1.0})}
	var go: Tween = o.q.create_tween()
	go.tween_method(func(u: float):
		var k := u * u
		var at: Vector2 = (now.p as Vector2) + Vector2.from_angle(turn + 2.6 * k) * Vector2(1.0, 0.72) * far * (1.0 - k)
		var s := Vector2.ONE * r * 4.5 * smoothstep(0.0, 0.3, u) * (1.0 - 0.35 * k)
		o.q.size = s
		o.q.position = at - s / 2.0, 0.0, 1.0, 0.39)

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
		tail.modulate.a = smoothstep(0.0, 0.25, u), 0.0, 1.0, randf_range(0.34, 0.46))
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
