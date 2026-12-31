class_name BurningQuestion
extends Node2D
## The Inquisitor, Burn the Question. He does not chase them: he draws a line round them. The bell at the end of his staff goes along the floor, out on this side of them and
## back on the other, and where it has been it burns. When there is no way out of it he lifts the bell, lets it swing once, and asks with all his weight.

const FIRE := Color("ff4420")

var battle: Control
var c := Vector2.ZERO
var r := 400.0
var d := 1.0
var done := 0.0 ## how much of the ring is drawn 0..1
var high := 1.0
var on := 1.0
var front := false
var twin: BurningQuestion
var clock := 0.0

static func asks(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var dir: float = b._dir
	var one := Blow.open(b, v, Color("0c0302"), 0.46, Color(1.0, 0.62, 0.35))
	var line := Bosses._lined(foes, dir)
	var ring := BurningQuestion.new()
	ring.twin = BurningQuestion.new()
	for q: BurningQuestion in [ring, ring.twin]:
		q.battle = b
		q.d = dir
		q.r = w * 0.5 + 175.0
		q.c = f + Vector2(0, 6)
		q.material = Vfx.shade("ringfire", {"col": FIRE})
		q.front = q == ring
		(b.fx if q.front else b.back).add_child(q)
	var stand := Vector2(Bodies._front(foes, dir) - one * 1.85 * dir, f.y + 10.0)
	stand.x = maxf(stand.x * dir, v.home.x * dir) * dir
	b.cam(v.home + Vector2(50 * dir, -one * 1.05), 1.30)
	Sound.sfx("bell", 0.0, -5.0)
	await Bodies._till(b, v, 0.20)
	if b.skipping: return ring.stop()
	Bodies._pass(v, stand, 0.55, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	Blow.guard(b, line, "brace", 0.04)
	await Bodies._till(b, v, 0.62)
	if b.skipping: return ring.stop()
	b.cam(f.lerp(stand, 0.32) + Vector2(0, -160), 1.02)
	for n in 2:
		await Bodies._till(b, v, [0.72, 1.44][n])
		if b.skipping: return ring.stop()
		v.sprite.trailing = true
		Sound.sfx("swing", 0.05, 6.0)
		Sound.sfx("fire", 0.0, 4.0 + 2.0 * n)
		Sound.sfx("rock", 0.0, 0.0)
		ring._goes(n, 0.40)
		await Bodies._till(b, v, [0.92, 1.63][n])
		if b.skipping: return ring.stop()
		Sound.sfx("bell", 0.0, 1.0 + 3.0 * n)
		Sound.sfx("hit", 0.0, 3.0)
		b.shake(16 + 6 * n)
		var row := line.duplicate()
		if n: row.reverse()
		Blow.land(b, row, n, dir if n == 0 else -dir, 0.5 + 0.15 * n, "brace", 0.14, 30.0 + 12.0 * n)
		for i in row.size(): b._later(0.14 * i / maxf(1.0, row.size() - 1.0), func():
			var x: UnitView = row[i]
			if b.skipping or x.dead: return
			b.fx.burst("spark", x.position + Vector2(0, -40), Color(1.0, 0.62, 0.30), 9, 330, 0.5, 0.7, -120, true, 30)
			b.fx.spr("glow", x.chest(), Color(1.0, 0.45, 0.2, 0.7), Vector2(1.4, 1.8), Vector2(2.4, 2.8), 0.22))
		b._later(0.20, func(): v.sprite.trailing = false)
	# there is no way out of it. Up, and it swings
	await Bodies._till(b, v, 1.98)
	if b.skipping: return ring.stop()
	b.cam(stand.lerp(f, 0.36) + Vector2(0, -one * 1.25), 1.16)
	Legends.veil(b, Color("080100"), 0.28, 0.35)
	ring._tall(1.45, 0.6)
	Sound.sfx("bell", 0.0, 2.0)
	for x: UnitView in line: if not x.dead: x.guard("guard")
	for i in 16: b._later(i * 0.038, func(): # what burns leans in towards the bell
		if b.skipping: return
		var to := Blow.at(v, 2)
		var from := ring._at(randf())
		var s: Sprite2D = b.fx.spr("glow", from, Color(1.0, 0.55, 0.22, 0.9), Vector2(0.16, 0.16), Vector2(0.05, 0.05), 0.34)
		s.create_tween().tween_property(s, "position", to, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))
	await Bodies._till(b, v, 2.70)
	if b.skipping: return ring.stop()
	Bodies._pass(v, stand + Vector2(one * 0.55 * dir, 0), 0.22, Tween.TRANS_QUAD, Tween.EASE_IN)
	b.cam(f + Vector2(-50 * dir, -180), 1.0)
	await Bodies._till(b, v, 2.80)
	if b.skipping: return ring.stop()
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 10.0)
	await Bodies._till(b, v, 2.95)
	if b.skipping: return ring.stop()
	var p := Blow.at(v, 2, 2.96, stand + Vector2(one * 0.55 * dir, 0))
	p.y = f.y + 14.0
	Legends.blink(b, Color("ffe0b8"), 0.28, 0.14)
	for i in 3: b._later(i * 0.13, func(): if not b.skipping: Sound.sfx("bell", 0.0, 10.0 - 4.0 * i))
	Sound.sfx("land_fire", 0.0, 8.0)
	Blow.quake(b, p.lerp(f, 0.5), w + 150.0, FIRE, 1.2)
	_rings(b, p)
	ring._closes()
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "guard"
		b.fx.burst("spark", x.position, Color(1.0, 0.6, 0.28), 16, 460, 0.6, 1.0, -160, true, 46)
	ring._ends(v)

## The sound of it, as one sees it in the dust: hoops that shiver, going out along the floor and up.
static func _rings(b: Control, p: Vector2) -> void:
	for n in 4: b._later(n * 0.07, func():
		if b.skipping: return
		var l := Line2D.new()
		l.closed = true
		l.default_color = Color(1.0, 0.80, 0.48, 0.95 - 0.16 * n)
		l.material = b.fx._add
		l.position = p
		b.back.add_child(l)
		var t := l.create_tween()
		t.tween_method(func(u: float):
			var rr := lerpf(40.0, 660.0 - 70.0 * n, 1.0 - pow(1.0 - u, 3.0))
			var pts := PackedVector2Array()
			for i in 90:
				var a := TAU * i / 90.0
				pts.append(Vector2.from_angle(a) * Vector2(1.0, 0.30) * (rr + sin(a * 22.0 + n) * 12.0 * sin(u * 40.0) * (1.0 - u)))
			l.points = pts
			l.width = 13.0 * (1.0 - u) + 0.5
			l.modulate.a = 1.0 - u, 0.0, 1.0, 0.62)
		t.tween_callback(l.queue_free))

func _both(what: String, to: float, dur: float, trans := Tween.TRANS_SINE, ease := Tween.EASE_IN_OUT) -> void:
	for q: BurningQuestion in [self, twin]: if is_instance_valid(q): q.create_tween().tween_property(q, what, to, dur).set_trans(trans).set_ease(ease)

func _goes(n: int, dur: float) -> void:
	_both("done", 0.5 * (n + 1), dur, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
	for i in 9: battle._later(dur * i / 9.0, func():
		if battle.skipping or not is_inside_tree(): return
		var p := _at(done)
		battle.fx.burst("spark", p, Color("ffd090"), 5, 460, 0.36, 0.45, 900, true, 14)
		battle.fx.burst("rock", p, Color(0.30, 0.24, 0.22), 2, 220, 0.4, 0.4, 1100, true, 12, false)
		battle.shake(5))

func _tall(k: float, dur: float) -> void: _both("high", k, dur)

func _closes() -> void:
	_both("high", 3.0, 0.10, Tween.TRANS_EXPO, Tween.EASE_OUT)
	_both("r", r * 0.72, 0.10, Tween.TRANS_EXPO, Tween.EASE_OUT)
	await battle.wait(0.20)
	if not is_inside_tree(): return
	_both("r", r * 1.7, 0.75, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	_both("high", 0.3, 0.75)
	_both("on", 0.0, 0.75)

func _ends(v: UnitView) -> void:
	var b := battle
	await b.wait(0.18)
	v.sprite.trailing = false
	await Bodies._till(b, v, 3.78)
	stop()
	if not b.skipping and not v.dead: Bodies._pass(v, v.home, 0.8, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	await Blow.close(b, v, 4.95)

func stop() -> void:
	if is_instance_valid(twin): twin.queue_free()
	if is_inside_tree(): queue_free()

func _at(u: float) -> Vector2: return c + Vector2(-d * cos(TAU * u) * r, sin(TAU * u) * r * 0.30)

func _process(dt: float) -> void:
	if battle.skipping: return Blow.over(self)
	clock += dt
	(material as ShaderMaterial).set_shader_parameter("t", clock)
	queue_redraw()

func _draw() -> void:
	if done <= 0.005 or on <= 0.01: return
	var a := 0.0 if front else 0.5
	var z := minf(done, a + 0.5)
	if z <= a: return
	var n := 40
	var tall := (105.0 if front else 175.0) * high
	for i in n:
		var u0 := lerpf(a, z, float(i) / n)
		var u1 := lerpf(a, z, float(i + 1) / n)
		var p0 := _at(u0)
		var p1 := _at(u1)
		var k0 := on * smoothstep(0.0, 0.03, done - u0 + 0.004)
		var k1 := on * smoothstep(0.0, 0.03, done - u1 + 0.004)
		var h0 := Vector2(0, -tall * clampf((done - u0) * 7.0, 0.12, 1.0))
		var h1 := Vector2(0, -tall * clampf((done - u1) * 7.0, 0.12, 1.0))
		draw_primitive([p0, p0 + h0, p1 + h1], [Color(1, 1, 1, k0), Color(1, 1, 1, k0), Color(1, 1, 1, k1)], [Vector2(u0 * 2.0, 0), Vector2(u0 * 2.0, 1), Vector2(u1 * 2.0, 1)])
		draw_primitive([p0, p1 + h1, p1], [Color(1, 1, 1, k0), Color(1, 1, 1, k1), Color(1, 1, 1, k1)], [Vector2(u0 * 2.0, 0), Vector2(u1 * 2.0, 1), Vector2(u1 * 2.0, 0)])
