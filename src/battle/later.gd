class_name Later
## The great skills of those who join after the first chapter, and of the greatest enemies of the later ones.
## Each has one idea and ends on the blow, when the numbers appear. Everything stays on the battlefield.

static func _feet(foes: Array) -> Array: return foes.map(func(x: UnitView): return x.home + Vector2(0, 6))

## Fades something in and takes it away again after a while.
static func _show(s: CanvasItem, a: float, rise: float, stay: float, fall: float) -> void:
	s.modulate.a = 0.0
	var t := s.create_tween()
	t.tween_property(s, "modulate:a", a, rise)
	t.tween_interval(stay)
	t.tween_property(s, "modulate:a", 0.0, fall)
	t.tween_callback(s.queue_free)

## Their colours leave them for a moment.
static func _pale(x: UnitView, c: Color, down: float, back: float) -> void:
	var t := x.sprite.create_tween()
	t.tween_property(x.sprite, "modulate", c, down)
	t.tween_property(x.sprite, "modulate", x._tint(), back)

## Pressed toward the ground, or drawn toward a point, and let go.
static func _press(x: UnitView, k: float, dur: float) -> void:
	var own: Vector2 = x.sprite.scale
	var t := x.sprite.create_tween()
	t.tween_property(x.sprite, "scale", own * Vector2(1.0 + (1.0 - k) * 0.4, k), dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(x.sprite, "scale", own, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ---- Kael: Every Death I Remember ----
## He lowers his blade and is gone. The deaths he remembers step out of the dark one after another, each beside a different enemy,
## each in the middle of its cut. Nothing bleeds. He stands where he stood, slides the blade home, and every wound opens at once.
static func deaths(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("8a6aff")
	var d: float = b._dir
	Legends.veil(b, Color("04030e"), 0.74)
	b.cam(f.lerp(v.home, 0.35) + Vector2(0, -150), 1.04)
	v.sprite.play("cast", 13.0, false)
	Sound.sfx("dark", 0.0, -3.0)
	var gone := v.sprite.create_tween()
	gone.tween_property(v.sprite, "modulate", Color(0.25, 0.2, 0.5, 0.0), 0.26).set_delay(0.12)
	for i in 5: b.fx.spr("smoke", v.home + Vector2(randf_range(-40, 40), -40 - i * 34), Color(0.16, 0.12, 0.3, 0.8), b.fx.one(0.5), b.fx.one(1.5), 0.7, randf() * 6, 0.6, i * 0.03, false)
	await b.wait(0.4)
	if b.skipping: return
	var n := maxi(5, foes.size())
	for i in n:
		if b.skipping: return
		var x: UnitView = foes[(i * 2) % foes.size()] if foes.size() % 2 else foes[i % foes.size()]
		var far := 1.0 if i % 2 == 0 else -1.0 # from the front, then from behind
		var e := Legends.double(b, v, x.home + Vector2(-122 * d * far, 8), Color(0.55, 0.45, 1.0, 0.0))
		if far < 0: e.flip = not e.flip
		e.z_index = 1
		var fps := 46.0
		e.play("attack" if i % 2 == 0 or not e.sheet.an.has("attack2") else "attack2", fps, false, 4)
		e.trailing = true
		var t := e.create_tween()
		t.tween_property(e, "modulate:a", 0.92, 0.05)
		t.tween_interval(0.24)
		t.tween_property(e, "modulate:a", 0.0, 0.26)
		t.tween_callback(e.queue_free)
		var turn := randf_range(-0.5, 0.5) + 0.25 * far
		Legends.soon(b, 0.1, func():
			Sound.sfx("slash", 0.15, -7.0)
			var way := Vector2(cos(turn), sin(turn)) * 210.0
			Legends._scar(b, x.chest() - way, x.chest() + way, 5, 1.0) # the wound that has not noticed yet
			x.flash())
		await b.wait(0.15)
	await b.wait(0.2)
	if b.skipping: return
	v.sprite.play("cast", 20.0, false)
	var back := v.sprite.create_tween()
	back.tween_property(v.sprite, "modulate", v._tint(), 0.14)
	await b.wait(0.36)
	if b.skipping: return
	Sound.sfx("tap", 0.0, 4.0) # the blade is home
	b.fx.spr("ring", v.chest(), c.lightened(0.5), b.fx.one(0.05), b.fx.one(0.8), 0.24)
	await b.wait(0.1)
	if b.skipping: return
	Sound.sfx("slash")
	Sound.sfx("heavy")
	for x: UnitView in foes:
		for k in 3: SpiritStrike.slash(b, x.chest(), Vector2(520 - k * 60, 150), -0.55 + k * 0.55 + randf_range(-0.12, 0.12), c if k != 1 else c.lightened(0.35), 0.6, 0.3)
		b.fx.burst("spark", x.chest(), c.lightened(0.55), 24, 820, 0.8, 0.6, 700, false, 30)
		SpiritStrike.shock(b, x.home, 320, c, 0.55)
	Legends._scar(b, f + Vector2(-wide * 0.5 - 260, -120), f + Vector2(wide * 0.5 + 260, -160), 13, 0.3)
	SpiritStrike.great_blow(b, f + Vector2(0, -130), c, 24.0)

# ---- Draeven: Last Breath of the Dragons ----
## He plants his feet and breathes in, and the air on the whole field goes with it. Behind him the fire of his people takes the shape
## they had. Then both breathe out, and one stream of flame rolls across the ground from his side to the other.
static func breath(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("ff5a18")
	var d: float = b._dir
	var mouth := v.home + Vector2(52 * d, -v.tall * 0.86)
	Legends.veil(b, Color("0a0204"), 0.62)
	b.cam(f.lerp(v.home, 0.5) + Vector2(0, -170), 0.98)
	v.sprite.play("cast", 8.0, false)
	Sound.sfx("wind")
	Legends.light(b.fx, "inhale", mouth, Vector2(620, 620), Color("ff9a50"), 0.95, {"power": 0.85})
	Vfx.make(b.back, "fissure", v.home + Vector2(0, 6), c, 1.3, d, 1.8)
	var old := UnitSprite.new("forgedragon") # the shape his people had, made of nothing but fire
	var fire := ShaderMaterial.new()
	fire.shader = load("res://src/battle/shaders/wash.gdshader")
	for k in [["sat", 0.0], ["val", 1.7], ["tint", Color("ff5a14")], ["amount", 0.92]]: fire.set_shader_parameter(k[0], k[1])
	old.material = fire
	old.flip = d > 0
	old.position = v.home + Vector2(-96 * d, 14)
	old.scale = Vector2.ONE * v._own * 1.0 * 220.0 / float(old.sheet.ppm)
	old.modulate = Color(1, 1, 1, 0)
	b.back.add_child(old)
	old.play("idle", 10.0)
	var t := old.create_tween()
	t.tween_property(old, "modulate:a", 0.62, 0.5)
	t.parallel().tween_property(old, "scale", old.scale * 1.18, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	for i in 5: Legends.soon(b, i * 0.14, func(): Vfx.energy(b.back, v.home + Vector2(-60 * d + randf_range(-70, 70), 8), Vector2(200, 380 + i * 40), c, 0.8, 1.2, 0.8))
	for x: UnitView in foes: # the wind pulls at them
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_property(x, "position", x.home + Vector2(-26 * d, 0), 0.8).set_ease(Tween.EASE_IN)
	await b.wait(0.86)
	if b.skipping: return
	Sound.sfx("roar")
	Sound.sfx("fire")
	b.shake(14)
	v.sprite.play("cast", 20.0, false, 6)
	old.play("attack", 20.0, false, 2)
	var stop := Vector2(f.x + (wide * 0.5 + 760) * d, f.y - 30)
	var pour := 0.95
	for i in 2:
		var q := Legends.light(b.back if i == 0 else b.fx, "stream", f, Vector2(10, 10), c if i == 0 else Color("ffa040"), pour, {"solid": 0.9 if i == 0 else 0.4, "spread": 0.12, "white": 0.35})
		Legends.aim(q, mouth, stop, 620 if i == 0 else 360)
	t = old.create_tween()
	t.tween_property(old, "position", old.position + Vector2(120 * d, 30), 0.16).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.5)
	t.tween_property(old, "modulate:a", 0.0, 0.4)
	t.tween_callback(old.queue_free)
	var line := foes.duplicate()
	line.sort_custom(func(p, q): return p.home.x * d < q.home.x * d)
	for i in line.size():
		var x: UnitView = line[i]
		Legends.soon(b, 0.14 + i * 0.07, func():
			x.flash()
			x._stop()
			x._mv = x.create_tween()
			x._mv.tween_property(x, "position", x.home + Vector2(30 * d, 0), 0.12)
			x._mv.tween_property(x, "position", x.home, 0.6)
			b.shake(9)
			b.fx.burst("flame", x.home, c, 12, 420, 1.0, 0.7, -200, true, 40))
	await b.wait(0.5)
	if b.skipping: return
	for x: UnitView in foes:
		Legends.light(b.back, "skylance", x.home + Vector2(0, -300), Vector2(240, 640), c, 0.9, {"ratio": 2.6})
		SpiritStrike.shock(b, x.home, 340, c, 0.6)
	Sound.sfx("rock")
	SpiritStrike.great_blow(b, f + Vector2(0, -100), c, 28.0)

# ---- Elyndra: The Future I Chose ----
## Every enemy comes apart into the futures they have left: three pale copies, drifting. She looks through them, one after another,
## and closes her hand. All the futures fall back into one, and it is the one where they lose.
static func futures(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("8ff0b8")
	var gold := Color("ffe0a0")
	var d: float = b._dir
	var hand := v.home + Vector2(40 * d, -v.tall * 0.78)
	Legends.veil(b, Color("03100e"), 0.66)
	b.cam(f.lerp(v.home, 0.35) + Vector2(0, -160), 1.02)
	v.sprite.play("cast", 9.0, false)
	Sound.sfx("light")
	var ring := Legends.put(b.back, "dial", v.home + Vector2(0, -v.tall * 0.62), Vector2.ONE * 0.2)
	ring.modulate = Color(0.7, 1.2, 0.95, 0.0)
	var t := ring.create_tween()
	t.tween_property(ring, "modulate:a", 0.75, 0.25)
	t.parallel().tween_property(ring, "scale", Vector2.ONE * 0.62, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(ring, "rotation", TAU * 0.6 * d, 1.5)
	t.tween_property(ring, "rotation", TAU * 0.3 * d, 0.12)
	t.tween_property(ring, "modulate:a", 0.0, 0.4)
	t.tween_callback(ring.queue_free)
	var ghosts := []
	for x: UnitView in foes:
		for i in 3:
			var e := Legends.double(b, x, x.home + Vector2(0, x.base_y), Color(0.55, 1.0, 0.8, 0.0))
			e.material = null
			e.play(["hurt", "idle", "attack"][i], 5.0, false)
			var off: Vector2 = [Vector2(-104, -26), Vector2(8, -84), Vector2(104, -26)][i]
			var g := e.create_tween()
			g.tween_property(e, "modulate:a", 0.42, 0.3)
			g.parallel().tween_property(e, "position", e.position + off, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			ghosts.append([e, x])
		_pale(x, Color(0.6, 0.85, 0.75), 0.4, 1.2)
		Legends.light(b.back, "pool", x.home + Vector2(0, 8), Vector2(300, 100), c, 1.7)
	await b.wait(0.62)
	if b.skipping: return
	for i in foes.size(): # she looks at each of them
		var x: UnitView = foes[i]
		Legends._ribbon(b.fx, func(u: float): return hand.lerp(x.chest(), u) + Vector2(0, -120 * sin(u * PI)), 20, gold, 0.6, i * 0.07, 0.3)
	Sound.sfx("wind", 0.0, -4.0)
	await b.wait(0.62)
	if b.skipping: return
	for g in ghosts: # the hand closes
		var e: UnitSprite = g[0]
		var x: UnitView = g[1]
		var s := e.create_tween()
		s.tween_property(e, "position", x.home + Vector2(0, x.base_y), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		s.parallel().tween_property(e, "modulate", Color(1.6, 2.2, 1.8, 0.9), 0.13)
		s.tween_property(e, "modulate:a", 0.0, 0.12)
		s.tween_callback(e.queue_free)
	Sound.sfx("swing")
	await b.wait(0.14)
	if b.skipping: return
	Sound.sfx("heavy")
	for x: UnitView in foes:
		x.flash()
		Legends.light(b.fx, "nova", x.chest(), Vector2(480, 480), c, 0.6)
		b.fx.burst("petal", x.chest(), Color("c8ffd8"), 16, 420, 0.9, 1.0, 120, false, 40, false)
		SpiritStrike.shock(b, x.home, 330, c, 0.6)
	for x: UnitView in b.views: # and her own side gets the days that are left over
		if x.dead or x.u.side != v.u.side: continue
		b.fx.burst("petal", x.chest(), gold, 7, 160, 0.7, 1.1, -60, true, 50, false)
	SpiritStrike.great_blow(b, f + Vector2(0, -130), c, 20.0)

# ---- Azrael: The Kindest End ----
## One black feather falls, slowly, and all sound stops while it does. Where it touches the ground everything lets go of its colour.
## Then the wings he lost open over them, once, and close.
static func kind_end(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("b03a5a")
	var d: float = b._dir
	Legends.veil(b, Color("020104"), 0.8)
	b.cam(f.lerp(v.home, 0.3) + Vector2(0, -190), 0.98)
	v.sprite.play("cast", 7.0, false)
	var top := f + Vector2(-40 * d, -520)
	var foot := f + Vector2(0, 8)
	var q := Legends.put(b.fx, "feather", top, Vector2.ONE * 0.5)
	q.modulate = Color(0.2, 0.12, 0.2, 0.0)
	var fall := 1.05
	var t := q.create_tween()
	t.tween_method(func(k: float):
		q.position = top.lerp(foot + Vector2(0, -16), k) + Vector2(sin(k * 9.0) * 74 * (1.0 - k), 0)
		q.rotation = sin(k * 9.0 + 1.2) * 0.6 * (1.0 - k * 0.6)
		q.modulate.a = minf(1.0, k * 6.0), 0.0, 1.0, fall)
	t.tween_property(q, "modulate:a", 0.0, 0.2)
	t.tween_callback(q.queue_free)
	Legends._ribbon(b.fx, func(u: float): return top.lerp(foot, u) + Vector2(sin(u * 9.0) * 74 * (1.0 - u), 0), 12, c, 1.3, 0.05, 1.0)
	Sound.sfx("wind", 0.0, -8.0)
	await b.wait(fall)
	if b.skipping: return
	# it touches the ground
	Legends.light(b.back, "pool", foot, Vector2(wide + 620, 250), Color("5a1a34"), 1.7)
	for x: UnitView in foes: _pale(x, Color(0.24, 0.2, 0.26), 0.2, 1.0)
	b.fx.spr("ring", foot, Color(c, 0.9), Vector2(0.1, 0.04), Vector2(3.6, 1.2), 0.7)
	Sound.sfx("dark", 0.0, -2.0)
	await b.wait(0.26)
	if b.skipping: return
	for side in [-1.0, 1.0]: # the wings
		for i in 3:
			var w := Legends.put(b.back, "wing", foot + Vector2(24 * side, -150), Vector2(0.1 * side, 0.3))
			w.modulate = Color(0.16, 0.07, 0.12, 0.0) if i else Color(0.34, 0.1, 0.18, 0.0)
			w.rotation = side * (0.5 - i * 0.24)
			var far := clampf(wide / 760.0, 0.7, 1.15) * (1.0 - i * 0.16)
			var o := w.create_tween()
			o.tween_property(w, "modulate:a", 0.95, 0.08)
			o.parallel().tween_property(w, "scale", Vector2(far * side, far), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			o.parallel().tween_property(w, "rotation", side * (-0.16 - i * 0.2), 0.34)
			o.tween_interval(0.1)
			o.tween_property(w, "rotation", side * (0.62 + i * 0.05), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			o.tween_property(w, "modulate:a", 0.0, 0.34)
			o.tween_callback(w.queue_free)
	Sound.sfx("swing")
	v.sprite.play("attack", 26.0, false)
	await b.wait(0.56)
	if b.skipping: return
	Sound.sfx("heavy")
	Sound.sfx("dark")
	Legends._scar(b, f + Vector2(-wide * 0.5 - 300, -110), f + Vector2(wide * 0.5 + 300, -110), 12, 0.34)
	for x: UnitView in foes:
		SpiritStrike.slash(b, x.chest(), Vector2(440, 120), randf_range(-0.2, 0.2), c, 0.6, 0.25)
		SpiritStrike.shock(b, x.home, 330, c, 0.7)
	for i in 26: # what is left of the wings comes down
		var p := f + Vector2(randf_range(-0.6, 0.6) * wide, randf_range(-420, -160))
		var g := Legends.put(b.fx, "feather", p, Vector2.ONE * randf_range(0.1, 0.24))
		g.modulate = Color(0.2, 0.1, 0.16, 0.95)
		g.rotation = randf() * TAU
		var o := g.create_tween()
		o.tween_property(g, "position", p + Vector2(randf_range(-80, 80), randf_range(160, 300)), randf_range(0.7, 1.2))
		o.parallel().tween_property(g, "rotation", g.rotation + randf_range(-2, 2), 1.0)
		o.parallel().tween_property(g, "modulate:a", 0.0, 0.5).set_delay(0.45)
		o.tween_callback(g.queue_free)
	SpiritStrike.great_blow(b, f + Vector2(0, -120), c, 24.0)

# ---- the seven lights ----
const SEVEN := [Color("ffe8b0"), Color("c04a5a"), Color("70e0a0"), Color("5aa0ff"), Color("ff8a40"), Color("b090ff"), Color("e8e8f0")]

# ---- Vaelthar: Before the Stars ----
## Seven lights appear over them, one for each Divinity. He turns his hand and they fall in toward one another,
## until there is one light, as there was before there were seven. Then he lets it be what it was.
static func before_stars(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("a080ff")
	var d: float = b._dir
	var hub := f + Vector2(0, -330)
	Legends.veil(b, Color("020108"), 0.84)
	b.cam(f.lerp(v.home, 0.25) + Vector2(0, -230), 0.93)
	v.sprite.play("cast", 7.0, false)
	var stars := []
	for i in 7:
		var s := Legends.light(b.fx, "star", hub, Vector2(118, 118), SEVEN[i], 2.4)
		s.modulate.a = 0.0
		s.create_tween().tween_property(s, "modulate:a", 1.0, 0.12).set_delay(i * 0.07)
		Legends.soon(b, i * 0.07, func(): Sound.sfx("light", 0.1 + i * 0.02, -9.0))
		stars.append(s)
	var turn := 1.55
	var way := b.fx.create_tween() as Tween
	way.tween_method(func(k: float):
		var far := lerpf(1.0, 0.0, smoothstep(0.35, 1.0, k))
		for i in 7:
			if not is_instance_valid(stars[i]): continue
			var a: float = i / 7.0 * TAU + k * k * 11.0 * d
			stars[i].position = hub + Vector2(cos(a) * (wide * 0.32 + 150), sin(a) * 120) * far - stars[i].size / 2, 0.0, 1.0, turn)
	for x: UnitView in foes: _press(x, 0.86, turn + 0.2)
	Legends.soon(b, 0.7, func(): Sound.sfx("dark"))
	await b.wait(turn)
	if b.skipping: return
	for s in stars: if is_instance_valid(s): s.queue_free()
	var hole := Legends.light(b.back, "hole", hub, Vector2(900, 900), c, 1.1)
	hole.scale = Vector2(0.05, 0.05)
	hole.create_tween().tween_property(hole, "scale", Vector2(0.95, 0.62), 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Legends.light(b.fx, "nova", hub, Vector2(700, 700), Color("e8e0ff"), 0.5)
	Sound.sfx("heavy", 0.0, -4.0)
	await b.wait(0.3)
	if b.skipping: return
	for i in foes.size():
		var x: UnitView = foes[i]
		var q := Legends.light(b.fx, "stream", hub, Vector2(10, 10), c, 0.7, {"solid": 0.6, "spread": 0.9, "white": 0.7})
		Legends.aim(q, hub, x.home + Vector2(0, 14), 150)
		SpiritStrike.shock(b, x.home, 360, SEVEN[i % 7], 0.7)
	await b.wait(0.12)
	if b.skipping: return
	Sound.sfx("heavy")
	Legends.blink(b, Color("d8ccff"), 0.45, 0.3)
	for x: UnitView in foes: b.fx.burst("spark", x.home, Color("d8ccff"), 22, 760, 0.9, 0.6, 600, true, 40)
	SpiritStrike.great_blow(b, f + Vector2(0, -110), c, 28.0)

# ---- Memory of the Schism: The Thousand-Year War ----
## Seven weapons in seven colours come down out of the sky one after another, and stay standing where they fell. Then all seven go off.
static func seven(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var d: float = b._dir
	Legends.veil(b, Color("06040c"), 0.7)
	b.cam(f.lerp(v.home, 0.25) + Vector2(0, -200), 0.95)
	v.sprite.play("cast", 8.0, false)
	Sound.sfx("roar")
	await b.wait(0.3)
	var stand := []
	for i in 7:
		if b.skipping: return
		var x: UnitView = foes[(i * 3) % foes.size()]
		var p := x.home + Vector2(randf_range(-80, 80), randf_range(-14, 22))
		var s := Legends.put(b.fx if p.y > x.home.y else b.back, ["b_lance", "b_sword", "b_scythe", "b_axe", "b_hammer", "b_lance", "b_sword"][i], p + Vector2(-190 * d, -760), Vector2.ONE * [0.42, 0.3, 0.34, 0.34, 0.36, 0.42, 0.3][i])
		s.rotation = 0.2 * d + (PI if i in [3, 4] else 0.0) # the heavy ones come down head first
		var steel := ShaderMaterial.new() # dark steel with only a breath of each god's colour
		steel.shader = load("res://src/battle/shaders/wash.gdshader")
		for k in [["sat", 0.3], ["val", 0.9], ["tint", SEVEN[i]], ["amount", 0.45]]: steel.set_shader_parameter(k[0], k[1])
		s.material = steel
		var t := s.create_tween()
		t.tween_property(s, "position", p + Vector2(0, -130), 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		Legends.soon(b, 0.15, func():
			x.flash()
			b.shake(10)
			Sound.sfx("slash", 0.1, -4.0)
			SpiritStrike.shock(b, p, 280, SEVEN[i], 0.5)
			b.fx.burst("spark", p, SEVEN[i], 14, 560, 0.7, 0.5, 800, true, 14))
		stand.append([s, p, SEVEN[i]])
		await b.wait(0.13)
	await b.wait(0.36)
	if b.skipping: return
	Sound.sfx("heavy")
	for q in stand:
		Legends.light(b.back, "skylance", q[1] + Vector2(0, -330), Vector2(190, 760), q[2], 0.85, {"ratio": 4.0})
		var t: Tween = q[0].create_tween()
		t.tween_property(q[0], "modulate", Color(3, 3, 3, 0), 0.22)
		t.tween_callback(q[0].queue_free)
	SpiritStrike.great_blow(b, f + Vector2(0, -120), Color("f0e4ff"), 28.0)

# ---- The Celestial Authority: By the Throne, Which Is Empty ----
## Three wheels turn above them, each its own way. When they stand in line, the light that was behind the mask falls straight through.
static func wheels(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("ffe2a0")
	var hub := f + Vector2(0, -400)
	Legends.veil(b, Color("0a0608"), 0.6)
	b.cam(f.lerp(v.home, 0.2) + Vector2(0, -210), 0.93)
	v.sprite.play("cast", 7.0, false)
	Sound.sfx("light")
	for i in 3:
		var s := Legends.put(b.back, ["b_halo", "b_halo", "b_iris"][i], hub, Vector2(0.1, 0.05))
		s.modulate = Color(0.95, 0.88, 0.8, 0.0)
		var k: float = [0.52, 0.34, 0.24][i]
		s.rotation = [2.2, -2.9, 3.6][i]
		var t := s.create_tween()
		t.tween_property(s, "modulate:a", 1.0, 0.2).set_delay(i * 0.12)
		t.parallel().tween_property(s, "scale", Vector2(k, k * [0.42, 0.55, 0.8][i]), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(i * 0.12)
		t.parallel().tween_property(s, "rotation", 0.0, 1.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(s, "modulate", Color(1.8, 1.6, 1.3, 1), 0.1)
		t.tween_interval(0.35)
		t.tween_property(s, "modulate:a", 0.0, 0.4)
		t.tween_callback(s.queue_free)
	for x: UnitView in foes: Legends.light(b.back, "pool", x.home + Vector2(0, 8), Vector2(270, 92), c, 2.0)
	await b.wait(1.42)
	if b.skipping: return
	Sound.sfx("heavy")
	Sound.sfx("light")
	for x: UnitView in foes:
		Legends.light(b.back, "skylance", x.home + Vector2(0, -430), Vector2(260, 900), c, 0.95, {"ratio": 3.4})
		b.fx.spr("beam", x.home + Vector2(0, -300), Color(1, 0.95, 0.8), Vector2(6, 1.6), Vector2(6, 0.1), 0.5, PI / 2)
		SpiritStrike.shock(b, x.home, 340, c, 0.6)
	Legends.blink(b, Color("fff4d8"), 0.4, 0.3)
	SpiritStrike.great_blow(b, f + Vector2(0, -120), c, 26.0)

# ---- The Prisoner: Come Home, Little Piece ----
## Dark water spreads from under it to their feet. Out of the water come arms, gently, around every one of them. Then they close.
static func embrace(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("3a78c8")
	var d: float = b._dir
	Legends.veil(b, Color("00050c"), 0.78)
	b.cam(f.lerp(v.home, 0.3) + Vector2(0, -150), 0.97)
	v.sprite.play("cast", 6.0, false)
	Sound.sfx("dark")
	var from := v.home + Vector2(0, 14)
	for i in 6:
		Legends.soon(b, i * 0.08, func(): Legends.light(b.back, "pool", from.lerp(f + Vector2(0, 12), i / 5.0), Vector2(460 + i * wide * 0.13, 150 + i * 18), c.darkened(0.45), 2.4 - i * 0.08))
	await b.wait(0.55)
	if b.skipping: return
	for x: UnitView in foes:
		_pale(x, Color(0.4, 0.55, 0.8), 0.6, 0.8)
		for i in 6: # the arms
			var side := -1.0 if i % 2 else 1.0
			var root := x.home + Vector2((66 + i * 9) * side, 14)
			var up := x.tall * (0.5 + 0.13 * (i / 2))
			Legends._ribbon(b.fx if i < 4 else b.back, func(u: float): return root + Vector2(-side * 88 * u * u + side * 46 * sin(u * PI), -up * sin(u * PI * 0.62)), 46, c, 1.05, i * 0.06, 1.0)
	Sound.sfx("wind", 0.0, -5.0)
	await b.wait(0.78)
	if b.skipping: return
	for x: UnitView in foes: _press(x, 0.8, 0.12)
	await b.wait(0.12)
	if b.skipping: return
	Sound.sfx("heavy")
	for x: UnitView in foes:
		Legends.splash(b, x.home + Vector2(0, 14), 0.3, 0.42)
		Legends._crown(b, x.home + Vector2(0, 8), 1.0, c, 9)
		SpiritStrike.shock(b, x.home, 340, c, 0.7)
	SpiritStrike.great_blow(b, f + Vector2(0, -110), c, 28.0)

# ---- The Wave: Every Light at Once ----
## A wall of night with every swallowed star still burning in it. It rises over them, leans, and comes down.
static func star_tide(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("5a48c0")
	var d: float = b._dir
	Legends.veil(b, Color("010208"), 0.82)
	b.cam(f.lerp(v.home, 0.3) + Vector2(0, -210), 0.93)
	v.sprite.play("cast", 7.0, false)
	Sound.sfx("roar")
	var way := 1.2
	for k in 2:
		var m := Vfx.shade("swell", {"col": c if k == 0 else c.lightened(0.18), "seed": k * 0.37, "solid": 0.95 if k == 0 else 0.45})
		var q := Vfx.quad(m, Vector2(1500, 820))
		(b.back if k == 0 else b.fx).add_child(q)
		var a: float = v.home.x - 200 * d
		q.pivot_offset = q.size / 2
		q.scale.x = -d # the shader's wave runs to the left
		var t := q.create_tween()
		t.tween_method(func(u: float):
			m.set_shader_parameter("t", u * way)
			m.set_shader_parameter("high", smoothstep(-0.1, 0.55, u))
			m.set_shader_parameter("curl", smoothstep(0.0, 0.7, u) * 1.5)
			q.position = Vector2(lerpf(a, f.x + 120 * d, u * u) - q.size.x / 2, f.y + 46 - q.size.y), 0.0, 1.0, way)
		t.tween_property(q, "modulate:a", 0.0, 0.4)
		t.tween_callback(q.queue_free)
	for i in 60: # the stars inside
		Legends.soon(b, randf() * way * 0.8, func():
			var p := Vector2(lerpf(v.home.x, f.x, randf()), f.y - randf_range(60, 560))
			var s: Sprite2D = b.fx.spr("spark", p, [Color("dfe4ff"), Color("ffd8a8")][randi() % 2], b.fx.one(1.0), b.fx.one(0.25), 0.7)
			s.create_tween().tween_property(s, "position", p + Vector2(260 * d, 60), 0.7))
	await b.wait(way)
	if b.skipping: return
	Sound.sfx("heavy")
	Sound.sfx("ice")
	for x: UnitView in foes:
		Legends.splash(b, x.home + Vector2(0, 14), 0.4, 0.5)
		b.fx.burst("spark", x.chest(), Color("dfe4ff"), 18, 700, 0.9, 0.7, 700, true, 50)
		SpiritStrike.shock(b, x.home, 360, c.lightened(0.3), 0.7)
	SpiritStrike.great_blow(b, f + Vector2(0, -120), c.lightened(0.3), 28.0)

# ---- The Page Eater: There Was Never Such a Place ----
## Pages tear loose and close around them like a book. One line of ink runs across everything, and what it runs across is struck out.
static func pages(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("8878b8")
	var d: float = b._dir
	Legends.veil(b, Color("060408"), 0.7)
	b.cam(f.lerp(v.home, 0.3) + Vector2(0, -170), 0.97)
	v.sprite.play("cast", 8.0, false)
	Sound.sfx("wind")
	for i in 64:
		var x: UnitView = foes[i % foes.size()]
		Legends.soon(b, i * 0.012, func():
			var p := Legends.put(b.fx if i % 2 else b.back, "b_page", v.home + Vector2(120 * d, -v.tall * 0.55), Vector2(randf_range(0.6, 1.0), 1.0) * randf_range(0.15, 0.25))
			p.modulate = Color(0.9, 0.86, 0.84)
			var a0 := randf() * TAU
			var h := randf_range(0.05, 1.1) * x.tall
			var from := p.position
			var t := p.create_tween()
			t.tween_method(func(k: float):
				var a := a0 + k * 7.0
				var round_ := x.home + Vector2(cos(a) * 86, sin(a) * 26 - h)
				p.position = from.lerp(round_, smoothstep(0.0, 0.35, k))
				p.rotation = a * 0.6, 0.0, 1.0, 1.25)
			t.tween_property(p, "modulate", Color(0.05, 0.03, 0.08, 1), 0.08)
			t.tween_property(p, "position:y", x.home.y + 10, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.parallel().tween_property(p, "modulate:a", 0.0, 0.5)
			t.tween_callback(p.queue_free))
	await b.wait(1.3)
	if b.skipping: return
	var l := Line2D.new() # the line of ink
	l.width_curve = Curve.new()
	for q in [[0.0, 0.2], [0.3, 1.0], [0.7, 0.8], [1.0, 0.1]]: l.width_curve.add_point(Vector2(q[0], q[1]))
	l.width = 46
	l.default_color = Color(0.02, 0.01, 0.04)
	b.fx.add_child(l)
	var from := f + Vector2(-(wide * 0.5 + 260) * d, -170)
	var to := f + Vector2((wide * 0.5 + 260) * d, -60)
	var t := l.create_tween()
	t.tween_method(func(k: float):
		var pts := PackedVector2Array()
		for i in 25: pts.append(from.lerp(to, k * i / 24.0) + Vector2(0, sin(i * 0.7) * 9))
		l.points = pts, 0.0, 1.0, 0.16)
	t.tween_interval(0.25)
	t.tween_property(l, "width", 0.0, 0.3)
	t.tween_callback(l.queue_free)
	Sound.sfx("slash")
	await b.wait(0.17)
	if b.skipping: return
	Sound.sfx("dark")
	for x: UnitView in foes:
		_pale(x, Color(0.12, 0.1, 0.16), 0.06, 0.8)
		b.fx.burst("smoke", x.chest(), Color(0.05, 0.03, 0.1, 0.9), 9, 260, 0.9, 1.0, 60, false, 40, false)
		SpiritStrike.shock(b, x.home, 320, c, 0.6)
	SpiritStrike.great_blow(b, f + Vector2(0, -120), c, 24.0)

# ---- The Eater of Futures: No Tomorrow ----
## A great clock face opens under the sky and its hand runs through all the days they have. At the last stroke it stops.
static func no_tomorrow(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("a070e8")
	var hub := f + Vector2(0, -300)
	Legends.veil(b, Color("05020c"), 0.76)
	b.cam(f.lerp(v.home, 0.25) + Vector2(0, -210), 0.94)
	v.sprite.play("cast", 7.0, false)
	Sound.sfx("dark")
	var face := Legends.put(b.back, "b_dialface", hub, Vector2.ONE * 0.16)
	var hand := Legends.put(b.back, "b_dialbone", hub, Vector2.ONE * 0.16)
	hand.offset = Vector2(0, -310) # it turns on its knuckle, not on its middle
	var k := clampf(wide / 620.0, 0.8, 1.05) * 0.42
	for s in [face, hand]:
		s.modulate = Color(0.92, 0.86, 1.0, 0.0)
		var t: Tween = s.create_tween()
		t.tween_property(s, "modulate:a", 1.0, 0.25)
		t.parallel().tween_property(s, "scale", Vector2.ONE * k, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var turn := hand.create_tween()
	turn.tween_property(hand, "rotation", TAU * 4.0, 1.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for x: UnitView in foes: # the days run out of them
		for i in 12:
			var s: Sprite2D = b.fx.spr("spark", x.chest() + Vector2(randf_range(-40, 40), randf_range(-60, 60)), Color("e0c8ff"), b.fx.one(0.7), b.fx.one(0.1), 0.6, 0, 0, i * 0.08)
			s.create_tween().tween_property(s, "position", hub, 0.6 + i * 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_pale(x, Color(0.5, 0.42, 0.62), 1.2, 0.7)
	for i in 5: Legends.soon(b, 0.3 + i * 0.24, func(): Sound.sfx("tap", 0.0, 2.0))
	await b.wait(1.36)
	if b.skipping: return
	Sound.sfx("heavy")
	for s in [face, hand]:
		s.modulate = Color(1.7, 1.5, 2.2, 1)
		s.create_tween().tween_property(s, "modulate:a", 0.0, 0.45)
		s.create_tween().tween_callback(s.queue_free).set_delay(0.5)
	b.fx.burst("shard", hub, Color("e0ccff"), 50, 760, 1.1, 0.9, 800, false, 180, false)
	for x: UnitView in foes:
		var q := Legends.light(b.fx, "bolt", x.home + Vector2(0, -320), Vector2(300, 660), c, 0.4)
		q.z_index = 0
		SpiritStrike.shock(b, x.home, 340, c, 0.7)
	SpiritStrike.great_blow(b, hub, c, 28.0)

# ---- The First Existence: Everything, Quietly ----
## There is no blow. The world grows light, and they grow lighter with it, until they are only outlines. Then it remembers that they exist.
static func quietly(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("f4eeff")
	Legends.veil(b, Color("cfc8dc"), 0.72)
	b.cam(f.lerp(v.home, 0.35) + Vector2(0, -190), 0.95)
	v.sprite.play("cast", 5.0, false)
	Sound.sfx("light", 0.0, -4.0)
	var soft := 1.5
	for x: UnitView in foes:
		var t := x.sprite.create_tween()
		t.tween_property(x.sprite, "modulate", Color(3.2, 3.0, 3.4, 0.32), soft)
		t.tween_property(x.sprite, "modulate", x._tint(), 0.5)
		Legends.lift(x, 46, soft * 0.9, 0.05, 0.14)
		for i in 16:
			var p := x.home + Vector2(randf_range(-60, 60), randf_range(-x.tall, 0))
			var s: Sprite2D = b.fx.spr("spark", p, SEVEN[i % 7].lightened(0.3), b.fx.one(0.25), b.fx.one(0.6), 0.8, 0, 0, i * 0.05)
			s.create_tween().tween_property(s, "position", p + Vector2(randf_range(-30, 30), -300), 0.8 + i * 0.05).set_ease(Tween.EASE_IN)
	for i in 4: Legends.soon(b, i * 0.3, func(): SpiritStrike.shock(b, v.home, 700 + i * 420, c, 1.0))
	Legends.soon(b, 0.8, func(): Sound.sfx("wind", 0.0, -6.0))
	await b.wait(soft + 0.12)
	if b.skipping: return
	Sound.sfx("heavy")
	Legends.blink(b, Color.WHITE, 0.55, 0.4)
	for x: UnitView in foes:
		Legends.light(b.fx, "nova", x.chest(), Vector2(520, 520), c, 0.6)
		SpiritStrike.shock(b, x.home, 360, c, 0.7)
	SpiritStrike.great_blow(b, f + Vector2(0, -120), c, 28.0)
