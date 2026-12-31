class_name Orrery
extends Node2D
## Vaelthar, Before the Stars. The three rings that turn behind him are blades. He opens his hands and lets them go out round all of them, as large as the field,
## and closes them one at a time, a hand for each; and the last with his fist, down to a point, until there is nothing between.

const VOID := Color("a894ff")
const GOLD := Color("d8c088")

class Ring extends RefCounted:
	var c := Vector2.ZERO
	var r := 100.0
	var flat := 1.0
	var tilt := 0.0
	var on := 0.0
	var heat := 0.25
	var speed := 1.4
	var a := 0.0

var battle: Control
var boss: UnitView
var twin: Orrery ## the far half, behind them
var near := true
var rings: Array[Ring] = []
var turn := 0.0

static func closes(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var m := Blow.open(b, v, Color("040309"), 0.50, Color(0.8, 0.75, 1.0))
	var line := Bosses._lined(foes, d)
	var o := Orrery.new()
	o.battle = b
	o.boss = v
	o._make(m)
	b.fx.add_child(o)
	b.cam(v.home + Vector2(40 * d, -m * 1.25), 1.28)
	Sound.sfx("light", 0.0, -4.0)
	Sound.sfx("dark", 0.0, -2.0)
	await Bodies._till(b, v, 0.62)
	if b.skipping: return o.stop()
	# they leave him
	Sound.sfx("wind", 0.0, 5.0)
	var c0 := v.position + Vector2(0, -m * 1.62)
	var mid := f + Vector2(0, -120)
	for i in 3:
		var r: Ring = o.rings[i]
		r.c = c0
		r.on = 0.0
		var t := o.create_tween()
		t.tween_interval(0.06 * i)
		t.tween_property(o.rings[i], "on", 1.0, 0.12)
		var t2 := o.create_tween()
		t2.tween_interval(0.06 * i)
		t2.tween_method(func(u: float):
			var e := u * u * (3.0 - 2.0 * u)
			r.c = c0.lerp(mid + Vector2(0, [40.0, -20.0, -80.0][i]), e) + Vector2(0, -110.0 * sin(u * PI))
			r.r = lerpf(m * (0.55 + 0.18 * i), w * 0.5 + [215.0, 270.0, 330.0][i], e)
			r.flat = lerpf(1.0, [0.30, 0.34, 0.38][i], e)
			r.tilt = lerpf(0.0, [0.10, -0.16, 0.05][i] * d, e), 0.0, 1.0, 0.62)
	b.cam(f.lerp(v.home, 0.25) + Vector2(0, -190), 0.98)
	Blow.guard(b, line, "brace", 0.04)
	for n in 2:
		await Bodies._till(b, v, [1.44, 1.94][n])
		if b.skipping: return o.stop()
		Sound.sfx("swing", 0.0, 8.0)
		var r: Ring = o.rings[n]
		o.create_tween().tween_property(o.rings[n], "heat", 1.0, 0.10)
		var t := o.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(o.rings[n], "r", w * 0.30 + 20.0, 0.16)
		t.set_parallel().tween_property(o.rings[n], "speed", 13.0, 0.16)
		await Bodies._till(b, v, [1.57, 2.07][n])
		if b.skipping: return o.stop()
		Sound.sfx("clash", 0.04, 5.0)
		Sound.sfx("blades", 0.0, 3.0)
		b.shake(19 + 5 * n)
		b.tick(n)
		for x: UnitView in line: if not x.dead: # it comes at each of them from outside, and pushes them together
			x.flash()
			x._poses("brace", [[3, 0.03], [4, 0.15], [5, 0.07], [2, 1.2]])
			var to := x.home.lerp(Vector2(f.x, x.home.y), 0.22 + 0.16 * n)
			Bodies._pass(x, to, 0.20, Tween.TRANS_EXPO, Tween.EASE_OUT)
			b.fx.burst("spark", x.shield(), VOID.lightened(0.5), 8, 600, 0.35, 0.4, 500, true, 16)
			var cc: Vector2 = x.chest()
			Blow.claws(b, cc + Vector2(-110, 24 - 48 * n), cc + Vector2(110, -20 + 40 * n), 1, 0.0, Color(VOID if n else GOLD, 1.0), 22.0, 0.10, 0.20)
		var far: float = [235.0, 300.0][n]
		o._later_open(n, w * 0.5 + far)
		r.heat = 1.0
	# everything stands still
	await Bodies._till(b, v, 2.28)
	if b.skipping: return o.stop()
	Legends.veil(b, Color("020106"), 0.34, 0.4)
	b.cam(f.lerp(v.home, 0.12) + Vector2(0, -170), 1.10)
	Sound.sfx("light", 0.0, 3.0)
	for i in 3:
		o.create_tween().tween_property(o.rings[i], "heat", 1.0, 0.35)
		o.create_tween().tween_property(o.rings[i], "speed", 0.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	for x: UnitView in line: if not x.dead: x.guard("brace")
	await Bodies._till(b, v, 2.80)
	if b.skipping: return o.stop()
	# his fist
	Sound.sfx("wind", 0.0, 9.0)
	Sound.sfx("ult", 0.0, 0.0)
	for i in 3:
		o.rings[i].speed = [18.0, -20.0, 22.0][i]
		var t := o.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_parallel()
		t.tween_property(o.rings[i], "r", 0.0, 0.14)
		t.tween_property(o.rings[i], "c", f + Vector2(0, -95), 0.14)
	for x: UnitView in line: if not x.dead: Bodies._pass(x, x.home.lerp(Vector2(f.x, x.home.y), 0.52), 0.14, Tween.TRANS_QUAD, Tween.EASE_IN)
	await Bodies._till(b, v, 2.935)
	if b.skipping: return o.stop()
	Legends.blink(b, Color("e6deff"), 0.28, 0.14)
	b.shake(48)
	Sound.sfx("land_dark", 0.0, 9.0)
	Sound.sfx("break", 0.0, 4.0)
	Sound.sfx("crit", 0.0, 4.0)
	var hole := Sprite2D.new() # for an instant there is nothing there
	hole.texture = Db.tex("fx/glow")
	hole.modulate = Color(0, 0, 0, 1)
	hole.position = f + Vector2(0, -95)
	b.fx.add_child(hole)
	var px := float(hole.texture.get_width())
	var ht := hole.create_tween()
	ht.tween_property(hole, "scale", Vector2(560, 440) / px, 0.10).from(Vector2.ZERO).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	ht.tween_property(hole, "scale", Vector2.ZERO, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	ht.tween_callback(hole.queue_free)
	for i in 3: # three broken circles, thrown out again
		o.rings[i].r = 30.0
		o.rings[i].speed = [5.0, -6.0, 7.0][i]
		var t := o.create_tween().set_parallel()
		t.tween_property(o.rings[i], "r", w * 0.5 + 330.0 + 90.0 * i, 0.55).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		t.tween_property(o.rings[i], "on", 0.0, 0.40).set_delay(0.22)
	Grand.crater(b, f + Vector2(0, 8), w + 60.0, Color(VOID, 0.35), 1.2, Color(0.56, 0.52, 0.66))
	Grand.rocks(b, f, w * 0.5, 10, 260.0)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "root"
	o._ends()

func _later_open(n: int, r: float) -> void:
	await battle.wait(0.12)
	if battle.skipping or not is_inside_tree(): return
	var t := create_tween().set_parallel()
	t.tween_property(rings[n], "r", r, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(rings[n], "speed", 1.4, 0.34)
	t.tween_property(rings[n], "heat", 0.25, 0.34)

func _ends() -> void:
	var b := battle
	var v := boss
	await Bodies._till(b, v, 3.62)
	stop()
	await Blow.close(b, v, 4.78)

func stop() -> void:
	if is_instance_valid(twin): twin.queue_free()
	if is_instance_valid(self): queue_free()

func _make(m: float) -> void:
	for i in 3:
		var r := Ring.new()
		r.r = m * 0.5
		r.speed = [1.4, -1.7, 2.0][i]
		r.a = i * 1.3
		rings.append(r)
	twin = Orrery.new()
	twin.battle = battle
	twin.rings = rings
	twin.near = false
	battle.back.add_child(twin)

func _process(dt: float) -> void:
	if battle.skipping:
		queue_free()
		return
	if near: for r: Ring in rings: r.a += r.speed * dt
	queue_redraw()

## Three long blades to a ring, thin at the ends, honed on the inside; the near half before the fighters and the far half behind them.
func _draw() -> void:
	for i in 3:
		var r: Ring = rings[i]
		if r.on <= 0.01 or r.r < 2.0: continue
		var steel: Color = GOLD if i == 1 else Color(0.62, 0.60, 0.74)
		for arc: Array in [[0.2, 2.3], [2.7, 4.0], [4.4, 6.1]]:
			var last := []
			for k in 27:
				var u := k / 26.0
				var a: float = lerpf(arc[0], arc[1], u) + r.a
				var fade := 1.0
				var mine: bool = (sin(a) >= 0.0) == near or r.flat > 0.95 and near
				var thick := 22.0 * minf(1.0, minf(u, 1.0 - u) * 5.0 + 0.04) * clampf(r.r / 260.0, 0.35, 1.3) * (1.25 if near else 0.8)
				var dir := Vector2.from_angle(a)
				var p := func(rr: float) -> Vector2: return r.c + (dir * rr * Vector2(1.0, r.flat)).rotated(r.tilt)
				var now := [p.call(r.r + thick), p.call(r.r + thick * 0.15), p.call(r.r - thick * 0.35), p.call(r.r - thick * 2.6)]
				if mine and not last.is_empty() and thick > 1.0:
					var al: float = r.on * fade * (1.0 if near else 0.75)
					var dark := steel.darkened(0.45 if near else 0.6)
					_quad(last[0], now[0], now[1], last[1], Color(dark, al), Color(steel, al))
					_quad(last[1], now[1], now[2], last[2], Color(VOID.lerp(Color.WHITE, 0.35 + 0.6 * r.heat), al), Color(1, 1, 1, al))
					_quad(last[2], now[2], now[3], last[3], Color(VOID, al * (0.18 + 0.60 * r.heat)), Color(VOID, 0.0))
				last = now

func _quad(a: Vector2, b: Vector2, c: Vector2, e: Vector2, out: Color, ins: Color) -> void:
	draw_primitive([a, b, c], [out, out, ins], [])
	draw_primitive([a, c, e], [out, ins, ins], [])
