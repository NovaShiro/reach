class_name StruckOut
extends Node2D
## The Namekeeper, Nobody by That Name. He lets his pages go and finds them in it: their names stand before them. One stroke of the staff, as of a pen, through all of them;
## one across it, to be sure. They were never ink: it is the world he has cut. He forces the staff into the place where they cross and levers it open; what is written goes in first, and they are dragged after it;
## and then he brings the staff down, and it shuts on them.

const INK := Color("1a0c30")
const PALE := Color("cdb8ff")

class Letter extends Label:
	var from := Vector2.ZERO
	var who: UnitView
	var at := Vector2.ZERO

var battle: Control
var rift: ColorRect ## the cuts, once they are open
var age := 0.0
var strokes: Array = [] # each: a, z, u (how far), wide, on

static func strikes(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("04020a"), 0.50, Color(0.78, 0.70, 1.0))
	var line := Bosses._lined(foes, d)
	var s := StruckOut.new()
	s.battle = b
	b.fx.add_child(s)
	s.tree_exiting.connect(func(): if is_instance_valid(s.rift): s.rift.queue_free())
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
	# he puts the staff into the place where they cross
	await Bodies._till(b, v, 2.34)
	if b.skipping: return
	var c := f + Vector2(0, -165)
	b.cam(f.lerp(v.home, 0.40) + Vector2(0, -190), 1.04)
	Legends.veil(b, Color("010003"), 0.22, 0.5)
	await Bodies._till(b, v, 2.52)
	if b.skipping: return
	Sound.sfx("break", 0.0, 3.0)
	Sound.sfx("rip", 0.0, 4.0)
	b.shake(16)
	var size := Vector2(1900, 1060)
	var hole := Vfx.shade("rift", {"size": size, "one": Vector4(a.x - c.x, a.y - c.y, z.x - c.x, z.y - c.y), "two": Vector4(a.x - c.x, z.y - 30.0 - c.y, z.x - c.x, a.y + 70.0 - c.y)})
	var q := Vfx.quad(hole, size)
	q.position = c - size / 2
	b.back.add_child(q)
	s.rift = q
	s.create_tween().tween_method(func(u: float): for x: Dictionary in s.strokes: x.on = u, 1.0, 0.0, 0.16)
	for i in 7: b.fx.burst("spark", a.lerp(z, i / 6.0), PALE, 4, 380, 0.3, 0.5, 500, true, 14)
	var give := s.create_tween()
	give.tween_method(func(u: float): hole.set_shader_parameter("open", u), 0.02, 0.16, 0.12).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	give.tween_interval(0.10) # it does not want to
	give.tween_callback(func():
		if b.skipping: return
		Sound.sfx("land_dark", 0.0, 7.0)
		Sound.sfx("rip", 0.0, 8.0)
		Sound.sfx("wind", 0.0, 8.0)
		b.shake(30)
		Legends.blink(b, Color("b8a0ff"), 0.16, 0.14)
		b.cam(f.lerp(v.home, 0.34) + Vector2(0, -190), 0.99)
		s._splinters(c, 16, 420.0))
	give.tween_method(func(u: float): hole.set_shader_parameter("open", u), 0.16, 1.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	give.tween_method(func(u: float): hole.set_shader_parameter("open", 1.0 + 0.10 * u + 0.03 * sin(u * 40.0)), 0.0, 1.0, 0.60)
	s.create_tween().tween_method(func(u: float): hole.set_shader_parameter("pull", u), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for x: UnitView in line: if not x.dead: x.guard("root")
	await Bodies._till(b, v, 2.86)
	if b.skipping: return
	# what is written goes first
	for l: Letter in letters: if is_instance_valid(l):
		l.who = null
		var from: Vector2 = l.position - c
		var late := randf_range(0.0, 0.34)
		var t := l.create_tween()
		t.tween_method(func(u: float): l.position = c + from + Vector2(randf_range(-4, 4), randf_range(-4, 4)), 0.0, 1.0, maxf(0.02, late))
		t.tween_method(func(u: float):
			l.position = c + from.rotated(-2.4 * u) * (1.0 - u) - Vector2(8, 20) * u
			l.rotation = -3.4 * u
			l.scale = Vector2.ONE * (1.0 - 0.85 * u)
			l.modulate.a = 1.0 - smoothstep(0.8, 1.0, u), 0.0, 1.0, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(l.queue_free)
	# and they are dragged after it, on their heels
	for x: UnitView in line: if not x.dead and not x.thrown:
		Bodies._pass(x, Vector2(lerpf(x.home.x, c.x, 0.40), x.home.y), 0.66, Tween.TRANS_QUAD, Tween.EASE_IN)
		for i in 7: b._later(0.10 + i * 0.08, func():
			if b.skipping or x.dead: return
			b._scrape(x.position, signf(c.x - x.position.x), 0.5)
			var h: Vector2 = x.chest() + Vector2(randf_range(-40, 40), randf_range(-70, 60))
			var g: Sprite2D = b.fx.spr("glow", h, Color(PALE, 0.8), Vector2(0.8, 0.08), Vector2(0.2, 0.03), 0.22, (c - h).angle())
			g.create_tween().tween_property(g, "position", h.lerp(c, 0.85), 0.21).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))
	for i in 22: b._later(i * 0.030, func(): # pages, dust and stone, from everywhere
		if b.skipping: return
		var h := c + Vector2.from_angle(randf() * TAU) * Vector2(randf_range(420, 760), randf_range(180, 330))
		s._sucked(h, c, i % 3 == 0))
	b._later(0.30, func(): if not b.skipping: b.shake(14))
	await Bodies._till(b, v, 3.545)
	if b.skipping: return
	# shut
	v.sprite.trailing = true
	b._later(0.2, func(): v.sprite.trailing = false)
	Sound.sfx("swing", 0.0, 9.0)
	give.kill()
	s.create_tween().tween_method(func(u: float): hole.set_shader_parameter("open", u), 1.1, 0.0, 0.075).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(0.07)
	if b.skipping: return
	Legends.blink(b, Color("efe6ff"), 0.42, 0.14)
	Sound.sfx("crit", 0.0, 5.0)
	Sound.sfx("break", 0.0, 9.0)
	Sound.sfx("land_dark", 0.0, 9.0)
	b.cam(f.lerp(v.home, 0.24) + Vector2(0, -170), 1.03)
	hole.set_shader_parameter("pull", 0.0)
	# along both cuts, through whoever stands there
	Blow.cut(b, a, z, 150.0, Color(PALE, 1.0), 0.0, 0.42)
	Blow.cut(b, Vector2(a.x, z.y - 30.0), Vector2(z.x, a.y + 70.0), 150.0, Color(PALE, 1.0), 0.0, 0.42)
	Legends.light(b.fx, "shock", c, Vector2(1300, 620), Color("a080ff"), 0.45)
	s._splinters(c, 34, 900.0)
	b.fx.burst("smoke", c, Color(INK, 0.95), 26, 820, 0.6, 0.9, 60, true, 46, false)
	Blow.quake(b, f, w + 120.0, Color("a080ff"), 1.0)
	s.create_tween().tween_method(func(u: float): hole.set_shader_parameter("on", 1.0 - u), 0.0, 1.0, 0.7).set_delay(0.25) # the scar stays a moment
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

## Pieces of what the world was painted on.
func _splinters(c: Vector2, n: int, speed: float) -> void:
	for i in n:
		var p := Polygon2D.new()
		var r := randf_range(9, 34)
		var pts := PackedVector2Array()
		for q in 3 + i % 2: pts.append(Vector2.from_angle(TAU * q / (3.0 + i % 2) + randf_range(-0.5, 0.5)) * r * randf_range(0.5, 1.2))
		p.polygon = pts
		p.color = Color(0.10, 0.07, 0.17) if i % 3 else Color(0.62, 0.55, 0.85)
		var l := Line2D.new()
		l.points = pts
		l.closed = true
		l.width = 1.8
		l.default_color = Color(PALE, 0.9)
		p.add_child(l)
		var k := randf_range(-1.0, 1.0)
		p.position = c + Vector2(k * 420.0, k * 105.0 * (1.0 if i % 2 else -1.0))
		battle.fx.add_child(p)
		var way := Vector2.from_angle(randf() * TAU) * Vector2(1.0, 0.7) * speed * randf_range(0.35, 1.0)
		var from := p.position
		var spin := randf_range(-9, 9)
		var t := p.create_tween()
		t.tween_method(func(u: float):
			p.position = from + way * (1.0 - pow(1.0 - u, 2.0)) * 0.5 + Vector2(0, 240.0 * u * u)
			p.rotation = spin * u
			p.scale = Vector2(cos(u * 11.0 + i), 1.0)
			p.modulate.a = 1.0 - smoothstep(0.6, 1.0, u), 0.0, 1.0, randf_range(0.45, 0.85))
		t.tween_callback(p.queue_free)

## Something loose goes in.
func _sucked(from: Vector2, c: Vector2, page: bool) -> void:
	var p := Grand.put(battle.back, "page" if page else "rock_" + ["a", "b", "c"][randi() % 3], from, Vector2.ONE * 0.05)
	var k := (62.0 if page else randf_range(20, 46)) / float(p.texture.get_height())
	var spin := randf_range(-7, 7)
	var t := p.create_tween()
	t.tween_method(func(u: float):
		p.position = c + (from - c).rotated(-1.1 * u) * (1.0 - u)
		p.rotation = spin * u
		p.scale = Vector2.ONE * k * (1.0 - 0.8 * u)
		p.modulate = Color(0.6, 0.56, 0.66, minf(1.0, u * 6.0) * (1.0 - smoothstep(0.88, 1.0, u))), 0.0, 1.0, randf_range(0.34, 0.5)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(p.queue_free)

func _ends(v: UnitView) -> void:
	var b := battle
	await Bodies._till(b, v, 4.65)
	if is_inside_tree(): queue_free()
	await Blow.close(b, v, 5.40)

func _process(dt: float) -> void:
	if battle.skipping:
		if is_instance_valid(rift): rift.visible = false
		return Blow.over(self)
	for n in get_children():
		var l := n as Letter
		if l and l.who: l.position = l.who.position + l.from + l.at
	if is_instance_valid(rift):
		age += dt
		rift.material.set_shader_parameter("t", age)
	queue_redraw()

## A cut in the air: ragged at both edges, black, with a thin line of light along them.
func _draw() -> void:
	for s: Dictionary in strokes:
		if s.on <= 0.01: continue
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
				var none := Color(PALE, 0)
				draw_primitive([last[2], now[2], now[3]], [g, g, none], [])
				draw_primitive([last[2], now[3], last[3]], [g, none, none], [])
				var e := Color(PALE, 0.5 * s.on)
				draw_primitive([last[4], now[4], now[5]], [e, e, none], [])
				draw_primitive([last[4], now[5], last[5]], [e, none, none], [])
			last = now
