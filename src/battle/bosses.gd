class_name Bosses
## The great blows of the bosses from chapter 2 on. Each has one idea, and it comes out of the boss's own body:
## what it holds, what it is made of, or what it does to a road.

const ALL := ["warden", "judge", "harvester", "goldcaptain", "failed", "orderking", "rootgate", "guardian", "hunter", "ashcommander", "forgedragon", "swallower", "champion", "deeplantern", "colossus", "lastangel", "second", "inquisitor", "namekeeper", "mapmaker", "lastwall"]
static func has(id: String) -> bool: return id.trim_suffix("_big") in ALL and id.ends_with("_big")

static func play(b: Control, id: String, v: UnitView, foes: Array) -> void:
	var f: Vector2 = b._middle(foes)
	var w := SpiritStrike.span(foes)
	match id.trim_suffix("_big"):
		"warden": await road(b, v, foes, f, w)
		"judge": await gavel(b, v, foes, f, w)
		"harvester": await harvest(b, v, foes, f, w)
		"goldcaptain": await ranks(b, v, foes, f, w)
		"failed": await person(b, v, foes, f, w)
		"orderking": await order(b, v, foes, f, w)
		"rootgate": await forest(b, v, foes, f, w)
		"guardian": await stampede(b, v, foes, f, w)
		"hunter": await saved(b, v, foes, f, w)
		"ashcommander": await bone(b, v, foes, f, w)
		"forgedragon": await forge(b, v, foes, f, w)
		"swallower": await harbours(b, v, foes, f, w)
		"champion": await watch(b, v, foes, f, w)
		"deeplantern": await heard(b, v, foes, f, w)
		"colossus": await glass(b, v, foes, f, w)
		"lastangel": await heaven(b, v, foes, f, w)
		"second": await oath(b, v, foes, f, w)
		"inquisitor": await question(b, v, foes, f, w)
		"namekeeper": await nobody(b, v, foes, f, w)
		"mapmaker": await scale(b, v, foes, f, w)
		"lastwall": await closed(b, v, foes, f, w)
	Legends.unveil(b)

# ---- shared pieces ----
## Dark air, a slow look at the whole field, and the boss begins to move.
static func _begin(b: Control, v: UnitView, f: Vector2, c: Color, a: float, anim := "cast", fps := 9.0, zoom := 0.95) -> void:
	Legends.veil(b, c, a * 0.78)
	b.cam(f.lerp(v.home, 0.3) + Vector2(0, -190), zoom)
	v.sprite.play(anim, fps, false)

## Something carved comes up through the floor, stays, and goes back down. foot is where it breaks through.
static func rise(b: Control, n: String, foot: Vector2, k: float, up: float, stay: float, o := {}) -> Painted:
	var tex := Db.tex("grand/" + n)
	var s := tex.get_size() / Painted.SHARP * k
	var hole := Control.new() # everything below the floor line stays hidden
	hole.clip_contents = true
	hole.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hole.size = Vector2(s.x * 1.5, s.y * 1.35)
	hole.position = foot - Vector2(hole.size.x / 2, hole.size.y)
	(b.fx if o.get("near", false) else b.back).add_child(hole)
	var stand := Vector2(hole.size.x / 2, hole.size.y - s.y / 2 + s.y * float(o.get("deep", 0.02)))
	var p := SpiritStrike.piece(hole, "/" + n, stand + Vector2(0, s.y), Vector2(k * (-1.0 if o.get("flip", false) else 1.0), k))
	p.modulate = o.get("tint", Color.WHITE)
	p.rotation = float(o.get("lean", 0.0))
	var t := p.create_tween()
	t.tween_interval(maxf(0.001, float(o.get("wait", 0.0))))
	t.tween_property(p, "position", stand, up).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(maxf(0.001, stay))
	if o.get("burst", false):
		t.tween_property(p, "modulate", Color(2.6, 2.6, 2.6, 0.0), 0.16)
	else: t.tween_property(p, "position", stand + Vector2(0, s.y * 1.05), 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(hole.queue_free)
	Legends.soon(b, float(o.get("wait", 0.0)), func(): _break(b, foot, s.x * 0.8, 3))
	return p

## The floor gives way in one place.
static func _break(b: Control, foot: Vector2, wide: float, n := 4) -> void:
	Grand.rocks(b, foot, wide, n, 110)
	b.fx.burst("smoke", foot, Color(0.42, 0.38, 0.4, 0.7), 5, 190, 0.7, 0.9, -40, true, wide * 0.25, false)

## Something carved flies from one point to another, and calls back when it lands.
static func fly(b: Control, n: String, from: Vector2, to: Vector2, k: Vector2, dur: float, wait: float, turn: float, land: Callable, o := {}) -> Painted:
	var p := SpiritStrike.piece(o.get("host", b.fx), "/" + n, from, k)
	p.rotation = turn
	var tint: Color = o.get("tint", Color.WHITE)
	p.modulate = Color(tint, 0.0) if wait > 0.0 else tint
	var t := p.create_tween()
	if wait > 0.0:
		t.tween_property(p, "modulate", tint, minf(0.12, wait))
		t.tween_interval(maxf(0.001, wait - 0.12))
	t.tween_property(p, "position", to, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func(): if not b.skipping: land.call())
	t.tween_interval(maxf(0.001, float(o.get("stay", 0.0))))
	t.tween_property(p, "modulate", Color(tint * 1.6, 0.0), float(o.get("fade", 0.18)))
	t.tween_callback(p.queue_free)
	return p

static func _nudge(x: UnitView, by: Vector2, there: float, back: float) -> void:
	x._stop()
	x._mv = x.create_tween()
	x._mv.tween_property(x, "position", x.home + by, there).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	x._mv.tween_property(x, "position", x.home, back).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)

## Everybody is struck at once: the ground answers under each of them.
static func _strike(b: Control, foes: Array, f: Vector2, c: Color, sound: String, wide := 340.0) -> void:
	Sound.sfx(sound)
	for x: UnitView in foes:
		x.flash()
		SpiritStrike.shock(b, x.home, wide, c, 0.65)
		b.fx.burst("spark", x.chest(), c.lightened(0.45), 12, 620, 0.7, 0.55, 700, true, 36)
	SpiritStrike.great_blow(b, f + Vector2(0, -110), c, 28.0)

static func _lined(foes: Array, d: float) -> Array:
	var l := foes.duplicate()
	l.sort_custom(func(p, q): return p.home.x * d < q.home.x * d)
	return l

static func _near(b: Control, p: Vector2, f: Vector2) -> Node: return b.fx if p.y > f.y else b.back

## Its ordinary skills: one small piece of the same body, for every enemy struck. how: it rises, drops, or flies across.
const OWN := {
	"warden": ["b_claw", "rise", 0.3, "a0c8ff"], "judge": ["b_hammer", "drop", 0.42, "b8a8ff"], "harvester": ["b_scythe", "across", 0.4, "ffd890"], "goldcaptain": ["b_lance", "drop", 0.5, "ffdf90"],
	"failed": ["b_spire", "rise", 0.36, "d8ecff"], "orderking": ["b_lance", "drop", 0.55, "ffe8b0"], "pageeater": ["b_claw", "rise", 0.32, "c8b0ff"], "rootgate": ["b_root", "rise", 0.42, "ffffff"],
	"guardian": ["b_root", "rise", 0.38, "c8b8ff"], "seer": ["b_skullhead", "across", 0.34, "d8b0ff"], "hunter": ["b_harpoon", "across", 0.42, "ffffff"], "ashcommander": ["b_axe", "drop", 0.42, "ffb890"],
	"forgedragon": ["b_claw", "rise", 0.42, "ffffff"], "swallower": ["b_tentacle", "rise", 0.42, "ffffff"], "champion": ["b_tentacle", "rise", 0.36, "b0f0ff"], "deeplantern": ["b_tentacle", "rise", 0.42, "a8c0e0"],
	"prisoner": ["b_claw", "rise", 0.44, "7098d0"], "colossus": ["b_slab", "drop", 0.42, "ffffff"], "lastangel": ["b_feather", "across", 0.62, "ffffff"], "schism": ["b_axe", "drop", 0.42, "c8b0ff"],
	"second": ["b_sword", "drop", 0.32, "c0d4ff"], "inquisitor": ["b_bell", "drop", 0.26, "c8b0a0"], "namekeeper": ["b_tomb", "rise", 0.34, "c0b8ff"], "mapmaker": ["b_crystal", "rise", 0.28, "ffe0b0"],
	"lastwall": ["b_wallpiece", "rise", 0.36, "ffffff"], "devourer": ["b_claw", "rise", 0.46, "8068c0"], "belfry": ["b_bell", "drop", 0.26, "b0a0c0"]}
## What a boss throws instead of plain light: a piece of itself, burning in its own colour. Returns the flight time.
static func throw(b: Control, v: UnitView, from: Vector2, to: Vector2) -> float:
	var o: Array = OWN[v.u.look]
	var n: String = {"b_harpoon": "b_harpoon", "b_feather": "b_feather", "b_spire": "b_shard", "b_scythe": "b_shard", "b_claw": "b_shard", "b_root": "b_shard", "b_tentacle": "b_shard"}.get(o[0], "b_skullhead")
	var head: bool = n == "b_skullhead"
	var d := signf(to.x - from.x)
	var dur := clampf(from.distance_to(to) / 1900.0, 0.14, 0.36)
	var c: Color = b._tone
	var mid := from.lerp(to, 0.5) + Vector2(0, randf_range(-130, -30))
	var path := func(u: float) -> Vector2: return from.lerp(mid, u).lerp(mid.lerp(to, u), u)
	Legends._ribbon(b.fx, path, 40, c, dur + 0.25, 0.0, 0.5)
	var s := Grand.put(b.fx, n, from, Vector2(-d if head else 1.0, 1.0) * 0.1)
	s.modulate = Color(o[3]).lightened(0.15)
	var t := s.create_tween()
	t.tween_method(func(u: float):
		var ahead: Vector2 = path.call(minf(1.0, u + 0.03)) - path.call(maxf(0.0, u - 0.03))
		s.rotation = clampf(ahead.angle() if d > 0 else wrapf(ahead.angle() - PI, -PI, PI), -0.7, 0.7) if head else ahead.angle()
		s.position = path.call(u)
		s.scale = Vector2(-d if head else 1.0, 1.0) * lerpf(0.1, 0.26 if head else 0.44, minf(1.0, u * 2.0)), 0.0, 1.0, dur)
	t.tween_property(s, "modulate:a", 0.0, 0.06)
	t.tween_callback(s.queue_free)
	return dur

static func small(b: Control, v: UnitView, foes: Array) -> void:
	if not OWN.has(v.u.look): return
	var o: Array = OWN[v.u.look]
	var d: float = b._dir
	var tint := Color(o[3])
	for x: UnitView in foes:
		if x.u.side == v.u.side: continue
		match o[1]:
			"rise":
				if o[0] in ["b_root", "b_claw", "b_tentacle"]: # they close in from both sides
					for q in 2: rise(b, o[0], x.home + Vector2([-66, 62][q], [18, -14][q]), o[2] * [0.72, 0.9][q], 0.1, 0.4, {"tint": tint.lightened(0.1), "near": q == 0, "flip": q == 1, "lean": [0.2, -0.2][q]})
				else: rise(b, o[0], x.home + Vector2(18 * d, -12), o[2], 0.1, 0.34, {"tint": tint, "flip": d > 0})
			"drop":
				var head: bool = o[0] in ["b_hammer", "b_axe"] # these fall head first
				var high: float = Db.tex("grand/" + o[0]).get_size().y / Painted.SHARP * o[2]
				var to: Vector2 = x.home + Vector2(26 * d, 8 - high * 0.46)
				fly(b, o[0], to + Vector2(-60 * d, -260), to, Vector2.ONE * o[2], 0.09, 0.0, (PI if head else 0.0) + 0.1 * d, func():
					_break(b, x.home, 150, 3)
					b.shake(8), {"tint": tint, "stay": 0.26, "host": b.back})
			"across":
				var way := Vector2(330 * d, 0)
				for i in 3 if o[0] == "b_feather" else 1:
					var at := x.chest() + Vector2(0, (i - 1) * 46 if o[0] == "b_feather" else 0)
					fly(b, o[0], at - way * (0.6 + i * 0.2), at + way * 0.5, Vector2(o[2] * (-d if o[0] in ["b_scythe", "b_skullhead"] else d), o[2]), 0.2, 0.0, 0.0, func(): pass, {"tint": tint, "fade": 0.12})

# ---- Warden: The Road That Ends ----
## His lantern opens. The people who followed it come out, pass through everyone on the road, and the road itself takes hold.
static func road(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("8cc4ff")
	var d: float = b._dir
	_begin(b, v, f, Color("02060e"), 0.76)
	var lamp := v.home + Vector2(86 * d, -v.tall * 0.86)
	Sound.sfx("dark")
	Legends.light(b.fx, "inhale", lamp, Vector2(340, 340), c, 0.55, {"power": 0.8})
	await b.wait(0.42)
	if b.skipping: return
	Legends.light(b.back, "nova", lamp, Vector2(560, 560), c, 0.6, {"strength": 0.7})
	Sound.sfx("wind")
	for i in 11: # those who followed the light
		var x: UnitView = foes[i % foes.size()]
		var a := lamp + Vector2(randf_range(-10, 10), randf_range(-10, 10))
		var bow := Vector2(randf_range(0.2, 0.6) * (x.home.x - a.x), randf_range(-260, 160))
		var s := Grand.put(b.fx, "b_skullhead", a, Vector2(0.02 * -d, 0.02))
		s.modulate = Color(0.7, 1.05, 1.7, 0.0)
		var past := x.chest() + Vector2(190 * d, randf_range(-60, 60))
		var path := func(u: float) -> Vector2: return a.bezier_interpolate(a + bow, x.chest() + Vector2(-160 * d, randf_range(-1, 1)), past, u)
		var t := s.create_tween()
		t.tween_interval(0.001 + i * 0.055)
		t.tween_property(s, "modulate:a", 0.85, 0.06)
		t.parallel().tween_method(func(u: float):
			var p: Vector2 = path.call(u)
			s.rotation = clampf((p - s.position).angle() - (0.0 if d > 0 else PI), -0.6, 0.6) if absf(p.x - s.position.x) > 2 else s.rotation
			s.position = p
			s.scale = Vector2(-d, 1.0) * lerpf(0.05, 0.32, minf(1.0, u * 2.0)), 0.0, 1.0, 0.62)
		t.parallel().tween_property(s, "modulate:a", 0.0, 0.16).set_delay(0.47)
		t.tween_callback(s.queue_free)
		Legends._ribbon(b.back, path, 44, c, 0.75, i * 0.055, 0.6)
		Legends.soon(b, i * 0.055 + 0.5, func():
			x.flash()
			Sound.sfx("hit", 0.2, -9.0))
	await b.wait(0.62)
	if b.skipping: return
	for i in foes.size(): # and the road takes hold
		var x: UnitView = foes[i]
		for q in 2: rise(b, "b_claw", x.home + Vector2([-78, 74][q], [16, -14][q]), 0.36 - 0.06 * q, 0.2, 0.36, {"near": q == 0, "flip": q == 1, "tint": Color(0.6, 0.85, 1.35), "wait": 0.04 * i + 0.05 * q, "lean": [0.22, -0.22][q]})
	await b.wait(0.46)
	if b.skipping: return
	for x: UnitView in foes: Later._press(x, 0.76, 0.1)
	await b.wait(0.1)
	if b.skipping: return
	_strike(b, foes, f, c, "land_dark")

# ---- Judge: Nobody Leaves With That Story ----
## Three knocks. Every time his arm comes down, so does the hammer over their heads, and each is larger than the last.
static func gavel(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("b09cff")
	var d: float = b._dir
	Legends.veil(b, Color("06040e"), 0.55)
	b.cam(f.lerp(v.home, 0.25) + Vector2(0, -200), 0.94)
	for i in 3:
		if b.skipping: return
		var k: float = [0.42, 0.58, 0.95][i]
		var p := f + Vector2([-0.24, 0.24, 0.0][i] * (w - 300), [22, -14, 10][i])
		var grip := p + Vector2(-640 * k * d, 0) # the end of the handle, in a hand nobody sees
		v.sprite.play("attack", 24.0 if i < 2 else 17.0, false, 2)
		var s := Grand.put(b.fx if i != 1 else b.back, "b_hammer", grip, Vector2.ONE * k)
		s.offset = Vector2(0, -430)
		s.rotation = -0.75 * d
		s.modulate = Color(1.1, 1.0, 1.35, 0.0)
		var pull: float = [0.2, 0.2, 0.32][i]
		var t := s.create_tween()
		t.tween_property(s, "modulate:a", 1.0, 0.1)
		t.parallel().tween_property(s, "rotation", -1.0 * d, pull).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "rotation", 1.36 * d, 0.13).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		t.tween_property(s, "rotation", 1.26 * d, 0.05)
		t.tween_interval(0.14 if i < 2 else 0.3)
		t.tween_property(s, "modulate:a", 0.0, 0.2)
		t.tween_callback(s.queue_free)
		Sound.sfx("wind", 0.1, -6.0)
		await b.wait(pull + 0.12)
		if b.skipping: return
		Grand.crater(b, p + Vector2(0, 6), [440.0, 580.0, maxf(760, w * 0.95)][i], c, 0.35 if i < 2 else 1.0)
		Grand.rocks(b, p, 400 * k + 160, 5 + i * 4, 170 + i * 90)
		SpiritStrike.shock(b, p, 640 * k + 260, c, 0.6)
		if i < 2:
			Sound.sfx("heavy", 0.0, -3.0)
			b.shake(12 + i * 6)
			for x: UnitView in foes:
				x.flash()
				Later._press(x, 0.9, 0.05)
			await b.wait(0.17)
	Grand.dust(b, f, w * 1.4, 6, 0.42, Color(0.72, 0.68, 0.8), 1.1)
	_strike(b, foes, f, c, "land_rock", 420)

# ---- The Harvester: Harvest Home ----
## It lifts both its reaping legs. A blade goes through the field one way, a blade comes back the other, and the field lies down.
static func harvest(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ffcf70")
	_begin(b, v, f, Color("0c0702"), 0.66, "attack", 13.0)
	Sound.sfx("roar", 0.0, -3.0)
	for x: UnitView in foes: # a field, for a moment
		for i in 9:
			var p := x.home + Vector2(randf_range(-110, 110), randf_range(-16, 20))
			b.fx.spr("spark", p, Color(1, 0.8, 0.4, 0.8), Vector2(0.2, 0.4), Vector2(0.24, 2.4), 0.9, 0.0, 0.0, randf() * 0.3)
	await b.wait(0.4)
	for i in 2:
		if b.skipping: return
		var way: float = b._dir * (1.0 if i == 0 else -1.0)
		var y := f.y + (30 if i == 0 else -14)
		var s := Grand.put(b.fx if i == 0 else b.back, "b_scythe", Vector2(f.x - way * (w * 0.32 + 190), y - 30), Vector2(-0.64 * way, 0.64))
		s.offset = Vector2(-60, -330)
		s.rotation = -0.1 * way
		var t := s.create_tween().set_parallel()
		t.tween_property(s, "position:x", f.x + way * (w * 0.1), 0.36).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(s, "rotation", 1.62 * way, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(s, "modulate", Color(1.7, 1.5, 1.2, 0.0), 0.16).set_delay(0.33)
		t.chain().tween_callback(s.queue_free)
		for q in 4: # the air it leaves behind
			var g := Grand.put(b.back, "b_scythe", s.position, s.scale)
			g.offset = s.offset
			g.modulate = Color(1.5, 1.1, 0.5, 0.0)
			var e := g.create_tween().set_parallel()
			var late := 0.03 + q * 0.026
			e.tween_property(g, "modulate:a", 0.3 - q * 0.06, 0.06).set_delay(late)
			e.tween_property(g, "position:x", f.x + way * (w * 0.1), 0.36).from(s.position.x).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_delay(late)
			e.tween_property(g, "rotation", 1.62 * way, 0.36).from(-0.1 * way).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(late)
			e.tween_property(g, "modulate:a", 0.0, 0.1).set_delay(late + 0.3)
			e.chain().tween_callback(g.queue_free)
		Sound.sfx("slash", 0.0, 2.0)
		Sound.sfx("wind", 0.0, -4.0)
		var line := _lined(foes, way)
		for q in line.size():
			var x: UnitView = line[q]
			Legends.soon(b, 0.12 + 0.16 * q / maxf(1, line.size() - 1), func():
				x.flash()
				_nudge(x, Vector2(26 * way, 0), 0.08, 0.3)
				var cut := x.home + Vector2(0, -x.tall * 0.3)
				Legends._scar(b, cut - Vector2(190 * way, -16), cut + Vector2(190 * way, -26), 8, 0.35)
				b.fx.burst("petal", cut, Color("e8b850"), 12, 460, 0.9, 0.5, 500, true, 50))
		b.shake(9)
		await b.wait(0.36)
		if i == 0: v.sprite.play("attack", 22.0, false, 4)
	if b.skipping: return
	var cut := f + Vector2(0, -60)
	Legends._scar(b, cut - Vector2(w * 0.62, 0), cut + Vector2(w * 0.62, 0), 16, 0.5)
	_strike(b, foes, f, c, "land_cut")

# ---- The Gold Captain: The King's Peace ----
## He brings down his halberd, and the king's guard answers from under the ground: rank after rank of blades, marching.
static func ranks(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ffd978")
	var d: float = b._dir
	_begin(b, v, f, Color("0a0602"), 0.64, "attack", 17.0)
	await b.wait(0.36)
	if b.skipping: return
	var from: float = v.home.x + 130 * d
	var to: float = f.x + (w * 0.5 - 90) * d
	SpiritStrike.shock(b, v.home + Vector2(110 * d, 0), 420, c, 0.6)
	b.shake(10)
	var n := 9
	for i in n:
		if b.skipping: return
		var x: float = lerpf(from, to, i / (n - 1.0))
		var end := i >= n - 4
		for q in 3:
			var p := Vector2(x + (q - 1.0) * 26 * d, f.y - 60 + q * 52 + 4)
			var s := rise(b, "b_lance", p, (0.62 if end else 0.46) * randf_range(0.94, 1.06), 0.1, 0.62 if end else 0.14, {"near": p.y > f.y + 12, "lean": PI + 0.16 * d, "tint": Color(1.1, 1.05, 0.95), "deep": 0.06, "burst": end})
			s.z_index = q
		Sound.sfx("block", 0.1, -8.0)
		b.shake(6 + i)
		for u: UnitView in foes:
			if absf(u.home.x - x) < 70:
				u.flash()
				_nudge(u, Vector2(24 * d, -26), 0.08, 0.5)
		await b.wait(0.07)
	await b.wait(0.28)
	if b.skipping: return
	for x: UnitView in foes: Legends.light(b.back, "skylance", x.home + Vector2(0, -300), Vector2(200, 660), c, 0.8, {"ratio": 3.0})
	_strike(b, foes, f, c, "land_light")

# ---- The Failed One: I Was a Person ----
## It screams, and everything it was made out of tries to leave. Bone tears through the ground from its feet to theirs, higher each time.
static func person(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("a8dcff")
	var d: float = b._dir
	_begin(b, v, f, Color("04060c"), 0.74, "cast", 8.0)
	Sound.sfx("roar")
	for i in 4: b.fx.spr("ring", v.home + Vector2(50 * d, -v.tall * 0.8), Color(0.8, 0.92, 1, 0.5), b.fx.one(0.1), b.fx.one(2.4 + i * 0.4), 0.6, 0, 0, i * 0.11)
	b.shake(12)
	await b.wait(0.45)
	if b.skipping: return
	var n := 6
	for i in n:
		if b.skipping: return
		var u := i / (n - 1.0)
		var p := (v.home + Vector2(190 * d, 0)).lerp(f + Vector2(w * 0.24 * d, 0), u) + Vector2(0, 16 if i % 2 else -10)
		rise(b, "b_spire", p, 0.3 + 0.42 * u, 0.13, 0.95 - u * 0.45, {"near": i % 2 == 1 and i < 4, "flip": i % 2 == 1, "lean": 0.12 * d, "tint": Color(0.92, 1.0, 1.15), "burst": true})
		Sound.sfx("rock", 0.1, -5.0)
		b.shake(7 + i * 2)
		await b.wait(0.085)
	for x: UnitView in foes:
		rise(b, "b_spire", x.home + Vector2(0, -12), 0.5, 0.12, 0.4, {"tint": Color(0.92, 1.0, 1.2), "burst": true})
		x.flash()
		_nudge(x, Vector2(10 * d, -34), 0.1, 0.55)
	await b.wait(0.5)
	if b.skipping: return
	for i in 26: # and it all comes apart
		var a := f + Vector2(randf_range(-0.4, 0.4) * w, -randf_range(20, 260))
		var out := Vector2((a.x - f.x) * 1.4 + randf_range(-160, 160), randf_range(-420, -60))
		fly(b, "b_shard", a, a + out, Vector2.ONE * randf_range(0.2, 0.42), 0.34, 0.0, out.angle(), func(): pass, {"fade": 0.2, "tint": Color(1.0, 1.1, 1.3)})
	_strike(b, foes, f, c, "land_ice")

# ---- The King of Order: Perfect Order ----
## He raises his sword. Swords stand in the sky, evenly, every one in its place. He lowers his. They all fall in the same instant.
static func order(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ffe6a0")
	_begin(b, v, f, Color("0a0804"), 0.68, "cast", 9.0, 0.92)
	Sound.sfx("light")
	var cols := maxi(7, int(w / 95.0))
	var swords := []
	for r in 3:
		for i in cols:
			var p := f + Vector2((i - (cols - 1) / 2.0) * 96 + (48 if r == 1 else 0), -58 + r * 46)
			var s := Grand.put(b.back if r < 2 else b.fx, "b_lance", p + Vector2(0, -380 - r * 26), Vector2.ONE * (0.42 + r * 0.05))
			s.modulate = Color(3, 2.7, 2.0, 0.0)
			var t := s.create_tween()
			t.tween_interval(0.001 + absf(i - (cols - 1) / 2.0) * 0.035 + r * 0.13)
			t.tween_property(s, "modulate", Color(1.15, 1.08, 0.9, 1), 0.16)
			swords.append([s, p, r])
	await b.wait(0.62)
	if b.skipping: return
	for q in swords: q[0].create_tween().tween_property(q[0], "position:y", q[0].position.y - 46, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	for x: UnitView in foes: Legends.light(b.back, "pool", x.home + Vector2(0, 8), Vector2(260, 90), c, 0.8)
	await b.wait(0.24) # nothing moves
	if b.skipping: return
	v.sprite.play("attack", 34.0, false, 5)
	Sound.sfx("wind")
	for q in swords:
		var s: Painted = q[0]
		var t := s.create_tween()
		t.tween_property(s, "position:y", q[1].y - 318 * s.scale.y + 6, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_interval(0.45)
		t.tween_property(s, "modulate", Color(3, 2.7, 2, 0), 0.25)
		t.tween_callback(s.queue_free)
	await b.wait(0.12)
	if b.skipping: return
	for q in swords: b.fx.burst("spark", q[1], c, 3, 380, 0.6, 0.4, 700, true, 8)
	Grand.dust(b, f, w * 1.2, 5, 0.34, Color(0.85, 0.8, 0.7), 1.0)
	_strike(b, foes, f, c, "land_light", 380)

# ---- The Root Gate: The Forest Shuts ----
## It pushes its hands into the earth. Something runs under the ground towards them. The forest comes up on every side, and shuts.
static func forest(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("9ad05a")
	var d: float = b._dir
	_begin(b, v, f, Color("030803"), 0.7, "attack", 12.0)
	Sound.sfx("roar", 0.0, -4.0)
	await b.wait(0.42)
	if b.skipping: return
	b.shake(14)
	Sound.sfx("rock")
	for i in 7: # the ground lifts and settles as it passes
		var p := (v.home + Vector2(150 * d, 0)).lerp(f, i / 6.0)
		Legends.soon(b, i * 0.05, func():
			_break(b, p + Vector2(0, randf_range(-30, 24)), 170, 4)
			rise(b, "b_root", p + Vector2(0, 20 if i % 2 else -14), 0.2 + 0.02 * i, 0.12, 0.08, {"near": i % 2 == 1, "flip": d < 0}))
	await b.wait(0.36)
	for i in foes.size():
		if b.skipping: return
		var x: UnitView = foes[i]
		for q in 4: # they lean over whoever stands between them
			var side := -1.0 if q % 2 == 0 else 1.0
			var near := q >= 2
			var s := rise(b, "b_root", x.home + Vector2(side * (104 - 18 * int(near)), 26 if near else -18), 0.46 - 0.08 * int(near), 0.2, 0.56, {"near": near, "flip": side > 0, "wait": q * 0.04})
			var t := s.create_tween()
			t.tween_interval(0.4)
			t.tween_property(s, "rotation", -side * 0.34, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await b.wait(0.03)
	Sound.sfx("rock", 0.0, -2.0)
	await b.wait(0.4)
	if b.skipping: return
	for x: UnitView in foes:
		Later._press(x, 0.8, 0.08)
		b.fx.burst("petal", x.chest(), Color("7aa040"), 12, 420, 1.0, 0.5, 300, true, 60)
	_strike(b, foes, f, c, "land_rock")

# ---- The Guardian: The Silence Answers ----
## No sound at all. Then the whole herd it used to run with comes out of its own shape, and goes through.
static func stampede(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("b89aff")
	var d: float = b._dir
	_begin(b, v, f, Color("05060a"), 0.8, "cast", 10.0)
	b.fx.gather(v.chest(), v.home, c, 0.4)
	await b.wait(0.55)
	var far: float = f.x + (w * 0.5 + 420) * d
	for i in 5:
		if b.skipping: return
		var lane: float = [6, -58, 44, -26, 20][i]
		var e := Legends.double(b, v, v.home + Vector2(-40 * d, lane), Color(1.25, 1.15, 2.2, 0.0) if i < 4 else Color(1.5, 1.4, 2.0, 0.0))
		e.scale *= [0.7, 0.66, 0.8, 0.72, 1.05][i]
		e.z_index = 1 if lane > 0 else 0
		e.play("attack", 17.0, false, 3)
		var run := 0.62 if i < 4 else 0.5
		var t := e.create_tween().set_parallel()
		t.tween_property(e, "modulate:a", 0.85 if i < 4 else 1.0, 0.12)
		t.tween_property(e, "position:x", far, run).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		var y0 := e.position.y
		t.tween_method(func(u: float): # three leaps
			e.position.y = y0 - absf(sin(u * PI * 3.0)) * 62
			e.rotation = -cos(u * PI * 6.0) * 0.09 * d, 0.0, 1.0, run)
		t.tween_property(e, "modulate:a", 0.0, 0.14).set_delay(run - 0.12)
		t.chain().tween_callback(e.queue_free)
		for q in 3: Legends.soon(b, 0.15 + q * 0.12, func(): if is_instance_valid(e): e.ghost(Color(0.6, 0.5, 1.2, 0.35), 0.2))
		for q in 4:
			var u := (q + 1) / 4.0
			Legends.soon(b, run * sqrt(u), func(): _break(b, Vector2(lerpf(v.home.x, far, u), v.home.y + lane + 6), 120, 2))
		for x: UnitView in foes:
			var at := sqrt(clampf(absf(x.home.x - v.home.x) / absf(far - v.home.x), 0.0, 1.0)) * run
			Legends.soon(b, at, func():
				x.flash()
				b.shake(8 + i)
				if i == 4: _nudge(x, Vector2(46 * d, -20), 0.1, 0.5)
				else: _nudge(x, Vector2(16 * d, 0), 0.05, 0.2))
		Sound.sfx("rock", 0.15, -7.0)
		await b.wait(0.12 if i < 3 else 0.2)
	await b.wait(0.2)
	if b.skipping: return
	Grand.dust(b, f, w * 1.4, 6, 0.4, Color(0.62, 0.58, 0.78), 1.1)
	_strike(b, foes, f, c, "land_dark")

# ---- The Hunter: The Shot He Saved ----
## He has one left. He marks every one of them, draws back, and throws it through all of them.
static func saved(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ff8a48")
	var d: float = b._dir
	_begin(b, v, f, Color("0a0503"), 0.72, "attack", 9.0)
	var line := _lined(foes, d)
	for i in line.size():
		var x: UnitView = line[i]
		Legends.soon(b, i * 0.08, func():
			Sound.sfx("tap", 0.1, -2.0)
			for q in 2: b.fx.spr("ring", x.chest(), Color(1, 0.5, 0.25, 0.9), b.fx.one(1.6 - q * 0.5), b.fx.one(0.42 - q * 0.14), 0.75))
	var hand := v.home + Vector2(30 * d, -v.tall * 0.62)
	var s := Grand.put(b.fx, "b_harpoon", hand + Vector2(-60 * d, 0), Vector2(0.44 * d, 0.44))
	s.modulate = Color(1.15, 1.0, 0.9, 0.0)
	var t := s.create_tween()
	t.tween_property(s, "modulate:a", 1.0, 0.3)
	t.parallel().tween_property(s, "position:x", hand.x - 130 * d, 0.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	Legends.light(b.back, "inhale", hand, Vector2(420, 420), c, 0.66, {"power": 0.8})
	await b.wait(0.64)
	if b.skipping: return
	var end := Vector2(f.x + (w * 0.5 + 700) * d, f.y - 96)
	t = s.create_tween()
	t.tween_property(s, "scale", Vector2(0.8 * d, 0.7), 0.05)
	t.parallel().tween_property(s, "position", end, 0.24)
	t.tween_callback(s.queue_free)
	Sound.sfx("wind", 0.0, 3.0)
	Sound.sfx("slash")
	b.shake(14)
	for i in 2:
		var q := Legends.light(b.back if i == 0 else b.fx, "stream", f, Vector2(10, 10), c if i == 0 else Color("ffd0a0"), 0.75, {"solid": 0.7, "spread": 0.1, "white": 0.6})
		Legends.aim(q, hand, end, 330 if i == 0 else 90)
	for i in line.size():
		var x: UnitView = line[i]
		Legends.soon(b, 0.05 + 0.13 * i / maxf(1, line.size()), func():
			x.flash()
			_nudge(x, Vector2(44 * d, 0), 0.07, 0.6)
			b.fx.spr("ring", x.chest(), Color(1, 0.8, 0.6, 1), Vector2(0.1, 0.3), Vector2(0.7, 2.4), 0.4)
			_break(b, x.home, 150, 3))
	await b.wait(0.36)
	if b.skipping: return
	Legends._scar(b, Vector2(f.x - w * 0.6 * d, f.y - 90), Vector2(f.x + w * 0.6 * d, f.y - 100), 14, 0.5)
	_strike(b, foes, f, c, "land_cut")

# ---- The Ash Commander: Down to the Bone ----
## He runs at them and brings the axe down once. The ground opens along the cut, all the way through, and what is under it comes up.
static func bone(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ff6426")
	var d: float = b._dir
	Legends.veil(b, Color("0c0301"), 0.55)
	b.cam(f.lerp(v.home, 0.2) + Vector2(0, -170), 0.98)
	b._moved = true
	var front: UnitView = _lined(foes, d)[0]
	await b.wait(v.dash_to(Vector2(front.home.x - 215 * d, f.y + 4)))
	if b.skipping: return
	v.ghosting = false
	v.sprite.rotation = 0.0
	v.sprite.play("attack", 20.0, false, 0)
	Vfx.energy(b.back, v.position, Vector2(300, 460), c, 0.6, 1.2, 0.9)
	await b.wait(v.sprite.hit_frame("attack") / 20.0 - 0.04)
	if b.skipping: return
	Sound.sfx("heavy")
	b.shake(20)
	var from := Vector2(front.home.x - 110 * d, f.y + 8)
	var to := Vector2(f.x + (w * 0.5 + 60) * d, f.y + 8)
	Vfx.make(b.back, "fissure", from, c, 1.5, d, 1.5)
	Grand.crater(b, from, 420, c, 1.0)
	var n := 8
	for i in n:
		var p := from.lerp(to, i / (n - 1.0)) + Vector2(0, randf_range(-26, 22))
		Legends.soon(b, 0.05 + i * 0.045, func():
			Vfx.energy(b.back if p.y < f.y else b.fx, p, Vector2(190, 300 + i * 18), c, 0.75, 0.6, 1.0)
			_break(b, p, 160, 3)
			b.fx.burst("flame", p, c, 6, 420, 0.9, 0.6, -200, true, 30)
			b.shake(9))
	for x: UnitView in foes:
		Legends.soon(b, 0.06 + 0.3 * clampf(absf(x.home.x - from.x) / maxf(1.0, absf(to.x - from.x)), 0.0, 1.0), func():
			x.flash()
			_nudge(x, Vector2(20 * d, -30), 0.1, 0.5))
	await b.wait(0.48)
	if b.skipping: return
	Grand.rocks(b, f, w * 0.8, 10, 320)
	Grand.dust(b, f, w * 1.3, 5, 0.4, Color(0.6, 0.42, 0.38), 1.1)
	_strike(b, foes, f, c, "land_fire", 400)

# ---- The Forge Dragon: Somebody Else's Fire ----
## It coughs up what was put into it: lumps of white-hot iron, thrown high, coming down like a hammer on an anvil. The last is the heart of the forge.
static func forge(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ff6a1e")
	var d: float = b._dir
	_begin(b, v, f, Color("0c0301"), 0.68, "cast", 10.0)
	Sound.sfx("roar")
	var maw := v.home + Vector2(150 * d, -v.tall * 0.72)
	Legends.light(b.fx, "inhale", maw, Vector2(380, 380), c, 0.5, {"power": 0.8})
	await b.wait(0.46)
	var n := maxi(5, foes.size())
	for i in n + 1:
		if b.skipping: return
		var last := i == n
		var p: Vector2 = f + Vector2(0, 8) if last else foes[(i * 2) % foes.size()].home + Vector2(randf_range(-46, 46), randf_range(-10, 16))
		var top := maw.lerp(p, 0.5) + Vector2(0, -430 if last else -300)
		var size := Vector2(620, 310) if last else Vector2(300, 150)
		var dur := 0.52 if last else 0.4
		if last:
			await b.wait(0.12)
			if b.skipping: return
			v.sprite.play("attack", 26.0, false, 3)
		var q := Legends.light(b.fx, "comet", maw, size, c, dur + 0.03)
		q.pivot_offset = Vector2(size.x * 0.8, size.y / 2)
		b.fx.burst("flame", maw, c, 6, 380, 0.5, 0.5, -60, true, 16)
		var path := func(u: float) -> Vector2: return maw.lerp(top, u).lerp(top.lerp(p, u), u)
		q.create_tween().tween_method(func(u: float):
			var at: Vector2 = path.call(u * u * 0.4 + u * 0.6)
			var ahead: Vector2 = path.call(minf(1.0, u * u * 0.4 + u * 0.6 + 0.02))
			q.position = at - q.pivot_offset
			if at.distance_to(ahead) > 1: q.rotation = (ahead - at).angle(), 0.0, 1.0, dur)
		Sound.sfx("fire", 0.1, -5.0)
		if last: break
		Legends.soon(b, dur, func():
			Sound.sfx("block", 0.05, -2.0)
			b.shake(12)
			Grand.crater(b, p, 330, c, 0.5)
			Legends.light(b.back, "blast", p + Vector2(0, -90), Vector2(320, 320), c, 0.6)
			_break(b, p, 170, 4)
			for x: UnitView in foes:
				if x.home.distance_to(p) < 150: x.flash())
		await b.wait(0.13)
	await b.wait(0.52)
	if b.skipping: return
	Legends.light(b.fx, "blast", f + Vector2(0, -160), Vector2(760, 760), c, 0.95)
	Grand.crater(b, f + Vector2(0, 8), maxf(800, w), c)
	Grand.rocks(b, f, w * 0.8, 12, 340)
	for x: UnitView in foes: Vfx.energy(b.back, x.home, Vector2(230, 360), c, 0.9, 0.7, 1.0)
	_strike(b, foes, f, c, "land_fire", 420)

# ---- The Harbour Swallower: Three Harbours Deep ----
## The floor under them turns to water and begins to turn. Something is at the bottom of it, coming up with its mouth open.
static func harbours(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("2f88b8")
	_begin(b, v, f, Color("00060c"), 0.78, "cast", 7.0, 0.93)
	Sound.sfx("water")
	var wide := maxf(820, w * 1.15)
	Legends.light(b.back, "whirl", f + Vector2(0, 10), Vector2(wide, wide * 0.36), c, 2.1)
	for x: UnitView in foes: # they are drawn towards the middle
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_property(x, "position", x.home.lerp(f, 0.24) + Vector2(0, 14), 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		x._mv.tween_interval(0.5)
		x._mv.tween_property(x, "position", x.home, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await b.wait(0.72)
	if b.skipping: return
	Sound.sfx("roar", 0.0, 3.0)
	b.shake(16)
	var k := clampf(wide / 1000.0, 0.8, 1.15)
	var tall := 1000.0 / Painted.SHARP * k
	var low := rise(b, "b_jaw_low", f + Vector2(0, 58), k, 0.24, 0.62, {"near": true, "deep": 0.42})
	var top := Grand.put(b.back, "b_jaw_top", f + Vector2(0, -tall * 0.1), Vector2(k, k * 0.2)) # the upper jaw comes up behind them
	top.modulate = Color(0.7, 0.8, 0.9, 0.0)
	var t := top.create_tween()
	t.tween_property(top, "modulate", Color.WHITE, 0.08)
	t.parallel().tween_property(top, "position:y", f.y - 380 * k, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(top, "scale:y", k, 0.2)
	for i in 5: Legends.splash(b, f + Vector2((i - 2) * wide * 0.17, 8), 0.26, 0.34 + 0.08 * (i % 2))
	await b.wait(0.4)
	if b.skipping: return
	top.reparent(b.fx) # and shuts in front of them
	t = top.create_tween()
	t.tween_property(top, "position:y", f.y - tall * 0.36, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_interval(0.34)
	t.tween_property(top, "position:y", f.y + 60, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(top, "modulate:a", 0.0, 0.2).set_delay(0.06)
	t.tween_callback(top.queue_free)
	low.create_tween().tween_property(low, "position:y", low.position.y - tall * 0.1, 0.1)
	await b.wait(0.1)
	if b.skipping: return
	for i in 5: Legends.splash(b, f + Vector2((i - 2) * wide * 0.2, 20), 0.34, 0.5 - 0.06 * absf(i - 2))
	_strike(b, foes, f, c.lightened(0.3), "land_ice", 400)

# ---- The Champion of the Deep: Seventh Watch ----
## He strikes the stone with his trident, once for every watch. An arm of the sea stands up each time. At the seventh they all come down.
static func watch(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("3aa8d8")
	var d: float = b._dir
	_begin(b, v, f, Color("00070c"), 0.74, "attack", 20.0)
	Legends.light(b.back, "pool", f + Vector2(0, 10), Vector2(w * 1.25, w * 0.4), c.darkened(0.35), 2.0)
	var arms := []
	await b.wait(0.24)
	for i in 7:
		if b.skipping: return
		var side := -1.0 if i % 2 == 0 else 1.0
		var out: float = w * (0.44 - 0.05 * i)
		var p := f + Vector2(side * out, [-52, -44, 36, 30, -58, 40, -50][i])
		var k := 0.46 + 0.035 * i
		var s := rise(b, "b_tentacle", p, k, 0.18, 1.02 - i * 0.075, {"near": p.y > f.y, "flip": side < 0})
		arms.append([s, side])
		s.create_tween().set_loops(3).tween_method(func(u: float): if is_instance_valid(s) and not s.has_meta("down"): s.rotation = sin(u * TAU) * 0.07 * side, 0.0, 1.0, 0.7)
		Legends.splash(b, p + Vector2(0, 8), 0.16, 0.26)
		Sound.sfx("water" if i % 2 else "block", 0.1, -7.0)
		if i in [2, 4]: v.sprite.play("attack", 30.0, false, 4)
		b.shake(5 + i)
		await b.wait(0.095)
	await b.wait(0.16)
	if b.skipping: return
	Sound.sfx("wind")
	for q in arms:
		var s: Painted = q[0]
		if not is_instance_valid(s): continue
		s.set_meta("down", true)
		s.create_tween().tween_property(s, "rotation", -q[1] * 0.62, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(0.13)
	if b.skipping: return
	for x: UnitView in foes:
		Legends.splash(b, x.home + Vector2(0, 14), 0.34, 0.46)
		Later._press(x, 0.8, 0.06)
	_strike(b, foes, f, c, "water", 380)

# ---- The Deep Lantern: What You Heard When You Died ----
## Every light goes out but its own. It hums, and they lean towards it, and it is warm. Then it opens its eyes.
static func heard(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("8cf0dc")
	var d: float = b._dir
	_begin(b, v, f, Color("000306"), 0.9, "cast", 6.0)
	var lure := f + Vector2(-(w * 0.5 + 10) * d, -330)
	Sound.sfx("dark", 0.0, -2.0)
	for i in 3: # a small warm light, breathing
		var s: Sprite2D = b.fx.spr(["glow", "rays", "glow"][i], lure, [Color(1, 0.72, 0.36, 0.55), Color(1, 0.85, 0.55, 0.5), Color(1, 0.96, 0.85, 1)][i], b.fx.one(0.2), b.fx.one([7.5, 1.5, 1.7][i]), 1.35, 0.0, 0.5)
		s.create_tween().tween_property(s, "modulate:a", 0.0, 0.25).set_delay(1.1)
	Legends._ribbon(b.back, func(u: float): return (v.home + Vector2(20 * d, -v.tall * 0.95)).bezier_interpolate(v.home + Vector2(60 * d, -v.tall * 1.5), lure + Vector2(-60 * d, -150), lure, u), 26, Color("2a6a88"), 1.5, 0.0, 1.0)
	for i in 5: # the hum
		Legends.soon(b, i * 0.2, func():
			b.fx.spr("ring", lure, Color(0.75, 1, 0.92, 0.45), b.fx.one(3.6), b.fx.one(0.1), 0.6)
			Sound.sfx("tap", 0.0, -8.0))
	for x: UnitView in foes:
		Later._pale(x, Color(0.75, 0.85, 0.7), 0.5, 0.9)
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_property(x, "position", x.home + Vector2(-46 * d, 0), 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		x._mv.tween_interval(0.14)
		x._mv.tween_property(x, "position", x.home + Vector2(40 * d, 0), 0.1)
		x._mv.tween_property(x, "position", x.home, 0.5)
	for i in 6: rise(b, "b_tentacle", f + Vector2((i - 2.5) * w * 0.19, [-60, 46][i % 2]), 0.5 + 0.05 * (i % 3), 0.7, 0.45, {"near": i % 2 == 1, "flip": i < 3, "wait": 0.25 + i * 0.03, "tint": Color(0.7, 0.8, 0.92)})
	await b.wait(1.06)
	if b.skipping: return
	Legends.light(b.fx, "nova", lure, Vector2(1100, 1100), c, 0.8)
	Legends.blink(b, Color("dffff4"), 0.55, 0.3)
	v.sprite.play("attack", 30.0, false, 4)
	Sound.sfx("roar", 0.0, 3.0)
	var line := _lined(foes, d)
	for i in line.size(): Legends._scar(b, lure, line[i].chest() + (line[i].chest() - lure).normalized() * 90, 11, 0.4)
	await b.wait(0.1)
	if b.skipping: return
	_strike(b, foes, f, c, "land_light", 360)

# ---- The Colossus: The Blow That Made the Glass ----
## The statue walks in. It cuts across them, cuts back and throws them off their feet, lifts everything it has and brings it down.
## Where the blade went in, the ground runs like glass, and stands up around them. Then it tears the sword out again.
## All of it follows the pictures of its body (big.js): the times below are the moments of that movement.
static func glass(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ffa04a")
	var d: float = b._dir
	var one := v.sprite.scale.y * float(v.sprite.sheet.ppm) # what one measure of its body is on the field
	var stand := Vector2(f.x - (w * 0.5 + one * 0.95) * d, lerpf(v.home.y, f.y + 40, 0.6))
	if (stand.x - v.home.x) * d < 0.0: stand.x = v.home.x
	var path := stand - v.home
	Legends.veil(b, Color("0a0402"), 0.5)
	b.cam(f.lerp(v.home, 0.42) + Vector2(0, -190), 0.95)
	v._stop()
	v.pulled = true
	b._moved = true # so it goes home afterwards
	v.sprite.trail_color = Color(1.0, 0.52, 0.18)
	v.sprite.play("big", 24.0, false)
	Sound.sfx("roar", 0.0, -5.0)
	b.fx.gather(v.home + Vector2(20 * d, -v.tall * 0.55), v.home, c, 0.34)
	# two strides, each with its whole weight
	var walk := v.create_tween()
	v._mv = walk
	walk.tween_interval(0.36)
	walk.tween_property(v, "position", v.home + path * 0.45, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	walk.tween_interval(0.04)
	walk.tween_property(v, "position", stand, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for q in [[0.64, v.home + path * 0.45, 9.0], [0.94, stand, 13.0]]:
		Legends.soon(b, q[0], func():
			Sound.sfx("heavy", 0.0, -6.0)
			b.shake(q[2])
			_break(b, q[1] + Vector2(46 * d, 6), 190.0, 3)
			Grand.dust(b, q[1] + Vector2(40 * d, 8), 230.0, 3, 0.3, Color(0.7, 0.62, 0.58), 0.8)
			for x: UnitView in foes: Legends.lift(x, 10, 0.05, 0.0, 0.1)) # the floor jumps under them
	await b.wait(0.95)
	if b.skipping: return
	# across: whoever stands nearest is caught first
	v.sprite.trailing = true
	Sound.sfx("wind", 0.0, 2.0)
	b.cam(f.lerp(stand, 0.3) + Vector2(0, -150), 1.03)
	var line := _lined(foes, d)
	for i in line.size():
		Legends.soon(b, 0.10 + i * 0.025, func():
			var x: UnitView = line[i]
			_cut(b, x, c, 0.22 * d)
			_nudge(x, Vector2(54 * d, 0), 0.1, 0.24))
	Legends.soon(b, 0.12, func():
		Sound.sfx("crit")
		b.shake(12))
	await b.wait(0.45)
	if b.skipping: return
	# back and up: it takes them off the ground with it
	Sound.sfx("wind", 0.0, 4.0)
	for i in line.size():
		Legends.soon(b, 0.07 + i * 0.02, func():
			var x: UnitView = line[line.size() - 1 - i]
			_cut(b, x, c, -0.9 * d)
			Legends.lift(x, 116 + 22 * (i % 3), 0.34, 0.27 - i * 0.02, 0.09)
			var t := x.sprite.create_tween() # thrown backwards, not carried
			t.tween_property(x.sprite, "rotation", -0.42 * d * (-1.0 if x.sprite.scale.x < 0 else 1.0), 0.34).set_ease(Tween.EASE_OUT)
			t.tween_interval(0.27)
			t.tween_property(x.sprite, "rotation", 0.0, 0.1))
	Legends.soon(b, 0.1, func():
		Sound.sfx("crit")
		b.shake(14))
	await b.wait(0.3)
	if b.skipping: return
	v.sprite.trailing = false
	# everything it has: the furnace opens, and the light runs up the arm into the blade
	b.cam(f.lerp(stand, 0.5) + Vector2(0, -290), 0.94)
	var own: Vector2 = v.sprite.scale # it draws back to lift, and looms as it falls: head and blade stay in the picture
	var loom := v.sprite.create_tween()
	loom.tween_property(v.sprite, "scale", own * 0.84, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	loom.tween_interval(0.1)
	loom.tween_property(v.sprite, "scale", own * 1.04, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	loom.tween_property(v.sprite, "scale", own, 0.4)
	Sound.sfx("roar", 0.0, 0.0)
	var high := stand + Vector2(-10 * d, -one * 5.4)
	for i in 26:
		var from := stand + Vector2(randf_range(-150, 150), randf_range(-60, 10))
		var s: Sprite2D = b.fx.spr("spark", from, Color(1.0, 0.62, 0.25), b.fx.one(0.35), b.fx.one(0.7), 0.42, 0, 0, i * 0.012)
		s.create_tween().tween_property(s, "position", high + Vector2(randf_range(-70, 70), randf_range(-40, 40)), 0.42 + i * 0.012).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(0.4)
	if b.skipping: return
	v.sprite.trailing = true
	await b.wait(0.11)
	if b.skipping: return
	# down
	Sound.sfx("heavy", 0.0, 4.0)
	Sound.sfx("wind", 0.0, 3.0)
	b.shake(30)
	b.cam(f + Vector2(0, -150), 1.0)
	var bite := Vector2(f.x - w * 0.16 * d, f.y + 26)
	Legends.light(b.back, "flood", f + Vector2(0, 14), Vector2(w * 1.6, w * 0.52), c, 1.25, {"source": Vector2(0.5 - 0.16 * d, 0.5)})
	SpiritStrike.shock(b, bite, w * 1.7, c, 0.7)
	Grand.dust(b, bite, w * 1.5, 7, 0.46, Color(0.75, 0.6, 0.5), 1.0)
	_break(b, bite, 360.0, 6)
	for x: UnitView in foes:
		x.flash()
		Legends.soon(b, 0.05, func(): Later._press(x, 0.68, 0.06))
	await b.wait(0.14)
	if b.skipping: return
	v.sprite.trailing = false
	# the glass runs away from the blade, row by row
	for i in 9:
		var u := i / 8.0
		var near := i % 2 == 0
		var p := Vector2(f.x + (u * 1.12 - 0.5) * w * d, f.y + (44 if near else -34) + 10 * (i % 3))
		rise(b, "b_crystal", p, [0.15, 0.21, 0.26, 0.19, 0.28, 0.23, 0.30, 0.21, 0.25][i], 0.13, 0.34 - i * 0.018, {"near": near, "flip": i % 3 == 1, "lean": 0.16 * d * (u - 0.3), "tint": Color(1.1, 0.8, 0.6), "burst": true, "wait": i * 0.03})
	Sound.sfx("ice")
	await b.wait(0.33)
	if b.skipping: return
	Sound.sfx("ice", 0.0, -7.0) # it turns the blade in the wound
	b.shake(8)
	await b.wait(0.13)
	if b.skipping: return
	v.sprite.trailing = true
	Legends.soon(b, 0.25, func(): v.sprite.trailing = false)
	for x: UnitView in foes:
		b.fx.burst("shard", x.chest() + Vector2(0, 40), Color("ffd0a0"), 18, 860, 0.9, 0.7, 1000, true, 70)
		_nudge(x, Vector2(34 * d, 0), 0.1, 0.34)
	_strike(b, foes, f, c, "land_ice", 400)

## The line a great blade leaves on one of them.
static func _cut(b: Control, x: UnitView, c: Color, tilt: float) -> void:
	x.flash()
	var q := Legends.light(b.fx, "slash", x.chest(), Vector2(330, 120), c, 0.3)
	q.rotation = tilt
	b.fx.burst("spark", x.chest(), c.lightened(0.3), 9, 640, 0.6, 0.4, 700, true, 40)

# ---- The Last Angel: Heaven, One Last Time ----
## It opens its wings all the way, as it used to. Every feather leaves, turns its point towards them, waits, and goes.
static func heaven(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ffeec8")
	var d: float = b._dir
	_begin(b, v, f, Color("06060c"), 0.72, "cast", 9.0)
	var back := v.home + Vector2(-20 * d, -v.tall * 0.62)
	Legends.light(b.back, "nova", back, Vector2(620, 620), c, 0.7, {"strength": 0.6})
	Sound.sfx("light")
	var n := 30
	for i in n:
		var row := i % 3
		var a := lerpf(-1.25, 1.25, (i / 3) / (n / 3 - 1.0)) + row * 0.06 # a fan behind it
		var out := Vector2(-sin(absf(a)) * 0.35 * d + 0.0, 0) + Vector2(sin(a), -cos(a) * 0.9 - 0.1)
		var seat := back + out * (170 + row * 74)
		var x: UnitView = foes[i % foes.size()]
		var to := x.chest() + Vector2(randf_range(-46, 46), randf_range(-30, 100))
		var s := Grand.put(b.fx, "b_feather", back, Vector2(0.1, 0.1))
		s.rotation = out.angle()
		s.modulate = Color(1.05, 1.0, 1.0, 0.0)
		var turn := lerp_angle(s.rotation, (to - seat).angle(), 1.0)
		var go := 0.62 + (i % 10) * 0.028
		var t := s.create_tween()
		t.tween_property(s, "modulate:a", 1.0, 0.1)
		t.parallel().tween_property(s, "position", seat, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(s, "scale", Vector2(0.46, 0.46), 0.3)
		t.tween_property(s, "rotation", turn, 0.16).set_trans(Tween.TRANS_QUAD)
		t.tween_interval(maxf(0.001, go - 0.52))
		t.tween_property(s, "position", to, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(func():
			b.fx.burst("spark", to, c, 4, 380, 0.5, 0.4, 500, true, 8)
			if i % 4 == 0: Sound.sfx("slash", 0.2, -9.0)
			if i % 5 == 0: x.flash())
		t.tween_interval(0.34)
		t.tween_property(s, "modulate", Color(3, 2.8, 2.4, 0), 0.16)
		t.tween_callback(s.queue_free)
	await b.wait(0.62)
	if b.skipping: return
	v.sprite.play("attack", 26.0, false, 4)
	Sound.sfx("wind")
	for x: UnitView in foes: Legends.soon(b, 0.16, func(): _nudge(x, Vector2(26 * d, 0), 0.25, 0.5))
	await b.wait(0.74)
	if b.skipping: return
	for x: UnitView in foes: Legends.light(b.back, "skylance", x.home + Vector2(0, -320), Vector2(220, 700), c, 0.85, {"ratio": 3.0})
	_strike(b, foes, f, c, "land_light")

# ---- The Second: The Oath You Broke ----
## Five steps, five cuts, never stopping. She ends where she meant to: in front of them. Then all five are felt.
static func oath(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("a8c4ff")
	var d: float = b._dir
	Legends.veil(b, Color("03050c"), 0.55)
	b.cam(f + Vector2(-60 * d, -170), 1.0)
	b._moved = true
	var line := _lined(foes, d)
	var n := 5
	for i in n:
		if b.skipping: return
		var x: UnitView = line[line.size() - 1 - int(i * line.size() / float(n))] # from the last to the first, so she comes back to her own side
		var to := x.home + Vector2(-125 * d, 10)
		b._blink(v, to)
		v.z_index = 1
		Sound.sfx("slash", 0.12, -2.0)
		v.sprite.play("attack" if i % 2 == 0 else "attack2", 44.0, false, 5)
		var up := i % 2 == 0
		var turn := (-0.5 if up else 0.45) * d
		Legends.soon(b, 0.09, func():
			var way := Vector2(cos(turn), sin(turn)) * 250.0
			Legends._scar(b, x.chest() - way, x.chest() + way, 9, 1.15 - i * 0.16)
			SpiritStrike.slash(b, x.chest(), Vector2(520, 520), turn + (0.0 if d > 0 else PI), c, 0.4)
			x.flash()
			b.shake(8)
			_nudge(x, Vector2(18 * d, 0), 0.05, 0.3))
		await b.wait(0.19)
	if b.skipping: return
	var front: UnitView = line[0]
	b._blink(v, front.home + Vector2(-190 * d, 10))
	v.sprite.play("cast", 18.0, false)
	await b.wait(0.3)
	if b.skipping: return
	for x: UnitView in foes:
		for a in [-0.55, 0.55]:
			var way := Vector2(cos(a), sin(a)) * 230.0
			Legends._scar(b, x.chest() - way, x.chest() + way, 12, 0.35)
		b.fx.burst("petal", x.chest(), Color("8898d8"), 10, 420, 0.9, 0.5, 200, true, 40)
	_strike(b, foes, f, c, "land_cut")

# ---- The Inquisitor: Burn the Question ----
## The bell on the end of the staff, but the size of a church. It comes down over them. It is struck. What is inside it burns.
static func question(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("ff5c28")
	_begin(b, v, f, Color("0c0201"), 0.74, "cast", 9.0, 0.92)
	Sound.sfx("buff")
	for x: UnitView in foes: Legends.light(b.back, "pool", x.home + Vector2(0, 8), Vector2(260, 90), c.darkened(0.2), 0.8)
	var k := clampf(w / 1000.0, 0.7, 0.92)
	var stand := f + Vector2(0, -430 * k + 40)
	var s := Grand.put(b.fx, "b_bell", stand + Vector2(0, -900), Vector2(k * 1.12, k))
	s.modulate = Color(0.82, 0.75, 0.72)
	var t := s.create_tween()
	t.tween_interval(0.36)
	t.tween_property(s, "position:y", stand.y, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(s, "scale", Vector2(k * 1.2, k * 0.92), 0.05)
	t.tween_property(s, "scale", Vector2(k * 1.12, k), 0.1)
	await b.wait(0.59)
	if b.skipping: return
	Sound.sfx("heavy", 0.0, 2.0)
	b.shake(22)
	Grand.crater(b, f + Vector2(0, 10), maxf(860, w), c, 0.9)
	Grand.dust(b, f, w * 1.4, 6, 0.4, Color(0.72, 0.58, 0.55), 0.9)
	v.sprite.play("attack", 24.0, false, 2)
	await b.wait(0.2)
	for i in 3: # it is struck, and glows more each time
		if b.skipping: return
		var glow: float = [1.25, 1.6, 2.1][i]
		s.modulate = Color(glow * 1.25, glow * 0.95, glow * 0.8)
		s.create_tween().tween_property(s, "modulate", Color(0.95 + i * 0.25, 0.78 + i * 0.08, 0.7), 0.15)
		var r := s.create_tween()
		r.tween_property(s, "rotation", 0.035 * (1 if i % 2 else -1), 0.04)
		r.tween_property(s, "rotation", 0.0, 0.1)
		b.fx.spr("ring", stand, Color(1, 0.6, 0.3, 0.8), b.fx.one(1.2), b.fx.one(4.6), 0.5)
		Sound.sfx("block", 0.0, 2.0)
		b.shake(12 + i * 4)
		await b.wait(0.16)
	if b.skipping: return
	t = s.create_tween()
	t.tween_property(s, "modulate", Color(4, 2.4, 1.2, 0), 0.16)
	t.tween_callback(s.queue_free)
	Legends.light(b.fx, "blast", f + Vector2(0, -200), Vector2(820, 820), c, 0.9)
	Grand.rocks(b, f + Vector2(0, -60), w * 0.6, 10, 360)
	for x: UnitView in foes: Vfx.energy(b.back, x.home, Vector2(230, 380), c, 0.9, 0.7, 1.0)
	_strike(b, foes, f, c, "land_fire", 400)

# ---- The Name Keeper: Nobody by That Name ----
## A stone comes up behind each of them. The letters of who they are run out of them and into the stone. Then the stone shuts on it.
static func nobody(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("b09aff")
	_begin(b, v, f, Color("04030a"), 0.78, "cast", 8.0)
	Sound.sfx("dark")
	var stones := []
	for i in foes.size():
		var x: UnitView = foes[i]
		stones.append(rise(b, "b_tomb", x.home + Vector2(0, -16), 0.42, 0.3, 0.95 - i * 0.04, {"wait": 0.1 + i * 0.06, "burst": true, "tint": Color(0.85, 0.85, 1.05)}))
		Legends.soon(b, 0.1 + i * 0.06, func():
			Sound.sfx("rock", 0.1, -6.0)
			b.shake(7))
		Later._pale(x, Color(0.42, 0.42, 0.55), 0.7, 0.8)
	await b.wait(0.5)
	if b.skipping: return
	Sound.sfx("wind")
	for x: UnitView in foes:
		var face := x.home + Vector2(0, -225)
		for i in 3: Legends._ribbon(b.fx, func(u: float): return x.chest() + Vector2(sin(u * 5.0 + i * 2.1) * 62 * (1.0 - u), 0) + (face - x.chest()) * u, 13, c, 0.75, i * 0.08, 0.4)
		for i in 9: # the letters
			var from := x.chest() + Vector2(randf_range(-60, 60), randf_range(-70, 80))
			var s: Sprite2D = b.fx.spr("spark", from, Color("d8ccff"), Vector2(0.5, 0.9), Vector2(0.2, 0.3), 0.6, randf() * 3, 2.0, i * 0.05)
			s.create_tween().tween_property(s, "position", face, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(i * 0.05)
	await b.wait(0.7)
	if b.skipping: return
	for s in stones: # the stones light up with what they have taken
		if is_instance_valid(s):
			var t: Tween = s.create_tween()
			t.tween_property(s, "modulate", Color(1.7, 1.5, 2.3), 0.12)
	v.sprite.play("attack", 26.0, false, 4)
	await b.wait(0.14)
	if b.skipping: return
	for x: UnitView in foes:
		Later._press(x, 0.84, 0.05)
		Grand.rocks(b, x.home + Vector2(0, -90), 110, 3, 210)
	_strike(b, foes, f, c, "land_dark")

# ---- The Mapmaker: Not to Scale ----
## They are drawn too large. The mapmaker corrects it. For a moment they are very small, and there is somebody very big above them with a staff.
static func scale(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("f0dcb0")
	var d: float = b._dir
	_begin(b, v, f, Color("08070a"), 0.76, "cast", 9.0, 0.93)
	Sound.sfx("buff")
	for i in 11: # the lines of the map
		var u := i / 10.0 * 2.0 - 1.0
		Legends.soon(b, i * 0.018, func():
			Legends._scar(b, f + Vector2(u * w * 0.75 - 60, 62), f + Vector2(u * w * 0.62 + 60, -62), 2.4, 1.0)
			if i < 5: Legends._scar(b, f + Vector2(-w * 0.8, -60 + i * 31), f + Vector2(w * 0.8, -60 + i * 31), 2.4, 1.0))
	await b.wait(0.34)
	if b.skipping: return
	Sound.sfx("wind", 0.0, -2.0)
	for x: UnitView in foes:
		x._stop()
		var own: Vector2 = x.sprite.scale
		x.aura.visible = false
		var t := x.sprite.create_tween()
		t.tween_property(x.sprite, "scale", own * 0.42, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		t.tween_interval(0.86)
		t.tween_property(x.sprite, "scale", own, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_callback(func(): x.aura.visible = true)
		b.fx.spr("ring", x.home, Color(1, 0.9, 0.7, 0.9), Vector2(1.8, 0.6), Vector2(0.2, 0.07), 0.4)
	var e := Legends.double(b, v, f + Vector2(-(w * 0.5 + 60) * d, 70), Color(0.6, 0.55, 0.62, 0.0)) # the hand that holds the pen
	e.scale *= 1.75
	e.play("attack", 13.0, false, 0)
	var t := e.create_tween()
	t.tween_property(e, "modulate", Color(1.0, 0.95, 0.98, 1.0), 0.25)
	t.tween_interval(0.66)
	t.tween_property(e, "modulate:a", 0.0, 0.3)
	t.tween_callback(e.queue_free)
	v.sprite.play("attack", 13.0, false, 0)
	var hit := e.hit_frame("attack") / 13.0
	await b.wait(hit)
	if b.skipping: return
	Grand.crater(b, f + Vector2(0, 8), maxf(820, w), c, 0.9)
	Grand.rocks(b, f, w * 0.7, 12, 330)
	Grand.dust(b, f, w * 1.4, 6, 0.44, Color(0.8, 0.74, 0.66), 1.1)
	_strike(b, foes, f, c, "land_rock", 420)

# ---- The Last Wall: Closed Since Before ----
## It puts its hands together. The wall comes up on both sides of them, and does the same.
static func closed(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var c := Color("d8cce8")
	_begin(b, v, f, Color("050408"), 0.74, "cast", 8.0, 0.93)
	Sound.sfx("roar", 0.0, -3.0)
	var walls := []
	for side in [-1.0, 1.0]:
		for q in 3:
			var out := w * 0.5 + 40
			var s := rise(b, "b_wallpiece", f + Vector2(side * out + side * q * 16, -58 + q * 52), 0.62 + 0.03 * q, 0.3, 1.0, {"near": q == 2, "flip": side > 0, "wait": q * 0.06})
			walls.append([s.get_parent(), side, f.x + side * (56 + q * 6)])
	await b.wait(0.26)
	if b.skipping: return
	b.shake(14)
	Sound.sfx("rock")
	await b.wait(0.24)
	if b.skipping: return
	for q in walls:
		if not is_instance_valid(q[0]): continue
		var h: Control = q[0]
		var stop: float = q[2] - h.size.x / 2
		var t := h.create_tween()
		t.tween_property(h, "position:x", lerpf(h.position.x, stop, 0.12), 0.24).set_trans(Tween.TRANS_SINE)
		t.tween_property(h, "position:x", stop, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		t.tween_property(h, "position:x", stop + q[1] * 30, 0.1)
	for i in 5: Legends.soon(b, 0.1 * i, func():
		for side in [-1.0, 1.0]: _break(b, f + Vector2(side * lerpf(w * 0.5, 90, pow(i / 4.0, 2.0)), 26), 130, 2))
	for x: UnitView in foes: # they are pushed together
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_interval(0.26)
		x._mv.tween_property(x, "position", Vector2(lerpf(x.home.x, f.x, 0.72), x.home.y), 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		x._mv.tween_interval(0.28)
		x._mv.tween_property(x, "position", x.home, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await b.wait(0.48)
	if b.skipping: return
	Grand.rocks(b, f + Vector2(0, -200), 320, 12, 260)
	Grand.dust(b, f, w * 1.2, 6, 0.46, Color(0.66, 0.62, 0.7), 1.1)
	_strike(b, foes, f, c, "land_rock", 420)
