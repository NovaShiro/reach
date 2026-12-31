class_name Gatekeeper
extends Node2D
## The Gatekeeper of Roots, The Forest Shuts. It cannot go to them, so it makes them come. Its hands go into the ground, its roots come out of it under their feet,
## and it hauls them in, heels and all, to where its two arms stand open like a gate. Then the gate shuts on them; and when it has done with them it throws them out.
## (This node is one root: under the floor from its hand to somebody's feet, round their legs, and then taut.)

var x: UnitView
var hand := Callable() # where it starts
var bend: Array[Vector2] = [] # its way under the floor, before it is pulled tight
var head := 0.0 # how far it has come, 0..1
var coil := 0.0 # how much of it is round them
var taut := 0.0
var fat := 15.0
var lit := 0.35
var grip := 0.0 # where on them it holds: px above or below their feet
var gone := 0.0 # 0..1: it lets go, and sinks back
var _side := 1.0
var _wraps: Array[Wrap] = []

func _init(who: UnitView, from: Callable, side: float) -> void:
	x = who
	hand = from
	_side = side
	material = Vfx.shade("bark", {"seed": randf()})
	var a: Vector2 = from.call()
	var z := who.position
	var n := (z - a).orthogonal().normalized()
	for i in 9: bend.append(n * sin(i / 8.0 * PI) * randf_range(-34.0, 34.0))
	process_priority = 52

func wind(b: Control) -> void:
	for i in 2:
		var w := Wrap.new()
		w.of = self
		w.front = i == 1
		w.material = Vfx.shade("bark", {"seed": randf()})
		b.ground.add_child(w)
		_wraps.append(w)

func let_go() -> void:
	for w in _wraps: if is_instance_valid(w): w.queue_free()
	queue_free()

func _process(_dt: float) -> void:
	(material as ShaderMaterial).set_shader_parameter("lit", lit)
	queue_redraw()

func _draw() -> void:
	if not is_instance_valid(x) or head <= 0.01 or gone >= 1.0: return
	var a: Vector2 = hand.call()
	var z := x.position + Vector2(0, 2.0 + x.sprite.position.y - x.base_y + grip)
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	for i in 41:
		var u := i / 40.0 * head
		var k := u * 8.0
		var j := mini(int(k), 7)
		var off := bend[j].cubic_interpolate(bend[j + 1], bend[maxi(j - 1, 0)], bend[mini(j + 2, 8)], k - j)
		var sag := Vector2(0, sin(u * PI) * lerpf(10.0, 26.0, taut) * (1.0 - 0.8 * taut)) + Vector2(0, gone * 26.0)
		pts.append(a.lerp(z, u) + off * (1.0 - taut) + sag)
		ws.append(fat * (1.0 - 0.45 * u) * (1.0 - gone) * (smoothstep(1.0, 0.86, i / 40.0) if head < 1.0 else 1.0) * (0.92 + 0.16 * sin(u * 23.0 + bend[1].x)))
	strip(self, pts, ws)

## A ribbon of quads with bark on it.
static func strip(n: CanvasItem, p: PackedVector2Array, w: PackedFloat32Array) -> void:
	var far := 0.0
	var last: Array = []
	for i in p.size():
		var t := (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized().orthogonal()
		if i > 0: far += p[i].distance_to(p[i - 1]) / 9.0
		var now := [p[i] + t * w[i], p[i] - t * w[i], far]
		if i > 0 and (w[i] > 0.05 or w[i - 1] > 0.05):
			var o := [Vector2(last[2], 0), Vector2(far, 0), Vector2(far, 1), Vector2(last[2], 1)]
			var c := [Color.WHITE, Color.WHITE, Color.WHITE]
			n.draw_primitive([last[0], now[0], now[1]], c, [o[0], o[1], o[2]])
			n.draw_primitive([last[0], now[1], last[1]], c, [o[0], o[2], o[3]])
		last = now

## Round and round their legs: one of these is behind them and one in front.
class Wrap extends Node2D:
	var of: Gatekeeper
	var front := false
	func _init() -> void: process_priority = 53
	func _process(_dt: float) -> void:
		if not is_instance_valid(of) or not is_instance_valid(of.x): return
		position = of.x.position + Vector2(0, (1.0 if front else -1.0) + of.x.sprite.position.y - of.x.base_y + minf(of.grip + 30.0, 0.0))
		modulate.a = of.x.modulate.a
		(material as ShaderMaterial).set_shader_parameter("lit", of.lit)
		queue_redraw()
	func _draw() -> void:
		if not is_instance_valid(of) or of.coil <= 0.0 or of.gone >= 1.0: return
		var k := clampf(of.x.tall, 120.0, 260.0) / 190.0
		for s in 2: # two of them, against each other
			var pts := PackedVector2Array()
			var ws := PackedFloat32Array()
			var n := 46
			for i in n + 1:
				var u := i / float(n)
				var on := u <= of.coil
				var a := (u * TAU * (2.3 if s == 0 else 1.7) + 0.6 + s * 2.4) * (1.0 if s == 0 else -1.0)
				var r := (31.0 - 9.0 * u + s * 3.0) * k * (1.0 + 0.5 * of.gone)
				var y := -(4.0 + u * (92.0 - 26.0 * s)) * k + of.gone * 70.0 * k * u
				var inside := (sin(a) >= -0.05) == front and on
				if not inside:
					if pts.size() > 1: Gatekeeper.strip(self, pts, ws)
					pts.clear()
					ws.clear()
					continue
				pts.append(Vector2(cos(a) * r * of._side, y + sin(a) * 8.0 * k - (1.0 if front else -1.0)))
				ws.append(lerpf(8.0, 2.6, u) * k * smoothstep(0.0, 0.12, of.coil - u + 0.012) * (1.0 - of.gone))
			if pts.size() > 1: Gatekeeper.strip(self, pts, ws)

## The arm that is nearer to us, drawn once more in front of whoever it holds.
class Arm extends Node2D:
	var of: UnitSprite
	var on := false
	func _init() -> void: process_priority = 51
	func _process(_dt: float) -> void: queue_redraw()
	func _draw() -> void:
		if not on or of.anim != "big": return
		draw_set_transform_matrix(global_transform.affine_inverse() * of.global_transform * Transform2D(0.0, Vector2(-1 if of.flip else 1, 1), 0.0, Vector2.ZERO))
		var m := float(of.sheet.ppm)
		var at := of._at(of._t)
		var line := [of._blade(at, 10), of._blade(at, 4), of._blade(at, 6)] # elbow, palm, fingertips
		line[2] += ((line[2] as Vector2) - line[1]).normalized() * m * 0.30
		var shape := PackedVector2Array()
		for q in [[line[0], line[1], 0.27], [line[1], line[2], 0.42]]:
			var t: Vector2 = ((q[1] as Vector2) - q[0]).normalized().orthogonal() * m * float(q[2])
			var part := PackedVector2Array([q[0] + t, q[1] + t, q[1] - t, q[0] - t])
			if shape.is_empty(): shape = part
			else:
				var both := Geometry2D.merge_polygons(shape, part)
				if not both.is_empty(): shape = both[0]
		var r := of.region()
		if not r[0].has_area(): return
		var to: Rect2 = r[1]
		var tex := of.page()
		for q in Geometry2D.intersect_polygons(shape, PackedVector2Array([to.position, Vector2(to.end.x, to.position.y), to.end, Vector2(to.position.x, to.end.y)])):
			if q.size() < 3: continue
			var uv := PackedVector2Array()
			for p in q: uv.append((p - to.position + r[0].position) / tex.get_size())
			draw_colored_polygon(q, Color.WHITE, uv, tex)

static func shuts(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var green := Color("a8e060")
	var earth := Color(0.46, 0.38, 0.30, 0.62)
	v._stop()
	v.pulled = true
	v.aura.visible = false
	b._walks = true
	b._moved = true
	b.plain = true
	var line := Bosses._lined(foes, d)
	var one: float = v.sprite.scale.y * float(v.sprite.sheet.ppm)
	var state := {"on": true}
	var made: Array = []
	_blot(b, v, foes, made, state)
	Legends.veil(b, Color("030703"), 0.34, 0.5)
	v.sprite.play("big", 24.0, false)
	var palm := func(o: int) -> Vector2: return v.position + v.sprite.point(o)
	b.cam(v.home + Vector2(150 * d, -one * 1.55), 1.10)
	Sound.sfx("rock", 0.0, -5.0)
	Sound.sfx("wind", 0.0, -3.0)
	for i in 3: b._later(0.10 + i * 0.13, func(): if not b.skipping: b.fx.burst("petal", v.home + Vector2(randf_range(-90, 90), -one * 3.6), Color("5c7a34"), 6, 180, 1.3, 0.55, 260, true, 90))
	await Bodies._till(b, v, 0.42)
	if b.skipping: return
	Sound.sfx("roar", 0.0, 1.0)
	b.shake(9)
	await Bodies._till(b, v, 0.73)
	if b.skipping: return
	# both hands, up to the wrist
	var holes := [palm.call(2), palm.call(6)]
	var dug := Vector2((holes[0].x + holes[1].x) / 2.0, (holes[0].y + holes[1].y) / 2.0)
	Sound.sfx("heavy", 0.0, 6.0)
	Sound.sfx("rock", 0.0, 4.0)
	b.shake(34)
	for h: Vector2 in holes:
		Grand.crater(b, h + Vector2(0, 6), 260, Color(green, 0.25), 1.0, Color(0.62, 0.56, 0.48))
		Grand.rocks(b, h, 90, 5, 170)
	b.fx.burst("smoke", dug, earth, 8, 320, 0.6, 0.9, -30, true, 70, false)
	b.cam(f.lerp(dug, 0.42) + Vector2(0, -160), 1.02)
	# under the floor, towards their feet
	var roots: Array[Gatekeeper] = []
	for i in line.size():
		var who: UnitView = line[i]
		var o := 2 if i % 2 == 0 else 6
		var g := Gatekeeper.new(who, func() -> Vector2: return palm.call(o), 1.0 if i % 2 else -1.0)
		b.back.add_child(g)
		g.wind(b)
		roots.append(g)
		made.append(g)
		var late := 0.05 + i * 0.03
		g.create_tween().tween_property(g, "head", 1.0, 0.60 - late).set_delay(late).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		b._later(late, func(): if not b.skipping and not who.dead: who.guard("root"))
	for i in 7: b._later(0.07 + i * 0.075, func(): # the ground lifts over them as they go
		if b.skipping: return
		b.shake(5 + i)
		if i % 2 == 0: Sound.sfx("rock", 0.12, -9.0 + i)
		for g in roots: if randf() < 0.55:
			var p: Vector2 = (g.hand.call() as Vector2).lerp(g.x.position, g.head)
			b.fx.burst("smoke", p, earth, 2, 130, 0.35, 0.5, -16, true, 14, false)
			Grand.rocks(b, p, 34, 1, 46))
	await Bodies._till(b, v, 1.40)
	if b.skipping: return
	# they come up
	Sound.sfx("rip", 0.0, 3.0)
	Sound.sfx("rock", 0.0, 6.0)
	Sound.sfx("roar", 0.0, 2.0)
	b.shake(28)
	for i in roots.size():
		var g := roots[i]
		g.create_tween().tween_property(g, "coil", 1.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		g.create_tween().tween_property(g, "lit", 1.0, 0.2)
		var p := g.x.position
		Grand.rocks(b, p, 60, 3, 130)
		b.fx.burst("smoke", p, earth, 5, 220, 0.45, 0.7, -30, true, 24, false)
		if not g.x.dead: g.x.flash()
	b.tick(0)
	await b.wait(0.16)
	if b.skipping: return
	# they pull against it, each in their own time
	for g in roots: if not g.x.dead:
		g.x.pulled = true
		g.x.sprite.trailing = false
		_struggle(b, g, d)
	await Bodies._till(b, v, 1.76)
	if b.skipping: return
	# it hauls
	var spot := v.position + (v.sprite.point(0, 3.24 * 24.0) + v.sprite.point(4, 3.24 * 24.0)) / 2.0 # between its hands, where they will meet
	var base := Vector2(spot.x - one * 0.16 * -d, maxf(v.home.y + one * 0.42, f.y))
	for g in roots: g.create_tween().tween_property(g, "taut", 1.0, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var middle := base.lerp(f, 0.42)
	b.cam(middle + Vector2(0, -185), 1.02)
	for beat in 2:
		await Bodies._till(b, v, [1.80, 2.20][beat])
		if b.skipping: return
		var dur: float = [0.24, 0.36][beat]
		var share: float = [0.36, 1.0][beat]
		Sound.sfx("roar" if beat else "heavy", 0.0, [2.0, 4.0][beat])
		Sound.sfx("rock", 0.0, 3.0)
		b.shake(20 + 8 * beat)
		for i in roots.size():
			var g := roots[i]
			var who := g.x
			if who.dead: continue
			var to := base + Vector2((who.home.x - f.x) * 0.36, (who.home.y - f.y) * 0.42)
			var at := who.position
			var goal := who.home.lerp(to, share)
			var told := [0.0]
			g.set_meta("way", true)
			var t := who.create_tween()
			t.tween_interval(0.015 * i)
			t.tween_method(func(u: float):
				if b.skipping or who.dead: return
				who.position = at.lerp(goal, u)
				if u - told[0] > 0.13: # their heels tear the ground open
					told[0] = u
					b._scrape(who.position + Vector2(14 * d, 2), -d, 0.8)
					b.fx.burst("smoke", who.position + Vector2(16 * d, 4), earth, 2, 150, 0.35, 0.55, -20, true, 12, false), 0.0, 1.0, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT if beat else Tween.EASE_OUT)
		if beat: # its hands come out of the ground, and the ground with them
			b._later(0.10, func():
				if b.skipping: return
				for h: Vector2 in holes: Grand.rocks(b, h, 100, 5, 260)
				b.fx.burst("smoke", dug, earth, 8, 360, 0.6, 1.0, -40, true, 80, false))
			b.cam(base + Vector2(-60 * d, -one * 1.35), 1.10)
	await Bodies._till(b, v, 2.62)
	if b.skipping: return
	# the gate stands open
	for g in roots: # what held them to its hands lets go of the hands; their legs stay bound
		g.create_tween().tween_property(g, "gone", 0.0, 0.01)
		g.hand = func() -> Vector2: return g.x.position + Vector2(-40.0 * d * (1.0 if g._side > 0 else -0.6), 16)
		g.fat = 9.0
	Sound.sfx("ult", 0.0, -3.0)
	Sound.sfx("wind", 0.0, 2.0)
	for g in roots: if not g.x.dead: g.x.sprite.hold(2, "guard")
	var arm := Arm.new()
	arm.of = v.sprite
	arm.position.y = base.y + 60.0
	b.ground.add_child(arm)
	made.append(arm)
	for i in 8: b._later(0.02 + i * 0.045, func(): # leaves are drawn in between
		if b.skipping: return
		var s: Sprite2D = b.fx.spr("petal", base + Vector2(randf_range(-330, 330), -randf_range(40, 380)), Color("7a9c46"), Vector2(0.5, 0.5), Vector2(0.2, 0.2), 0.42)
		s.create_tween().tween_property(s, "position", base + Vector2(0, -90), 0.42).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD))
	await Bodies._till(b, v, 3.05)
	if b.skipping: return
	# and shuts
	arm.on = true
	Sound.sfx("swing", 0.0, 10.0)
	b.shut_in = true
	await Bodies._till(b, v, 3.165)
	if b.skipping: return
	var heart := v.position + (v.sprite.point(0) + v.sprite.point(4)) / 2.0
	Sound.sfx("heavy", 0.0, 10.0)
	Sound.sfx("block", 0.0, 6.0)
	Sound.sfx("rock", 0.0, 6.0)
	b.shake(56)
	Legends.blink(b, Color("d8f0a8"), 0.16, 0.10)
	b.tick(1)
	_clap(b, heart, base, green, d)
	for g in roots: if not g.x.dead:
		g.x.flash()
		var who := g.x
		var at := who.position
		who.create_tween().tween_property(who, "position", Vector2(lerpf(at.x, heart.x, 0.40), at.y), 0.04)
		who._poses("guard", [[4, 0.05], [3, 0.05], [4, 0.6]])
	for i in 3: b._later(0.07 + i * 0.07, func(): # it does not stop pressing
		if b.skipping: return
		b.shake(12)
		b.fx.burst("shard", heart + Vector2(randf_range(-40, 40), randf_range(-50, 50)), Color("6a4c34"), 4, 380, 0.5, 0.35, 700, true, 30))
	await Bodies._till(b, v, 3.485)
	if b.skipping: return
	# it throws them out
	Sound.sfx("land_rock", 0.0, 6.0)
	Sound.sfx("rip", 0.0, 6.0)
	b.shake(44)
	arm.on = false
	Legends.light(b.back, "blast", heart, Vector2(760, 620), green, 0.6)
	Grand.dust(b, base, 640, 7, 0.42, Color(0.52, 0.46, 0.36), 0.9)
	b.fx.burst("petal", heart, Color("7aa040"), 22, 760, 1.1, 0.5, 420, true, 60)
	b.fx.burst("shard", heart, Color("7a5a3c"), 18, 900, 0.7, 0.4, 900, true, 50)
	for g in roots:
		g.head = 0.0
		g.create_tween().tween_property(g, "gone", 1.0, 0.16)
		var who := g.x
		if who.dead: continue
		who.sprite.rotation = 0.0
		who.pulled = false
		who.coming = "root" # out and up, each to their own place
	b.shut_in = false
	for who: UnitView in b.fallen: who.die()
	b.fallen = []
	b.cam(f.lerp(v.home, 0.35) + Vector2(0, -165), 0.98)
	_rests(b, v, state, made)

## They hack and wrench at it, and it does not give.
static func _struggle(b: Control, g: Gatekeeper, d: float) -> void:
	var who := g.x
	var t := randf() * TAU
	while is_instance_valid(g) and not b.skipping and not who.dead and who.pulled and g.gone <= 0.0:
		t += who.get_process_delta_time()
		var hauled := g.has_meta("way")
		if not b.shut_in and v_ok(who):
			if hauled and g.taut >= 1.0 and g.fat > 10.0: # leaning back with all their weight
				who.sprite.hold(4 if fmod(t * 5.0, 2.0) < 1.0 else 3, "brace")
				who.sprite.rotation = lerp_angle(who.sprite.rotation, 0.20 * d, 0.2)
			else:
				who.sprite.hold([2, 3, 5][int(t * 6.0) % 3], "root")
				who.sprite.rotation = lerp_angle(who.sprite.rotation, 0.05 * sin(t * 17.0), 0.3)
		await b.get_tree().process_frame

static func v_ok(who: UnitView) -> bool: return who.able() and not who.thrown

## Two palms the size of doors: the air goes out between them.
static func _clap(b: Control, p: Vector2, foot: Vector2, c: Color, _d: float) -> void:
	Legends.light(b.back, "blast", p, Vector2(560, 560), c, 0.36)
	Legends.light(b.back, "shock", foot + Vector2(0, 4), Vector2(1250, 380), Color("e8d8a8"), 0.55)
	Grand.crater(b, foot + Vector2(0, 8), 560, Color(c, 0.35), 0.9, Color(0.62, 0.56, 0.48))
	Grand.rocks(b, foot, 260, 9, 240)
	b.fx.burst("shard", p, Color("7a5a3c"), 20, 980, 0.6, 0.45, 800, true, 40)
	b.fx.burst("petal", p, Color("6a8c3c"), 16, 700, 1.0, 0.5, 380, true, 60)

static func _rests(b: Control, v: UnitView, state: Dictionary, made: Array) -> void:
	await b.wait(0.2)
	state.on = false
	if not b.skipping: for q in made: if is_instance_valid(q):
		if q is Gatekeeper: q.let_go()
		else: q.queue_free()
	await Bodies._till(b, v, 4.76)
	if not v.dead:
		v.settle()
		v.idle()
		v.aura.visible = v._burns
	b._walks = false

## If it is interrupted nobody stays bound.
static func _blot(b: Control, v: UnitView, foes: Array, made: Array, state: Dictionary) -> void:
	while state.on and not b.skipping: await b.get_tree().process_frame
	if not state.on: return
	for q in made: if is_instance_valid(q):
		if q is Gatekeeper: q.let_go()
		else: q.queue_free()
	b.shut_in = false
	for who: UnitView in foes:
		who.sprite.rotation = 0.0
		who.pulled = false
		if not who.dead:
			for t in who.loose: if t: t.kill()
			who.loose.clear()
			who.sprite.position.y = who.base_y
			who.lower()
	if not v.dead: v.aura.visible = v._burns
