class_name WholeAgain
extends Node2D
## Azrael, The Kindest End. His sword was broken, and he fights with the break: he throws the end of it at them, and it goes through them as splinters.
## He tears it home, and it goes through them again. Then, for one cut, the sword is whole, and he does not need another.

const EMBER := Color("ff5a34")
const N := 15

var bits: Array = [] # each: p, v (last p), a, s, off (its place past the tip, in shares along and across)
var way := 0 ## 0 at the blade, 1 flying out, 2 coming home, 3 locked in
var boss: UnitView
var battle: Control
var goal := Vector2.ZERO ## the middle of where they go
var d := 1.0
var one := 200.0
var span := 300.0
var since := 0.0
var dim := 1.0

static func ends(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var dir: float = b._dir
	var m := Blow.open(b, v, Color("0a0306"), 0.46, Color(1.0, 0.45, 0.35))
	var line := Bosses._lined(foes, dir)
	var s := WholeAgain.new()
	s.boss = v
	s.battle = b
	s.d = dir
	s.one = m
	s.span = w
	s.goal = f + Vector2((w * 0.5 + 210.0) * dir, -110)
	s.process_priority = 60
	s._make()
	b.fx.add_child(s)
	b.cam(v.home + Vector2(60 * dir, -m * 1.0), 1.36)
	Sound.sfx("dark", 0.0, -2.0)
	for i in 3: b._later(0.10 + i * 0.16, func(): if not b.skipping: Sound.sfx("tick", 0.2, -2.0 + 2.0 * i))
	Blow.guard(b, line, "brace", 0.03)
	await Bodies._till(b, v, 0.66)
	if b.skipping: return s.queue_free()
	var stand := Vector2(Bodies._front(foes, dir) - m * 2.9 * dir, f.y + 8.0)
	stand.x = maxf(stand.x * dir, v.home.x * dir) * dir
	b.cam(f.lerp(stand, 0.42) + Vector2(0, -165), 1.10)
	Bodies._pass(v, stand, 0.22, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
	v.sprite.trailing = true
	await Bodies._till(b, v, 0.86)
	if b.skipping: return s.queue_free()
	# out
	Sound.sfx("swing", 0.0, 8.0)
	Sound.sfx("blades", 0.0, 3.0)
	b._scrape(v.position + Vector2(40 * dir, 4), dir, 0.8)
	s.go(1)
	await Bodies._till(b, v, 1.05)
	if b.skipping: return s.queue_free()
	v.sprite.trailing = false
	Sound.sfx("hit", 0.0, 4.0)
	Sound.sfx("block", 0.1, 2.0)
	b.shake(17)
	Blow.land(b, line, 0, dir, 0.55, "brace", 0.14, 58.0)
	_sparks(b, line, 0.14, dir)
	await Bodies._till(b, v, 1.50)
	if b.skipping: return s.queue_free()
	b.cam(f.lerp(stand, 0.34) + Vector2(0, -160), 1.06)
	# and home, through their backs
	await Bodies._till(b, v, 1.80)
	if b.skipping: return s.queue_free()
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 6.0)
	Sound.sfx("blades", 0.0, 5.0)
	s.go(2)
	await Bodies._till(b, v, 1.95)
	if b.skipping: return s.queue_free()
	Sound.sfx("hit", 0.0, 5.0)
	Sound.sfx("block", 0.1, 3.0)
	b.shake(20)
	var back := line.duplicate()
	back.reverse()
	Blow.land(b, back, 1, -dir, 0.5, "brace", 0.12, 74.0)
	_sparks(b, back, 0.12, -dir)
	await Bodies._till(b, v, 2.13)
	if b.skipping: return s.queue_free()
	v.sprite.trailing = false
	s.go(3) # every splinter in its place
	Sound.sfx("break", 0.0, -3.0)
	Sound.sfx("fire", 0.0, 2.0)
	b.fx.spr("spark", Blow.at(v, 2), Color(1.0, 0.75, 0.6), Vector2(0.14, 0.14), Vector2(0.9, 0.9), 0.30)
	b.shake(10)
	# he walks up to them with it
	var close := Vector2(Bodies._front(foes, dir) - m * 1.75 * dir, f.y + 8.0)
	Bodies._pass(v, close, 0.58, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	b.cam(f.lerp(close, 0.5) + Vector2(0, -m * 1.10), 1.14)
	for i in 2: b._later(0.22 + 0.26 * i, func():
		if b.skipping: return
		Sound.sfx("heavy", 0.0, -5.0)
		b.fx.burst("smoke", v.position, Color(0.40, 0.30, 0.34, 0.5), 3, 110, 0.4, 0.6, -10, true, 14, false))
	for x: UnitView in line: if not x.dead: x.guard("guard")
	Legends.veil(b, Color("060104"), 0.30, 0.5)
	await Bodies._till(b, v, 2.84)
	if b.skipping: return s.queue_free()
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 11.0)
	Bodies._pass(v, close + Vector2(50 * dir, 0), 0.14, Tween.TRANS_EXPO, Tween.EASE_IN)
	await Bodies._till(b, v, 2.93)
	if b.skipping: return s.queue_free()
	var from := f + Vector2(-(w * 0.42 + 70.0) * dir, -430)
	var to := f + Vector2((w * 0.5 + 120.0) * dir, 14)
	Blow.claws(b, from, to, 1, 0.0, Color(EMBER, 1.0), 120.0, -0.16 * dir, 0.44)
	Blow.claws(b, from, to, 1, 0.0, Color(1.0, 0.92, 0.88, 1.0), 44.0, -0.16 * dir, 0.50)
	b.cam(f.lerp(close, 0.25) + Vector2(0, -160), 1.12)
	await Bodies._till(b, v, 3.0)
	if b.skipping: return s.queue_free()
	Legends.blink(b, Color("ffd8cc"), 0.22, 0.10)
	Blow.quake(b, f + Vector2(30 * dir, 4), w + 120.0, EMBER, 1.15)
	Sound.sfx("crit", 0.0, 5.0)
	Sound.sfx("land_cut", 0.0, 7.0)
	s._crack(f + Vector2(-(w * 0.4) * dir, 14), f + Vector2((w * 0.5 + 330.0) * dir, 30))
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "guard"
		b.fx.burst("spark", x.chest(), Color("ffb8a0"), 10, 800, 0.45, 0.5, 800, true, 24)
	s._leaves()

static func _sparks(b: Control, line: Array, late: float, dir: float) -> void:
	for i in line.size(): b._later(0.001 + late * i / maxf(1.0, line.size() - 1.0), func():
		var x: UnitView = line[i]
		if b.skipping or x.dead: return
		b.fx.burst("spark", x.shield(), Color("ffc0a4"), 8, 620, 0.35, 0.4, 700, true, 16)
		var c: Vector2 = x.chest()
		for k in 2: Blow.claws(b, c + Vector2(-90 * dir, randf_range(-50, 30)), c + Vector2(110 * dir, randf_range(-40, 40)), 1, 0.0, Color(EMBER, 0.95), 13.0, 0.0, 0.18))

## The splinters: a row that narrows to the point the sword once had.
func _make() -> void:
	for i in N:
		var u := (i + 0.5) / N
		var side := (1.0 if i % 2 else -1.0) * (1.0 - u) * 0.050
		var size := lerpf(0.105, 0.045, u)
		var pts := PackedVector2Array()
		for q: Array in [[-0.9, 0.0], [-0.25, -0.52], [0.55, -0.34], [1.15, 0.05], [0.35, 0.50], [-0.5, 0.36]]:
			pts.append(Vector2(q[0], q[1]) * size * randf_range(0.82, 1.18))
		bits.append({"along": u * 0.50, "side": side, "pts": pts, "p": Vector2.ZERO, "a": 0.0, "from": Vector2.ZERO, "spin": randf_range(-9, 9), "dy": randf_range(-1.0, 1.0), "late": randf() * 0.07, "seed": randf() * TAU})

func go(n: int) -> void:
	way = n
	since = 0.0
	for q: Dictionary in bits:
		q.from = q.p
		q.fa = q.a

func _process(dt: float) -> void:
	if battle.skipping or boss.dead: return Blow.over(self)
	since += dt
	var tip: Vector2 = Blow.at(boss, 2)
	var ax: Vector2 = (tip - Blow.at(boss, 0)).normalized()
	for q: Dictionary in bits:
		var ease_in := 1.0 if way == 3 else 0.0
		var loose := (1.0 - ease_in * minf(1.0, since / 0.10))
		var wob := Vector2(sin(since * 3.0 + q.seed), cos(since * 2.3 + q.seed)) * one * 0.018 * loose
		var place: Vector2 = tip + ax * one * (q.along * (1.0 + 0.30 * loose) - 0.07) + ax.orthogonal() * one * q.side * (1.0 + 0.7 * loose) + wob
		match way:
			0, 3:
				q.p = place
				q.a = ax.angle()
			1: # past them, spreading, and it hangs in the air behind them
				var u := clampf((since - q.late) / 0.34, 0.0, 1.0)
				var out: Vector2 = goal + Vector2((q.along - 0.25) * 230.0 * d, q.dy * 135.0)
				var was: Vector2 = q.p
				q.p = (q.from as Vector2).lerp(out, 1.0 - pow(1.0 - u, 1.7)) + Vector2(0, -60.0 * sin(u * PI) * q.dy)
				q.a = (q.p - was).angle() if u < 0.93 and was != q.p else q.a + q.spin * dt * maxf(0.12, 1.0 - since)
			2:
				var u := clampf((since - q.late * 0.6) / 0.28, 0.0, 1.0)
				var was: Vector2 = q.p
				q.p = (q.from as Vector2).lerp(place, u * u * (1.6 - 0.6 * u)) + Vector2(0, 44.0 * sin(u * PI) * q.dy)
				if was != q.p: q.a = (q.p - was).angle()
		q.was = q.get("now", q.p)
		q.now = q.p
	queue_redraw()

func _draw() -> void:
	if bits.is_empty() or not bits[0].has("now"): return
	for q: Dictionary in bits:
		var tr := Transform2D(q.a, q.p)
		var pts := PackedVector2Array()
		for c: Vector2 in q.pts: pts.append(tr * (c * one))
		var step: Vector2 = q.now - q.was
		if step.length() > 9.0: # what it leaves in the air
			var side := step.normalized().orthogonal() * one * 0.03
			var end: Vector2 = q.p - step.limit_length(75.0) * 2.4
			draw_primitive([q.p + side, q.p - side, end], [Color(EMBER, 0.75 * dim), Color(EMBER, 0.75 * dim), Color(EMBER, 0.0)], [])
		draw_colored_polygon(pts, Color(0.075, 0.07, 0.11, dim))
		draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.70, 0.70, 0.80, 0.9 * dim), maxf(1.2, one * 0.008), true)
	if way == 3: # the glowing crack runs on through them to the point
		var h := minf(1.0, since / 0.12) * dim
		var ax := Vector2.from_angle(bits[0].a)
		var a := Blow.at(boss, 2) - ax * one * 0.12
		var pts := PackedVector2Array()
		for i in 9: pts.append(a + ax * one * (0.64 * i / 8.0) + ax.orthogonal() * one * 0.022 * (1.0 if i % 2 else -1.0) * (1.0 - i / 8.0))
		draw_polyline(pts, Color(EMBER, h), one * 0.030, true)
		draw_polyline(pts, Color(1.0, 0.90, 0.82, h), one * 0.012, true)

## The cut goes on through the floor, thin and red, and closes.
func _crack(a: Vector2, z: Vector2) -> void:
	for k in 2:
		var l := Line2D.new()
		var pts := PackedVector2Array()
		for i in 19: pts.append(a.lerp(z, i / 18.0) + Vector2(0, (0.0 if i in [0, 18] else randf_range(-7, 7))))
		l.points = pts
		l.width = [15.0, 5.0][k]
		l.default_color = [EMBER, Color(1.0, 0.9, 0.82)][k]
		l.material = battle.fx._add
		var thin := Curve.new()
		for q in [[0.0, 0.2], [0.4, 1.0], [1.0, 0.0]]: thin.add_point(Vector2(q[0], q[1]))
		l.width_curve = thin
		battle.back.add_child(l)
		var t := l.create_tween()
		t.tween_property(l, "width", 0.0, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(l.queue_free)

func _leaves() -> void:
	await battle.wait(0.12)
	boss.sprite.trailing = false
	await Bodies._till(battle, boss, 3.72)
	if not battle.skipping and not boss.dead:
		if is_inside_tree(): go(0)
		Bodies._pass(boss, boss.home, 0.78, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	var b := battle
	var v := boss
	b._later(0.45, func(): if is_instance_valid(self): create_tween().tween_property(self, "dim", 0.0, 0.3))
	await Blow.close(b, v, 4.62)
	if is_instance_valid(self): queue_free()
