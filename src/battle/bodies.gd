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
## Up through the roof on two beats of its wings. Back across the hall in one low pass, mouth open. Out of nowhere down in front of them,
## two rakes of its claws, and then everything it has left, from as near as it can stand.
static func breath(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var own: Vector2 = v.sprite.scale
	await _breath(b, v, foes, f, w)
	v.sprite.trailing = false
	v.sprite.second_only = false
	v.sprite.rotation = 0.0
	if b.skipping:
		v.sprite.scale = own
		v.sprite.position.y = v.base_y

static func _breath(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ff6a1e")
	var d: float = b._dir
	var own: Vector2 = v.sprite.scale
	var one := _start(b, v, Color("0c0301"), 0.34, Color(1.0, 0.50, 0.16))
	v.sprite.second_only = true
	var land := Vector2(f.x - (w * 0.5 + one * 1.75) * d, f.y + 22)
	var floor_y := v.base_y
	b.cam(f.lerp(v.home, 0.5) + Vector2(0, -190), 0.96)
	Sound.sfx("roar", 0.0, -5.0)
	await _till(b, v, 0.5)
	if b.skipping: return
	# up
	Sound.sfx("wind", 0.0, 5.0)
	Sound.sfx("heavy", 0.0, 0.0)
	b.shake(18)
	Grand.dust(b, v.home, one * 6, 8, 0.42, Color(0.62, 0.52, 0.48), 0.9)
	Bosses._break(b, v.home, one * 3, 5)
	var climb := v.sprite.create_tween()
	climb.tween_property(v.sprite, "position:y", floor_y - 150, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	climb.tween_property(v.sprite, "position:y", floor_y - 1150, 0.50).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_go(v, v.home + Vector2(-90 * d, 0), 0.8)
	Legends.soon(b, 0.42, func():
		Sound.sfx("wind", 0.0, 5.0)
		Grand.dust(b, v.position, one * 7, 6, 0.36, Color(0.62, 0.52, 0.48), 0.8)
		for x: UnitView in foes: Bosses._nudge(x, Vector2(16 * d, 0), 0.12, 0.3))
	await _till(b, v, 1.44)
	if b.skipping: return
	# across, low, with its mouth open
	climb.kill()
	v._stop()
	b.cam(f + Vector2(0, -235), 0.90)
	v.sprite.scale = own * 0.84
	v.sprite.position.y = floor_y - 1150
	var from := f.x - 1220 * d
	var to := f.x + 1260 * d
	var pass_ := 1.08
	var lit := {"n": 0, "hit": {}}
	Sound.sfx("roar", 0.0, 4.0)
	Sound.sfx("wind", 0.0, 3.0)
	var jet: ColorRect = Legends.light(b.fx, "firebreath", f, Vector2(10, 10), c, 0.94, {"open": 0.8})
	jet.visible = false
	lit.jet = jet
	var fly := v.create_tween()
	fly.tween_method(func(u: float):
		v.position = Vector2(lerpf(from, to, u), f.y - 14)
		var dip := sin(clampf(u * 1.06, 0.0, 1.0) * PI)
		v.sprite.position.y = floor_y - lerpf(420.0, 150.0, dip)
		v.sprite.rotation = -cos(u * PI) * 0.17 * d * -1.0
		if not is_instance_valid(lit.jet): return
		var mouth := v.position + v.sprite.point(0)
		var spot := Vector2(mouth.x + (150.0 + 90.0 * u) * d, f.y + 16 + 12 * sin(u * 11.0))
		lit.jet.visible = u > 0.06
		Legends.aim(lit.jet, mouth, spot + (spot - mouth).normalized() * 70.0, 300.0)
		if (spot.x - (f.x - w * 0.75 * d)) * d < 0.0 or (spot.x - (f.x + w * 0.8 * d)) * d > 0.0: return
		if int(u * 34) > int(lit.n): # the floor stays alight behind it
			lit.n = int(u * 34)
			b.shake(9)
			b.fx.burst("flame", spot, c, 9, 430, 0.8, 0.6, -190, true, 48)
			b.fx.burst("spark", spot, Color("ffd890"), 6, 660, 0.6, 0.5, 700, true, 30)
			var ember: Sprite2D = b.fx.spr("glow", spot + Vector2(0, 8), Color(c, 0.8), Vector2(1.7, 0.5), Vector2(3.4, 0.9), 1.9)
			ember.reparent(b.back)
			for k in 4: Legends.soon(b, 0.15 + k * 0.24, func(): b.fx.burst("flame", spot + Vector2(randf_range(-36, 36), 6), c, 3, 170, 0.5, 0.42, -230, true, 34))
			if int(lit.n) % 3 == 0: Sound.sfx("fire", 0.1, -2.0)
		for x: UnitView in foes:
			if lit.hit.has(x) or (spot.x - x.home.x) * d < 0.0: continue
			lit.hit[x] = true
			x.flash()
			_toss(x, d, 58, 0.13, 0.04, 0.2)
			Bosses._nudge(x, Vector2(36 * d, 0), 0.13, 0.4)
			Legends.boom(b, x.chest(), 270, c, 0.5), 0.0, 1.0, pass_)
	await b.wait(pass_)
	if b.skipping: return
	# only its shadow, and then all of it
	fly.kill()
	v.sprite.rotation = 0.0
	v.sprite.scale = own
	v.position = land
	v.sprite.position.y = floor_y - 1000
	b.cam(f.lerp(land, 0.45) + Vector2(0, -215), 0.92)
	var shade: Sprite2D = b.fx.spr("glow", land + Vector2(0, 6), Color(0, 0, 0, 0.85), Vector2(0.6, 0.12), Vector2(4.6, 0.95), 0.75, 0.0, 0.0, 0.0, false) # it is coming
	shade.reparent(b.back)
	await _till(b, v, 2.64)
	if b.skipping: return
	Sound.sfx("wind", 0.0, 5.0)
	var drop := v.sprite.create_tween()
	drop.tween_property(v.sprite, "position:y", floor_y, 0.29).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for i in 5: Legends.soon(b, 0.03 + i * 0.05, func(): v.sprite.ghost(Color(1.0, 0.5, 0.2, 0.4), 0.2))
	await _till(b, v, 2.94)
	if b.skipping: return
	Sound.sfx("heavy", 0.0, 6.0)
	Sound.sfx("break", 0.0, 0.0)
	b.shake(32)
	Bosses._break(b, land, one * 4.6, 9)
	SpiritStrike.shock(b, land, one * 8.5, c, 0.65)
	Grand.dust(b, land, one * 6.5, 8, 0.46, Color(0.68, 0.52, 0.45), 0.9)
	b.fx.burst("flame", land, c, 26, 760, 1.1, 0.7, -120, true, 46)
	for x: UnitView in foes: _toss(x, d, 74, 0.12, 0.04, 0.17)
	# one paw, and the other
	var line := Bosses._lined(foes, d)
	for i in 2:
		await _till(b, v, [3.22, 3.48][i])
		if b.skipping: return
		v.sprite.trailing = i == 1
		Sound.sfx("roar", 0.1, -3.0)
		_go(v, land + Vector2((34 + 40 * i) * d, 0), 0.18, Tween.TRANS_QUAD, Tween.EASE_IN)
		await _till(b, v, [3.35, 3.60][i])
		if b.skipping: return
		Sound.sfx("blades", 0.1, 2.0)
		Sound.sfx("wind", 0.0, 0.0)
		b.shake(15)
		for q in line.size():
			var x: UnitView = line[q]
			Legends.soon(b, q * 0.022, func():
				_claws(b, x.chest(), c, 0.55 * d * (1.0 if i == 0 else -1.0))
				x.flash()
				Bosses._nudge(x, Vector2(34 * d, 0), 0.08, 0.2))
	v.sprite.trailing = false
	await _bomb(b, v, foes, f, w, one, c)

## All the fire in the hall, pressed into one ball in front of its teeth; and it eats it; and then it lets go.
static func _bomb(b: Control, v: UnitView, foes: Array, f: Vector2, w: float, one: float, c: Color) -> void:
	var d: float = b._dir
	await _till(b, v, 3.84)
	if b.skipping: return
	# room first: a spring backwards on one beat
	var stand := v.home + Vector2(-one * 0.2 * d, 0)
	Sound.sfx("wind", 0.0, 4.0)
	Grand.dust(b, v.position, one * 6, 6, 0.36, Color(0.68, 0.52, 0.45), 0.7)
	_go(v, stand, 0.32, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	Legends.lift(v, one * 0.55, 0.16, 0.0, 0.16)
	b.cam(f.lerp(v.home, 0.52) + Vector2(0, -262), 0.87)
	await _till(b, v, 4.17)
	if b.skipping: return
	Sound.sfx("heavy", 0.0, 2.0)
	b.shake(16)
	Bosses._break(b, stand, one * 4, 6)
	Grand.dust(b, stand, one * 5, 6, 0.34, Color(0.68, 0.52, 0.45), 0.7)
	await _till(b, v, 4.42)
	if b.skipping: return
	# it gathers
	Legends.veil(b, Color("0a0201"), 0.30)
	Sound.sfx("roar", 0.0, -4.0)
	Sound.sfx("dark", 0.0, 2.0)
	var full := one * 1.02 # half the width of the ball at its largest
	var ball: ColorRect = Legends.light(b.fx, "bombcore", v.chest(), Vector2(4, 4), c, 1.60)
	var now := {"p": Vector2.ZERO, "r": 0.0, "ball": ball}
	var hold := func() -> Vector2:
		var m := v.position + v.sprite.point(0)
		return m + (v.position + v.sprite.point(2) - m).normalized() * (now.r * 0.80 + one * 0.42)
	now.p = hold.call()
	var grow := v.create_tween()
	grow.tween_method(func(_u: float):
		var s: float = v.sprite._t / 24.0
		var press := smoothstep(5.50, 5.64, s)
		var g := smoothstep(4.42, 5.42, s)
		g = lerpf(g, floorf(g * 5.0) / 5.0 + smoothstep(0.0, 0.45, fposmod(g * 5.0, 1.0)) / 5.0, 0.55) # it swells by gulps
		now.r = maxf(1.0, full * g * (1.0 + 0.035 * sin(s * 44.0) * g) * lerpf(1.0, 0.27, press))
		if s < 5.60: now.p = (now.p as Vector2).lerp(hold.call(), 0.35)
		var mouth: Vector2 = v.position + (v.sprite.point(0) + v.sprite.point(2)) / 2.0
		var at: Vector2 = (now.p as Vector2).lerp(mouth, smoothstep(5.74, 5.83, s))
		if not is_instance_valid(now.ball): return
		now.ball.size = Vector2.ONE * now.r / 0.44 * 2.0
		now.ball.pivot_offset = now.ball.size / 2.0
		now.ball.position = at - now.ball.size / 2.0
		now.ball.visible = s < 5.86
		now.ball.material.set_shader_parameter("crush", press), 0.0, 1.0, 1.6)
	# what it is made of: out of its own breast, off the burning floor, and out of the air
	for i in 116:
		Legends.soon(b, 0.02 + i * 0.0090, func():
			var from: Vector2
			match i % 3:
				0: from = v.position + v.sprite.point(8) + Vector2(randf_range(-30, 30), randf_range(-24, 24))
				1: from = Vector2(f.x + randf_range(-0.65, 0.65) * w, f.y + randf_range(-20, 34))
				_: from = (now.p as Vector2) + Vector2.from_angle(randf() * TAU) * randf_range(170, 330)
			_falls_in(b, from, now, c, i % 4 == 1, one))
	for i in 7: Legends.soon(b, 0.18 + i * 0.13, func(): # and the hall feels it
		b.shake(5 + i * 2)
		Sound.sfx("wind", 0.1, -5.0 + i)
		var p: Vector2 = now.p
		Legends.arc(b, p + Vector2(0, now.r * 0.96), Vector2(p.x + randf_range(-1.5, 1.5) * one, stand.y + randf_range(-10, 24)), Color("ff8a3a"), 120.0 + i * 12.0, 0.2)
		Grand.rocks(b, Vector2(p.x, stand.y + 10), one * 3.4, 2, 120, 60.0)
		var pull := Legends.light(b.back, "innerfire", Vector2(p.x, stand.y + 6), Vector2(one * (2.6 + i * 0.5), one * 0.8), c, 0.3, {"power": 0.55})
		pull.create_tween().tween_property(pull, "modulate:a", 0.0, 0.3)
		for x: UnitView in foes: Bosses._nudge(x, Vector2((-7 - i * 2) * d, 0), 0.06, 0.12))
	await _till(b, v, 5.50)
	if b.skipping: return
	# pressed together
	Sound.sfx("dark", 0.0, 5.0)
	Sound.sfx("wind", 0.0, 4.0)
	for i in 3: Legends.soon(b, i * 0.035, func():
		var q := Legends.light(b.fx, "innerfire", now.p, Vector2.ONE * one * (5.4 - i), c, 0.2, {"power": 0.32})
		q.scale = Vector2.ONE * 1.25
		q.create_tween().tween_property(q, "scale", Vector2.ONE * 0.15, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))
	b.cam((now.p as Vector2).lerp(f, 0.30) + Vector2(0, 30), 0.95)
	await _till(b, v, 5.86)
	if b.skipping: return
	# and eaten
	if is_instance_valid(now.ball): now.ball.visible = false
	var jaws := v.position + (v.sprite.point(0) + v.sprite.point(2)) / 2.0
	Sound.sfx("hit", 0.0, 5.0)
	Sound.sfx("rock", 0.0, 3.0)
	b.shake(20)
	b.fx.burst("spark", jaws, Color("ffd890"), 26, 900, 0.32, 0.45, 900, true, 26)
	# it goes down: one light behind the teeth, in the throat, in the breast
	var lump: ColorRect = Legends.light(b.fx, "innerfire", jaws, Vector2.ONE * one * 1.6, c, 0.97, {"power": 0.0})
	now.lump = lump
	var down := v.create_tween()
	down.tween_method(func(_u: float):
		if not is_instance_valid(now.lump): return
		var s: float = v.sprite._t / 24.0
		var mouth := v.sprite.point(0)
		var throat := v.sprite.point(10)
		var breast := v.sprite.point(8)
		var k := smoothstep(5.88, 6.12, s)
		var p := mouth.lerp(throat, k).lerp(throat.lerp(breast, smoothstep(6.10, 6.30, s)), k)
		var up := smoothstep(6.62, 6.77, s) # and up again
		p = p.lerp(throat, minf(up * 2.0, 1.0)).lerp(mouth, maxf(up * 2.0 - 1.0, 0.0))
		var big := lerpf(1.35, 3.3, smoothstep(6.22, 6.60, s)) * (1.0 + 0.07 * sin(s * 58.0) * smoothstep(6.25, 6.6, s)) * lerpf(1.0, 0.62, up)
		now.lump.size = Vector2.ONE * one * big
		now.lump.pivot_offset = now.lump.size / 2.0
		now.lump.position = v.position + p - now.lump.size / 2.0
		now.lump.material.set_shader_parameter("power", smoothstep(5.86, 5.94, s) * lerpf(0.75, 1.0, smoothstep(6.2, 6.6, s))), 0.0, 1.0, 0.97)
	await _till(b, v, 6.14)
	if b.skipping: return
	Sound.sfx("heavy", 0.0, -3.0) # it lands in the furnace
	b.shake(9)
	await _till(b, v, 6.30)
	if b.skipping: return
	# it holds it: smoke between its teeth, and the ground under it gives
	Sound.sfx("dark", 0.0, 0.0)
	for i in 5: Legends.soon(b, i * 0.075, func():
		var m := v.position + v.sprite.point(0)
		b.shake(5 + i * 3)
		b.fx.burst("smoke", m, Color(0.30, 0.24, 0.24, 0.75), 3, 240, 0.55, 0.6, -160, true, 22, false)
		b.fx.burst("spark", v.position + v.sprite.point(8), Color("ffb050"), 6, 420, 0.5, 0.35, -200, true, 60)
		if i % 2: Bosses._break(b, stand + Vector2(randf_range(-1, 1) * one, 4), one * 2, 3))
	await _till(b, v, 6.77)
	if b.skipping: return
	# out
	Sound.sfx("fire", 0.0, 6.0)
	Sound.sfx("roar", 0.0, 6.0)
	Sound.sfx("heavy", 0.0, 6.0)
	b.shake(38)
	b.cam(f.lerp(v.home, 0.40) + Vector2(0, -215), 0.91)
	var pour := 0.90
	var m0 := v.position + v.sprite.point(0)
	var flare := Legends.light(b.fx, "innerfire", m0, Vector2.ONE * one * 3.6, c, pour * 0.95, {"power": 0.85})
	flare.create_tween().tween_property(flare, "modulate:a", 0.0, pour * 0.9).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	now.flare = flare
	SpiritStrike.shock(b, stand, one * 9, c, 0.6)
	Grand.dust(b, stand + Vector2(-one * d, 0), one * 6, 7, 0.42, Color(0.68, 0.52, 0.45), 0.9)
	_go(v, stand + Vector2(-one * 0.55 * d, 0), pour, Tween.TRANS_QUAD, Tween.EASE_OUT) # it is pushed back by its own fire
	var thick := one * 4.1
	var beam: ColorRect = Legends.light(b.fx, "bombbeam", f, Vector2(10, 10), c, pour)
	var under: ColorRect = Legends.light(b.back, "innerfire", f + Vector2(0, 14), Vector2(w * 3.0, one * 2.4), c, pour, {"power": 0.75})
	under.position.x += w * 0.2 * d
	now.beam = beam
	var pierce := v.create_tween()
	pierce.tween_method(func(u: float):
		if not is_instance_valid(now.beam): return
		var m := v.position + v.sprite.point(0)
		var aimed := Vector2(f.x, f.y - 92 + 20 * cos(u * PI))
		var to := m + (aimed - m).normalized() * (absf(f.x - m.x) + w * 0.5 + 760.0)
		Legends.aim(now.beam, m, to, thick)
		now.beam.material.set_shader_parameter("ratio", now.beam.size.x / thick)
		if is_instance_valid(now.flare): now.flare.position = m - now.flare.size / 2.0, 0.0, 1.0, pour)
	var line := Bosses._lined(foes, d)
	for i in 10: Legends.soon(b, 0.06 + i * 0.075, func():
		b.shake(17 - i * 0.6)
		if i % 3 == 0: Sound.sfx("fire", 0.1, 1.0)
		if i % 3 == 1: Sound.sfx("heavy", 0.1, -3.0)
		var m := v.position + v.sprite.point(0)
		b.fx.burst("spark", m, Color("ffd890"), 7, 820, 0.7, 0.35, 300, true, 20)
		for q in line.size():
			var x: UnitView = line[q]
			x.flash()
			x.position.x = x.home.x + (16 + i * 9) * d + randf_range(-6, 6)
			b.fx.burst("flame", Vector2(x.position.x, f.y + 8), c, 4, 560, 0.9, 0.5, -240, true, 60)
			if (q + i) % 3 == 0: b.fx.burst("spark", x.chest(), Color("ffd890"), 6, 900, 0.7, 0.4, 500, true, 44))
	await _till(b, v, 7.52)
	if b.skipping: return
	# and what it went through goes up, one after the other
	for q in line.size():
		var x: UnitView = line[q]
		Legends.soon(b, q * 0.035, func():
			Legends.light(b.fx, "blast", x.home + Vector2(20 * d, -100), Vector2(400, 440), c, 0.7)
			_toss(x, d, 80, 0.12, 0.03, 0.2)
			Bosses._nudge(x, Vector2(96 * d, 0), 0.12, 0.5)
			b.fx.burst("smoke", x.home, Color(0.32, 0.25, 0.25, 0.7), 5, 260, 0.9, 1.0, -120, true, 60, false))
	Legends.soon(b, 0.16, func(): for i in 6: Legends.soon(b, i * 0.1, func():
		b.fx.burst("smoke", v.position + v.sprite.point(0), Color(0.34, 0.28, 0.28, 0.7), 2, 90, 0.5, 0.9, -190, true, 12, false)))
	await b.wait(0.12)
	if b.skipping: return
	Bosses._strike(b, foes, f, c, "land_fire")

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

## Three claws across one body.
static func _claws(b: Control, p: Vector2, c: Color, tilt: float) -> void:
	for i in 3:
		var q := Legends.light(b.fx, "slash", p + Vector2(0, (i - 1) * 40).rotated(tilt), Vector2(330 - absf(i - 1) * 70, 84), c, 0.26 + i * 0.03)
		q.rotation = tilt
	b.fx.burst("spark", p, c.lightened(0.3), 12, 700, 0.6, 0.4, 700, true, 40)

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
