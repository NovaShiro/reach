class_name LastFlight
## The Last Angel, Heaven, One Last Time. One beat of the wings carries it into them behind the halberd; round, and round again the other way.
## Then it goes straight up, out of sight, as high as it once lived; and it comes back the way it came the first time. It fell.

const SUN := Color("ffe6a8")

static func falls(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("0a0810"), 0.44, Color(1.0, 0.92, 0.75))
	var line := Bosses._lined(foes, d)
	b.cam(v.home + Vector2(40 * d, -one * 1.2), 1.30)
	Sound.sfx("wind", 0.0, 0.0)
	Blow.guard(b, line, "brace", 0.03)
	await Bodies._till(b, v, 0.62)
	if b.skipping: return
	var stand := Vector2(Bodies._front(foes, d) - one * 1.50 * d, f.y + 10.0)
	b.cam(f.lerp(stand, 0.42) + Vector2(0, -170), 1.12)
	_beat(b, v, one, 1.0)
	Bodies._pass(v, stand + Vector2(0, -34), 0.44, Tween.TRANS_QUAD, Tween.EASE_IN)
	await Bodies._till(b, v, 1.05)
	if b.skipping: return
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 7.0)
	Bodies._pass(v, stand, 0.10, Tween.TRANS_QUAD, Tween.EASE_OUT)
	_round(b, f, w, d, -1.0, -96.0)
	await Bodies._till(b, v, 1.17)
	if b.skipping: return
	_struck(b, line, 0, d, 0.6)
	b._scrape(stand, d, 0.9)
	await Bodies._till(b, v, 1.42)
	if b.skipping: return
	v.sprite.trailing = false
	await Bodies._till(b, v, 1.54)
	if b.skipping: return
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 8.0)
	Bodies._pass(v, stand + Vector2(30 * d, 0), 0.14, Tween.TRANS_QUAD, Tween.EASE_OUT)
	_round(b, f + Vector2(24 * d, 0), w, d, 1.0, -150.0)
	await Bodies._till(b, v, 1.64)
	if b.skipping: return
	_struck(b, line, 1, d, 0.8)
	await Bodies._till(b, v, 1.90)
	if b.skipping: return
	v.sprite.trailing = false
	# up
	b.cam(stand.lerp(f, 0.35) + Vector2(0, -200), 1.0)
	await Bodies._till(b, v, 2.27)
	if b.skipping: return
	_beat(b, v, one, 1.7)
	Sound.sfx("rock", 0.0, 2.0)
	Grand.crater(b, v.position + Vector2(0, 8), one * 2.3, Color(SUN, 0.3), 0.9, Color(0.62, 0.60, 0.64))
	b.shake(20)
	v.z_index = 4
	Bodies._pass(v, stand + Vector2(-20 * d, -1150), 0.30, Tween.TRANS_QUAD, Tween.EASE_IN)
	Blow.claws(b, stand + Vector2(0, -80), stand + Vector2(-20 * d, -900), 1, 0.0, Color(SUN, 0.8), 60.0, 0.0, 0.5)
	for i in 16: _feather(b, stand + Vector2(randf_range(-90, 90), -randf_range(80, 420)), randf_range(0.7, 1.5))
	for x: UnitView in line: b._later(0.10 + randf() * 0.12, func(): if not b.skipping and not x.dead: x.guard("guard"))
	# nothing; only its light, high over them, and its shadow
	await Bodies._till(b, v, 2.62)
	if b.skipping: return
	Legends.veil(b, Color("06040a"), 0.24, 0.3)
	var hit := f + Vector2(-30 * d, 6)
	var star: Sprite2D = b.fx.spr("spark", hit + Vector2(-140 * d, -620), Color(SUN, 1.0), Vector2(0.10, 0.10), Vector2(0.95, 0.95), 0.50)
	star.create_tween().tween_property(star, "position", hit + Vector2(-110 * d, -480), 0.50).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	Sound.sfx("light", 0.0, 2.0)
	Sound.sfx("wind", 0.0, 7.0)
	var shade := Sprite2D.new()
	shade.texture = Db.tex("fx/glow")
	shade.modulate = Color(0, 0, 0, 0.0)
	shade.position = hit
	shade.scale = Vector2(500, 130) / float(shade.texture.get_width())
	b.back.add_child(shade)
	shade.create_tween().tween_property(shade, "modulate:a", 0.8, 0.45)
	await Bodies._till(b, v, 3.02)
	if b.skipping:
		shade.queue_free()
		return
	# down: the point goes into the middle of them, and it comes to its knees behind the shaft, before them
	var land := hit - Vector2(v.sprite.point(2, 3.24 * 24.0).x, 0)
	land.x = minf(land.x * d, (Bodies._front(foes, d) - one * 0.55 * d) * d) * d
	land.y = f.y + 10.0
	v.position = land + Vector2(-330 * d, -1050)
	v.sprite.trailing = true
	Bodies._pass(v, land, 0.17, Tween.TRANS_QUAD, Tween.EASE_IN)
	Blow.claws(b, land + Vector2(-380 * d, -1100), hit, 1, 0.0, Color(SUN, 1.0), 150.0, 0.0, 0.42)
	Blow.claws(b, land + Vector2(-380 * d, -1100), hit, 1, 0.0, Color(1, 1, 1, 1), 60.0, 0.0, 0.46)
	await Bodies._till(b, v, 3.19)
	shade.queue_free()
	if b.skipping: return
	v.z_index = 0
	Legends.blink(b, Color("fff2d0"), 0.36, 0.20)
	Blow.quake(b, hit, w + 210.0, SUN, 1.4)
	b.cam(f.lerp(land, 0.3) + Vector2(0, -165), 1.12)
	Sound.sfx("land_light", 0.0, 8.0)
	Sound.sfx("crit", 0.0, 4.0)
	for i in 11: # the light it brought with it goes out along the floor and up
		var a := -PI * (0.06 + 0.88 * i / 10.0)
		Blow.claws(b, hit, hit + Vector2(cos(a) * (w * 0.6 + 240.0), sin(a) * 330.0), 1, 0.0, Color(SUN, 0.9), 40.0, 0.0, 0.40)
	for i in 34: _feather(b, hit + Vector2(randf_range(-1.0, 1.0) * (w * 0.7 + 120.0), -randf_range(160, 560)), randf_range(1.3, 2.6))
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "root"
		b.fx.burst("spark", x.chest(), SUN, 9, 760, 0.45, 0.45, 700, true, 22)
	_rises(b, v)

static func _beat(b: Control, v: UnitView, one: float, k: float) -> void:
	Sound.sfx("wind", 0.0, 6.0 * k)
	b.shake(7 * k)
	for s in [-1.0, 1.0]: for i in 4:
		b.fx.burst("smoke", v.position + Vector2(s * (30 + 34 * i) * k, 2), Color(0.66, 0.62, 0.70, 0.55), 2, 240 * k, 0.4, 0.7, -14, true, 26, false)
	for i in int(5 * k): _feather(b, v.position + Vector2(randf_range(-1.0, 1.0) * one, -one * randf_range(0.8, 1.9)), randf_range(0.8, 1.5))

static func _struck(b: Control, line: Array, n: int, d: float, k: float) -> void:
	Sound.sfx("block", 0.05, 5.0)
	Sound.sfx("heavy", 0.05, 2.0)
	b.shake(20 + 8 * n)
	Blow.land(b, line, n, d, k, "brace", 0.05, 70.0)
	for x: UnitView in line: if not x.dead: b.fx.burst("spark", x.shield(), SUN, 8, 640, 0.35, 0.4, 700, true, 16)

## The path of the halberd's head: half round them, flat, near us or far from us.
static func _round(b: Control, f: Vector2, w: float, d: float, way: float, h: float) -> void:
	var r := Vector2(w * 0.5 + 150.0, 74.0)
	var a := f + Vector2(-r.x * d, h - r.y * 0.3 * way)
	var z := f + Vector2(r.x * d, h + r.y * 0.9 * way * -1.0)
	if way > 0.0: Blow.claws(b, z, a, 1, 0.0, Color(SUN, 1.0), 64.0, -0.16 * d, 0.30)
	else: Blow.claws(b, a, z, 1, 0.0, Color(SUN, 1.0), 64.0, -0.16 * d, 0.30)

static func _feather(b: Control, p: Vector2, dur: float) -> void:
	var s := Sprite2D.new()
	s.texture = Db.tex("grand/b_feather")
	s.scale = Vector2.ONE * randf_range(26, 46) / float(maxi(s.texture.get_width(), s.texture.get_height()))
	s.modulate = Color(0.86, 0.82, 0.90, 0.95)
	s.position = p
	s.rotation = randf() * TAU
	b.fx.add_child(s)
	var t := s.create_tween()
	t.set_parallel()
	t.tween_property(s, "position", p + Vector2(randf_range(-70, 70), randf_range(120, 260)), dur).set_trans(Tween.TRANS_SINE)
	t.tween_property(s, "rotation", s.rotation + randf_range(-2.2, 2.2), dur).set_trans(Tween.TRANS_SINE)
	t.tween_property(s, "modulate:a", 0.0, dur * 0.4).set_delay(dur * 0.6)
	t.chain().tween_callback(s.queue_free)

static func _rises(b: Control, v: UnitView) -> void:
	await b.wait(0.08)
	v.sprite.trailing = false
	await Bodies._till(b, v, 4.24)
	if not b.skipping and not v.dead: Bodies._pass(v, v.home, 0.72, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	await Blow.close(b, v, 5.04)
