class_name Quarry
extends Node2D
## Varr the Hunter, The Shot He Saved. He does not run after anything. He slides a trap under them, on its chain, and it shuts; he waits; he pulls, and they come off their feet.
## Then he has all the time he wants for one throw. What he throws hangs on the same chain, and comes home.

const IRON := Color(0.38, 0.37, 0.38)

var battle: Control
var boss: UnitView
var trap := Vector2.INF ## where it lies; INF: not there
var open := 1.0 ## 1 wide open .. 0 shut
var slack := 1.0 ## how much the chain hangs
var chain := 1.0
var spear: Sprite2D

static func shot(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("060a06"), 0.44, Color(0.86, 0.95, 0.86))
	var line := Bosses._lined(foes, d)
	var q := Quarry.new()
	q.battle = b
	q.boss = v
	q.process_priority = 60
	b.fx.add_child(q)
	b.cam(v.home + Vector2(70 * d, -one * 0.85), 1.40)
	Sound.sfx("tick", 0.0, 2.0)
	b._later(0.22, func(): if not b.skipping: Sound.sfx("tick", 0.0, 4.0))
	await Bodies._till(b, v, 0.60)
	if b.skipping: return q.queue_free()
	# along the floor
	var lie := Vector2(Bodies._front(foes, d) + 26.0 * d, f.y + 26.0)
	q.trap = v.home + Vector2(one * 0.75 * d, 8)
	Sound.sfx("swing", 0.0, 2.0)
	Sound.sfx("rock", 0.0, -2.0)
	b.cam(f.lerp(v.home, 0.40) + Vector2(0, -150), 1.10)
	var slide := q.create_tween()
	slide.tween_property(q, "trap", lie, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	for i in 7: b._later(i * 0.045, func():
		if b.skipping: return
		b._scrape(q.trap, d, 0.4)
		b.fx.burst("spark", q.trap, Color("ffd8a0"), 2, 260, 0.3, 0.3, 700, true, 8))
	Blow.guard(b, line, "root", 0.04)
	await Bodies._till(b, v, 1.02)
	if b.skipping: return q.queue_free()
	Sound.sfx("block", 0.0, 8.0)
	Sound.sfx("break", 0.0, 2.0)
	b.shake(20)
	q.create_tween().tween_property(q, "open", 0.0, 0.045)
	b.fx.burst("spark", lie, Color("ffe6c0"), 18, 620, 0.4, 0.45, 1100, true, 26)
	b.fx.spr("spark", lie + Vector2(0, -34), Color.WHITE, Vector2(0.2, 0.2), Vector2(0.9, 0.9), 0.18)
	Grand.rocks(b, lie, 90, 5, 170.0)
	Blow.land(b, line, 0, -d, 0.5, "root", 0.05, 22.0)
	# he waits. Then he pulls
	await Bodies._till(b, v, 1.27)
	if b.skipping: return q.queue_free()
	q.create_tween().tween_property(q, "slack", 0.0, 0.11).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	Sound.sfx("block", 0.0, 3.0)
	await Bodies._till(b, v, 1.39)
	if b.skipping: return q.queue_free()
	Sound.sfx("swing", 0.0, 6.0)
	Sound.sfx("heavy", 0.0, 5.0)
	b.shake(26)
	var drawn := lie - Vector2(130.0 * d, 0)
	q.create_tween().tween_property(q, "trap", drawn, 0.20).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	Blow.land(b, line, 1, -d, 0.9, "root", 0.04, 104.0)
	for i in 5: b._later(i * 0.03, func():
		if b.skipping: return
		b._scrape(lie + Vector2((w * (0.7 - 0.2 * i)) * d, -10), -d, 0.9)
		b.fx.burst("smoke", lie + Vector2(w * randf_range(0.0, 0.9) * d, 0), Color(0.48, 0.46, 0.40, 0.55), 3, 200, 0.55, 0.6, -20, true, 30, false))
	await Bodies._till(b, v, 1.76)
	if b.skipping: return q.queue_free()
	q.create_tween().tween_property(q, "slack", 1.0, 0.3)
	# up, and he aims. Nothing else moves
	b.cam(v.home + Vector2(30 * d, -one * 1.35), 1.44)
	Legends.veil(b, Color("020402"), 0.30, 0.4)
	Sound.sfx("wind", 0.0, -2.0)
	for x: UnitView in line: b._later(0.25 + randf() * 0.1, func(): if not b.skipping and not x.dead: x.guard("brace"))
	b._later(0.42, func(): # the edge catches the light, once
		if b.skipping: return
		Sound.sfx("light", 0.0, -3.0)
		b.fx.spr("spark", Blow.at(v, 2), Color.WHITE, Vector2(0.10, 0.10), Vector2(0.80, 0.80), 0.34))
	await Bodies._till(b, v, 2.60)
	if b.skipping: return q.queue_free()
	var run := v.home + Vector2(one * 0.95 * d, 4)
	Bodies._pass(v, run, 0.34, Tween.TRANS_QUAD, Tween.EASE_IN)
	b.cam(f.lerp(run, 0.40) + Vector2(0, -170), 1.04)
	Sound.sfx("wind", 0.0, 5.0)
	await Bodies._till(b, v, 2.95)
	if b.skipping: return q.queue_free()
	# and it is gone from his hand
	var from := run + Vector2(one * 0.9 * d, -one * 1.75)
	var end := Vector2(f.x + (w * 0.5 + 250.0) * d, f.y - 26.0)
	q._throws(from, end, one, d)
	Sound.sfx("swing", 0.0, 11.0)
	Sound.sfx("ult", 0.0, 2.0)
	await b.wait(0.075)
	if b.skipping: return q.queue_free()
	Legends.blink(b, Color("f2ffe8"), 0.26, 0.12)
	Sound.sfx("crit", 0.0, 5.0)
	Sound.sfx("blades", 0.0, 6.0)
	b.shake(40)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "brace"
		b.fx.burst("spark", x.chest(), Color("fff0d0"), 12, 820, 0.4, 0.45, 700, true, 20)
		b.fx.spr("spark", x.chest(), Color.WHITE, Vector2(0.2, 0.2), Vector2(0.8, 0.8), 0.20)
	q._sticks(end, one, d, w)

## Straight, and so fast that one sees where it has been. The air is torn open round it.
func _throws(from: Vector2, end: Vector2, one: float, d: float) -> void:
	spear = Sprite2D.new()
	spear.texture = Db.tex("grand/varr_spear")
	var k := one * 2.46 / 840.0
	var a := (end - from).angle()
	spear.rotation = a
	spear.scale = Vector2(k, k if d > 0 else -k)
	spear.offset = Vector2(-840 * 0.5, 0) # it is held by its point
	spear.position = from
	add_child(spear)
	spear.create_tween().tween_property(spear, "position", end, 0.10)
	var go := (end - from).normalized()
	var side := go.orthogonal()
	Blow.claws(battle, from - go * 60, end + go * 60, 1, 0.0, Color(0.80, 1.0, 0.80, 0.9), 120.0, 0.0, 0.36)
	Blow.claws(battle, from - go * 30, end + go * 90, 1, 0.0, Color(1, 1, 1, 1), 46.0, 0.0, 0.42)
	for i in 5: # rings of air, one behind the other
		var p := from.lerp(end, 0.12 + 0.19 * i)
		battle._later(0.018 * i, func():
			if battle.skipping: return
			var l := Line2D.new()
			l.width = 9.0
			l.closed = true
			l.default_color = Color(0.86, 1.0, 0.88, 0.85)
			l.material = battle.fx._add
			for j in 40: l.add_point(go * cos(TAU * j / 40.0) * 26.0 + side * sin(TAU * j / 40.0) * 92.0)
			l.position = p
			battle.fx.add_child(l)
			var t := l.create_tween().set_parallel()
			t.tween_property(l, "scale", Vector2.ONE * (1.5 + 0.12 * i), 0.36).from(Vector2.ONE * 0.2).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			t.tween_property(l, "width", 0.5, 0.36)
			t.tween_property(l, "modulate:a", 0.0, 0.36)
			t.chain().tween_callback(l.queue_free))

## It stands in the floor behind them, and the floor breaks. Then the chain takes it back.
func _sticks(end: Vector2, one: float, d: float, w: float) -> void:
	var b := battle
	var v := boss
	await b.wait(0.03)
	if b.skipping: return queue_free()
	Blow.quake(b, end + Vector2(0, 20), 430.0, Color("e8ffd8"), 0.95)
	for i in 8: b._later(i * 0.014, func():
		if b.skipping: return
		var p := Vector2(end.x - (w + 160.0) * (1.0 - i / 8.0) * d, end.y + 36)
		Grand.rocks(b, p, 60, 2, 150.0)
		b._scrape(p, d, 1.0))
	var a := spear.rotation
	var t := spear.create_tween()
	for i in 6: t.tween_property(spear, "rotation", a + 0.045 * (1 if i % 2 else -1) * (1.0 - i / 6.0), 0.035)
	t.tween_property(spear, "rotation", a, 0.03)
	await Bodies._till(b, v, 3.36)
	if not b.skipping and not v.dead: Bodies._pass(v, v.home, 0.5, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	await Bodies._till(b, v, 3.98)
	if b.skipping or v.dead or not is_inside_tree():
		if is_inside_tree(): queue_free()
		Blow.rest(b, v)
		return
	slack = 0.0
	Sound.sfx("block", 0.0, 2.0)
	Sound.sfx("swing", 0.0, 2.0)
	b.fx.burst("rock", end, Color(0.42, 0.40, 0.36), 6, 260, 0.5, 0.5, 1200, true, 16, false)
	var hand := v.home + Vector2(0.45 * one * d, -one * 1.1)
	var back := spear.create_tween().set_parallel()
	back.tween_property(spear, "position", hand + Vector2(one * 0.8 * d, 0), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	create_tween().tween_property(self, "trap", v.home + Vector2(one * 0.5 * d, 0), 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await Bodies._till(b, v, 4.21)
	if is_inside_tree():
		if not b.skipping: Sound.sfx("block", 0.0, 1.0)
		queue_free()
	await Blow.close(b, v, 5.05)

func _process(_dt: float) -> void:
	if battle.skipping: return Blow.over(self)
	queue_redraw()

func _draw() -> void:
	if trap == Vector2.INF: return
	var d: float = battle._dir
	var one: float = boss.sprite.scale.y * float(boss.sprite.sheet.ppm)
	var hand := boss.position + Vector2(0.20 * one * d, -one * 0.62)
	_links(hand, trap, slack * 60.0)
	if spear and slack < 0.01: _links(hand, spear.position - Vector2.from_angle(spear.rotation) * one * 2.3, 0.0)
	_jaws(trap)

func _links(a: Vector2, z: Vector2, hang: float) -> void:
	var n := maxi(2, int(a.distance_to(z) / 13.0))
	var last := a
	for i in range(1, n + 1):
		var u := float(i) / n
		var p := a.lerp(z, u) + Vector2(0, sin(u * PI) * hang)
		p.y = minf(p.y, maxf(a.y, z.y) + 6.0)
		var way := (p - last)
		draw_set_transform(last + way * 0.5, way.angle(), Vector2.ONE)
		if i % 2: # flat, then on edge
			draw_arc(Vector2.ZERO, 5.4, 0, TAU, 12, Color(0.06, 0.05, 0.06), 5.2, true)
			draw_arc(Vector2.ZERO, 5.4, 0, TAU, 12, IRON, 2.6, true)
			draw_arc(Vector2.ZERO, 5.8, PI * 1.1, PI * 1.8, 6, IRON.lightened(0.55), 1.3, true)
		else:
			draw_line(Vector2(-8, 0), Vector2(8, 0), Color(0.06, 0.05, 0.06), 6.4, true)
			draw_line(Vector2(-7, 0), Vector2(7, 0), IRON.darkened(0.15), 3.4, true)
			draw_line(Vector2(-6, -1), Vector2(6, -1), IRON.lightened(0.45), 1.1, true)
		last = p
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Two toothed half hoops of old iron on a plate. Open they lie flat, shut they stand.
func _jaws(p: Vector2) -> void:
	var r := 62.0
	draw_set_transform(p, 0.0, Vector2.ONE)
	draw_colored_polygon(_oval(38, 13, Vector2(0, 4)), Color(0.05, 0.04, 0.05))
	draw_colored_polygon(_oval(33, 10, Vector2(0, 2)), IRON.darkened(0.45))
	for s in [-1.0, 1.0]: # far one first
		var up := Vector2(0, lerpf(-1.0, 0.36 * s, open)) # which way this half stands
		var hoop := PackedVector2Array()
		for i in 21:
			var a := PI * i / 20.0
			hoop.append(Vector2(cos(a) * r, 0) + up * sin(a) * r + Vector2(0, 2.0 * s * (1.0 - open)))
		draw_polyline(hoop, Color(0.05, 0.04, 0.05), 12.0, true)
		draw_polyline(hoop, IRON, 7.0, true)
		draw_polyline(hoop, IRON.lightened(0.45), 1.8, true)
		for i in range(2, 19, 2):
			var c := hoop[i]
			var tooth := Vector2(0, -19) if open > 0.5 else (Vector2(0, 6) - c).normalized() * 17.0
			var e := (hoop[i + 1] - hoop[i - 1]).normalized() * 5.0
			draw_colored_polygon(PackedVector2Array([c - e * 1.4, c + tooth * 1.18, c + e * 1.4]), Color(0.05, 0.04, 0.05))
			draw_colored_polygon(PackedVector2Array([c - e, c + tooth, c + e]), IRON.lightened(0.35))
	for s in [-1.0, 1.0]:
		draw_circle(Vector2(r * s, 0), 9.0, Color(0.05, 0.04, 0.05))
		draw_circle(Vector2(r * s, 0), 6.0, IRON.darkened(0.1))
		draw_circle(Vector2(r * s - 1.5, -2), 2.2, IRON.lightened(0.6))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func _oval(rx: float, ry: float, c: Vector2) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 20: o.append(c + Vector2(cos(TAU * i / 20.0) * rx, sin(TAU * i / 20.0) * ry))
	return o
