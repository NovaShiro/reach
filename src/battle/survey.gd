class_name Survey
extends Node2D
## The Mapmaker, Not to Scale. The staff is one leg of his compasses, and he sets it in the floor. The other leg is his arm: it goes over the land they stand on, and draws,
## out and back, and everything it goes over it cuts. When the piece is drawn he takes the staff out and stamps on it, and the land does what a map does: it comes off.

const PEN := Color("e4f0e8")

var battle: Control
var d := 1.0
var key := Vector2.ZERO ## the leg that stands
var r1 := 200.0
var r2 := 700.0
var arm := -1.0 ## where the other leg is now, -1..1
var arm_on := 0.0
var drawn := [[0.0, 0.0], [0.0, 0.0]] # each of the two lines: from, to
var last := -1.0
var up := 0.0 ## how far the piece is out of the ground
var on := 0.0
var way := 0

static func stamps(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var dir: float = b._dir
	var one := Blow.open(b, v, Color("0c1114"), 0.34, Color(0.90, 1.0, 0.94))
	var line := Bosses._lined(foes, dir)
	var s := Survey.new()
	s.battle = b
	s.d = dir
	b.back.add_child(s)
	b.cam(v.home + Vector2(60 * dir, -one * 1.15), 1.30)
	Sound.sfx("paper", 0.0, 2.0)
	Blow.guard(b, line, "brace", 0.05)
	await Bodies._till(b, v, 0.565)
	if b.skipping: return s.queue_free()
	s.key = Vector2(Blow.at(v, 0, 0.60).x, f.y + 6.0)
	s.r1 = absf(Bodies._front(foes, dir) - s.key.x) - 90.0
	s.r2 = absf(f.x - s.key.x) + w * 0.5 + 130.0
	Sound.sfx("heavy", 0.0, 3.0)
	Sound.sfx("rock", 0.0, 1.0)
	b.shake(16)
	Grand.crater(b, s.key, 170.0, Color(PEN, 0.3), 2.4, Color(0.64, 0.66, 0.64))
	Grand.rocks(b, s.key, 50, 4, 140.0)
	b.cam(f.lerp(v.home, 0.26) + Vector2(0, -150), 1.0)
	await Bodies._till(b, v, 0.86)
	if b.skipping: return s.queue_free()
	s.create_tween().tween_property(s, "arm_on", 1.0, 0.2) # the length of it is measured
	Sound.sfx("light", 0.0, -2.0)
	for n in 2:
		await Bodies._till(b, v, [1.15, 1.92][n])
		if b.skipping: return s.queue_free()
		s.way = n
		s.last = s.arm
		Sound.sfx("swing", 0.05, 6.0)
		Sound.sfx("blades", 0.0, 3.0)
		s.create_tween().tween_property(s, "arm", 1.0 if n == 0 else -1.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		await b.wait(0.12)
		if b.skipping: return s.queue_free()
		Sound.sfx("hit", 0.0, 4.0)
		Sound.sfx("rock", 0.0, 3.0)
		b.shake(18 + 7 * n)
		Blow.land(b, line, n, dir, 0.5 + 0.2 * n, "root" if n else "brace", 0.05, 30.0 + 10.0 * n)
		for x: UnitView in line: if not x.dead:
			var p := x.position + Vector2(0, -70)
			Blow.claws(b, p + Vector2(-120, 70 if n else -90), p + Vector2(120, -80 if n else 60), 1, 0.0, Color(PEN, 0.9), 15.0, 0.12, 0.20)
			b.fx.burst("spark", p, PEN, 6, 460, 0.35, 0.4, 800, true, 16)
	await Bodies._till(b, v, 2.30)
	if b.skipping: return s.queue_free()
	s.create_tween().tween_property(s, "arm_on", 0.0, 0.18)
	s.create_tween().tween_property(s, "on", 1.0, 0.45) # the piece is drawn: its heights, its lines
	b.cam(v.home.lerp(f, 0.36) + Vector2(0, -one * 1.05), 1.08)
	Legends.veil(b, Color("020404"), 0.18, 0.35)
	Sound.sfx("paper", 0.0, 4.0)
	for x: UnitView in line: if not x.dead: x.guard("root")
	await Bodies._till(b, v, 2.78)
	if b.skipping: return s.queue_free()
	Sound.sfx("swing", 0.0, 8.0)
	b.cam(f + Vector2(-40 * dir, -190), 0.98)
	await Bodies._till(b, v, 2.93)
	if b.skipping: return s.queue_free()
	Sound.sfx("heavy", 0.0, 9.0)
	Sound.sfx("break", 0.0, 4.0)
	Sound.sfx("rock", 0.0, 8.0)
	b.shake(34)
	Grand.crater(b, v.home + Vector2(one * 0.45 * dir, 6), 260.0, Color(PEN, 0.4), 1.2, Color(0.62, 0.64, 0.62))
	# it comes off, and they are on it
	var t := s.create_tween()
	t.tween_property(s, "up", 118.0, 0.17).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.tween_property(s, "up", -10.0, 0.135).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(s, "up", 0.0, 0.10)
	for x: UnitView in line: if not x.dead and not x.thrown:
		var at := x.position
		if x._mv: x._mv.kill()
		x._mv = x.create_tween()
		x._mv.tween_property(x, "position", at - Vector2(0, 118), 0.17).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		x._mv.tween_property(x, "position", at, 0.135).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for i in 18:
		var p := s._pt(randf_range(-0.9, 0.9), s.r1 if i % 2 else s.r2)
		b.fx.burst("rock", p, Color(0.36, 0.36, 0.34), 2, 260, 0.5, 0.5, 1100, true, 14, false)
	await b.wait(0.305)
	if b.skipping: return s.queue_free()
	Legends.blink(b, Color("eef8f0"), 0.24, 0.12)
	Sound.sfx("crit", 0.0, 4.0)
	Blow.quake(b, f + Vector2(0, 14), w + 230.0, Color("c8e0d0"), 1.25)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "root"
	s._ends(v)

func _ends(v: UnitView) -> void:
	var b := battle
	create_tween().tween_property(self, "modulate:a", 0.0, 0.7).set_delay(0.35)
	await Bodies._till(b, v, 4.0)
	if is_inside_tree(): queue_free()
	await Blow.close(b, v, 4.88)

## A place on the land: k -1 (far edge) .. 1 (near edge) round the standing leg, at that distance from it.
func _pt(k: float, r: float) -> Vector2:
	var a := k * 0.80
	return key + Vector2(cos(a) * r * d, sin(a) * r * 0.30)

func _process(_dt: float) -> void:
	if battle.skipping: return Blow.over(self)
	if absf(arm - last) > 0.02:
		var p := _pt(arm, r2 if way else r1)
		battle._scrape(p, d, 0.7)
		battle.fx.burst("spark", p, PEN, 4, 420, 0.35, 0.4, 900, true, 12)
		if way == 0: drawn[0] = [-1.0, arm]
		else: drawn[1] = [arm, 1.0]
		last = arm
	queue_redraw()

func _edge(r: float, a: float, z: float, lift := 0.0) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 31: o.append(_pt(lerpf(a, z, i / 30.0), r) - Vector2(0, lift))
	return o

func _draw() -> void:
	if key == Vector2.ZERO: return
	if on > 0.01:
		var top := _edge(r1, -1.0, 1.0)
		var far := _edge(r2, -1.0, 1.0)
		far.reverse()
		top.append_array(far)
		if absf(up) > 0.5:
			draw_colored_polygon(top, Color(0.01, 0.015, 0.02, 0.96)) # the hole it leaves
			var n := maxi(1, int(maxf(up, 0.0) / 5.0))
			for i in n: # its thickness: layer on layer
				var h := up - 78.0 + 78.0 * i / n
				var g := 0.10 + 0.06 * (i % 4) / 3.0 + 0.10 * i / n
				draw_set_transform(Vector2(0, -h), 0.0, Vector2.ONE)
				draw_colored_polygon(top, Color(g, g * 0.98, g * 0.92))
		draw_set_transform(Vector2(0, -up), 0.0, Vector2.ONE)
		draw_colored_polygon(top, Color(0.24, 0.25, 0.235, on * (0.55 if absf(up) < 0.5 else 1.0)))
		var ink := Color(PEN, 0.55 * on)
		for i in range(1, 6): draw_polyline(_edge(lerpf(r1, r2, i / 6.0), -1.0, 1.0), ink, 1.8, true)
		for i in range(1, 9):
			var k := lerpf(-1.0, 1.0, i / 9.0)
			draw_line(_pt(k, r1), _pt(k, r2), ink, 1.8, true)
		for h in 3: # hills: heights drawn one inside the other
			var m := _pt([-0.45, 0.35, 0.05][h], lerpf(r1, r2, [0.30, 0.42, 0.78][h]))
			for q in 4:
				var ring := PackedVector2Array()
				for i in 31:
					var a := TAU * i / 30.0
					ring.append(m + Vector2(cos(a), sin(a) * 0.30) * (22.0 + 24.0 * q) * (1.0 + 0.16 * sin(a * 3.0 + h * 2.0)))
				draw_polyline(ring, Color(PEN, 0.75 * on), 2.4, true)
		for k in [-1.0, 1.0]: draw_line(_pt(k, r1), _pt(k, r2), Color(PEN, on), 5.0, true)
	for i in 2:
		var q: Array = drawn[i]
		if q[1] - q[0] < 0.02: continue
		var l := _edge(r1 if i == 0 else r2, q[0], q[1])
		draw_polyline(l, Color(0.01, 0.02, 0.02, 0.9), 17.0, true)
		draw_polyline(l, Color(PEN, 0.9), 6.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if arm_on > 0.01: # the leg that draws, thin as a needle, and where it has just been
		for i in 10:
			var k := clampf(arm + (0.05 * i) * (-1.0 if way == 0 else 1.0) * (0.0 if absf(absf(arm) - 1.0) < 0.01 else 1.0), -1.0, 1.0)
			draw_line(key - Vector2(0, 60), _pt(k, r2), Color(PEN, arm_on * (0.9 if i == 0 else 0.22 * (1.0 - i / 10.0))), 7.0 if i == 0 else 22.0, true)
		draw_line(key - Vector2(0, 60), _pt(arm, r2), Color(1, 1, 1, arm_on), 2.6, true)
		draw_circle(_pt(arm, r2), 9.0, Color(1, 1, 1, arm_on))
