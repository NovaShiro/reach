class_name LastSeal
extends Node2D
## Tethis, Seventh Watch. Six seals were broken; he has kept the seventh for longer than anyone remembers. The trident is its key: he sets it in the floor and turns it,
## against all that leans on the other side, once, twice, three times, and then he pulls it out, and lets them have what he was keeping in.

const SEA := Color("4fd8d0")
const N := 7

var battle: Control
var c := Vector2.ZERO
var r := 400.0
var angle := 0.0
var lit := 0.0 ## how far the seal is open 0..1
var on := 0.0

static func turns(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("020a0e"), 0.46, Color(0.75, 1.0, 0.98))
	var line := Bosses._lined(foes, d)
	var s := LastSeal.new()
	s.battle = b
	s.c = f + Vector2(0, 12)
	s.r = w * 0.5 + 190.0
	var mid := s.c
	var rim := s.r
	b.back.add_child(s)
	b.cam(v.home + Vector2(60 * d, -one * 1.1), 1.34)
	Sound.sfx("wind", 0.0, -3.0)
	Blow.guard(b, line, "root", 0.04)
	await Bodies._till(b, v, 0.77)
	if b.skipping: return s.queue_free()
	var key := Blow.at(v, 2, 0.80)
	key.y = v.home.y + 6
	Sound.sfx("heavy", 0.0, 6.0)
	Sound.sfx("block", 0.0, 4.0)
	b.shake(26)
	Grand.crater(b, key, 250.0, Color(SEA, 0.4), 2.6, Color(0.62, 0.70, 0.72))
	Grand.rocks(b, key, 70, 6, 190.0)
	b.fx.burst("spark", key, Color("d8fffa"), 14, 560, 0.4, 0.5, 900, true, 20)
	# it runs from the key to the seal, and the seal is there
	_crack(b, key, mid - Vector2(rim * 0.98 * d, 0))
	b.cam(f.lerp(v.home, 0.30) + Vector2(0, -150), 1.02)
	b._later(0.10, func(): if not b.skipping: s.create_tween().tween_property(s, "on", 1.0, 0.30))
	for n in 3:
		await Bodies._till(b, v, [1.19, 1.62, 2.06][n])
		if b.skipping: return s.queue_free()
		Sound.sfx("rock", 0.0, 3.0 + 2.0 * n)
		var t := s.create_tween().set_parallel()
		t.tween_property(s, "angle", TAU / N * (n + 1.0) * d, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "lit", (n + 1.0) / 3.0, 0.24)
		v.sprite.trailing = false
		await Bodies._till(b, v, [1.36, 1.79, 2.23][n])
		if b.skipping: return s.queue_free()
		Sound.sfx("block", 0.0, 1.0 + 3.0 * n)
		Sound.sfx("water", 0.0, -1.0 + 3.0 * n)
		b.shake(14 + 8 * n)
		for i in 5 + 2 * n: # through every joint of it comes a little of what is below
			var p := mid + Vector2.from_angle(TAU * (i + randf() * 0.4) / (5.0 + 2.0 * n)) * Vector2(1.0, 0.30) * rim * randf_range(0.42, 0.95)
			b._later(randf() * 0.09, func(): if not b.skipping: _jet(b, p, 90.0 + 55.0 * n + randf() * 60.0, 60.0 + 16.0 * n, 0.55))
		if n == 1: Blow.land(b, line, 0, d, 0.5, "root", 0.08, 26.0)
		if n == 2: Blow.land(b, line, 1, -d, 0.75, "root", 0.08, 40.0)
	# it is only his hand that holds it now
	await Bodies._till(b, v, 2.46)
	if b.skipping: return s.queue_free()
	b.cam(v.home.lerp(f, 0.42) + Vector2(0, -one * 1.0), 1.10)
	Legends.veil(b, Color("00060a"), 0.30, 0.25)
	Sound.sfx("roar", 0.0, 1.0)
	for i in 8: b._later(i * 0.045, func():
		if b.skipping: return
		b.shake(4 + i * 2)
		b.fx.burst("rock", mid + Vector2(randf_range(-0.8, 0.8) * rim, randf_range(-30, 40)), Color(0.36, 0.42, 0.44), 2, 200, 0.45, 0.4, 900, true, 18, false))
	await Bodies._till(b, v, 2.79)
	if b.skipping: return s.queue_free()
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 10.0)
	b.cam(f + Vector2(0, -230), 0.96)
	b.fx.burst("rock", key, Color(0.40, 0.44, 0.46), 14, 520, 0.6, 0.6, 1200, true, 24, false)
	_jet(b, key, 420.0, 90.0, 0.8)
	await Bodies._till(b, v, 2.89)
	if b.skipping: return s.queue_free()
	# all of it
	Legends.blink(b, Color("d8fffa"), 0.28, 0.14)
	Sound.sfx("water", 0.0, 11.0)
	Sound.sfx("ult", 0.0, 3.0)
	Sound.sfx("break", 0.0, 5.0)
	Blow.quake(b, mid, w + 190.0, SEA, 1.25)
	s._breaks()
	for i in 9:
		var u := (i / 8.0) * 2.0 - 1.0
		var p := mid + Vector2(u * rim * 0.78, [-34, 20, -6][i % 3])
		b._later(absf(u) * 0.10, func(): if not b.skipping: _jet(b, p, 640.0 - 250.0 * absf(u) + randf() * 60.0, 170.0 - 40.0 * absf(u), 1.15, b.fx if i % 3 == 1 else b.back))
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "root"
	b._later(0.5, func(): # and comes down again as rain
		if b.skipping: return
		for i in 34: b._later(randf() * 0.7, func():
			if b.skipping: return
			var p := mid + Vector2(randf_range(-1.1, 1.1) * w, -randf_range(260, 520))
			var q: Sprite2D = b.fx.spr("spark", p, Color(0.75, 1.0, 0.98, 0.7), Vector2(0.03, 0.30), Vector2(0.02, 0.40), 0.36)
			q.create_tween().tween_property(q, "position:y", p.y + 420.0, 0.36)))
	s._ends(v)

static func _crack(b: Control, a: Vector2, z: Vector2) -> void:
	var way := PackedVector2Array()
	for i in 9: way.append(a.lerp(z, i / 8.0) + Vector2(0, randf_range(-11, 11) * sin(i / 8.0 * PI)))
	for l: Line2D in Bodies._scar(b, 1.2, 2.6, Color(SEA, 0.75), Color(0.85, 1.0, 0.98, 1.0)):
		l.create_tween().tween_method(func(u: float): l.points = way.slice(0, maxi(2, int(ceilf(u * way.size())))), 0.0, 1.0, 0.10)

## A jet of sea, up out of a joint in the stone, with a white heart and a broken head.
static func _jet(b: Control, p: Vector2, high: float, wide: float, dur: float, host: Node = null) -> void:
	var s := Vector2(wide * 2.0, high)
	Legends.light(host if host else b.back, "spout", p - Vector2(0, high * 0.5 - 6), s, SEA.darkened(0.12), dur)
	b.fx.burst("glow", p + Vector2(0, -10), Color(0.80, 1.0, 0.98, 0.7), 6, high * 1.5, 0.16, dur * 0.8, 900, false, wide * 0.4)
	b.fx.burst("smoke", p, Color(0.62, 0.86, 0.88, 0.40), 3, 150, 0.5, dur * 0.8, -30, true, wide * 0.4, false)

func _breaks() -> void:
	var t := create_tween()
	t.tween_property(self, "on", 0.0, 0.5).set_delay(0.10)

func _ends(v: UnitView) -> void:
	var b := battle
	await b.wait(0.2)
	v.sprite.trailing = false
	await Bodies._till(b, v, 3.70)
	if is_inside_tree(): queue_free()
	await Blow.close(b, v, 4.88)

func _process(_dt: float) -> void:
	if battle.skipping: return Blow.over(self)
	queue_redraw()

## A round lid of stone in the floor, in two rings that turn against each other, seven signs, and light in every joint the more it is turned.
func _draw() -> void:
	if on <= 0.01: return
	draw_set_transform(c, 0.0, Vector2(1.0, 0.30))
	draw_circle(Vector2.ZERO, r * 1.04, Color(0.01, 0.05, 0.06, 0.72 * on))
	var glow := Color(SEA.lerp(Color.WHITE, 0.35 * lit), on)
	for k in 2: # the slabs
		var out: float = r * [1.0, 0.60][k]
		var ins: float = r * [0.64, 0.24][k]
		var a0: float = angle * [1.0, -1.0][k]
		for i in N:
			var gap := 0.022 + 0.045 * lit
			var pts := PackedVector2Array()
			for q in 9: pts.append(Vector2.from_angle(a0 + TAU * (i + gap + (1.0 - 2.0 * gap) * q / 8.0) / N) * out)
			for q in range(8, -1, -1): pts.append(Vector2.from_angle(a0 + TAU * (i + gap + (1.0 - 2.0 * gap) * q / 8.0) / N) * ins)
			var tone := 0.10 + 0.035 * ((i * 3 + k) % 4)
			draw_colored_polygon(pts, Color(tone * 0.85, tone * 1.20, tone * 1.25, on))
			pts.append(pts[0])
			draw_polyline(pts, Color(glow, on * (0.25 + 0.75 * lit)), 3.0 + 6.0 * lit, true)
			if k == 0: # its sign: a wave between two bars; the seventh is whole, the others are broken through
				var m := Vector2.from_angle(a0 + TAU * (i + 0.5) / N)
				var side := m.orthogonal()
				var sign := PackedVector2Array()
				for q in 13: sign.append(m * r * (0.82 + 0.05 * sin(q / 12.0 * TAU * 1.5)) + side * (q / 12.0 - 0.5) * r * 0.36)
				draw_polyline(sign, Color(glow, on * (0.45 + 0.55 * lit)), 7.0, true)
				if i: draw_line(m * r * 0.70 - side * r * 0.10, m * r * 0.95 + side * r * 0.10, Color(0.01, 0.05, 0.06, on), 15.0, true)
	draw_circle(Vector2.ZERO, r * 0.20, Color(0.04, 0.12, 0.13, on))
	draw_circle(Vector2.ZERO, r * (0.05 + 0.13 * lit), Color(glow, on * lit * 0.9))
	for a in 3: draw_line(Vector2.from_angle(angle + TAU * a / 3.0) * r * 0.06, Vector2.from_angle(angle + TAU * a / 3.0) * r * 0.19, glow, 8.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
