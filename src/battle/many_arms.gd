class_name ManyArms
## The Deep Lantern, What You Heard When You Died. All of its arms go out at once, one for each of them. It takes them by the body, lifts them to its face, and there it lets them
## hear it; and then it brings all of its arms down.

const SEA := Color("5cb8ff")

static func seizes(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("01060e"), 0.44, Color(0.5, 0.8, 1.0))
	var line := Bosses._lined(foes, d)
	var state := {"held": true}
	var arms: Array[Gatekeeper] = []
	_tidy(b, v, arms, line, state)
	b.cam(v.home + Vector2(60 * d, -one * 2.0), 1.12)
	Sound.sfx("water", 0.0, 0.0)
	Sound.sfx("dark", 0.0, 0.0)
	Blow.guard(b, line, "brace", 0.04)
	await Bodies._till(b, v, 0.80)
	if b.skipping: return
	# out
	var stand := Vector2(lerpf(v.home.x, Bodies._front(foes, d) - one * 2.0 * d, 0.75), lerpf(v.home.y, f.y, 0.5))
	Bodies._pass(v, stand, 0.30, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
	b.cam(f.lerp(stand, 0.42) + Vector2(0, -205), 1.02)
	Sound.sfx("swing", 0.0, 8.0)
	Sound.sfx("rip", 0.0, 0.0)
	for i in line.size():
		var who: UnitView = line[i]
		var o: int = [6, 10, 0][i % 3]
		var side := randf_range(-0.5, 0.5) * one
		var from := func() -> Vector2: return v.position + v.sprite.point(0) + Vector2(side - 0.2 * one * -d, one * 0.12 + 0.0 * o)
		var g := Gatekeeper.new(who, from, 1.0 if i % 2 else -1.0)
		g.grip = -60.0
		g.fat = 17.0
		g.lit = 0.8
		g.modulate = Color(0.55, 0.85, 1.55)
		(g.material as ShaderMaterial).set_shader_parameter("col", SEA)
		b.fx.add_child(g)
		b.fx.move_child(g, 0)
		g.wind(b)
		for q in g._wraps:
			q.modulate = Color(0.55, 0.85, 1.55)
			(q.material as ShaderMaterial).set_shader_parameter("col", SEA)
		arms.append(g)
		var late := 0.02 * i
		g.create_tween().tween_property(g, "head", 1.0, 0.26 - late).set_delay(late).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await Bodies._till(b, v, 1.07)
	if b.skipping: return
	Sound.sfx("block", 0.0, 6.0)
	Sound.sfx("water", 0.0, 6.0)
	b.shake(26)
	for g in arms:
		g.create_tween().tween_property(g, "coil", 1.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		b.fx.burst("spark", g.x.chest(), Color("bfe6ff"), 8, 520, 0.4, 0.45, 700, true, 20)
	Blow.land(b, line, 0, d, 0.5, "brace", 0.0, 20.0)
	await Bodies._till(b, v, 1.32)
	if b.skipping: return
	# up, all of them
	Sound.sfx("roar", 0.0, 0.0)
	b.cam(f.lerp(stand, 0.40) + Vector2(0, -330), 0.96)
	b.shut_in = true
	for i in arms.size():
		var g := arms[i]
		g.create_tween().tween_property(g, "taut", 0.7, 0.3)
		var who := g.x
		if who.dead: continue
		who.pulled = true
		_kicks(b, who, state)
		var high := 170.0 + 34.0 * (i % 3)
		who.create_tween().tween_method(func(u: float):
			if state.held and not b.skipping: who.sprite.position.y = who.base_y - high * u, 0.0, 1.0, 0.46).set_delay(0.02 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		b.fx.burst("smoke", who.position, Color(0.42, 0.50, 0.62, 0.55), 4, 180, 0.4, 0.6, -20, true, 20, false)
	await Bodies._till(b, v, 1.90)
	if b.skipping: return
	# and now they hear it
	Legends.veil(b, Color("000308"), 0.34, 0.12)
	Sound.sfx("roar", 0.0, 9.0)
	Sound.sfx("dark", 0.0, 8.0)
	b.tick(1)
	for x: UnitView in line: if not x.dead: x.flash()
	for i in 9: b._later(i * 0.068, func():
		if b.skipping: return
		b.shake(16)
		_cry(b, v.position + v.sprite.point(0) + Vector2(20.0 * d, 10), f + Vector2(w * 0.30 * d, -150), i)
		for g in arms: # it runs down the arms into them
			g.create_tween().tween_property(g, "lit", 0.8, 0.09).from(2.6)
			if randf() < 0.6: b.fx.spr("ring", g.x.chest() + Vector2(0, g.x.sprite.position.y - g.x.base_y), Color(SEA, 0.6), Vector2(0.10, 0.10), Vector2(0.7, 0.7), 0.3))
	await Bodies._till(b, v, 2.64)
	if b.skipping: return
	# down
	Sound.sfx("swing", 0.0, 12.0)
	b.cam(f + Vector2(-20 * d, -165), 1.12)
	for g in arms:
		var who := g.x
		if who.dead: continue
		var from: float = who.sprite.position.y
		who.create_tween().tween_method(func(u: float): if state.held and not b.skipping: who.sprite.position.y = lerpf(from, who.base_y, u), 0.0, 1.0, 0.145).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await Bodies._till(b, v, 2.80)
	if b.skipping: return
	state.held = false
	b.shut_in = false
	Legends.blink(b, Color("bfe4ff"), 0.22, 0.12)
	Blow.quake(b, f, w + 150.0, SEA, 1.2)
	Sound.sfx("crit", 0.0, 4.0)
	Sound.sfx("water", 0.0, 6.0)
	for g in arms:
		Grand.rocks(b, g.x.position, 70, 4, 260)
		g.create_tween().tween_property(g, "gone", 1.0, 0.30).set_delay(0.10)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.sprite.rotation = 0.0
		x.sprite.position.y = x.base_y
		x.pulled = false
		x.coming = "guard"
	_leaves(b, v)

## Held round the body with nothing under their feet.
static func _kicks(b: Control, who: UnitView, state: Dictionary) -> void:
	var t := randf() * TAU
	while state.held and not b.skipping and not who.dead and who.able():
		t += who.get_process_delta_time()
		who.sprite.hold(3 if fmod(t * 4.0, 2.0) < 1.0 else 4, "root")
		who.sprite.rotation = 0.16 * sin(t * 7.0)
		await b.get_tree().process_frame

## Whatever happens, no arm stays behind and nobody hangs in the air.
static func _tidy(b: Control, v: UnitView, arms: Array[Gatekeeper], line: Array, state: Dictionary) -> void:
	while not b.skipping and is_instance_valid(v) and v.sprite.anim == "big": await b.get_tree().process_frame
	state.held = false
	b.shut_in = false
	for g in arms: if is_instance_valid(g): g.let_go()
	if b.skipping: for x: UnitView in line: if is_instance_valid(x):
		x.sprite.position.y = x.base_y
		x.sprite.rotation = 0.0
		x.pulled = false
		if not x.dead: x.lower()

static func _leaves(b: Control, v: UnitView) -> void:
	await Bodies._till(b, v, 3.40)
	if not b.skipping and not v.dead: Bodies._pass(v, v.home, 0.80, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	await Blow.close(b, v, 4.96)

## One breath of the scream, as one sees it in water: a hoop that shivers, out of the mouth, over all of them, wider the further it comes.
static func _cry(b: Control, m: Vector2, to: Vector2, n: int) -> void:
	var go := (to - m).normalized()
	var side := go.orthogonal()
	var far := m.distance_to(to)
	for k in 2:
		var l := Line2D.new()
		l.closed = true
		l.default_color = Color(SEA.lightened(0.45), 0.55) if k == 0 else Color(1, 1, 1, 0.85)
		l.material = b.fx._add
		b.fx.add_child(l)
		var t := l.create_tween()
		t.tween_method(func(u: float):
			var r := lerpf(14.0, 270.0, pow(u, 0.8))
			var pts := PackedVector2Array()
			for i in 64:
				var a := TAU * i / 64.0
				var q := r + sin(a * 14.0 + n * 1.7) * 11.0 * sin(u * 46.0) * u
				pts.append(go * cos(a) * q * 0.30 + side * sin(a) * q)
			l.points = pts
			l.position = m + go * far * u
			l.width = (15.0 if k == 0 else 3.4) * (1.15 - u)
			l.modulate.a = smoothstep(0.0, 0.08, u) * (1.0 - smoothstep(0.60, 1.0, u)), 0.0, 1.0, 0.42)
		t.tween_callback(l.queue_free)
