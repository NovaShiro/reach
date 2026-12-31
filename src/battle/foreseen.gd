class_name Foreseen
## The Eater of Futures, No Tomorrow. It has watched this day already. What they see first is not the blow but the blow that is going to be: a pale one of it strikes,
## they lift their weapons against that, and then it does strike, there, where they already are. Twice with its claws; and then it rises as high as it goes and falls on them.

const AHEAD := 0.24 # seconds
const PALE := Color(0.50, 0.72, 1.35)

static func strikes(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var blue := Color("7ab8ff")
	var one := Blow.open(b, v, Color("04050f"), 0.42, Color(0.55, 0.78, 1.0))
	var line := Bosses._lined(foes, d)
	b.cam(v.home + Vector2(100 * d, -one * 1.75), 1.16)
	Sound.sfx("wind", 0.0, -2.0)
	Sound.sfx("wind", 0.0, 3.0)
	Blow.guard(b, line, "brace", 0.05)
	await Bodies._till(b, v, 0.30)
	if b.skipping: return
	Sound.sfx("roar", 0.0, -5.0)
	await Bodies._till(b, v, 0.92)
	if b.skipping: return
	# along the ground, until its claws can reach the last of them
	var stand := Vector2(Bodies._front(foes, d) - (absf(v.sprite.point(2, 1.58 * 24.0).x) * 0.72) * d, f.y + 6.0)
	Bodies._pass(v, stand, 0.38, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	b.cam(f.lerp(stand, 0.42) + Vector2(0, -185), 1.06)
	Sound.sfx("rip", 0.0, -4.0)
	for i in 6: b._later(0.05 + i * 0.055, func():
		if b.skipping: return
		b.fx.burst("smoke", v.position + Vector2(randf_range(-50, 50), 4), Color(0.44, 0.44, 0.56, 0.5), 3, 170, 0.4, 0.7, -16, true, 40, false))
	var pale := _pale(b, v)
	for n in 2:
		var hit: float = [1.545, 2.065][n]
		var up := -1.0 if n == 0 else 1.0
		var a := f + Vector2(-(w * 0.40 + 60.0) * d, -190.0 + 30.0 * up)
		var z := f + Vector2((w * 0.46 + 50.0) * d, -60.0 - 26.0 * up)
		await Bodies._till(b, v, hit - AHEAD)
		if b.skipping: return
		Blow.claws(b, a, z, 4, 34.0, Color(0.30, 0.48, 0.95, 0.55), 6.0, 0.13 * up * d, 0.34) # so it will be
		Sound.sfx("swing", 0.1, -6.0)
		for x: UnitView in line: if not x.dead: x._poses("brace", [[1, 0.04], [2, 1.0]])
		await Bodies._till(b, v, hit - 0.10)
		if b.skipping: return
		v.sprite.trailing = true
		Sound.sfx("swing", 0.05, 8.0)
		await Bodies._till(b, v, hit)
		if b.skipping: return
		Blow.claws(b, a, z, 4, 34.0, Color(0.55, 0.76, 1.0, 1.0), 17.0, 0.13 * up * d, 0.30) # and so it is
		Sound.sfx("rip", 0.0, 5.0)
		Sound.sfx("blades", 0.05, 3.0)
		b.shake(24 + 6 * n)
		Blow.land(b, line, n, d, 0.75 + 0.2 * n, "brace", 0.05)
		for x: UnitView in line: if not x.dead: b.fx.burst("spark", x.shield(), Color("cfe4ff"), 7, 560, 0.35, 0.4, 600, true, 12)
		b._later(0.14, func(): if not b.skipping: v.sprite.trailing = false)
	# as high as it goes
	await Bodies._till(b, v, 2.32)
	if b.skipping: return
	b.cam(f.lerp(stand, 0.5) + Vector2(0, -one * 1.75), 0.98)
	Legends.veil(b, Color("02030a"), 0.30, 0.35)
	Sound.sfx("roar", 0.0, 4.0)
	Sound.sfx("ult", 0.0, -3.0)
	for x: UnitView in line: b._later(0.16 + randf() * 0.1, func(): if not b.skipping and not x.dead: x.guard("guard"))
	var under := Vector2(stand.x + absf(v.sprite.point(2, 3.10 * 24.0).x) * 0.72 * d, f.y + 8.0)
	for i in 10: b._later(0.05 + i * 0.045, func(): # every tomorrow there is runs into that eye
		if b.skipping: return
		var from := f + Vector2(randf_range(-0.7, 0.7) * w, -randf_range(20, 130))
		var s: Sprite2D = b.fx.spr("spark", from, Color(0.62, 0.82, 1.0, 0.95), Vector2(0.30, 0.10), Vector2(0.10, 0.04), 0.34)
		var to := Blow.at(v, 10)
		s.rotation = (to - from).angle()
		s.create_tween().tween_property(s, "position", to, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))
	await Bodies._till(b, v, 2.94)
	if b.skipping: return
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 10.0)
	Bodies._pass(v, stand + Vector2(clampf(absf(f.x - under.x), 0.0, 130.0) * d, 0), 0.15, Tween.TRANS_QUAD, Tween.EASE_IN)
	b.cam(f + Vector2(-30 * d, -165), 1.12)
	await Bodies._till(b, v, 3.085)
	if b.skipping: return
	pale.queue_free()
	Legends.blink(b, Color("b8d4ff"), 0.20, 0.12)
	Blow.quake(b, f, w + 110.0, blue, 1.15)
	for i in 2: Blow.claws(b, f + Vector2((-w * 0.30 + i * w * 0.42) * d, -250), f + Vector2((-w * 0.18 + i * w * 0.52) * d, 26), 4, 30.0, Color(0.55, 0.76, 1.0, 1.0), 19.0, 0.05, 0.36)
	for i in 8: # sixteen claws went into the floor: it is torn open away from it
		var side := (i - 3.5) / 3.5
		var from := f + Vector2((-0.1 + 0.05 * absf(side)) * w * d, side * 34.0 + 6.0)
		Blow.claws(b, from, from + Vector2((w * 0.62 + 170.0 - 70.0 * absf(side)) * d, side * 46.0), 1, 0.0, Color(0.45, 0.68, 1.0, 1.0), 26.0, 0.0, 0.62, b.back)
	Sound.sfx("crit", 0.0, 3.0)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "guard"
		b.fx.burst("spark", x.position + Vector2(0, -20), Color("cfe4ff"), 9, 640, 0.5, 0.4, 900, true, 24)
	_leaves(b, v)

## Itself, a moment from now.
static func _pale(b: Control, v: UnitView) -> UnitSprite:
	var e := Legends.double(b, v, v.position, Color(PALE, 0.0))
	e.material = CanvasItemMaterial.new()
	(e.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	e.play("big", 0.0, false)
	e.process_priority = 60
	e.create_tween().set_loops().tween_callback(func():
		var s := v.sprite._t / 24.0
		e._t = v.sprite._t + AHEAD * 24.0
		e.position = v.position + v.sprite.position + Vector2(34.0 * b._dir, 1)
		var a := 0.0
		for q in [[1.20, 1.56], [1.74, 2.08], [2.66, 3.09]]: a = maxf(a, smoothstep(q[0], q[0] + 0.10, s) * (1.0 - smoothstep(q[1] - 0.12, q[1], s)))
		e.modulate.a = 0.62 * a).set_delay(0.001)
	return e

static func _leaves(b: Control, v: UnitView) -> void:
	await Bodies._till(b, v, 3.72)
	v.sprite.trailing = false
	if not b.skipping and not v.dead:
		Bodies._pass(v, v.home, 0.85, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		b.fx.burst("smoke", v.position, Color(0.44, 0.44, 0.56, 0.5), 5, 170, 0.5, 0.8, -16, true, 50, false)
	await Blow.close(b, v, 4.96)
