class_name Grand
## The great skills, told like the classic ninja games: power gathers in a circle underfoot, something crosses the field,
## and then something enormous lands and breaks the ground. Every function ends at the moment the numbers should appear.

static func has(id: String) -> bool: return id == "hagane_u"

static func play(b: Control, id: String, v: UnitView, foes: Array) -> void:
	b.fx.gain = 0.6
	Vfx.gain = 0.6
	match id:
		"hagane_u": await _every_blade(b, v, foes)

# ---- building blocks ----
static func put(host: Node, n: String, p: Vector2, s: Vector2) -> Painted: return SpiritStrike.piece(host, "/" + n, p, s)

## A summoning circle lying on the ground, turning. It fades in, stays, and fades out.
static func circle(b: Control, foot: Vector2, c: Color, k: float, dur: float) -> void:
	var flat := Node2D.new()
	flat.position = foot
	flat.scale = Vector2(k, k * 0.3)
	b.back.add_child(flat)
	for i in 2:
		var s := put(flat, "circle", Vector2.ZERO, Vector2.ONE * (1.0 - 0.45 * i))
		s.modulate = Color(c.lightened(0.15 + 0.35 * i), 0.0)
		s.material = CanvasItemMaterial.new()
		s.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		var t := s.create_tween()
		t.tween_property(s, "modulate:a", 0.95, 0.18)
		t.parallel().tween_property(s, "rotation", (2.2 if i == 0 else -3.0) * dur, dur)
		t.tween_property(s, "modulate:a", 0.0, 0.3)
	var u := flat.create_tween()
	u.tween_property(flat, "scale", flat.scale, 0.22).from(flat.scale * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	u.tween_interval(dur + 0.1)
	u.tween_callback(flat.queue_free)

## Rolling clouds of dust along the ground: most of them behind the fighters, low ones in front.
static func dust(b: Control, foot: Vector2, wide: float, n: int, k: float, tint := Color.WHITE, life := 1.1) -> void:
	for i in n:
		var u := (i + 0.5) / n * 2.0 - 1.0
		var near := i % 3 == 0
		var s := put(b.fx if near else b.back, "puff_a" if i % 2 else "puff_b", foot + Vector2(u * wide * 0.32, 24 if near else 8), Vector2.ZERO)
		s.offset = Vector2(0, -130)
		s.modulate = Color(tint, 0.0)
		var z := k * randf_range(0.75, 1.15) * (0.42 if near else 1.0)
		var t := s.create_tween().set_parallel()
		t.tween_property(s, "scale", Vector2(z * (1 if randf() < 0.5 else -1), z), life).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "position", s.position + Vector2(u * wide * 0.3, -14), life).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "modulate:a", 0.92, 0.06)
		t.tween_property(s, "modulate:a", 0.0, life * 0.5).set_delay(life * 0.5)
		t.chain().tween_callback(s.queue_free)

## Broken ground under a blow. Slabs jut out for a moment, then sink away.
static func crater(b: Control, foot: Vector2, wide: float, c: Color, stay := 1.3) -> void:
	var k := wide / 1000.0
	var g: Sprite2D = b.fx.spr("glow", foot, Color(c, 0.9), Vector2(1.0, 0.4), Vector2(wide / 64.0, wide / 230.0), stay)
	g.reparent(b.back)
	var s := put(b.back, "crater", foot + Vector2(0, -12), Vector2(k * 0.5, k * 0.2))
	var t := s.create_tween()
	t.tween_property(s, "scale", Vector2(k, k), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(stay)
	t.tween_property(s, "modulate:a", 0.0, 0.5)
	t.tween_callback(s.queue_free)

## Rocks torn from the ground. lift: they hang in the air first; otherwise they are thrown and fall.
static func rocks(b: Control, foot: Vector2, wide: float, n: int, high: float, lift := 0.0) -> void:
	for i in n:
		var p := foot + Vector2(randf_range(-0.5, 0.5) * wide, randf_range(-14, 22))
		var k := randf_range(0.1, 0.34)
		var s := put(b.fx if i % 3 == 0 else b.back, "rock_" + ["a", "b", "c"][i % 3], p, Vector2.ONE * k)
		s.rotation = randf() * TAU
		var up := randf_range(0.45, 1.0) * high
		var t := s.create_tween()
		if lift > 0.0:
			t.tween_property(s, "position:y", p.y - up, lift).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(s, "rotation", s.rotation + randf_range(-1.5, 1.5), lift)
			t.parallel().tween_property(s, "scale", s.scale, lift * 0.4).from(Vector2.ZERO)
			t.tween_property(s, "position", s.position + Vector2((p.x - foot.x) * 2.4, -up - 260), 0.35).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(s, "modulate:a", 0.0, 0.35)
		else:
			var dur := randf_range(0.7, 1.1)
			var far := (p.x - foot.x) * randf_range(1.2, 2.2) + randf_range(-60, 60)
			t.tween_method(func(q: float):
				s.position = p + Vector2(far * q, -4.0 * up * q * (1.0 - q))
				s.rotation += 0.12, 0.0, 1.0, dur)
			t.tween_property(s, "modulate:a", 0.0, 0.25)
		t.tween_callback(s.queue_free)

## A standing column of light: white heart, coloured skirt.
static func column(b: Control, foot: Vector2, wide: float, c: Color, dur := 0.7) -> void:
	var s: Sprite2D = b.fx.spr("pillar", foot + Vector2(0, -330), Color(c, 1), Vector2(wide / 190.0 * 0.3, 1.5), Vector2(wide / 190.0, 1.5), dur)
	s.reparent(b.back)
	b.fx.spr("pillar", foot + Vector2(0, -330), Color(1, 1, 1, 0.9), Vector2(wide / 190.0 * 0.5, 1.5), Vector2(0.02, 1.5), dur * 0.6)

# ---- the skills ----
## Hagane: cuts through, leaps back, and calls every blade he owns. They swirl, they fly, and the greatest one falls from the sky.
static func _every_blade(b: Control, v: UnitView, foes: Array) -> void:
	var red := Color("ff3048")
	var f: Vector2 = b._middle(foes)
	var d: float = b._dir
	var wide := SpiritStrike.span(foes)
	circle(b, v.home + Vector2(0, 4), red, 0.36, 2.6)
	Vfx.energy(b.back, v.home, Vector2(300, 420), red, 0.9, 1.4, 1.0)
	Sound.sfx("buff")
	await b.wait(0.3)
	if b.skipping: return
	# one cut through all of them, and back
	b.cam(f + Vector2(-130 * d, -130), 1.16)
	Sound.sfx("slash")
	b._blink(v, f + Vector2(-150 * d, 4))
	await b.wait(v.swing("attack", 36.0, 2))
	if b.skipping: return
	SpiritStrike.slash(b, f + Vector2(0, -95), Vector2(wide + 160, 300), -0.12 * d, red, 0.5, 0.4)
	b.shake(12)
	for x in foes:
		x.flash()
		b.fx.burst("spark", x.chest(), Color(1, 0.8, 0.75), 12, 560, 0.5, 0.45, 300)
	await b.wait(0.2)
	v.sprite.trailing = false
	v.move_to(v.home, 0.34, Tween.TRANS_SINE, Tween.EASE_OUT, 90.0)
	v.sprite.play("leap", 10.0, false)
	v.ghosting = true
	b.cam(v.home + Vector2(150 * d, -190), 1.08)
	await b.wait(0.36)
	if b.skipping: return
	v.ghosting = false
	v.sprite.play("cast", 16.0, false)
	# the blades rise out of the circle and swirl around him
	Sound.sfx("ult")
	var blades: Array = []
	var turn := [0.0]
	var c := v.home + Vector2(0, -150)
	for i in 16:
		var s := put(b.fx, "blade", v.home, Vector2.ZERO)
		blades.append(s)
	var swirl := func(q: float):
		for i in blades.size():
			if not is_instance_valid(blades[i]) or blades[i].has_meta("gone"): continue
			var s: Painted = blades[i]
			var a := TAU * i / blades.size() + q * 7.0
			var near := 0.5 + 0.5 * sin(a)
			var r := (150.0 + 55.0 * (i % 3)) * minf(1.0, q * 3.2)
			var rise := minf(1.0, q * 2.6)
			s.position = c + Vector2(cos(a) * r, sin(a) * r * 0.34 + (1.0 - rise) * 150 - (i % 4) * 42 + 40)
			s.rotation = -PI / 2 + cos(a) * 0.5
			s.scale = Vector2.ONE * lerpf(0.19, 0.3, near) * rise
			s.z_index = 1 if near > 0.5 else -1
			s.modulate = Color.WHITE.darkened(0.45 * (1.0 - near))
	var spin: Tween = b.fx.create_tween()
	spin.tween_method(swirl, 0.0, 1.0, 1.25)
	Vfx.energy(b.back, v.home, Vector2(380, 520), red, 1.1, 1.8, 1.0)
	await b.wait(0.75)
	if b.skipping:
		for s in blades: s.queue_free()
		return
	# they turn towards the enemy and fly
	b.cam(f + Vector2(-90 * d, -140), 1.04)
	for i in blades.size():
		var s: Painted = blades[i]
		var x: UnitView = foes[i % foes.size()]
		b._later(i * 0.034, func():
			if not is_instance_valid(s): return
			s.set_meta("gone", true)
			s.z_index = 2
			s.modulate = Color.WHITE
			var to: Vector2 = x.chest() + Vector2(randf_range(-34, 34), randf_range(-60, 60))
			var way := (to - s.position).normalized()
			s.scale = Vector2(0.4, 0.34)
			s.rotation = way.angle()
			var t := s.create_tween()
			t.tween_property(s, "position", to, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			b.fx.spr("beam", to - way * 260, Color(1, 0.5, 0.5, 0.8), Vector2(2.0, 0.5), Vector2(8.0, 0.1), 0.26, way.angle(), 0, 0.09)
			t.tween_callback(func():
				x.flash()
				if i % 3 == 0: Sound.sfx("slash")
				b.shake(7)
				b.fx.impact(to, d, red, 0.8)
				b.fx.burst("spark", to, Color(1, 0.75, 0.7), 8, 520, 0.4, 0.45, 300))
			t.tween_property(s, "position", to + way * 520, 0.16)
			t.parallel().tween_property(s, "modulate:a", 0.0, 0.16)
			t.tween_callback(s.queue_free))
	await b.wait(0.72)
	if b.skipping: return
	dust(b, f, wide, 6, 0.42, Color(0.92, 0.84, 0.82), 1.0)
	# a dark ring opens in the sky, a thin line of light marks the place
	Sound.sfx("dark")
	b.cam(f + Vector2(-40 * d, -250), 0.98)
	var sky: Vector2 = f + Vector2(10 * d, -470)
	circle(b, sky, red, 0.62, 0.9)
	circle(b, f + Vector2(0, 6), red, minf(0.9, wide / 900.0), 0.75)
	b.fx.spr("pillar", f + Vector2(10 * d, -230), Color(1, 0.3, 0.35, 1), Vector2(0.02, 1.0), Vector2(0.12, 1.0), 0.7)
	rocks(b, f, wide, 14, 190, 0.62)
	b.shake(8)
	await b.wait(0.56)
	if b.skipping: return
	var great := put(b.back, "colossus", sky + Vector2(0, -900), Vector2(0.52, 0.52))
	great.offset = Vector2(0, -600) # its point is the origin
	great.z_index = 1
	var fall := great.create_tween()
	fall.tween_property(great, "position", f + Vector2(10 * d, 14), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(great, "position", f + Vector2(10 * d, 44), 0.05)
	fall.tween_interval(1.15)
	fall.tween_property(great, "modulate:a", 0.0, 0.4)
	fall.tween_callback(great.queue_free)
	await b.wait(0.2)
	if b.skipping: return
	Sound.sfx("heavy")
	Sound.sfx("break")
	crater(b, f + Vector2(0, 8), wide * 1.05, red)
	column(b, f + Vector2(10 * d, 0), 420, red, 0.7)
	SpiritStrike.shock(b, f + Vector2(0, 8), 1500, red, 0.95)
	SpiritStrike.shock(b, f + Vector2(0, 8), 900, Color("ffd0c0"), 0.55, true)
	dust(b, f, wide * 1.7, 7, 0.55, Color(0.95, 0.86, 0.84), 1.4)
	rocks(b, f, wide * 0.8, 18, 330)
	for x in foes:
		SpiritStrike.slash(b, x.chest(), Vector2(340, 150), randf_range(-0.9, 0.9), red, 0.45, 0.3)
		b.fx.burst("spark", x.chest(), Color(1, 0.7, 0.6), 18, 760, 0.7, 0.5, 400)
	SpiritStrike.great_blow(b, f + Vector2(0, -80), red, 32)
	for i in 5: b._later(0.25 + i * 0.13, func(): SpiritStrike.bolt(b, f + Vector2(randf_range(-0.4, 0.4) * wide, 10), red, 190, 0.22)) # arcs that linger
	await b.wait(0.08)
