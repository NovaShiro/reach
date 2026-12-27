class_name Legends
## The great skills of the LR fighters. Each is staged on its own: its own props, its own way of moving, its own ending.
## Every function ends at the moment the numbers should appear. (Hagane's lives in Grand.)

const ALL := ["asahiko_u", "yorunagi_u", "ryusen_u", "homurei_u", "ikazu_u", "senrei_u", "yumekaze_u", "shijima_u", "kanenari_u"]
static func has(id: String) -> bool: return id in ALL

static func play(b: Control, id: String, v: UnitView, at: Array) -> void:
	var f: Vector2 = b._middle(at)
	var wide := SpiritStrike.span(at)
	match id:
		"asahiko_u": await _daybreak(b, v, at, f, wide)
		"yorunagi_u": await _tide(b, v, at, f, wide)
		"ryusen_u": await _dragon(b, v, at, f, wide)
		"homurei_u": await _wings(b, v, at, f, wide)
		"ikazu_u": await _encore(b, v, at, f, wide)
		"senrei_u": await _hands(b, v, at, f, wide)
		"yumekaze_u": await _nightmares(b, v, at, f, wide)
		"shijima_u": await _quiet(b, v, at, f, wide)
		"kanenari_u": await _names(b, v, at, f, wide)
	if b.skipping: # nothing half-finished may stay behind
		Nav.unmute()
		for host in [b.back, b.fx]: for x in host.get_children(): x.queue_free()
		for x in b.views:
			x.sprite.frozen = 0.0
			if not x.dead: x.modulate.a = 1.0
			x.sprite.modulate = x._tint()

# ---- building blocks ----
static func put(host: Node, n: String, p: Vector2, s := Vector2.ONE, glow := false) -> Painted: return SpiritStrike.piece(host, "/" + n, p, s, glow)

## The whole scene takes on a colour behind the fighters, then lets it go.
static func veil(b: Control, c: Color, a: float, dur: float) -> void:
	var r := ColorRect.new()
	r.color = Color(c, 0.0)
	r.size = Vector2(4000, 2000)
	r.position = Vector2(-2000, -600)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.back.add_child(r)
	b.back.move_child(r, 0)
	var t := r.create_tween()
	t.tween_property(r, "color:a", a, 0.25)
	t.tween_interval(maxf(dur - 0.25, 0.01))
	t.tween_property(r, "color:a", 0.0, 0.35)
	t.tween_callback(r.queue_free)

## A blink of light over everything.
static func blink(b: Control, c: Color, a := 0.7, dur := 0.25) -> void:
	var r := ColorRect.new()
	r.color = Color(c, a)
	r.size = Vector2(4000, 2000)
	r.position = Vector2(-2000, -600)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.fx.add_child(r)
	SpiritStrike.fade(r, dur)

## Takes a fighter off their feet: up, a moment in the air, and down again.
static func lift(x: UnitView, h: float, up: float, hold: float, down: float) -> void:
	if x.dead: return
	var y := x.base_y
	var t := x.sprite.create_tween()
	t.tween_property(x.sprite, "position:y", y - h, up).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if hold > 0: t.tween_interval(hold)
	t.tween_property(x.sprite, "position:y", y, down).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

static func leave(x: Node2D, t: Tween, dur := 0.35) -> void:
	t.tween_property(x, "modulate:a", 0.0, dur)
	t.tween_callback(x.queue_free)

# ---- Asahiko: Daybreak Verdict ----
## The sun rises behind the enemy and marks each of them. One level cut draws the horizon, and the day breaks out of it.
static func _daybreak(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var gold := Color("ffb438")
	var d: float = b._dir
	veil(b, Color("ff7a1c"), 0.3, 2.2)
	Sound.sfx("light")
	if not b._swings: v.sprite.play("cast", 18.0, false)
	var sun := put(b.back, "sunwheel", f + Vector2(0, 160), Vector2.ONE * 0.45)
	sun.modulate = Color(1, 0.8, 0.7, 0)
	var t := sun.create_tween()
	t.tween_property(sun, "position:y", f.y - 250, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(sun, "scale", Vector2.ONE * 0.86, 0.85).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(sun, "modulate", Color(0.8, 0.74, 0.72), 0.3)
	sun.create_tween().tween_property(sun, "rotation", 0.9 * d, 2.6)
	b.fx.spr("rays", f + Vector2(0, -250), Color(1, 0.75, 0.3, 0.7), b.fx.one(0.6), b.fx.one(3.0), 2.0, 0, 0.5).reparent(b.back)
	b.cam(f + Vector2(-140 * d, -190), 1.02)
	await b.wait(0.62)
	for i in foes.size(): # the verdict: a thin ray finds each one
		if b.skipping: return
		var x: UnitView = foes[i]
		b.fx.spr("pillar", x.home + Vector2(0, -230), Color(1, 0.86, 0.5, 1), Vector2(0.03, 1.25), Vector2(0.16, 1.25), 0.95)
		var m := put(b.fx, "sunwheel", x.home + Vector2(0, -x.tall - 60), Vector2.ZERO)
		var u := m.create_tween()
		u.tween_property(m, "scale", Vector2.ONE * 0.12, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		u.parallel().tween_property(m, "rotation", 1.6, 0.9)
		u.tween_interval(0.35)
		leave(m, u, 0.2)
		Sound.sfx("coin", 0.1, -4.0)
		await b.wait(0.09)
	await b.wait(0.16)
	if b.skipping: return
	# one cut, level with the ground, right across the field
	Sound.sfx("swing")
	await b.wait(v.swing("attack", 32.0))
	if b.skipping: return
	Sound.sfx("slash")
	var line := f.y - 74
	SpiritStrike.slash(b, Vector2(f.x - 120 * d, line), Vector2(wide + 900, 210), 0.0, gold, 0.7, 0.05)
	var rim := ColorRect.new() # the horizon itself: a thread of white light
	rim.color = Color(1, 0.86, 0.5)
	rim.material = CanvasItemMaterial.new()
	rim.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	rim.size = Vector2(3000, 5)
	rim.position = Vector2(-1500, line)
	rim.pivot_offset = Vector2(1500 + v.home.x, 2)
	rim.scale = Vector2(0, 1)
	b.fx.add_child(rim)
	t = rim.create_tween()
	t.tween_property(rim, "scale:x", 1.0, 0.1)
	t.tween_interval(0.34)
	t.tween_property(rim, "scale:y", 26.0, 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(rim, "modulate:a", 0.0, 0.2)
	t.tween_callback(rim.queue_free)
	await b.wait(0.46)
	if b.skipping: return
	Sound.sfx("land_fire")
	b.shake(26)
	t = sun.create_tween()
	t.tween_property(sun, "scale", Vector2.ONE * 1.5, 0.45).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(sun, "modulate", Color(1.8, 1.5, 1.0, 0), 0.5)
	t.tween_callback(sun.queue_free)
	for i in 9: # a wall of dawn, all along the line
		var p := f + Vector2((i / 8.0 - 0.5) * wide * 1.25, -10 + (i % 3) * 14)
		Vfx.energy(b.back if i % 2 else b.fx, p, Vector2(250, 520 - absf(i - 4) * 50), Color("ff7a18") if i % 2 else gold, 1.0, 0.25 if i % 2 else -0.25, 1.5 if i % 2 else 0.7)
		b.fx.burst("flame", p, Color(1, 0.6, 0.2, 0.85), 7, 560, 1.0, 0.6, -300, true, 60)
	b.fx.burst("spark", f + Vector2(0, -70), Color(1, 0.85, 0.5), 60, 900, 1.3, 0.55, -120, true, wide * 0.5)
	for x in foes: x.flash()
	await b.wait(0.1)

# ---- Yorunagi: Black Tide ----
## Black water spreads under the enemy and the drowned moon climbs out of it, pulling them up. She lets go of it, and the sea falls back.
static func _tide(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("7a98ff")
	var d: float = b._dir
	veil(b, Color("060a30"), 0.6, 2.5)
	Sound.sfx("water")
	var pool := Vector2(wide * 1.3, wide * 0.44)
	SpiritStrike.light(b.back, "pool", Rect2(f + Vector2(0, 14) - pool / 2, pool), c, 3.2)
	SpiritStrike.light(b.back, "pool", Rect2(v.home - Vector2(130, 42), Vector2(260, 84)), c, 1.1)
	b.cam(f + Vector2(-120 * d, -200), 1.0)
	v._stop()
	var t := v.create_tween() # she steps down into it
	t.tween_property(v, "modulate:a", 0.0, 0.35)
	t.parallel().tween_property(v.sprite, "position:y", v.base_y + 90, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var moon := put(b.back, "seamoon", f + Vector2(10 * d, 230), Vector2.ONE * 0.5)
	moon.modulate.a = 0.0
	t = moon.create_tween()
	t.tween_interval(0.3)
	t.tween_property(moon, "position:y", f.y - 300, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(moon, "modulate:a", 1.0, 0.3)
	t.parallel().tween_property(moon, "scale", Vector2.ONE * 0.74, 0.8)
	await b.wait(0.75)
	if b.skipping:
		v.modulate.a = 1.0
		return
	Sound.sfx("dark")
	for i in foes.size(): # the pull
		var x: UnitView = foes[i]
		b._later(i * 0.05, func():
			lift(x, 130 + (i % 3) * 34, 0.5, 0.32, 0.13)
			b.fx.spr("pillar", x.home + Vector2(0, -190), Color(0.5, 0.65, 1, 0.8), Vector2(0.5, 1.1), Vector2(0.12, 1.3), 0.95)
			b.fx.burst("spark", x.home, Color(0.7, 0.8, 1), 14, 420, 1.0, 0.4, -380, true, 60))
	await b.wait(0.5)
	if b.skipping:
		v.modulate.a = 1.0
		return
	# she stands in front of the moon, and cuts the thread
	v._stop()
	v.position = f + Vector2(-20 * d, -190)
	b._moved = true
	v.ghosting = true
	v.modulate.a = 1.0
	Sound.sfx("swing")
	await b.wait(minf(v.swing("attack", 34.0, 1), 0.3))
	if b.skipping: return
	Sound.sfx("slash")
	SpiritStrike.slash(b, f + Vector2(0, -250), Vector2(780, 520), 1.35 * d, Color("c4d4ff"), 0.5, 0.75)
	t = moon.create_tween()
	t.tween_property(moon, "modulate", Color(0.12, 0.14, 0.4, 1), 0.1)
	t.tween_property(moon, "position:y", f.y + 60, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	leave(moon, t, 0.12)
	await b.wait(0.26)
	if b.skipping: return
	v.ghosting = false
	Sound.sfx("land_dark")
	Sound.sfx("water")
	b.shake(24)
	for i in 3: # the sea stands up around them and falls
		var s := put(b.fx if i == 2 else b.back, "tide", f + Vector2((i - 1) * wide * 0.2, 26 if i == 2 else 4), Vector2(wide / 1300.0 * [0.95, 0.95, 1.1][i], 0.0))
		s.offset = Vector2(0, -360)
		if i == 2: s.modulate = Color(1, 1, 1, 0.82)
		var h: float = [0.95, 0.85, 0.42][i]
		t = s.create_tween()
		t.tween_property(s, "scale:y", h, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_interval(0.1)
		t.tween_property(s, "scale:y", 0.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(s.queue_free)
	b.fx.burst("spark", f + Vector2(0, -60), Color(0.65, 0.78, 1), 60, 820, 1.2, 0.5, 900, true, wide * 0.4)
	for x in foes: x.flash()
	await b.wait(0.1)

# ---- Ryusen: Dragon Flood ----
## The river dragon leaves the water, swims once around all of them, climbs, and dives into the ground beneath their feet.
static func _dragon(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("40d8f0")
	var d: float = b._dir
	veil(b, Color("043048"), 0.5, 2.6)
	Sound.sfx("water")
	SpiritStrike.light(b.back, "pool", Rect2(v.home + Vector2(-60 * d, 10) - Vector2(190, 56), Vector2(380, 112)), c, 1.8)
	if not b._swings: v.sprite.play("cast", 18.0, false)
	b.cam(f + Vector2(-190 * d, -200), 0.98)
	# its way, and how deep each point lies: behind the enemy it is drawn behind them
	var way := Curve.new() # depth along the way, 0 far and 1 near
	var path := Curve2D.new()
	path.bake_interval = 12.0
	var pts: Array[Vector2] = [v.home + Vector2(-60 * d, 60), v.home + Vector2(-40 * d, -300), v.home + Vector2(170 * d, -400), f + Vector2(-(wide * 0.5 + 40) * d, -150)]
	var near: Array[float] = [1, 1, 1, 1]
	var rx := wide * 0.46
	for i in 11: # once around and a little more, climbing
		var a := PI - (i + 1) * TAU / 9.0
		pts.append(f + Vector2(cos(a) * rx * d, -sin(a) * rx * 0.24 - 60 - i * 13))
		near.append(1.0 if sin(a) < 0.05 else 0.0)
	pts.append(f + Vector2(130 * d, -470)); near.append(0.0)
	pts.append(f + Vector2(0, -640)); near.append(1.0)
	pts.append(f + Vector2(-26 * d, -420)); near.append(1.0)
	pts.append(f + Vector2(0, 40)); near.append(1.0)
	pts.append(f + Vector2(0, 1900)); near.append(1.0)
	var marks: Array[float] = []
	for i in pts.size():
		var from := pts[maxi(i - 1, 0)]
		var to := pts[mini(i + 1, pts.size() - 1)]
		var h := (to - from) / 6.0
		if i >= pts.size() - 2: h = Vector2(0, 40)
		path.add_point(pts[i], -h, h)
		marks.append(path.get_baked_length())
	var stop := marks[marks.size() - 2] # the ground under them
	var n := 25
	var lag := [0.0] # how far each piece trails the head
	for i in range(1, n): lag.append(lag[-1] + (84.0 if i == 1 else 60.0 * lerpf(1.0, 0.5, pow(float(i) / n, 1.6))))
	var body: Array = []
	for i in n:
		var pair := []
		for host in [b.back, b.fx]:
			var clip := Node2D.new()
			host.add_child(clip)
			var k := 0.5 if i == 0 else 0.4 * lerpf(1.0, 0.5, pow(float(i) / n, 1.6))
			var s := put(clip, "d_head" if i == 0 else ("d_tail" if i == n - 1 else "d_seg"), Vector2.ZERO, Vector2(k * (0.62 if i > 0 and i < n - 1 else 1.0), k))
			s.offset = Vector2(110, -40) if i == 0 else (Vector2(-160, 0) if i == n - 1 else Vector2(0, -15))
			s.visible = false
			clip.show_behind_parent = false
			pair.append(s)
		body.append(pair)
	for side in 2: # the head lies over the neck
		for i in range(n - 1, -1, -1): body[i][side].get_parent().move_to_front()
	var swim := func(at: float):
		for i in n:
			var o: float = at - lag[i]
			var show := o > 4.0 and o < stop + (40.0 if i == 0 else 0.0)
			var pair: Array = body[i]
			if not is_instance_valid(pair[0]) or not is_instance_valid(pair[1]): return
			var j := 0
			while j < marks.size() - 1 and marks[j + 1] < o: j += 1
			var front: bool = near[j] > 0.5
			pair[0].visible = show and not front
			pair[1].visible = show and front
			if not show: continue
			var p := path.sample_baked(o, true)
			var dir := path.sample_baked(o + 9.0, true) - path.sample_baked(o - 9.0, true)
			for s: Painted in pair:
				s.position = p
				s.rotation = dir.angle()
				s.scale.y = absf(s.scale.y) * (1.0 if dir.x >= 0 or absf(dir.x) < 2.0 and d > 0 else -1.0)
				s.modulate = Color.WHITE if front else Color(0.72, 0.8, 0.92)
	var t: Tween = b.fx.create_tween()
	t.tween_method(swim, 0.0, stop * 0.86, 1.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_method(swim, stop * 0.86, stop, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_method(swim, stop, stop + lag[-1] + 60, 0.6)
	t.tween_callback(func():
		for pair in body: for s in pair: if is_instance_valid(s): s.get_parent().queue_free())
	b._later(0.22, func(): Sound.sfx("roar"))
	for i in 5:
		b._later(0.55 + i * 0.16, func(): # the wash of its passing
			if b.skipping: return
			var x: UnitView = foes[i % foes.size()]
			x.flash()
			Sound.sfx("wind", 0.1, -6.0)
			b.shake(6)
			b.fx.burst("spark", x.home + Vector2(0, -30), Color(0.7, 0.95, 1), 12, 420, 0.8, 0.45, 500, true, 60))
	await b.wait(1.67)
	if b.skipping: return
	Sound.sfx("water")
	Sound.sfx("land_rock")
	b.shake(30)
	Grand.crater(b, f + Vector2(0, 10), wide * 0.6, c)
	for s in [-1, 1]: # the water it broke open runs out to both sides
		var w := Grand.put(b.back, "wave", f + Vector2(s * 70, 34), Vector2(0.12 * s, 0.0))
		w.offset = Vector2(0, -430)
		var u := w.create_tween()
		u.tween_property(w, "scale", Vector2(0.42 * s, 0.46), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		u.parallel().tween_property(w, "position:x", f.x + s * wide * 0.5, 0.6).set_ease(Tween.EASE_OUT)
		u.parallel().tween_property(w, "modulate:a", 0.0, 0.3).set_delay(0.34)
		u.tween_callback(w.queue_free)
	Vfx.energy(b.back, f, Vector2(420, 640), c, 1.1, 1.8, 1.5)
	Vfx.energy(b.fx, f, Vector2(240, 560), Color("d0faff"), 0.8, 2.4, 0.7)
	for x in foes:
		x.flash()
		lift(x, 90, 0.16, 0.05, 0.2)
	b.fx.burst("spark", f + Vector2(0, -300), Color(0.7, 0.95, 1), 70, 620, 1.6, 0.4, 900, false, wide * 0.4) # and comes down as rain
	await b.wait(0.12)

# ---- Homurei: Thousand Wings ----
## She rises on wings of fire and empties them, feather by feather. When nothing is left of her, two great wings close over the enemy, and she is back.
static func wing(host: Node, p: Vector2, k: float, side: float, a := 1.0) -> Painted:
	var s := put(host, "wing", p, Vector2(k * side, k))
	s.offset = Vector2(380, -380) # it grows from its root
	s.modulate.a = a
	return s

static func _wings(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("ff7a1c")
	var d: float = b._dir
	veil(b, Color("501008"), 0.5, 2.7)
	Sound.sfx("fire")
	b.cam(v.home.lerp(f, 0.4) + Vector2(0, -230), 1.05)
	v._stop()
	if not b._swings: v.sprite.play("cast", 14.0, false)
	v.sprite.create_tween().tween_property(v.sprite, "position:y", v.base_y - 120, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var own := Node2D.new()
	own.position = v.home + Vector2(0, -110)
	b.back.add_child(own)
	own.create_tween().tween_property(own, "position:y", v.home.y - 240, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	for side in [-1.0, 1.0]:
		var s := wing(own, Vector2(side * 10, 0), 0.05, side)
		s.rotation = side * 0.9
		var t := s.create_tween()
		t.tween_property(s, "scale", Vector2(0.4 * side, 0.4), 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(s, "rotation", side * -0.12, 0.34)
		for i in 3: # three beats, each throws a fan of feathers
			t.tween_property(s, "rotation", side * -0.3, 0.1)
			t.tween_property(s, "rotation", side * 0.42, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	SpiritStrike.fade(own, 0.25, 1.05)
	await b.wait(0.45)
	for i in 3:
		if b.skipping: return
		await b.wait(0.13)
		Sound.sfx("wind")
		for j in 12:
			var x: UnitView = foes[(i * 5 + j) % foes.size()]
			var from: Vector2 = own.position + Vector2(randf_range(-150, 150), randf_range(-150, 40))
			var to: Vector2 = x.chest() + Vector2(randf_range(-55, 55), randf_range(-70, 60))
			var mid: Vector2 = from.lerp(to, 0.45) + Vector2(0, -260 + j * 34 - i * 20)
			var s := put(b.fx, "feather", from, Vector2.ONE * randf_range(0.17, 0.25))
			var t := s.create_tween()
			t.tween_method(func(q: float):
				s.position = from.lerp(mid, q).lerp(mid.lerp(to, q), q)
				s.rotation = (from.lerp(mid, q)).angle_to_point(mid.lerp(to, q)), 0.0, 1.0, 0.36 + j * 0.012).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_callback(func():
				if j % 4 == 0:
					Sound.sfx("fire", 0.12, -5.0)
					x.flash()
					b.shake(6)
				b.fx.burst("flame", to, Color(1, 0.55, 0.2, 0.8), 3, 220, 0.5, 0.5, -200))
			leave(s, t, 0.25)
		await b.wait(0.1)
	await b.wait(0.12)
	if b.skipping: return
	# she burns out
	var gone := v.sprite.create_tween()
	gone.tween_property(v.sprite, "modulate", Color(3.0, 1.2, 0.3, 1), 0.12)
	gone.tween_property(v.sprite, "modulate", Color(1.2, 0.3, 0.1, 0), 0.2)
	b.fx.burst("flame", v.home + Vector2(0, -210), Color(1, 0.6, 0.25, 0.9), 26, 380, 0.9, 0.6, -240, true, 50)
	b.cam(f + Vector2(-60 * d, -200), 1.02)
	Sound.sfx("fall")
	for side in [-1.0, 1.0]:
		var s := wing(b.back if side < 0 else b.fx, f + Vector2(-side * wide * 0.5, 60), 0.1, side, 0.0)
		s.rotation = -side * 0.5
		var t := s.create_tween()
		t.tween_property(s, "scale", Vector2(0.72 * side, 0.72), 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(s, "modulate:a", 1.0 if side < 0 else 0.86, 0.15)
		t.tween_interval(0.12)
		t.tween_property(s, "rotation", side * 0.62, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN) # they clap shut
		t.tween_property(s, "modulate", Color(2.2, 1.6, 0.9, 0), 0.22)
		t.tween_callback(s.queue_free)
	await b.wait(0.57)
	if b.skipping:
		v.sprite.modulate = Color.WHITE
		return
	Sound.sfx("land_fire")
	b.shake(26)
	blink(b, Color(1, 0.6, 0.25), 0.18, 0.2)
	for i in 34: # everything that was a wing is feathers again
		var a := randf() * TAU
		var s := put(b.fx, "feather", f + Vector2(randf_range(-0.25, 0.25) * wide, -110), Vector2.ONE * randf_range(0.12, 0.24))
		s.rotation = a
		var far := s.position + Vector2(cos(a), sin(a) * 0.7) * randf_range(260, 620)
		var t := s.create_tween()
		t.tween_property(s, "position", far, 0.5).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "position", far + Vector2(randf_range(-30, 30), 90), 0.7)
		t.parallel().tween_property(s, "rotation", a + randf_range(-1.2, 1.2), 0.7)
		t.parallel().tween_property(s, "modulate:a", 0.0, 0.3).set_delay(0.4)
		t.tween_callback(s.queue_free)
	for x in foes:
		x.flash()
		Vfx.energy(b.back, x.home, Vector2(280, 420), c, 1.0, 1.0, 1.2)
		b.fx.burst("flame", x.home, Color(1, 0.55, 0.2, 0.85), 12, 480, 0.9, 0.6, -260, true, 50)
	b._later(0.15, func(): # reborn
		v._stop()
		v.sprite.modulate = Color(3.0, 1.8, 0.9, 1)
		v.sprite.create_tween().tween_property(v.sprite, "modulate", Color.WHITE, 0.5)
		b.fx.burst("flame", v.home, Color(1, 0.7, 0.3, 0.9), 20, 420, 0.9, 0.6, -240, true, 40)
		Sound.sfx("heal"))
	await b.wait(0.1)

# ---- Ikazu: Sky Encore ----
## The ground under the enemy is the skin of a drum. He plays it, they dance, and the last beat calls the storm.
const SKIN := Color(0.72, 0.67, 0.78)
static func _encore(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var gold := Color("ffe860")
	var c := Color("a48cff")
	var d: float = b._dir
	veil(b, Color("1a1040"), 0.5, 2.8)
	Sound.sfx("rock")
	b.cam(f + Vector2(-90 * d, -170), 1.04)
	var k := wide / 1440.0 * 1.16
	var drum := put(b.back, "drumhead", f + Vector2(0, 240), Vector2(k, k))
	drum.offset = Vector2(0, 70)
	drum.modulate = Color(SKIN, 0.0)
	var t := drum.create_tween()
	t.tween_property(drum, "position:y", f.y + 8, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(drum, "modulate:a", 1.0, 0.12)
	Grand.dust(b, f, wide * 1.2, 5, 0.34, Color(0.8, 0.76, 0.9), 0.9)
	for x in foes: lift(x, 34, 0.16, 0.0, 0.16)
	var sticks: Array = []
	for side in [-1.0, 1.0]:
		var s := put(b.fx, "stick", f + Vector2(side * (wide * 0.5 + 130), -300), Vector2(0.66 * -side, 0.66))
		s.offset = Vector2(430, 0) # held by its end
		s.rotation = side * 0.75
		s.modulate.a = 0.0
		var u := s.create_tween()
		u.tween_interval(0.2)
		u.tween_property(s, "modulate:a", 1.0, 0.15)
		sticks.append(s)
	await b.wait(0.46)
	var hit := func(which: int, force: float):
		for i in 2:
			if which != i and which != 2 or not is_instance_valid(sticks[i]): continue
			var s: Painted = sticks[i]
			var side := -1.0 if i == 0 else 1.0
			var u := s.create_tween()
			u.tween_property(s, "rotation", -side * 0.62, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			u.tween_property(s, "rotation", side * (0.5 + 0.3 * force), 0.14).set_ease(Tween.EASE_OUT)
		b._later(0.07, func():
			if b.skipping or not is_instance_valid(drum): return
			Sound.sfx("heavy", 0.04)
			b.shake(8 + 10 * force)
			drum.scale = Vector2(k * (1 + 0.03 * force), k * (1 - 0.12 * force))
			drum.modulate = SKIN * (1.0 + 0.3 * force)
			var u := drum.create_tween()
			u.tween_property(drum, "scale", Vector2(k, k), 0.28).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			u.parallel().tween_property(drum, "modulate", SKIN, 0.22)
			for j in 2: SpiritStrike.light(b.back, "shock", Rect2(f.x - wide * 0.56, f.y - wide * 0.17, wide * 1.12, wide * 0.36), c if j else gold, 0.35 + j * 0.15)
			for x in foes: lift(x, (46 + randf() * 24) * (0.7 + force), 0.11, 0.0, 0.13))
	for beat in [[0, 0.3, 0.34], [1, 0.3, 0.34], [0, 0.5, 0.18], [1, 0.5, 0.18], [0, 0.7, 0.34]]:
		if b.skipping: break
		hit.call(beat[0], beat[1])
		if beat[1] > 0.4:
			var x: UnitView = foes[randi() % foes.size()]
			b._later(0.07, func():
				SpiritStrike.bolt(b, x.home + Vector2(0, 6), gold, 380, 0.3)
				Sound.sfx("thunder", 0.06, -4.0))
		await b.wait(beat[2])
	if b.skipping:
		for s in sticks + [drum]: s.queue_free()
		return
	for s in sticks: # both sticks go up, and he waits
		var side := -1.0 if s == sticks[0] else 1.0
		s.create_tween().tween_property(s, "rotation", side * 1.15, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	v.flare = 1.0
	if not b._swings: v.sprite.play("cast", 20.0, false)
	await b.wait(0.36)
	hit.call(2, 1.0)
	await b.wait(0.08)
	if b.skipping:
		for s in sticks + [drum]: s.queue_free()
		return
	Sound.sfx("land_thunder")
	b.shake(30)
	for x in foes:
		x.flash()
		for j in 2: SpiritStrike.bolt(b, x.home + Vector2(j * 40 - 20, 8), gold if j == 0 else c, 560, 0.6 + j * 0.15)
		lift(x, 190, 0.2, 0.1, 0.24)
	b.fx.burst("spark", f + Vector2(0, -40), Color(1, 0.95, 0.6), 60, 900, 1.1, 0.5, 300, false, wide * 0.4)
	for s in sticks + [drum]: SpiritStrike.fade(s, 0.3, 0.55)
	await b.wait(0.1)

# ---- Senrei: Lotus Unfolding ----
## A thousand hands open like a flower behind her own. Every petal is a palm, and the last one is held out to the enemy: enough.
static func _hands(b: Control, v: UnitView, allies: Array, f: Vector2, wide: float) -> void:
	var pink := Color("ff90c8")
	var gold := Color("ffd890")
	var d: float = b._dir
	veil(b, Color("582040"), 0.42, 2.6)
	Sound.sfx("heal")
	if not b._swings: v.sprite.play("cast", 16.0, false)
	b.cam(f + Vector2(40 * d, -220), 1.0)
	b.fx.spr("rays", f + Vector2(0, -170), Color(1, 0.8, 0.6, 0.7), b.fx.one(0.4), b.fx.one(3.0), 2.4, 0, 0.6).reparent(b.back)
	var all: Array = []
	var heart := f + Vector2(0, -110)
	for ring in 2: # the outer ones first, so the inner ones lie on top
		var n: int = [13, 8][ring]
		for i in n:
			var a: float = (float(i) / (n - 1) - 0.5) * [3.5, 2.75][ring]
			var s := put(b.back, "hand", heart, Vector2.ZERO)
			var k: float = [0.44, 0.38][ring] * minf(1.15, wide / 900.0)
			s.offset = Vector2(0, -330 - [430, 110][ring])
			s.rotation = 0.0
			s.modulate = Color(1, 1, 1, 0).darkened(0.34 - 0.16 * ring)
			var t := s.create_tween()
			t.tween_interval(0.001 + (1 - ring) * 0.2 + absf(a) * 0.05)
			t.tween_property(s, "rotation", a, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(s, "scale", Vector2(k * (1.0 if a >= 0 else -1.0), k), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(s, "modulate:a", 1.0, 0.18)
			t.tween_property(s, "rotation", a * 1.05, 0.7).set_trans(Tween.TRANS_SINE)
			leave(s, t, 0.4)
			all.append(s)
	for x in allies: Vfx.make(b.back, "lotus", x.home + Vector2(0, 6), pink, 1.0, 1, 2.0)
	await b.wait(0.95)
	if b.skipping: return
	Sound.sfx("bell")
	for s in all: # a breath of light runs through all of them
		if is_instance_valid(s): s.create_tween().tween_property(s, "modulate", s.modulate, 0.6).from(Color(1.35, 1.2, 1.1, 1))
	for x in allies:
		b.fx.spr("pillar", x.home + Vector2(0, -200), Color(1, 0.86, 0.7, 0.8), Vector2(0.9, 1.2), Vector2(0.3, 1.3), 1.1)
		b.fx.burst("petal", x.home + Vector2(0, -260), Color(1, 0.75, 0.9), 14, 140, 1.8, 0.6, 130, false, 80, false)
		b.fx.burst("spark", x.home, gold, 10, 260, 1.2, 0.4, -110, true, 50)
	var foes: Array = b.views.filter(func(x): return x.u.side != v.u.side and not x.dead)
	if not foes.is_empty():
		var to: Vector2 = b._middle(foes) + Vector2(0, -150)
		var s := put(b.fx, "hand", v.home + Vector2(60 * d, -150), Vector2.ONE * 0.12)
		s.modulate = Color(1.25, 1.1, 1.0, 0)
		var t := s.create_tween()
		t.tween_property(s, "modulate:a", 0.8, 0.12)
		t.parallel().tween_property(s, "position", to, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(s, "scale", Vector2.ONE * 0.72, 0.42)
		t.tween_callback(func():
			b.shake(9)
			Sound.sfx("wind")
			for x in foes: b.fx.burst("petal", x.chest(), Color(1, 0.7, 0.86), 10, 420, 1.1, 0.55, 90, false, 40, false))
		t.tween_property(s, "scale", Vector2.ONE * 0.95, 0.3)
		t.parallel().tween_property(s, "modulate:a", 0.0, 0.3)
		t.tween_callback(s.queue_free)
	await b.wait(0.46)

# ---- Yumekaze: Nine Nightmares ----
## The light goes. Nine tails come out of the dark, one after another, and then the dreamer behind them opens her eyes, and bites.
static func _nightmares(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("f060e0")
	var d: float = b._dir
	veil(b, Color("0c0218"), 0.86, 3.0)
	Sound.sfx("dark")
	b.cam(f + Vector2(-60 * d, -210), 1.0)
	if not b._swings: v.sprite.play("cast", 16.0, false)
	for i in 9: # they open behind her like a fan
		var a := (i - 4) * 0.3
		var s := put(b.back, "tail", v.home + Vector2(0, -30), Vector2.ZERO)
		s.offset = Vector2(0, -540)
		s.rotation = a * 0.3
		var k := 0.36 - absf(i - 4) * 0.018
		var t := s.create_tween()
		t.tween_interval(0.001 + absf(i - 4) * 0.035)
		t.tween_property(s, "scale", Vector2(k * (1 if i >= 4 else -1), k), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(s, "rotation", a, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_interval(0.06 + i * 0.055)
		t.tween_property(s, "scale:y", 0.0, 0.12).set_ease(Tween.EASE_IN) # and dives into the ground
		t.tween_callback(s.queue_free)
	await b.wait(0.62)
	for i in 9:
		if b.skipping: return
		var x: UnitView = foes[(i * 2) % foes.size()]
		var lean := randf_range(-0.5, 0.5)
		var s := put(b.back if i % 3 == 0 else b.fx, "tail", x.home + Vector2(randf_range(-70, 70), 26), Vector2(0.24, 0.0))
		s.offset = Vector2(0, -540)
		s.rotation = lean
		var t := s.create_tween()
		t.tween_property(s, "scale:y", 0.42, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "rotation", -lean * 1.3, 0.16).set_trans(Tween.TRANS_SINE)
		t.tween_property(s, "scale:y", 0.0, 0.14)
		t.tween_callback(s.queue_free)
		x.flash()
		lift(x, 40, 0.09, 0.0, 0.14)
		Sound.sfx("swing" if i % 3 == 0 else "slash", 0.12, -3.0)
		b.shake(7)
		b.fx.burst("flame", x.home, Color(0.85, 0.35, 1, 0.8), 5, 380, 0.7, 0.5, -200, true, 40)
		await b.wait(0.085)
	await b.wait(0.12)
	if b.skipping: return
	var top := put(b.back, "fox_top", f + Vector2(0, -300), Vector2.ONE * 0.74)
	top.modulate = Color(0.84, 0.78, 0.86, 0)
	var jaw := put(b.fx, "fox_jaw", f + Vector2(0, 250), Vector2.ONE * 0.8)
	jaw.modulate.a = 0.0
	var t := top.create_tween()
	t.tween_property(top, "modulate:a", 1.0, 0.3)
	t.parallel().tween_property(top, "position:y", f.y - 350, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(top, "scale", Vector2.ONE * 0.84, 0.42)
	t.tween_property(top, "position:y", f.y - 215, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_interval(0.22)
	t.tween_property(top, "modulate", Color(1.6, 0.8, 1.8, 0), 0.4)
	t.tween_callback(top.queue_free)
	var u := jaw.create_tween()
	u.tween_property(jaw, "position:y", f.y + 190, 0.42)
	u.parallel().tween_property(jaw, "modulate:a", 0.94, 0.3)
	u.tween_property(jaw, "position:y", f.y + 40, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	u.tween_interval(0.08)
	u.tween_property(jaw, "modulate:a", 0.0, 0.22)
	u.tween_callback(jaw.queue_free)
	Sound.sfx("roar")
	b.shake(6)
	await b.wait(0.5)
	if b.skipping: return
	Sound.sfx("land_dark")
	b.shake(28)
	blink(b, Color(0.05, 0, 0.1), 0.85, 0.3) # for a blink there is nothing
	for x in foes:
		x.flash()
		b.fx.burst("flame", x.home + Vector2(0, -30), Color(0.9, 0.35, 1, 0.85), 16, 520, 1.0, 0.6, -240, false, 50)
		b.fx.burst("petal", x.chest(), Color(1, 0.6, 0.95), 10, 380, 1.4, 0.55, 100, false, 40, false)
	for i in 6: # the dream comes apart in moths
		var s := Grand.put(b.fx, "moth", f + Vector2(randf_range(-0.3, 0.3) * wide, -120), Vector2.ONE * 0.2)
		var w := s.create_tween().set_parallel()
		w.tween_property(s, "position", s.position + Vector2(randf_range(-260, 260), -randf_range(240, 420)), 1.2).set_ease(Tween.EASE_OUT)
		w.tween_method(func(q: float): s.scale.x = 0.2 * absf(cos(q * 26.0)) + 0.03, 0.0, 1.0, 1.2)
		w.tween_property(s, "modulate:a", 0.0, 0.5).set_delay(0.7)
		w.chain().tween_callback(s.queue_free)
	await b.wait(0.1)

# ---- Shijima: Quiet Hour ----
## Colour, music and movement stop. Only one hand of the clock goes on. When it reaches the top, everything that did not happen happens at once.
static func _quiet(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("b0a8ff")
	var d: float = b._dir
	if not b._swings: v.sprite.play("cast", 16.0, false)
	b.cam(f + Vector2(-70 * d, -190), 1.03)
	Sound.sfx("fall")
	Nav.mute(2.6)
	Sound.hush(1.6)
	var dial := put(b.back, "dial", f + Vector2(0, -215), Vector2.ONE * 1.1)
	dial.modulate.a = 0.0
	var t := dial.create_tween()
	t.tween_property(dial, "modulate:a", 0.72, 0.3)
	t.parallel().tween_property(dial, "scale", Vector2.ONE * 0.8, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(dial, "rotation", -0.5, 0.45).from(0.4)
	t.tween_property(dial, "rotation", 0.0, 0.001)
	var hand := put(b.back, "dialhand", dial.position, Vector2.ONE * 0.8)
	hand.offset = Vector2(0, -250)
	hand.modulate.a = 0.0
	hand.rotation = -PI
	hand.create_tween().tween_property(hand, "modulate:a", 1.0, 0.3)
	await b.wait(0.3)
	if b.skipping: return
	for x in b.views: if x != v and not x.dead: x.sprite.frozen = 2.6 # nobody moves
	var lines: Array = []
	await b.wait(0.2)
	for i in 6:
		if b.skipping: return
		var w := hand.create_tween()
		w.tween_property(hand, "rotation", -PI + (i + 1) * PI / 6.0, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Sound.sfx("tick", 0.0)
		var x: UnitView = foes[i % foes.size()] # a thin line appears on someone. It does not hurt. Not yet.
		for j in 2:
			var a := randf_range(-1.2, 1.2)
			var l := ColorRect.new()
			l.color = Color(1, 1, 1, 0.95)
			l.size = Vector2(230, 2.6)
			l.pivot_offset = l.size / 2
			l.position = x.chest() - l.size / 2 + Vector2(randf_range(-20, 20), randf_range(-40, 40))
			l.rotation = a
			l.scale.x = 0.0
			b.fx.add_child(l)
			l.create_tween().tween_property(l, "scale:x", 1.0, 0.08)
			lines.append(l)
		await b.wait(0.2)
	await b.wait(0.24) # the longest moment
	Nav.unmute()
	for x in b.views: x.sprite.frozen = 0.0
	for l in lines:
		var q: Tween = l.create_tween()
		q.tween_property(l, "scale", Vector2(1.5, 9.0), 0.1)
		q.parallel().tween_property(l, "modulate:a", 0.0, 0.14)
		q.tween_callback(l.queue_free)
	if b.skipping: return
	for s in [dial, hand]:
		var w: Tween = s.create_tween()
		w.tween_property(s, "modulate", Color(2.2, 2.1, 2.6, 0), 0.25)
		w.parallel().tween_property(s, "scale", s.scale * 1.25, 0.25)
		w.tween_callback(s.queue_free)
	Sound.sfx("break")
	Sound.sfx("land_ice")
	b.shake(26)
	var glass := put(b.fx, "crack", f + Vector2(0, -130), Vector2.ONE * 0.5)
	t = glass.create_tween()
	t.tween_property(glass, "scale", Vector2.ONE * 1.15, 0.07).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.16)
	leave(glass, t, 0.3)
	for x in foes:
		x.flash()
		for j in 3: SpiritStrike.slash(b, x.chest() + Vector2(0, j * 22 - 22), Vector2(320, 110), randf_range(-1.3, 1.3), c, 0.4, 0.15)
		b.fx.burst("shard", x.chest(), Color(0.86, 0.83, 1), 18, 820, 1.0, 0.7, 760, false, 50, false)
	b.fx.burst("shard", f + Vector2(0, -160), Color(0.95, 0.93, 1), 40, 1100, 1.2, 0.9, 700, false, wide * 0.35, false)
	await b.wait(0.08)

# ---- Kanenari: Every Name Rings ----
## The gate of the great bell stands up behind his own team. Three strokes. Each one crosses the field and carries names with it.
static func _names(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("ffc848")
	var d: float = b._dir
	var own: Array = b.views.filter(func(x): return x.u.side == v.u.side and not x.dead)
	var h: Vector2 = b._middle(own) + Vector2(-10 * d, 0)
	veil(b, Color("402408"), 0.45, 2.9)
	b.cam(Vector2(-30 * d, f.y - 190), 0.97)
	if not b._swings: v.sprite.play("cast", 16.0, false)
	Sound.sfx("fall")
	var k := 0.47
	var gate := put(b.back, "gate", h + Vector2(0, -900), Vector2.ONE * k)
	gate.offset = Vector2(0, -600)
	var t := gate.create_tween()
	t.tween_property(gate, "position:y", h.y - 4, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(gate, "scale", Vector2(k * 1.03, k * 0.95), 0.05)
	t.tween_property(gate, "scale", Vector2.ONE * k, 0.12)
	await b.wait(0.3)
	if b.skipping: return
	Sound.sfx("heavy")
	b.shake(16)
	Grand.dust(b, h, 900, 5, 0.32, Color(0.46, 0.4, 0.36), 0.9)
	var bell := h + Vector2(0, -205)
	var rest := bell + Vector2(-380 * d, -60)
	var beam := put(b.back, "log", rest + Vector2(-200 * d, 0), Vector2(0.4 * d, 0.4))
	beam.offset = Vector2(-400, -110) # its front end
	beam.modulate.a = 0.0
	beam.create_tween().tween_property(beam, "modulate:a", 1.0, 0.15)
	var stuck: Array = []
	for i in 3:
		if b.skipping: return
		var last := i == 2
		t = beam.create_tween()
		t.tween_property(beam, "position", rest + Vector2(-60 * d, -26), 0.13).set_ease(Tween.EASE_OUT)
		t.tween_property(beam, "position", bell + Vector2(-66 * d, 10), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(beam, "position", rest, 0.28).set_ease(Tween.EASE_OUT)
		await b.wait(0.26)
		if b.skipping: return
		Sound.sfx("bell", 0.0)
		b.shake(10 + 5 * i)
		gate.modulate = Color(1.7, 1.5, 1.2)
		t = gate.create_tween()
		t.tween_property(gate, "modulate", Color.WHITE, 0.35)
		t.parallel().tween_property(gate, "rotation", 0.0, 0.35).from(0.016 * d).set_trans(Tween.TRANS_ELASTIC)
		for j in 3: # the sound is a wall that you can see coming
			var r: Sprite2D = b.fx.spr("ring", bell, Color(c.lightened(0.2 * j), 1), b.fx.one(0.3), b.fx.one(13.0 + i), 0.95, 0, 0, j * 0.07)
			r.z_index = 1
		for x in own: b.fx.burst("spark", x.home, Color(1, 0.88, 0.5), 7, 260, 1.0, 0.4, -120, true, 40)
		for j in 7: # names
			var x: UnitView = foes[(i * 7 + j) % foes.size()]
			var from := bell + Vector2(randf_range(-60, 60), randf_range(-70, 70))
			var to: Vector2 = x.chest() + Vector2(randf_range(-60, 60), randf_range(-70, 40))
			var mid := from.lerp(to, 0.5) + Vector2(0, randf_range(-330, -60))
			var s := put(b.fx, "slip", from, Vector2.ZERO)
			s.z_index = 2
			var turn := randf_range(-0.5, 0.5)
			t = s.create_tween()
			t.tween_method(func(q: float):
				s.position = from.lerp(mid, q).lerp(mid.lerp(to, q), q)
				s.scale = Vector2(0.2 * cos(q * 9.0 + j), 0.2) * minf(1.0, q * 5.0) if q < 1.0 else Vector2.ONE * 0.2
				s.rotation = turn + sin(q * 7.0) * 0.4, 0.0, 1.0, 0.46 + j * 0.02)
			t.tween_callback(func(): if j % 3 == 0: x.flash())
			stuck.append(s)
		await b.wait(0.36 if not last else 0.6)
	if b.skipping:
		for s in stuck: s.queue_free()
		return
	# every name that found its place answers
	Sound.sfx("land_light")
	b.shake(26)
	for s in stuck:
		if not is_instance_valid(s): continue
		t = s.create_tween()
		t.tween_property(s, "modulate", Color(3.0, 2.4, 1.2, 1), 0.06)
		t.tween_property(s, "scale", Vector2(0.03, 0.9), 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(s, "modulate:a", 0.0, 0.26)
		t.tween_callback(s.queue_free)
	for x in foes:
		x.flash()
		b.fx.spr("rays", x.chest(), Color(1, 0.8, 0.4, 0.9), b.fx.one(0.2), b.fx.one(1.3), 0.6, randf() * 6)
		b.fx.burst("spark", x.chest(), Color(1, 0.86, 0.5), 22, 720, 0.9, 0.5, 200)
	for x in own: b.fx.spr("pillar", x.home + Vector2(0, -190), Color(1, 0.86, 0.5, 0.75), Vector2(0.2, 1.2), Vector2(0.7, 1.2), 0.9)
	SpiritStrike.fade(gate, 0.45, 0.5)
	SpiritStrike.fade(beam, 0.3, 0.2)
	await b.wait(0.1)

# ---- their ordinary blows ----
## One small thing each, laid over the plain effect of the element.
static func touch(b: Control, v: UnitView, at: Array) -> void:
	if not (v.u.id + "_u" in ALL or v.u.id == "hagane"): return
	var d: float = b._dir
	for x: UnitView in at:
		var p := x.chest()
		match str(v.u.id):
			"asahiko": # a small sunrise behind the wound
				var s := put(b.back, "sunwheel", p, Vector2.ONE * 0.08)
				var t := s.create_tween()
				t.tween_property(s, "scale", Vector2.ONE * 0.36, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				t.parallel().tween_property(s, "rotation", 1.2 * d, 0.6)
				leave(s, t, 0.25)
			"yorunagi": # a crescent, and the splash after it
				SpiritStrike.slash(b, p, Vector2(360, 300), 1.1 * d, Color("c4d4ff"), 0.45, 0.8)
				var s := put(b.back, "tide", x.home + Vector2(0, 10), Vector2(0.24, 0.0))
				s.offset = Vector2(0, -360)
				var t := s.create_tween()
				t.tween_property(s, "scale:y", 0.24, 0.13).set_ease(Tween.EASE_OUT)
				t.tween_property(s, "scale:y", 0.0, 0.25).set_ease(Tween.EASE_IN)
				t.tween_callback(s.queue_free)
			"ryusen": # the dragon's head snaps out along the thrust
				var s := put(b.fx, "d_head", p + Vector2(-190 * d, -10), Vector2(0.3 * d, 0.3))
				s.modulate = Color(1.1, 1.15, 1.2, 0)
				var t := s.create_tween()
				t.tween_property(s, "modulate:a", 0.95, 0.05)
				t.parallel().tween_property(s, "position", p + Vector2(30 * d, 0), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				t.tween_property(s, "position:x", p.x + 110 * d, 0.2).set_ease(Tween.EASE_OUT)
				t.parallel().tween_property(s, "modulate:a", 0.0, 0.2)
				t.tween_callback(s.queue_free)
			"homurei":
				for i in 5:
					var s := put(b.fx, "feather", p, Vector2.ONE * 0.17)
					var a := (i - 2) * 0.42 + (0.0 if d > 0 else PI)
					s.rotation = a
					var t := s.create_tween()
					t.tween_property(s, "position", p + Vector2(cos(a), sin(a)) * 170, 0.3).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
					leave(s, t, 0.25)
			"ikazu":
				var s := put(b.fx, "stick", p + Vector2(-230 * d, -210), Vector2(0.4 * d, 0.4))
				s.offset = Vector2(430, 0)
				s.rotation = -0.5 * d
				var t := s.create_tween()
				t.tween_property(s, "rotation", 0.72 * d, 0.07).set_ease(Tween.EASE_IN)
				t.tween_property(s, "rotation", 0.3 * d, 0.14)
				leave(s, t, 0.15)
				SpiritStrike.bolt(b, x.home, Color("ffe860"), 260, 0.28)
			"senrei":
				var s := put(b.fx, "hand", p + Vector2(-60 * d, 0), Vector2.ONE * 0.12)
				s.modulate = Color(1.2, 1.1, 1.0, 0.85)
				var t := s.create_tween()
				t.tween_property(s, "scale", Vector2.ONE * 0.34, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				t.parallel().tween_property(s, "position", p, 0.16)
				leave(s, t, 0.25)
				b.fx.burst("petal", p, Color(1, 0.7, 0.86), 8, 300, 1.0, 0.5, 90, false, 20, false)
			"hagane": # two of his swords join in
				for i in 2:
					var a := (0.7 if i else -0.7)
					var way := Vector2(cos(a) * d, sin(a))
					var s := Grand.put(b.fx, "blade", p - way * 260, Vector2(0.36, 0.3))
					s.rotation = way.angle()
					var t := s.create_tween()
					t.tween_property(s, "position", p + way * 30, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
					t.tween_property(s, "position", p + way * 260, 0.13)
					t.parallel().tween_property(s, "modulate:a", 0.0, 0.13)
					t.tween_callback(s.queue_free)
			"yumekaze":
				var s := put(b.fx, "tail", x.home + Vector2(-40 * d, 20), Vector2(0.18 * d, 0.0))
				s.offset = Vector2(0, -540)
				s.rotation = -0.6 * d
				var t := s.create_tween()
				t.tween_property(s, "scale:y", 0.34, 0.08).set_ease(Tween.EASE_OUT)
				t.parallel().tween_property(s, "rotation", 0.7 * d, 0.2)
				t.tween_property(s, "scale:y", 0.0, 0.14)
				t.tween_callback(s.queue_free)
			"shijima":
				var s := put(b.back, "dial", p, Vector2.ONE * 0.36)
				s.rotation = -0.5
				var t := s.create_tween()
				for i in 3: t.tween_property(s, "rotation", -0.5 + (i + 1) * 0.26, 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				leave(s, t, 0.25)
				Sound.sfx("tick", 0.0)
			"kanenari":
				for i in 2: b.fx.spr("ring", p, Color(1, 0.82, 0.4), b.fx.one(0.1), b.fx.one(1.6 + i), 0.5, 0, 0, i * 0.07)
				var s := put(b.fx, "slip", p + Vector2(0, -20), Vector2(0.0, 0.24))
				var t := s.create_tween()
				t.tween_property(s, "scale:x", 0.24, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				t.tween_interval(0.12)
				t.tween_property(s, "scale", Vector2(0.02, 0.7), 0.18)
				t.parallel().tween_property(s, "modulate", Color(3, 2.4, 1.2, 0), 0.18)
				t.tween_callback(s.queue_free)
				Sound.sfx("light", 0.08, -4.0)
