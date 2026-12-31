class_name FallingWall
## The Last Wall, Closed Since Before. It beats on the floor with one fist and with the other, and the floor runs at them. Then it draws itself up, course by course,
## and does the only thing that a wall can do. It falls on them.

static func falls(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var pale := Color("cfd6e4")
	var grit := Color(0.52, 0.50, 0.50)
	var one := Blow.open(b, v, Color("07070a"), 0.34, Color(0.8, 0.8, 0.9))
	var line := Bosses._lined(foes, d)
	# where it has to stand so that they are under the middle of it when it is down
	var lies := (v.sprite.point(8, 3.24 * 24.0).x + v.sprite.point(10, 3.24 * 24.0).x) / 2.0
	var goal := Vector2(f.x - absf(lies) * d, f.y - 6.0)
	if (goal.x - v.home.x) * d < 0.0: goal.x = v.home.x
	var stands := [v.home.lerp(goal, 0.55), goal]
	b.cam(v.home.lerp(f, 0.45) + Vector2(0, -200), 1.0)
	Sound.sfx("rock", 0.0, 2.0)
	Sound.sfx("roar", 0.0, -4.0)
	Blow.guard(b, line, "root", 0.05)
	for n in 2:
		var hit: float = [0.815, 1.615][n]
		_grinds(b, v, stands[n], [0.62, 0.50][n], one, d)
		await Bodies._till(b, v, hit - 0.12)
		if b.skipping: return
		v.sprite.trailing = true
		Sound.sfx("swing", 0.0, 9.0)
		await Bodies._till(b, v, hit)
		if b.skipping: return
		v.sprite.trailing = false
		var p := Blow.at(v, [2, 6][n])
		p.y = f.y + [-14.0, 18.0][n]
		Blow.quake(b, p, 280.0 + 60.0 * n, pale, 0.75 + 0.2 * n)
		_runs(b, p, f, w, d, 0.8 + 0.3 * n, line, n)
		await Bodies._till(b, v, hit + 0.22)
		if b.skipping: return
	# course by course
	await Bodies._till(b, v, 1.96)
	if b.skipping: return
	v.z_index = 1
	b.cam(f.lerp(v.position, 0.5) + Vector2(0, -one * 2.0), 0.94)
	Sound.sfx("rock", 0.0, 8.0)
	for i in 9: b._later(i * 0.075, func():
		if b.skipping: return
		b.shake(6 + i)
		if i % 2 == 0: Sound.sfx("rock", 0.1, -6.0 + i)
		var p := v.position + Vector2(randf_range(-1.6, 1.6) * one, -randf_range(0.5, 4.4) * one)
		b.fx.burst("smoke", p, Color(grit, 0.5), 3, 90, 0.6, 0.5, 260, true, 24, false)
		b.fx.burst("rock", p, grit, 2, 120, 0.9, 0.35, 1200, true, 20, false))
	var under := _shadow(b, f, w)
	for x: UnitView in line: b._later(0.28 + randf() * 0.14, func(): if not b.skipping and not x.dead: x.guard("guard"))
	await Bodies._till(b, v, 2.70)
	if b.skipping: return
	Sound.sfx("rock", 0.0, 5.0)
	Sound.sfx("wind", 0.0, 6.0)
	b.cam(f + Vector2(-30 * d, -175), 1.10)
	await Bodies._till(b, v, 3.02)
	if b.skipping: return
	Sound.sfx("swing", 0.0, 12.0)
	v.sprite.trailing = true
	await Bodies._till(b, v, 3.215)
	if b.skipping: return
	v.sprite.trailing = false
	under.queue_free()
	Sound.sfx("land_rock", 0.0, 10.0)
	Sound.sfx("crit", 0.0, 2.0)
	Legends.blink(b, Color("e8ecf4"), 0.20, 0.12)
	Blow.quake(b, f + Vector2(0, 6), w + 240.0, pale, 1.45)
	Grand.rocks(b, f, w * 0.7, 10, 360.0)
	for e in [-1.0, 1.0]: # the air under it has to go somewhere
		for i in 5: b._later(i * 0.02, func():
			if b.skipping: return
			var s: Sprite2D = b.fx.spr("smoke", f + Vector2(e * (w * 0.4 + 60.0), -10.0 - i * 9.0), Color(grit, 0.62), Vector2(0.7, 0.4), Vector2(2.1, 1.0), 0.85, 0.0, e * 0.4, 0.0, false)
			s.create_tween().tween_property(s, "position:x", s.position.x + e * (240.0 + i * 46.0), 0.85).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT))
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "guard"
	_leaves(b, v, one, d)

## It does not walk. The floor makes way.
static func _grinds(b: Control, v: UnitView, to: Vector2, dur: float, one: float, d: float) -> void:
	Bodies._pass(v, to, dur, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	Sound.sfx("rock", 0.0, 5.0)
	for i in int(dur / 0.06): b._later(i * 0.06, func():
		if b.skipping: return
		b.shake(5)
		var p := v.position + Vector2(randf_range(-0.9, 0.9) * one, 6)
		b._scrape(p, d, 0.8)
		b.fx.burst("smoke", p, Color(0.50, 0.48, 0.48, 0.5), 2, 160, 0.4, 0.6, -16, true, 26, false))

## The floor breaks in a line from the fist to them, and throws up whoever it gets to.
static func _runs(b: Control, p: Vector2, f: Vector2, w: float, d: float, k: float, line: Array, n: int) -> void:
	var far := (f.x - p.x) * d + w * 0.5 + 50.0
	for i in 7: b._later(0.022 * i, func():
		if b.skipping: return
		var at := Vector2(p.x + far * (i + 0.6) / 7.0 * d, f.y + randf_range(-22, 26))
		Grand.crater(b, at, 130.0 + 60.0 * k, Color(0.8, 0.85, 1.0, 0.12), 0.7, Color(0.62, 0.60, 0.60))
		Grand.rocks(b, at, 44, 3, 170.0 * k)
		b.fx.burst("smoke", at, Color(0.50, 0.48, 0.48, 0.55), 3, 200, 0.45, 0.7, -40, true, 26, false))
	b._later(0.05, func(): if not b.skipping: Blow.land(b, line, n, d, 0.7 * k, "root", 0.10, 26.0))

## It gets dark where they stand.
static func _shadow(b: Control, f: Vector2, w: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Db.tex("fx/glow")
	s.modulate = Color(0, 0, 0, 0)
	s.position = f + Vector2(0, 8)
	var tw := float(s.texture.get_width())
	s.scale = Vector2(w + 120.0, 130.0) / tw
	b.back.add_child(s)
	s.create_tween().tween_property(s, "modulate:a", 0.85, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	s.create_tween().tween_property(s, "scale", Vector2(w + 420.0, 300.0) / tw, 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	return s

static func _leaves(b: Control, v: UnitView, one: float, d: float) -> void:
	await Bodies._till(b, v, 3.62)
	if not b.skipping:
		Sound.sfx("rock", 0.0, 4.0)
		b.fx.burst("rock", v.position + Vector2(absf(v.sprite.point(8).x) * d, -one * 0.8), Color(0.52, 0.50, 0.50), 10, 160, 0.9, 0.4, 1200, true, 120, false)
	await Bodies._till(b, v, 4.0)
	v.z_index = 0
	if not b.skipping and not v.dead: _grinds(b, v, v.home, 0.95, one, -d)
	await Blow.close(b, v, 5.16)
