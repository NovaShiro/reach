class_name Felled
## Commander Skarn, Down to the Bone. He does not fight them, he fells them, as one fells a tree: he walks up, one stroke into the cut from this side, one from that side,
## both into the same place, and when it is open to the bone he sets his feet and goes through. They fall the way he wants them to fall.

const STEEL := Color("ffe6c8")
const ASH := Color(0.46, 0.43, 0.42, 0.75)

static func fells(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("0b0706"), 0.42, Color(1.0, 0.86, 0.70))
	var line := Bosses._lined(foes, d)
	var stand := Vector2(Bodies._front(foes, d) - one * 1.55 * d, f.y + 10.0)
	var notch := Vector2(Bodies._front(foes, d) + 10.0 * d, f.y + 14.0) # where both of them go in
	b.cam(v.home.lerp(stand, 0.5) + Vector2(0, -one * 1.05), 1.26)
	await Bodies._till(b, v, 0.25)
	if b.skipping: return
	Bodies._pass(v, stand, 0.66, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	for i in 2: b._later([0.20, 0.52][i], func(): # two steps, and one hears what he weighs
		if b.skipping: return
		Sound.sfx("block", 0.0, -1.0)
		b.shake(5)
		b.fx.burst("smoke", v.position, ASH, 5, 120, 0.5, 0.5, -20, true, 26, false))
	b._later(0.45, func(): if not b.skipping: Blow.guard(b, line, "brace", 0.04))
	await Bodies._till(b, v, 0.98)
	if b.skipping: return
	b.cam(f.lerp(stand, 0.45) + Vector2(0, -165), 1.16)
	for n in 2:
		await Bodies._till(b, v, [1.17, 1.83][n])
		if b.skipping: return
		v.sprite.trailing = true
		Sound.sfx("swing", 0.05, 7.0 + n)
		await Bodies._till(b, v, [1.255, 1.92][n])
		if b.skipping: return
		var up := -1.0 if n == 0 else 1.0 # from behind it, then from before it
		var top := notch + Vector2(-120.0 * d, -300.0 + 40.0 * up)
		Blow.claws(b, top, notch + Vector2((190.0 + w * 0.35) * d, 18.0 * up), 1, 0.0, Color(STEEL, 1.0), 92.0 + 18.0 * n, 0.20 * d * up, 0.26)
		Sound.sfx("heavy", 0.0, 4.0 + 2.0 * n)
		Sound.sfx("blades", 0.0, 2.0)
		Sound.sfx("rock", 0.0, 2.0 + 2.0 * n)
		b.shake(22 + 10 * n)
		Blow.land(b, line, n, d, 0.55 + 0.2 * n, "brace", 0.07, 44.0 + 14.0 * n)
		_wedge(b, notch, d, 150.0 + w * 0.55, up, 1.0 + 0.35 * n)
		_chips(b, notch, d, 7 + 4 * n)
		for x: UnitView in line: if not x.dead: b.fx.burst("spark", x.shield(), Color("ffd8a8"), 6, 520, 0.35, 0.40, 900, true, 14)
		b._later(0.14, func(): v.sprite.trailing = false)
	# it is open. He takes his time over the last one
	await Bodies._till(b, v, 2.16)
	if b.skipping: return
	b.cam(stand.lerp(f, 0.30) + Vector2(0, -one * 1.0), 1.30)
	Legends.veil(b, Color("060302"), 0.28, 0.35)
	Sound.sfx("rock", 0.0, -2.0)
	b._scrape(stand + Vector2(-20 * d, 4), -d, 0.5)
	for x: UnitView in line: if not x.dead: x.guard("root")
	await Bodies._till(b, v, 2.70)
	if b.skipping: return
	v.sprite.trailing = true
	Sound.sfx("swing", 0.0, 11.0)
	Bodies._pass(v, stand + Vector2(one * 0.42 * d, 0), 0.20, Tween.TRANS_EXPO, Tween.EASE_IN)
	b.cam(f + Vector2(-40 * d, -165), 1.06)
	await Bodies._till(b, v, 2.88)
	if b.skipping: return
	Legends.blink(b, Color("fff0dc"), 0.24, 0.12)
	Sound.sfx("crit", 0.0, 5.0)
	Sound.sfx("break", 0.0, 4.0)
	_through(b, notch, d, w)
	Blow.quake(b, f + Vector2(20 * d, 0), w + 120.0, Color("ffb070"), 1.1)
	_wedge(b, notch, d, w + 60.0, 0.0, 1.8)
	_chips(b, notch, d, 16)
	Grand.dust(b, f + Vector2(w * 0.35 * d, 0), w * 0.8, 5, 0.34, Color(0.36, 0.33, 0.33), 1.5)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "root"
	_ash(b, f, w)
	_leaves(b, v)

## The cut in the floor, from the front of them inwards: it stays, and each stroke makes it wider.
static func _wedge(b: Control, from: Vector2, d: float, l: float, side: float, k: float) -> void:
	var way := PackedVector2Array()
	for i in 13: way.append(from + Vector2((l * i / 12.0 - 40.0) * d, side * 16.0 * (i / 12.0) + randf_range(-5, 5)))
	for s: Line2D in Bodies._scar(b, k, 1.7, Color(0.62, 0.22, 0.08, 0.45), Color(0.95, 0.62, 0.36, 0.55)):
		s.create_tween().tween_method(func(u: float): s.points = way.slice(0, maxi(2, int(ceilf(u * way.size())))), 0.0, 1.0, 0.09)

## Out of a cut fly chips, back towards the one who made it.
static func _chips(b: Control, p: Vector2, d: float, n: int) -> void:
	for i in n:
		var s := Grand.put(b.fx, "rock_" + ["a", "b", "c"][i % 3], p + Vector2(randf_range(-20, 60) * d, randf_range(-10, 10)), Vector2(randf_range(0.10, 0.26), randf_range(0.05, 0.10)))
		var a := s.position
		var far := Vector2(randf_range(-260, 60) * d, randf_range(-20, 50))
		var up := randf_range(110, 330)
		var spin := randf_range(-9, 9)
		var t := s.create_tween()
		t.tween_method(func(u: float):
			s.position = a + far * u + Vector2(0, -4.0 * up * u * (1.0 - u))
			s.rotation = spin * u, 0.0, 1.0, randf_range(0.55, 0.85))
		t.tween_property(s, "modulate:a", 0.0, 0.25)
		t.tween_callback(s.queue_free)

## The last stroke: one flat edge through all of them at the height of the belt, heavy in the middle.
static func _through(b: Control, p: Vector2, d: float, w: float) -> void:
	var a := p + Vector2(-230.0 * d, -84.0)
	var z := p + Vector2((w + 420.0) * d, -112.0)
	Blow.claws(b, a, z, 1, 0.0, Color(0.95, 0.42, 0.18, 0.9), 150.0, 0.05 * d, 0.40)
	Blow.claws(b, a, z, 1, 0.0, Color(STEEL, 1.0), 74.0, 0.05 * d, 0.46)
	for i in 5: b._later(0.02 * i, func():
		if not b.skipping: Blow.claws(b, a + Vector2(80.0 * i * d, randf_range(-50, 60)), z + Vector2(randf_range(-120, 60) * d, randf_range(-120, 90)), 1, 0.0, Color(1.0, 0.78, 0.55, 0.7), 10.0, 0.03 * d, 0.34))

static func _ash(b: Control, f: Vector2, w: float) -> void:
	for i in 26: b._later(0.10 + i * 0.03, func():
		if b.skipping: return
		var p := f + Vector2(randf_range(-0.8, 0.9) * w, -randf_range(200, 420))
		var s: Sprite2D = b.fx.spr("glow", p, Color(0.62, 0.58, 0.56, 0.8), Vector2(0.10, 0.07), Vector2(0.06, 0.05), 1.5)
		s.create_tween().tween_property(s, "position", p + Vector2(randf_range(-70, 70), randf_range(180, 330)), 1.5))

static func _leaves(b: Control, v: UnitView) -> void:
	await b.wait(0.16)
	v.sprite.trailing = false
	await Bodies._till(b, v, 3.62)
	if not b.skipping and not v.dead: Bodies._pass(v, v.home, 0.85, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	await Blow.close(b, v, 4.60)
