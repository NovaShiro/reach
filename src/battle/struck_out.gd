class_name StruckOut
extends Node2D
## The Namekeeper, Nobody by That Name. He lets his pages go and finds them in it: their names stand before them. One stroke of the staff, as of a pen, through all of them;
## one across it, to be sure. The ink is still wet: he hooks the staff into it, it runs round them like a line, and he hauls it in with all of him. It takes the names, and it takes them off their feet.

const INK := Color("1a0c30")
const PALE := Color("cdb8ff")

class Letter extends Label:
	var from := Vector2.ZERO
	var who: UnitView
	var at := Vector2.ZERO

var battle: Control
var boss: UnitView
var mid := Vector2.ZERO ## the middle of the noose
var rx := 200.0
var flow := 0.0 ## from two strokes in the air to two loops round them
var tight := 0.0
var haul := 0.0
var behind: Node2D ## the part of the loops that is behind them
var strokes: Array = [] # each: a, z, u (how far), wide, on

static func strikes(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("04020a"), 0.50, Color(0.78, 0.70, 1.0))
	var line := Bosses._lined(foes, d)
	var s := StruckOut.new()
	s.battle = b
	b.fx.add_child(s)
	s.behind = Node2D.new()
	b.back.add_child(s.behind)
	s.behind.draw.connect(func(): s._ink(s.behind, true))
	s.tree_exiting.connect(func(): if is_instance_valid(s.behind): s.behind.queue_free())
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
	# the ink is still wet. It lets go of the air and runs round them, and the end of it is on his staff
	await Bodies._till(b, v, 2.30)
	if b.skipping: return
	s.boss = v
	s.mid = f + Vector2(0, -92)
	s.rx = w * 0.5 + 92.0
	s.create_tween().tween_property(s, "flow", 1.0, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Sound.sfx("water", 0.0, 0.0)
	b.cam(f.lerp(v.home, 0.42) + Vector2(0, -190), 1.02)
	Legends.veil(b, Color("010003"), 0.26, 0.5)
	for x: UnitView in line: if not x.dead: x.guard("root")
	await Bodies._till(b, v, 2.72)
	if b.skipping: return
	# tight
	s.create_tween().tween_property(s, "tight", 1.0, 0.09).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	Sound.sfx("block", 0.0, 4.0)
	Sound.sfx("rip", 0.0, 2.0)
	b.shake(14)
	for x: UnitView in line: if not x.dead:
		Bodies._pass(x, Vector2(lerpf(x.position.x, f.x, 0.16), x.home.y), 0.09, Tween.TRANS_EXPO, Tween.EASE_OUT)
		b.fx.burst("smoke", x.chest(), Color(INK, 0.9), 4, 240, 0.3, 0.6, 300, true, 24, false)
	for l: Letter in letters: if is_instance_valid(l): # they do not want to go
		var t := l.create_tween()
		for i in 5: t.tween_property(l, "at", Vector2(randf_range(-6, 6), randf_range(-5, 5)) + Vector2(-5.0 * i * d, 0), 0.05)
	await Bodies._till(b, v, 2.965)
	if b.skipping: return
	# and in
	v.sprite.trailing = true
	b._later(0.22, func(): v.sprite.trailing = false)
	Sound.sfx("swing", 0.0, 9.0)
	Sound.sfx("break", 0.0, 5.0)
	Sound.sfx("crit", 0.0, 3.0)
	Sound.sfx("rip", 0.0, 8.0)
	b.shake(36)
	Legends.blink(b, Color("e8dcff"), 0.22, 0.10)
	b.cam(v.home.lerp(f, 0.50) + Vector2(0, -180), 0.98)
	s.create_tween().tween_property(s, "haul", 1.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var tip := func() -> Vector2: return Blow.at(v, 0)
	for l: Letter in letters: if is_instance_valid(l): # torn out: they fly as large as they were, and only his staff ends them
		l.who = null
		var from: Vector2 = l.position
		var late := randf_range(0.0, 0.09)
		var bow := randf_range(-90, 60)
		var spin := randf_range(-1.6, 1.6)
		var t := l.create_tween()
		t.tween_interval(maxf(0.001, late))
		t.tween_method(func(u: float):
			l.position = from.lerp(tip.call() + Vector2(-14, -20), u) + Vector2(0, bow * sin(u * PI))
			l.rotation = spin * u
			l.scale = Vector2.ONE * (1.0 + 0.5 * sin(u * PI) - 0.5 * u * u), 0.0, 1.0, randf_range(0.26, 0.34)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(l.queue_free)
	for x: UnitView in line: if not x.dead:
		x.flash()
		_hollow(b, x)
		x.drag = -d * clampf(absf(x.home.x - v.home.x) * 0.32, 100.0, 180.0)
		for i in 4: b._later(0.03 + i * 0.045, func(): if not b.skipping: b._scrape(x.position, -d, 0.9))
	Blow.claws(b, f + Vector2((w * 0.5 + 120.0) * d, -60), v.home + Vector2(360.0 * d, -110), 1, 0.0, Color(PALE, 0.95), 40.0, 0.05, 0.26)
	b._later(0.31, func(): # they come down, one heap, where he has dragged them
		if b.skipping: return
		b.shake(26)
		Blow.quake(b, f + Vector2(-140.0 * d, 0), w + 60.0, Color("a080ff"), 0.85))
	b._later(0.34, func(): # and he has them
		if b.skipping: return
		var p: Vector2 = tip.call()
		Sound.sfx("land_dark", 0.0, 6.0)
		b.fx.spr("spark", p, Color.WHITE, Vector2(0.2, 0.2), Vector2(1.5, 1.5), 0.30)
		b.fx.burst("spark", p, PALE, 24, 560, 0.4, 0.5, 300, true, 16)
		b.fx.burst("smoke", p, Color(INK, 0.95), 14, 420, 0.6, 0.8, -60, true, 40, false)
		for i in 9: _page(b, p, p + Vector2.from_angle(TAU * i / 9.0) * Vector2(randf_range(120, 260), randf_range(90, 200)), one))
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

func _ends(v: UnitView) -> void:
	var b := battle
	await Bodies._till(b, v, 3.70)
	if is_inside_tree(): queue_free()
	await Blow.close(b, v, 4.80)

func _process(_dt: float) -> void:
	if battle.skipping:
		behind.visible = false
		return Blow.over(self)
	for n in get_children():
		var l := n as Letter
		if l and l.who: l.position = l.who.position + l.from + l.at
	queue_redraw()
	behind.queue_redraw()

## Where the ink is: stroke i, at u along it. x, y; z: how wide; w: 1 when it lies behind them.
func _way(s: Dictionary, i: int, u: float) -> Vector4:
	var a: Vector2 = s.a
	var z: Vector2 = s.z
	var body: float = s.wide * 0.5 * pow(sin(minf(1.0, u * 1.15 + 0.03) * PI * 0.92), 0.45)
	var p := a.lerp(z, u)
	if flow <= 0.0: return Vector4(p.x, p.y, body, 0.0)
	var tip: Vector2 = Blow.at(boss, 0)
	var near := signf(boss.home.x - mid.x)
	var c := mid + Vector2(0, -46.0 + 92.0 * i)
	c = c.lerp(tip, haul)
	var r := Vector2(rx * lerpf(1.0, 0.80, tight), (66.0 - 10.0 * i) * lerpf(1.0, 0.72, tight)) * (1.0 - haul * 0.96)
	var q := Vector2.ZERO
	var back := 0.0
	if u < 0.30: # from the staff to them: it hangs until it is pulled
		var on := c + Vector2(r.x * near, 0)
		var k := u / 0.30
		q = tip.lerp(on, k) + Vector2(0, sin(k * PI) * (14.0 + 22.0 * i) * (1.0 - tight))
	else:
		var w := (u - 0.30) / 0.70 * TAU * 1.04 * (1.0 if i else -1.0)
		q = c + Vector2(cos(w) * near * r.x, sin(w) * r.y + cos(w) * near * r.x * (0.10 if i else -0.12) - near * r.x * (0.10 if i else -0.12) * 1.0)
		back = 1.0 if sin(w) < 0.0 and flow > 0.45 else 0.0
	var e := smoothstep(0.0, 1.0, clampf(flow * 1.6 - u * 0.6, 0.0, 1.0)) # the end at the staff goes first
	p = p.lerp(q, e) + Vector2(0, sin(u * PI) * 60.0 * sin(e * PI)) # it sags as it lets go of the air
	var thin := (21.0 + 7.0 * sin(u * 31.0 + s.seed + flow * 5.0)) * lerpf(1.0, 0.78, tight) * (1.0 + 0.5 * sin(haul * PI))
	return Vector4(p.x, p.y, lerpf(body, thin, e), back)

func _draw() -> void: _ink(self, false)

## Wet ink: ragged at both edges, thick where the pen was pressed, and a thin line of light where it is still wet.
func _ink(on: Node2D, back: bool) -> void:
	if haul >= 1.0: return
	for m in strokes.size():
		var s: Dictionary = strokes[m]
		var last := []
		var parts := 64
		var n := int(parts * s.u)
		var pts: Array = []
		for i in n + 1: pts.append(_way(s, m, i / float(parts)))
		for i in pts.size():
			var here: Vector4 = pts[i]
			var p := Vector2(here.x, here.y)
			var x: Vector4 = pts[mini(i + 1, pts.size() - 1)]
			var y: Vector4 = pts[maxi(i - 1, 0)]
			var side := Vector2(x.x - y.x, x.y - y.y).orthogonal().normalized()
			if side == Vector2.ZERO: side = Vector2.UP
			var up: float = here.z * (0.86 + 0.16 * sin(i * 1.9 + s.seed) + 0.10 * sin(i * 5.3))
			var low: float = here.z * (0.86 + 0.16 * sin(i * 2.3 - s.seed) + 0.10 * sin(i * 4.1))
			var now := [p + side * up, p - side * low, p + side * up * 0.96, p + side * up * 0.58, p - side * low * 0.96, p - side * low * 0.74]
			if i and (here.w > 0.5) == back:
				var c := Color(INK, 0.97 * s.on)
				_tri(on, last[0], now[0], now[1], c, c, c)
				_tri(on, last[0], now[1], last[1], c, c, c)
				var g := Color(PALE, 0.95 * s.on * (0.55 if back else 1.0))
				var none := Color(PALE, 0)
				_tri(on, last[2], now[2], now[3], g, g, none)
				_tri(on, last[2], now[3], last[3], g, none, none)
				var e := Color(PALE, 0.5 * s.on)
				_tri(on, last[4], now[4], now[5], e, e, none)
				_tri(on, last[4], now[5], last[5], e, none, none)
			last = now

static func _tri(on: Node2D, a: Vector2, b: Vector2, c: Vector2, x: Color, y: Color, z: Color) -> void: on.draw_primitive([a, b, c], [x, y, z], [])
