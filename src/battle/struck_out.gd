class_name StruckOut
extends Node2D
## The Namekeeper, Nobody by That Name. He lets his pages go and finds them in it: their names stand before them. One stroke of the staff, as of a pen, through all of them;
## one across it, to be sure. Then he holds out his hand, and closes it, and the names come to him.

const INK := Color("1a0c30")
const PALE := Color("cdb8ff")

class Letter extends Label:
	var from := Vector2.ZERO
	var who: UnitView
	var at := Vector2.ZERO

var battle: Control
var strokes: Array = [] # each: a, z, u (how far), wide, on

static func strikes(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("04020a"), 0.50, Color(0.78, 0.70, 1.0))
	var line := Bosses._lined(foes, d)
	var s := StruckOut.new()
	s.battle = b
	b.fx.add_child(s)
	b.cam(v.home + Vector2(50 * d, -one * 1.05), 1.32)
	Sound.sfx("paper", 0.0, 4.0)
	Sound.sfx("wind", 0.0, 0.0)
	# the pages go over to them
	for i in 18: b._later(0.10 + i * 0.035, func(): if not b.skipping: _page(b, v.home + Vector2(randf_range(-0.3, 0.5) * one * d, -one * randf_range(0.7, 1.7)), f + Vector2(randf_range(-0.7, 0.8) * w * d, -randf_range(20, 330)), one))
	Blow.guard(b, line, "brace", 0.04)
	await Bodies._till(b, v, 0.60)
	if b.skipping: return
	b.cam(f.lerp(v.home, 0.22) + Vector2(0, -180), 1.06)
	Sound.sfx("paper", 0.1, 2.0)
	var letters: Array = []
	for i in line.size(): if not line[i].dead: s._name(line[i], letters, 0.05 * i)
	var a := f + Vector2(-(w * 0.5 + 250.0) * d, -330)
	var z := f + Vector2((w * 0.5 + 230.0) * d, -20)
	for n in 2:
		await Bodies._till(b, v, [1.30, 1.98][n])
		if b.skipping: return
		v.sprite.trailing = true
		Sound.sfx("swing", 0.05, 7.0)
		Sound.sfx("rip", 0.05, 1.0 + 3.0 * n)
		if n == 0: s._stroke(a, z, 88.0)
		else: s._stroke(Vector2(a.x, z.y - 30.0), Vector2(z.x, a.y + 70.0), 104.0)
		await b.wait(0.07)
		if b.skipping: return
		Sound.sfx("dark", 0.0, 3.0)
		Sound.sfx("hit", 0.0, 3.0 + 2.0 * n)
		b.shake(17 + 7 * n)
		Blow.land(b, line, n, d, 0.5 + 0.2 * n, "brace", 0.05, 38.0 + 14.0 * n)
		for x: UnitView in line: if not x.dead: b.fx.burst("smoke", x.chest(), Color(INK, 0.85), 5, 260, 0.35, 0.6, 240, true, 26, false)
		b._later(0.2, func(): v.sprite.trailing = false)
	# his hand
	await Bodies._till(b, v, 2.38)
	if b.skipping: return
	var palm := v.home + Vector2(one * 0.72 * d, -one * 1.22)
	b.cam(v.home.lerp(f, 0.36) + Vector2(0, -one * 1.0), 1.12)
	Legends.veil(b, Color("010003"), 0.32, 0.35)
	Sound.sfx("dark", 0.0, 0.0)
	for x: UnitView in line: if not x.dead: x.guard("root")
	for l: Letter in letters: if is_instance_valid(l): # they tremble, they do not want to go
		var t := l.create_tween()
		for i in 8: t.tween_property(l, "at", Vector2(randf_range(-4, 4), randf_range(-4, 4)) + Vector2(-3.0 * i * d, 0), 0.055)
	await Bodies._till(b, v, 2.80)
	if b.skipping: return
	Sound.sfx("wind", 0.0, 8.0)
	Sound.sfx("summon", 0.0, 2.0)
	for l: Letter in letters: if is_instance_valid(l):
		l.who = null
		var t := l.create_tween()
		t.tween_property(l, "position", palm + Vector2(randf_range(-16, 16), randf_range(-24, 8)), randf_range(0.10, 0.17)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(l, "scale", Vector2(0.35, 0.35), 0.15)
		t.tween_callback(l.queue_free)
	for x: UnitView in line: if not x.dead: # and something of them comes along with it
		Bodies._drawn(b, x, x.chest(), PALE)
		for i in 5: b._later(i * 0.02, func():
			if b.skipping: return
			var q: Sprite2D = b.fx.spr("glow", x.chest() + Vector2(randf_range(-20, 20), randf_range(-50, 50)), Color(PALE, 0.8), Vector2(0.9, 0.10), Vector2(0.3, 0.03), 0.18, (palm - x.chest()).angle())
			q.create_tween().tween_property(q, "position", palm, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))
	await Bodies._till(b, v, 2.95)
	if b.skipping: return
	# shut
	b.cam(f.lerp(v.home, 0.24) + Vector2(0, -170), 1.02)
	Legends.blink(b, Color("e8dcff"), 0.26, 0.14)
	Sound.sfx("break", 0.0, 6.0)
	Sound.sfx("crit", 0.0, 3.0)
	Sound.sfx("land_dark", 0.0, 7.0)
	b.shake(42)
	b.fx.spr("spark", palm, Color.WHITE, Vector2(0.2, 0.2), Vector2(1.3, 1.3), 0.26)
	b.fx.burst("spark", palm, PALE, 22, 620, 0.35, 0.5, 300, true, 16)
	s._shuts(f + Vector2(0, -150))
	Blow.quake(b, f, w + 90.0, Color("a080ff"), 0.95)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "root"
		_hollow(b, x)
	s._ends(v)

## What is left for a moment: one's shape, with nobody in it.
static func _hollow(b: Control, x: UnitView) -> void:
	Bodies._ghost(b, x, Color(0.05, 0.03, 0.10, 0.9), 0.55)
	b.fx.burst("smoke", x.chest(), Color(INK, 0.9), 8, 300, 0.4, 0.8, -40, true, 34, false)

func _name(x: UnitView, letters: Array, late: float) -> void:
	var what := str(x.u.name).to_upper()
	var px := 38.0
	var font := ThemeDB.get_project_theme().default_font if ThemeDB.get_project_theme() else ThemeDB.fallback_font
	if font == null: font = ThemeDB.fallback_font
	var size := func(q: String) -> float: return font.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, int(px)).x
	var wide: float = size.call(what)
	for i in what.length():
		var l := Letter.new()
		l.text = what[i]
		l.add_theme_font_size_override("font_size", int(px))
		l.add_theme_color_override("font_color", Color("efe6ff"))
		l.add_theme_color_override("font_outline_color", Color("2a1050"))
		l.add_theme_constant_override("outline_size", 11)
		l.who = x
		l.from = Vector2(-wide * 0.5 + size.call(what.substr(0, i)), -x.tall * 0.62)
		l.position = x.position + l.from
		l.modulate.a = 0.0
		l.show_behind_parent = true # the ink goes over it
		l.add_theme_font_override("font", font)
		add_child(l)
		letters.append(l)
		var t := l.create_tween()
		t.tween_interval(maxf(0.001, late + 0.035 * i))
		t.tween_property(l, "modulate:a", 1.0, 0.10)

static func _page(b: Control, from: Vector2, to: Vector2, one: float) -> void:
	var p := Grand.put(b.fx, "page", from, Vector2.ONE * 0.05)
	var k := one * 0.30 / float(p.texture.get_height()) if p.texture else 0.1
	p.modulate = Color(0.72, 0.68, 0.72, 0.0)
	var spin := randf_range(-5.0, 5.0)
	var way := randf_range(60, 190)
	var t := p.create_tween()
	t.tween_method(func(u: float):
		var e := 1.0 - pow(1.0 - u, 2.2)
		p.position = from.lerp(to, e) + Vector2(0, -sin(u * PI) * way)
		p.rotation = spin * e + sin(u * 14.0) * 0.2
		p.scale = Vector2(k * cos(u * 11.0 + spin), k)
		p.modulate.a = minf(1.0, u * 8.0), 0.0, 1.0, randf_range(0.8, 1.2))
	t.tween_property(p, "position:y", to.y + 90.0, 1.3)
	t.parallel().tween_property(p, "rotation", spin + randf_range(-1.0, 1.0), 1.3)
	t.parallel().tween_property(p, "modulate:a", 0.0, 0.5).set_delay(0.8)
	t.tween_callback(p.queue_free)

func _stroke(a: Vector2, z: Vector2, wide: float) -> void:
	var s := {"a": a, "z": z, "wide": wide, "u": 0.0, "on": 1.0, "seed": randf() * 9.0}
	strokes.append(s)
	create_tween().tween_method(func(u: float): s.u = u, 0.0, 1.0, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	Blow.claws(battle, a, z, 1, 0.0, Color(PALE, 1.0), wide * 0.42, 0.0, 0.26)
	for i in 14: battle._later(i * 0.008, func():
		if battle.skipping: return
		battle.fx.burst("smoke", a.lerp(z, i / 13.0), Color(INK, 0.9), 2, 210, 0.22, 0.6, 500, true, 26, false))

## Everything that was written goes back into one point, and out.
func _shuts(to: Vector2) -> void:
	var from: Array = []
	for s: Dictionary in strokes: from.append([s.a, s.z])
	var t := create_tween()
	t.tween_method(func(u: float):
		for i in strokes.size():
			strokes[i].a = (from[i][0] as Vector2).lerp(to, u)
			strokes[i].z = (from[i][1] as Vector2).lerp(to, u)
			strokes[i].wide = lerpf(96.0, 190.0, u), 0.0, 1.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func():
		strokes.clear()
		if battle.skipping: return
		battle.fx.burst("smoke", to, Color(INK, 0.95), 18, 720, 0.6, 0.8, 200, true, 40, false)
		for i in 12: _page(battle, to, to + Vector2.from_angle(TAU * i / 12.0) * Vector2(randf_range(240, 460), randf_range(130, 240)), 200.0)
		for i in 9: Blow.claws(battle, to + Vector2.from_angle(TAU * i / 9.0 + 0.2) * 40.0, to + Vector2.from_angle(TAU * i / 9.0 + 0.2) * Vector2(520, 300), 1, 0.0, Color(PALE, 0.8), 22.0, 0.06, 0.34))

func _ends(v: UnitView) -> void:
	var b := battle
	await Bodies._till(b, v, 3.70)
	if is_inside_tree(): queue_free()
	await Blow.close(b, v, 4.80)

func _process(_dt: float) -> void:
	if battle.skipping: return Blow.over(self)
	for n in get_children():
		var l := n as Letter
		if l and l.who: l.position = l.who.position + l.from + l.at
	queue_redraw()

## A stroke of wet ink: ragged at both edges, thick where the pen was pressed, with bristles at the end, and a thin line of light where it is still wet.
func _draw() -> void:
	for s: Dictionary in strokes:
		var a: Vector2 = s.a
		var z: Vector2 = s.z
		var side := (z - a).orthogonal().normalized()
		var last := []
		var n := int(46 * s.u)
		for i in n + 1:
			var u := i / 46.0
			var body: float = s.wide * 0.5 * pow(sin(minf(1.0, u * 1.15 + 0.03) * PI * 0.92), 0.45)
			var up: float = body * (0.86 + 0.16 * sin(i * 1.9 + s.seed) + 0.10 * sin(i * 5.3))
			var low: float = body * (0.86 + 0.16 * sin(i * 2.3 - s.seed) + 0.10 * sin(i * 4.1))
			var p := a.lerp(z, u)
			var now := [p + side * up, p - side * low, p + side * up * 0.96, p + side * up * 0.58, p - side * low * 0.96, p - side * low * 0.74]
			if i:
				var c := Color(INK, 0.95 * s.on)
				draw_primitive([last[0], now[0], now[1]], [c, c, c], [])
				draw_primitive([last[0], now[1], last[1]], [c, c, c], [])
				var g := Color(PALE, 0.95 * s.on)
				draw_primitive([last[2], now[2], now[3]], [g, g, Color(PALE, 0)], [])
				draw_primitive([last[2], now[3], last[3]], [g, Color(PALE, 0), Color(PALE, 0)], [])
				var e := Color(PALE, 0.5 * s.on)
				draw_primitive([last[4], now[4], now[5]], [e, e, Color(PALE, 0)], [])
				draw_primitive([last[4], now[5], last[5]], [e, Color(PALE, 0), Color(PALE, 0)], [])
			last = now
