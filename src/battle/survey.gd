class_name Survey
extends Node2D
## The Mapmaker, Not to Scale. There is a wheel of spikes on one end of his staff and a spear on the other, and he is not as old as he looks. He comes on with the wheel dragging behind him, and rips it up through them;
## it goes round over his head and comes back flat, through all of them; both ways it went stay in the air, burning. Then he turns the staff over and drives the spear into the floor in front of them,
## the burning goes down after it, and the floor lets it out again under their feet.

const GOLD := Color("f0922c")
const PALE := Color("fff0cc")
const ASH := Color(0.40, 0.36, 0.32, 0.8)

class Scar extends Line2D: ## one burning way
	var m: ShaderMaterial
	var age := 0.0
	var loose := false
	func _process(dt: float) -> void:
		age += dt
		m.set_shader_parameter("t", age)

var battle: Control
var scars: Array = []

static func stamps(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("0b0805"), 0.40, Color(1.0, 0.82, 0.50))
	var line := Bosses._lined(foes, d)
	var s := Survey.new()
	s.battle = b
	b.fx.add_child(s)
	var stand := Vector2(Bodies._front(foes, d) - one * 1.45 * d, f.y + 12.0)
	b.cam(v.home.lerp(stand, 0.45) + Vector2(0, -one * 0.95), 1.26)
	await Bodies._till(b, v, 0.25)
	if b.skipping: return s.queue_free()
	# he comes, and the wheel comes after him
	Bodies._pass(v, stand, 0.78, Tween.TRANS_SINE, Tween.EASE_IN)
	Sound.sfx("rock", 0.0, 0.0)
	for i in 13: b._later(0.06 + i * 0.055, func():
		if b.skipping: return
		var p := Vector2(Blow.at(v, 2).x, v.position.y + 6.0)
		b._scrape(p, d, 0.35 + 0.05 * i)
		b.fx.burst("spark", p, GOLD, 3 + i / 3, 300 + 20 * i, 0.35, 0.4, 700, true, 10)
		if i % 4 == 1:
			Sound.sfx("block", 0.0, -3.0)
			b.shake(5)
		if i % 2 == 0: b.fx.burst("smoke", p, ASH, 2, 90, 0.5, 0.6, -20, true, 26, false))
	b._later(0.40, func(): if not b.skipping: Blow.guard(b, line, "brace", 0.04))
	await Bodies._till(b, v, 0.92)
	if b.skipping: return s.queue_free()
	b.cam(f.lerp(stand, 0.45) + Vector2(0, -175), 1.14)
	# up through them
	await Bodies._till(b, v, 1.16)
	if b.skipping: return s.queue_free()
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 9.0)
	Sound.sfx("rock", 0.0, 3.0)
	await Bodies._till(b, v, 1.235)
	if b.skipping: return s.queue_free()
	var far := absf(f.x - stand.x) + w * 0.02
	var hub := stand + Vector2(20.0 * d, -one * 0.80)
	var way := PackedVector2Array()
	for i in 33:
		var a := lerpf(deg_to_rad(82.0), deg_to_rad(-96.0), i / 32.0)
		way.append(hub + Vector2(cos(a) * far * d, sin(a) * one * (0.80 if a > 0.0 else 0.86)))
	s._burns(way, 230.0, 0.13, d > 0.0)
	Sound.sfx("heavy", 0.0, 6.0)
	Sound.sfx("fire", 0.0, 5.0)
	Sound.sfx("blades", 0.0, 2.0)
	b.shake(28)
	_rip(b, Vector2(stand.x + one * 0.8 * d, f.y + 10.0), d, w + 120.0)
	Blow.land(b, line, 0, d, 0.75, "brace", 0.06, 52.0)
	_sparks(b, line, 9)
	b._later(0.16, func(): v.sprite.trailing = false)
	# round, and through all of them
	await Bodies._till(b, v, 1.80)
	if b.skipping: return s.queue_free()
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 11.0)
	Bodies._pass(v, stand + Vector2(one * 0.35 * d, 0), 0.16, Tween.TRANS_EXPO, Tween.EASE_OUT)
	b._scrape(stand, d, 0.8)
	await Bodies._till(b, v, 1.885)
	if b.skipping: return s.queue_free()
	way = PackedVector2Array()
	for i in 37:
		var a := lerpf(deg_to_rad(112.0), deg_to_rad(-92.0), i / 36.0)
		way.append(stand + Vector2(one * 0.35 * d, -one * 0.62) + Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.55) * (far + w * 0.45) * d, sin(a) * 150.0 - cos(a) * 20.0))
	s._burns(way, 170.0, 0.14, d < 0.0)
	Sound.sfx("heavy", 0.0, 9.0)
	Sound.sfx("fire", 0.0, 7.0)
	Sound.sfx("hit", 0.0, 6.0)
	b.shake(38)
	Legends.blink(b, Color("ffe0a8"), 0.14, 0.10)
	Blow.land(b, line, 1, d, 1.0, "brace", 0.08, 66.0)
	_sparks(b, line, 14)
	for x: UnitView in line: if not x.dead: Grand.rocks(b, x.home, 60, 1, 120.0)
	b._later(0.18, func(): v.sprite.trailing = false)
	# the other end
	await Bodies._till(b, v, 2.32)
	if b.skipping: return s.queue_free()
	var at := stand + Vector2(one * 0.95 * d, 4)
	b.cam(at + Vector2(0, -one * 1.15), 1.30)
	Legends.veil(b, Color("040200"), 0.26, 0.35)
	Sound.sfx("blades", 0.0, -2.0)
	b._later(0.22, func(): # the spear catches the light
		if b.skipping: return
		Sound.sfx("light", 0.0, 0.0)
		b.fx.spr("spark", Blow.at(v, 0), Color.WHITE, Vector2(0.10, 0.10), Vector2(0.9, 0.9), 0.30))
	for x: UnitView in line: if not x.dead: x.guard("root")
	await Bodies._till(b, v, 2.79)
	if b.skipping: return s.queue_free()
	Sound.sfx("swing", 0.0, 10.0)
	await Bodies._till(b, v, 2.86)
	if b.skipping: return s.queue_free()
	at = Vector2(Blow.at(v, 0).x, stand.y + 2.0)
	Sound.sfx("heavy", 0.0, 9.0)
	Sound.sfx("break", 0.0, 3.0)
	b.shake(30)
	Legends.blink(b, Color("ffe8bc"), 0.18, 0.10)
	Grand.crater(b, at, 300.0, Color(GOLD, 0.7), 2.0, Color(0.72, 0.62, 0.52))
	Grand.rocks(b, at, 110, 8, 230.0)
	b.fx.spr("spark", at + Vector2(0, -16), Color.WHITE, Vector2(0.3, 0.2), Vector2(1.7, 0.7), 0.22)
	s._down(at) # what still burns in the air goes in after it
	s._cracks(at, f, w, d)
	b.cam(f.lerp(stand, 0.24) + Vector2(0, -215), 1.0)
	# one breath: it is under them
	b._later(0.12, func():
		if b.skipping: return
		Sound.sfx("rock", 0.0, 6.0)
		b.shake(12)
		for x: UnitView in line: if not x.dead:
			b.fx.burst("rock", x.home, Color(0.40, 0.36, 0.32), 3, 130, 0.5, 0.5, 700, true, 10, false))
	await Bodies._till(b, v, 3.20)
	if b.skipping: return s.queue_free()
	Legends.blink(b, Color("fff0cc"), 0.46, 0.16)
	Sound.sfx("crit", 0.0, 6.0)
	Sound.sfx("land_fire", 0.0, 9.0)
	Sound.sfx("break", 0.0, 9.0)
	Sound.sfx("ult", 0.0, 3.0)
	b.shake(56)
	s._bursts(b.back, f + Vector2(0, 34), Vector2(w * 1.75 + 620.0, 900), 0.0)
	s._bursts(b.fx, f + Vector2(0, 92), Vector2(w * 1.35 + 420.0, 560), 1.0)
	Blow.quake(b, f + Vector2(0, 12), w + 260.0, GOLD, 1.3)
	for i in 24: b._later(i * 0.022, func():
		if b.skipping: return
		var p := f + Vector2(randf_range(-0.75, 0.75) * (w + 120.0), randf_range(-60, 60))
		b.fx.burst("spark", p, GOLD if i % 2 else PALE, 5, randf_range(500, 1100), 0.8, 0.6, 900, true, 18)
		if i % 4 == 0: Grand.rocks(b, p, 80, 2, randf_range(260, 460)))
	b._later(0.30, func(): if not b.skipping: b.shake(26))
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "root" # from below
	s._ends(v, f, w)

func _ends(v: UnitView, f: Vector2, w: float) -> void:
	var b := battle
	for i in 30: b._later(0.5 + i * 0.05, func(): # embers, for a while
		if b.skipping: return
		var p := f + Vector2(randf_range(-0.9, 0.9) * w, randf_range(-20, 40))
		var g: Sprite2D = b.fx.spr("glow", p, Color(GOLD, 0.9), Vector2(0.10, 0.10), Vector2(0.03, 0.03), 1.2)
		g.create_tween().tween_property(g, "position", p + Vector2(randf_range(-60, 60), -randf_range(160, 420)), 1.2))
	await Bodies._till(b, v, 4.25)
	if is_inside_tree(): queue_free()
	if not b.skipping and not v.dead: Bodies._pass(v, v.home, 0.85, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	await Blow.close(b, v, 5.25)

func _burns(way: PackedVector2Array, wide: float, dur: float, other: bool) -> void:
	var l := Scar.new()
	l.m = Vfx.shade("sunscar", {"seed": randf(), "turn": 1.0 if other else 0.0})
	l.material = l.m
	l.texture = Db.tex("fx/noise")
	l.texture_mode = Line2D.LINE_TEXTURE_STRETCH
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	l.width = wide
	l.points = way
	add_child(l)
	scars.append(l)
	var t := l.create_tween()
	t.tween_method(func(u: float): l.m.set_shader_parameter("drawn", u * 1.18), 0.0, 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_method(func(u: float): l.m.set_shader_parameter("heat", u), 1.0, 0.62, 0.55)
	t.tween_method(func(u: float): l.m.set_shader_parameter("heat", u), 0.62, 0.42, 1.2)
	for i in 12: battle._later(dur * i / 12.0, func(): # and sheds
		if not battle.skipping: battle.fx.burst("spark", way[int(i / 12.0 * (way.size() - 1))], GOLD, 4, 420, 0.5, 0.45, 800, true, 14))

func _down(to: Vector2) -> void:
	for l: Scar in scars:
		var from := l.points
		var t := l.create_tween()
		t.tween_method(func(u: float):
			var p := PackedVector2Array()
			for i in from.size():
				var k := clampf(u * 1.5 - 0.5 * i / from.size(), 0.0, 1.0)
				p.append(from[i].lerp(to, k * k))
			l.points = p
			l.width = 200.0 * (1.0 - 0.75 * u)
			l.m.set_shader_parameter("heat", 0.4 + 0.6 * u), 0.0, 1.0, 0.15)
		t.tween_callback(l.queue_free)
	scars.clear()

## From the spear the floor comes apart, towards them and in under them.
func _cracks(at: Vector2, f: Vector2, w: float, d: float) -> void:
	for i in 9:
		var to := f + Vector2((randf_range(0.1, 0.75) * w + 40.0) * d, lerpf(-78.0, 96.0, i / 8.0))
		if i % 3 == 2: to = f + Vector2(randf_range(-0.4, 0.1) * w * d, lerpf(-90.0, 110.0, i / 8.0))
		var way := PackedVector2Array()
		for q in 15:
			var u := q / 14.0
			way.append(at.lerp(to, u) + Vector2(randf_range(-14, 14), randf_range(-9, 9) + sin(u * PI) * lerpf(-26.0, 26.0, i / 8.0)) * minf(1.0, u * 4.0))
		for s: Line2D in Bodies._scar(battle, 0.7 + 0.5 * randf(), 1.5, Color(0.95, 0.42, 0.08, 0.75), Color(1.0, 0.86, 0.52, 0.95)):
			s.create_tween().tween_method(func(u: float): s.points = way.slice(0, maxi(2, int(ceilf(u * way.size())))), 0.0, 1.0, 0.22)
	for i in 6: battle._later(i * 0.035, func():
		if not battle.skipping: battle.fx.burst("spark", at.lerp(f + Vector2(w * 0.5 * d, 0), i / 5.0), GOLD, 5, 340, 0.35, 0.4, 700, true, 12))

func _bursts(host: Node, foot: Vector2, size: Vector2, thin: float) -> void:
	var m := Vfx.shade("sunburst", {"seed": randf(), "thin": thin})
	var q := Vfx.quad(m, size)
	q.position = foot - Vector2(size.x / 2, size.y * 0.985)
	host.add_child(q)
	var t := q.create_tween().set_parallel()
	t.tween_method(func(u: float): m.set_shader_parameter("t", u), 0.0, 1.25, 1.25)
	t.tween_method(func(u: float): m.set_shader_parameter("rise", u), 0.05, 1.0, 0.17).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.tween_method(func(u: float): m.set_shader_parameter("power", u), 1.0, 0.0, 0.80).set_delay(0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(q.queue_free)

## The floor is torn open the way the wheel went.
static func _rip(b: Control, from: Vector2, d: float, l: float) -> void:
	for i in 8: b._later(i * 0.012, func():
		if b.skipping: return
		var p := from + Vector2(l * 0.5 * i / 7.0 * d, 0)
		Grand.rocks(b, p, 50, 2, 190.0 - 12.0 * i)
		b.fx.burst("smoke", p, ASH, 2, 200, 0.5, 0.7, -60, true, 34, false))

static func _sparks(b: Control, line: Array, n: int) -> void:
	for x: UnitView in line: if not x.dead: b.fx.burst("spark", x.shield(), GOLD, n, 620, 0.4, 0.45, 900, true, 16)

func _process(_dt: float) -> void:
	if battle.skipping: Blow.over(self)
