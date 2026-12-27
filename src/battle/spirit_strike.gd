class_name SpiritStrike
## How each fighting spirit strikes the whole enemy side: painted pieces, moving light, one great final blow.
## Every function ends at the moment the numbers should appear.

static func play(b: Control, id: String, foes: Array, allies: Array) -> void:
	var f: Vector2 = b._middle(foes)
	b.fx.gain = 0.6
	Vfx.gain = 0.6
	b.cam(f + Vector2(-70, -150), 1.0 if foes.size() > 2 else 1.06)
	match id:
		"enrakuma": await _ash(b, foes, f)
		"yatsukage": await _fangs(b, foes, f)
		"arashima": await _drums(b, foes, f)
		"fuyugami": await _winter(b, foes, f)
		"muragetsu": await _moon(b, foes, allies, f)
		"owari": await _bell(b, foes, f)

# ---- building blocks ----
static func piece(host: Node, n: String, p: Vector2, s: Vector2, glow := false) -> Painted:
	var x := Painted.new()
	x.texture = Db.tex("grand" + n if n.begins_with("/") else "blades/strike_" + n)
	x.position = p
	x.scale = s
	if glow:
		x.material = CanvasItemMaterial.new()
		x.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	host.add_child(x)
	return x

## A shader quad whose prog runs 0..1 over dur, then frees itself.
static func light(host: Node, file: String, rect: Rect2, c: Color, dur: float, o := {}) -> ColorRect:
	var d := {"col": c, "seed": randf()}
	d.merge(o, true)
	var m := Vfx.shade(file, d)
	var q := Vfx.quad(m, rect.size)
	q.position = rect.position
	host.add_child(q)
	var t := q.create_tween()
	t.tween_method(func(k: float):
		m.set_shader_parameter("prog", k)
		m.set_shader_parameter("t", k * dur), 0.0, 1.0, dur)
	t.tween_callback(q.queue_free)
	return q

static func bolt(b: Control, foot: Vector2, c: Color, wide := 420.0, dur := 0.4) -> void:
	light(b.fx, "bolt", Rect2(foot.x - wide / 2, foot.y - 640, wide, 646), c, dur)

static func slash(b: Control, p: Vector2, s: Vector2, turn: float, c: Color, dur := 0.6, bend := 0.5) -> void:
	var q := light(b.fx, "slash", Rect2(p - s / 2, s), c, dur, {"bend": bend})
	q.pivot_offset = s / 2
	q.rotation = turn

static func shock(b: Control, foot: Vector2, wide: float, c: Color, dur := 0.7, front := false) -> void:
	light(b.fx if front else b.back, "shock", Rect2(foot.x - wide / 2, foot.y - wide * 0.17, wide, wide * 0.34), c, dur)

## The last blow: speed lines from the screen's edge, a jolt, and a blink of slowed time.
static func great_blow(b: Control, p: Vector2, c: Color, force := 26.0) -> void:
	b.shake(force)
	var m := Vfx.shade("speed", {"col": c, "at": (b.world.position + p * b.world.scale.x) / b.size})
	var q := Vfx.quad(m, b.size)
	b.add_child(q)
	var t := q.create_tween()
	t.tween_method(func(k: float):
		m.set_shader_parameter("k", 1.0 - k * k)
		m.set_shader_parameter("t", k * 0.42), 0.0, 1.0, 0.42)
	t.tween_callback(q.queue_free)

static func fade(x: CanvasItem, dur: float, wait := 0.0) -> void:
	var t := x.create_tween()
	t.tween_interval(maxf(wait, 0.001))
	t.tween_property(x, "modulate:a", 0.0, dur)
	t.tween_callback(x.queue_free)

## How far the enemy side reaches, for effects that must cover all of it.
static func span(foes: Array) -> float:
	var x0 := 9999.0
	var x1 := -9999.0
	for v in foes:
		x0 = minf(x0, v.home.x)
		x1 = maxf(x1, v.home.x)
	return x1 - x0 + 420.0

# ---- the strikes ----
## A black sun climbs over the enemy, sinks into them and bursts: every enemy stands in a pillar of fire.
static func _ash(b: Control, foes: Array, f: Vector2) -> void:
	var c := Color("ff6a18")
	var sun := piece(b.fx, "sun", f + Vector2(0, -330), Vector2.ZERO)
	var t := sun.create_tween()
	t.tween_property(sun, "scale", Vector2(0.62, 0.62), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	sun.create_tween().tween_property(sun, "rotation", 1.1, 1.6)
	Sound.sfx("fire")
	for i in 26: # embers are drawn up into it
		var from := f + Vector2(randf_range(-330, 330), randf_range(-20, 40))
		var s: Sprite2D = b.fx.spr("spark", from, Color(1, 0.6, 0.2), b.fx.one(0.6), b.fx.one(0.2), 0.55, 0, 0, i * 0.018)
		s.create_tween().tween_property(s, "position", sun.position, 0.55 + i * 0.018).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(0.85)
	t = sun.create_tween()
	t.tween_property(sun, "position", f + Vector2(0, -70), 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(sun, "scale", Vector2(0.8, 0.68), 0.26)
	t.tween_property(sun, "scale", Vector2(1.5, 1.2), 0.22).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(sun, "modulate:a", 0.0, 0.22)
	t.tween_callback(sun.queue_free)
	await b.wait(0.27)
	Sound.sfx("land_fire")
	shock(b, f + Vector2(0, 8), 1300, c, 0.9)
	shock(b, f + Vector2(0, 8), 800, Color("ffd060"), 0.6, true)
	for v in foes:
		b._burst(v, "fire_pillar", foes.size())
		b.fx.burst("smoke", v.home, Color(0.1, 0.03, 0.06, 0.8), 10, 240, 1.3, 1.1, -160, true, 40, false)
		b.fx.burst("rock", v.home, Color(0.35, 0.2, 0.16), 6, 520, 0.9, 0.4, 900, true, 30, false)
	great_blow(b, f + Vector2(0, -80), c)
	await b.wait(0.1)

## Eight serpents lunge from every side, one after another. At least one bites each enemy, then all the venom bursts.
static func _fangs(b: Control, foes: Array, f: Vector2) -> void:
	var venom := Color("a8ff40")
	for v in foes: Vfx.energy(b.back, v.home + Vector2(0, 10), Vector2(300, 150), Color("7a2cd0"), 1.5, -1.4, 0.9) # shadows open underfoot
	Sound.sfx("dark")
	await b.wait(0.25)
	for i in 8:
		var v: UnitView = foes[i % foes.size()]
		var a: float = [-2.75, -0.35, -2.2, -0.9, -3.05, -0.1, -1.85, -1.3][i]
		var out := Vector2(cos(a), sin(a) * 0.75)
		var hit := v.chest() + Vector2(randf_range(-20, 20), randf_range(-34, 30))
		b._later(i * 0.12, func():
			var k := randf_range(0.42, 0.5)
			var s := piece(b.fx, "fang_open", hit + out * 620, Vector2(k, k * (1.0 if out.x < 0 else -1.0)))
			s.offset = Vector2(-330, 10) # its mouth is what reaches the enemy
			s.rotation = (-out).angle()
			s.modulate.a = 0.0
			var t := s.create_tween()
			t.tween_property(s, "position", hit, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			t.parallel().tween_property(s, "modulate:a", 1.0, 0.07)
			t.tween_callback(func():
				s.texture = Db.tex("blades/strike_fang_shut")
				Sound.sfx("slash")
				b.shake(9)
				for j in 2: slash(b, hit, Vector2(230, 130), s.rotation + 1.2 + j * 0.6, venom, 0.3, 0.3)
				b.fx.burst("spark", hit, venom, 14, 520, 0.6, 0.45, 300)
				b.fx.burst("smoke", hit, Color(0.45, 0.85, 0.2, 0.5), 5, 150, 0.9, 0.7, -40, false, 20, false))
			t.tween_property(s, "position", hit - out * 26, 0.12).set_ease(Tween.EASE_OUT) # sinks its teeth in and shakes
			t.tween_property(s, "position", hit + out * 14, 0.1)
			t.tween_interval(maxf(0.01, 1.15 - i * 0.12))
			t.tween_property(s, "position", hit + out * 380, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.parallel().tween_property(s, "modulate:a", 0.0, 0.28)
			t.tween_callback(s.queue_free))
	await b.wait(1.4)
	if b.skipping: return
	Sound.sfx("land_dark")
	b._tone = Color("9a40ff")
	shock(b, f + Vector2(0, 8), 1200, venom, 0.9)
	for v in foes:
		b._burst(v, "dark", foes.size())
		b.fx.burst("smoke", v.chest(), Color(0.45, 0.85, 0.2, 0.6), 14, 240, 1.4, 1.0, -60, false, 40, false)
	great_blow(b, f + Vector2(0, -90), venom)
	await b.wait(0.1)

## A ring of drums turns above the enemy. Each beat throws a bolt, and the last beat strikes everyone at once.
static func _drums(b: Control, foes: Array, f: Vector2) -> void:
	var gold := Color("ffe860")
	var sea := Color("50ffd8")
	var ring := Node2D.new()
	ring.position = f + Vector2(0, -335)
	b.fx.add_child(ring)
	var ds := []
	for i in 8: ds.append(piece(ring, "drum", Vector2.ZERO, Vector2.ZERO))
	var wide := minf(330.0, span(foes) * 0.42)
	var beat := [0.0]
	var spin := ring.create_tween()
	spin.tween_method(func(k: float):
		for i in 8:
			var a := TAU * i / 8 + k * 2.4
			var near := 0.5 + 0.5 * sin(a)
			ds[i].position = Vector2(cos(a) * wide, sin(a) * wide * 0.24) * minf(1.0, k * 4.0)
			ds[i].scale = Vector2.ONE * lerpf(0.27, 0.44, near) * minf(1.0, k * 4.0) * (1.0 + 0.3 * beat[0])
			ds[i].z_index = int(near * 8)
			ds[i].modulate = Color.WHITE.darkened(0.3 * (1.0 - near)) * (1.0 + 0.8 * beat[0]), 0.0, 1.0, 2.2)
	fade(ring, 0.3, 1.9)
	var pulse := func():
		beat[0] = 1.0
		if is_instance_valid(ring): ring.create_tween().tween_method(func(x: float): beat[0] = x, 1.0, 0.0, 0.16)
	Sound.sfx("buff")
	await b.wait(0.45)
	for i in maxi(5, foes.size()):
		if b.skipping: return
		var v: UnitView = foes[i % foes.size()]
		pulse.call()
		Sound.sfx("thunder")
		bolt(b, v.home + Vector2(0, 6), gold if i % 2 == 0 else sea, 420, 0.34)
		shock(b, v.home + Vector2(0, 8), 420, sea, 0.45)
		b.fx.burst("spark", v.home + Vector2(0, -20), Color(1, 1, 0.7), 16, 620, 0.6, 0.45, 500)
		b.shake(8 + i)
		await b.wait(0.16)
	await b.wait(0.24)
	if b.skipping: return
	pulse.call()
	Sound.sfx("land_thunder")
	shock(b, f + Vector2(0, 8), 1400, sea, 1.0)
	b._tone = sea
	for v in foes:
		for j in 2: bolt(b, v.home + Vector2(j * 30 - 15, 8), sea if j == 0 else gold, 640, 0.75)
		Vfx.make(b.back, "fissure", v.home, sea, 1.2, 1, 1.1)
		Vfx.energy(b.back, v.home, Vector2(280, 330), Color("30c8a0"), 0.9, 0.6, 0.9)
		b.fx.burst("rock", v.home, Color(0.4, 0.42, 0.4), 6, 560, 0.9, 0.4, 900, true, 30, false)
	great_blow(b, f + Vector2(0, -90), gold, 30)
	await b.wait(0.12)

## Ice races along the ground and closes over every enemy. For a heartbeat all is still, then it shatters.
static func _winter(b: Control, foes: Array, f: Vector2) -> void:
	var ice := Color("80e0ff")
	var row := foes.duplicate()
	row.sort_custom(func(x, y): return x.home.x < y.home.x)
	Sound.sfx("wind")
	for i in 5: b._later(i * 0.12, func(): b.fx.burst("smoke", f + Vector2(-420, -160 + i * 30), Color(0.85, 0.96, 1, 0.4), 8, 520, 1.3, 1.5, 0, false, 120, false))
	var all := []
	var grow := func(host: Node, p: Vector2, k: float):
		var s := piece(host, "ice_a" if randi() % 2 else "ice_b", p, Vector2(k * 1.1, 0.0))
		s.offset = Vector2(0, -306)
		s.scale.x *= -1.0 if randf() < 0.5 else 1.0
		var t := s.create_tween()
		t.tween_property(s, "scale:y", k * 1.18, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "scale:y", k, 0.1)
		all.append(s)
		b.fx.burst("shard", p, Color(0.85, 0.97, 1), 7, 420, 0.7, 0.4, 700, true, 30, false)
	var start: float = row[0].home.x - 300
	for i in 6: # the path towards them
		grow.call(b.back, Vector2(start + i * 46, f.y + 8 + (i % 2) * 16), 0.12 + i * 0.028)
		b.shake(3 + i)
		await b.wait(0.05)
	for v in row:
		if b.skipping: return
		grow.call(b.back, v.home + Vector2(0, -6), 0.62 * clampf(v.tall / 210.0, 0.9, 1.4))
		var near: Vector2 = v.home + Vector2(0, 16)
		for s in [-1, 1]: grow.call(b.fx, near + Vector2(s * 58, 0), 0.23)
		Sound.sfx("ice")
		b.shake(9)
		await b.wait(0.11)
	for v in foes: b.fx.spr("glow", v.chest(), Color(0.6, 0.9, 1, 0.5), b.fx.one(1.4), b.fx.one(1.7), 0.6)
	await b.wait(0.5) # stillness
	if b.skipping: return
	Sound.sfx("land_ice")
	for s in all:
		var k: float = absf(s.scale.y)
		b.fx.burst("shard", s.position + Vector2(0, -200 * k), Color(0.88, 0.98, 1), int(10 + 26 * k), 760, 1.0, 0.75, 700, false, 120 * k, false)
		s.modulate = Color(2, 2, 2)
		var t: Tween = s.create_tween()
		t.tween_property(s, "scale", s.scale * Vector2(1.16, 1.1), 0.12)
		t.parallel().tween_property(s, "modulate:a", 0.0, 0.14)
		t.tween_callback(s.queue_free)
	shock(b, f + Vector2(0, 8), 1300, ice, 0.95)
	for v in foes:
		slash(b, v.chest(), Vector2(330, 150), randf_range(-0.7, 0.7), ice, 0.4, 0.3)
		b.fx.burst("smoke", v.chest(), Color(0.85, 0.97, 1, 0.55), 9, 260, 1.4, 1.2, -20, false, 50, false)
	great_blow(b, f + Vector2(0, -90), ice)
	await b.wait(0.1)

## The red moon rises behind the enemy. Three silent cuts cross them all. Only then do the wounds open.
static func _moon(b: Control, foes: Array, allies: Array, f: Vector2) -> void:
	var red := Color("ff2030")
	var far := span(foes)
	var moon := piece(b.back, "moon", f + Vector2(20, 60), Vector2(0.62, 0.62))
	moon.modulate.a = 0.0
	var t := moon.create_tween()
	t.tween_property(moon, "position", f + Vector2(20, -230), 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(moon, "modulate:a", 1.0, 0.35)
	t.parallel().tween_property(moon, "scale", Vector2(0.78, 0.78), 0.75)
	fade(moon, 0.5, 2.6)
	Sound.sfx("dark")
	for i in 10: b._later(i * 0.12, func(): b.fx.burst("petal", f + Vector2(randf_range(-380, 380), -420), Color(0.9, 0.1, 0.18, 0.9), 4, 90, 2.0, 0.45, 160, false, 120, false))
	await b.wait(0.7)
	for i in 3:
		if b.skipping: return
		Sound.sfx("slash")
		slash(b, f + Vector2(0, -100 - (i % 2) * 24), Vector2(far + 420, 330), [-0.2, 0.24, -0.02][i], red, 0.75, [0.35, -0.35, 0.18][i])
		b.shake(10)
		await b.wait(0.17)
	await b.wait(0.42) # nothing moves
	if b.skipping: return
	Sound.sfx("land_cut")
	for v in foes:
		for j in 3: slash(b, v.chest() + Vector2(0, j * 18 - 18), Vector2(360, 150), randf_range(-1.0, 1.0), red, 0.5, 0.3)
		b.fx.burst("spark", v.chest(), Color(1, 0.25, 0.25), 26, 680, 0.8, 0.5, 300)
		b.fx.burst("petal", v.chest(), Color(0.9, 0.06, 0.15, 0.95), 16, 420, 1.3, 0.55, 220, false, 40, false)
		Vfx.energy(b.back, v.home, Vector2(270, 330), Color("c01020"), 0.8, -1.4, 0.9)
	shock(b, f + Vector2(0, 8), 1250, red, 0.9)
	great_blow(b, f + Vector2(0, -90), red)
	for v in allies: # the life flows home
		for i in 6:
			var s: Sprite2D = b.fx.spr("spark", f + Vector2(randf_range(-110, 110), -100 + randf_range(-60, 60)), Color(1, 0.35, 0.4), b.fx.one(0.9), b.fx.one(0.35), 0.7, 0, 0, i * 0.04)
			s.create_tween().tween_property(s, "position", v.chest(), 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(0.12)

## The bell that ends worlds drops behind the enemy. It is struck three times, and the third toll breaks them.
static func _bell(b: Control, foes: Array, f: Vector2) -> void:
	var c := Color("a860ff")
	var hang := Node2D.new() # swings from its top
	hang.position = f + Vector2(0, -900)
	b.back.add_child(hang)
	var bell := piece(hang, "bell", Vector2.ZERO, Vector2(0.56, 0.56))
	bell.offset = Vector2(0, 430)
	var t := hang.create_tween()
	t.tween_property(hang, "position:y", f.y - 462, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(hang, "position:y", f.y - 482, 0.08)
	t.tween_property(hang, "position:y", f.y - 462, 0.08)
	Sound.sfx("fall")
	await b.wait(0.42)
	b.shake(20)
	shock(b, f + Vector2(0, 8), 900, c, 0.7)
	b.fx.burst("smoke", f, Color(0.2, 0.12, 0.3, 0.7), 18, 420, 1.3, 1.3, -30, false, 220, false)
	await b.wait(0.4)
	for i in 3:
		if b.skipping: return
		var last := i == 2
		var sw := hang.create_tween()
		var turn := 0.1 + i * 0.05
		sw.tween_property(hang, "rotation", turn * (1 if i % 2 else -1), 0.12).set_ease(Tween.EASE_OUT)
		sw.tween_property(hang, "rotation", 0.0, 0.18)
		bell.modulate = Color(1.9, 1.7, 2.2)
		bell.create_tween().tween_property(bell, "modulate", Color.WHITE, 0.3)
		Sound.sfx("land_dark" if last else "bell", 0.03)
		var heart := hang.position + Vector2(0, 260)
		for j in (4 if last else 2): b.fx.spr("ring", heart, Color(0.85, 0.65, 1, 0.9), b.fx.one(0.2), b.fx.one(2.2 + i * 0.7), 0.7, 0, 0, j * 0.07)
		shock(b, f + Vector2(0, 8), 800 + i * 300, c, 0.8)
		for v in foes: # the sound itself wounds them
			slash(b, v.chest(), Vector2(300, 140), randf_range(-1.2, 1.2), c, 0.4, 0.4)
			b.fx.burst("spark", v.chest(), Color(0.85, 0.65, 1), 12, 480, 0.6, 0.45, 100)
		b.shake(12 + i * 5)
		if not last: await b.wait(0.36)
	b._tone = Color("8a4aff")
	for v in foes:
		b._burst(v, "dark", foes.size())
		Vfx.make(b.back, "fissure", v.home, c, 1.2, 1, 1.1)
		b.fx.burst("rock", v.home, Color(0.3, 0.24, 0.4), 7, 600, 0.9, 0.42, 900, true, 30, false)
	great_blow(b, f + Vector2(0, -90), c, 32)
	t = hang.create_tween() # its work done, it breaks into light
	t.tween_interval(0.35)
	t.tween_property(hang, "modulate", Color(2.4, 2.0, 3.0, 0.0), 0.45)
	t.tween_callback(hang.queue_free)
	await b.wait(0.12)
