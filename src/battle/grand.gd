class_name Grand
## The great skills, told like the classic ninja games: power gathers in a circle underfoot, something crosses the field,
## and then something enormous lands and breaks the ground. Every function ends at the moment the numbers should appear.

# What every great skill shows. c: its one colour. cross: what goes over the field first. great: what ends it.
# n: how many, k: how large (1 is about three fighters tall), piece: which painting, soil: the ground breaks.
const PLAN := {
	"toma_u": {"c": "ff6a1c", "cross": "cuts", "n": 2, "great": "fall", "piece": "bell", "k": 0.62, "burst": "fire_pillar", "soil": true},
	"daigo_u": {"c": "ffb040", "great": "swing", "piece": "axe", "k": 0.6, "burst": "rock", "soil": true},
	"shiori_u": {"c": "80e0ff", "cross": "volley", "piece2": "fx/shard", "n": 12, "great": "rise", "piece": "ice", "k": 0.72, "burst": "ice"},
	"akane_u": {"c": "ff6a1c", "great": "fall", "piece": "sun", "k": 0.8, "burst": "fire_pillar", "soil": true},
	"rin_u": {"c": "a050ff", "cross": "cuts", "n": 4, "great": "swing", "piece": "scythe", "k": 0.72, "burst": "dark"},
	"asahiko_u": {"c": "ffb030", "cross": "beam", "great": "fall", "piece": "sun", "k": 1.15, "burst": "fire_pillar", "soil": true},
	"yorunagi_u": {"c": "7a8cff", "cross": "moon", "n": 3, "great": "swing", "piece": "scythe", "k": 0.95, "burst": "dark"},
	"ryusen_u": {"c": "40d8f0", "cross": "wave", "k2": 0.62, "great": "beast", "piece": "dragon", "k": 0.78, "burst": "ice", "soil": true},
	"homurei_u": {"c": "ff7a1c", "cross": "volley", "piece2": "fx/flame", "n": 18, "great": "beast", "piece": "phoenix", "k": 0.86, "burst": "fire_pillar", "soil": true},
	"yumekaze_u": {"c": "f060e0", "cross": "volley", "piece2": "fx/flame", "n": 9, "great": "rise", "piece": "mask", "k": 0.72, "burst": "dark"},
	"shijima_u": {"c": "8c80ff", "cross": "still", "great": "rise", "piece": "clock", "k": 0.74, "burst": "dark", "shatter": true},
	"kanenari_u": {"c": "ffc040", "cross": "rings", "great": "fall", "piece": "bell", "k": 0.86, "burst": "spark", "soil": true},
	"mitsuha_u": {"c": "ff80dc", "cross": "volley", "piece2": "grand/lantern", "n": 9, "great": "rise", "piece": "mask", "k": 0.5, "burst": "dark"},
	"kagari_u": {"c": "ff5a14", "cross": "volley", "piece2": "fx/flame", "n": 8, "great": "swing", "piece": "hammer", "k": 0.72, "burst": "fire_pillar", "soil": true},
	"fujin_u": {"c": "50e8b0", "cross": "cuts", "n": 3, "great": "tornado", "k": 1.15, "burst": "slash_big"},
	"tamaki_u": {"c": "ffc050", "cross": "rift", "great": "rise", "piece": "crystal", "k": 0.72, "burst": "rock", "soil": true, "shatter": true},
	"kagero_u": {"c": "c050ff", "cross": "volley", "piece2": "grand/mask", "n": 7, "k2": 0.26, "great": "tornado", "k": 1.0, "burst": "dark"},
	"shinogi_u": {"c": "ff3048", "cross": "moon", "n": 5, "great": "swing", "piece": "scythe", "k": 0.8, "burst": "dark", "red": true},
	"tesshin_u": {"c": "ff9040", "cross": "rings", "great": "fall", "piece": "bell", "k": 0.74, "burst": "rock", "soil": true},
	"tsubame_u": {"c": "60f0b8", "cross": "cuts", "n": 2, "great": "tornado", "k": 0.85, "burst": "slash"},
	"ayame_u": {"c": "ffd860", "great": "rain", "piece2": "grand/blade", "n": 18, "burst": "spark"},
	"hisame_u": {"c": "4a9cff", "cross": "cuts", "n": 1, "great": "rise", "piece": "ice", "k": 0.8, "burst": "ice", "shatter": true},
	"raizo_u": {"c": "ff5a14", "cross": "cuts", "n": 3, "great": "burst", "burst": "fire_pillar", "soil": true},
	"suiren_u": {"c": "ffe890", "cross": "mirrors", "great": "burst", "burst": "spark"},
	"ganpachi_u": {"c": "ffa848", "cross": "rift", "great": "fall", "piece": "mountain", "k": 0.62, "burst": "rock", "soil": true},
	"tsukasa_u": {"c": "50e8a8", "cross": "cuts", "n": 2, "great": "beast", "piece": "eagle", "k": 0.72, "burst": "slash_big"},
	"itoha_u": {"c": "c070ff", "cross": "threads", "n": 14, "great": "burst", "burst": "dark"},
	"teruhiko_u": {"c": "ffe070", "great": "rain", "piece2": "fx/spark", "n": 22, "burst": "spark", "sky": true},
	"minato_u": {"c": "48b8ff", "great": "wave", "k": 0.6, "burst": "ice"},
	"goro_u": {"c": "ffb040", "great": "swing", "piece": "hammer", "k": 0.6, "burst": "rock", "soil": true},
	"hayato_u": {"c": "48b8ff", "cross": "cuts", "n": 4, "great": "wave", "k": 0.42, "burst": "ice"},
	"koharu_u": {"c": "ffe080", "cross": "cuts", "n": 1, "great": "burst", "burst": "spark"},
	"rokuro_u": {"c": "ffa040", "great": "fall", "piece": "tomb", "k": 0.52, "burst": "rock", "soil": true},
	"ayaka_u": {"c": "ff8040", "great": "fireworks", "n": 7, "burst": "fire_pillar"},
	"sora_u": {"c": "70f0c8", "great": "tornado", "k": 0.85, "burst": "slash"},
	"jinpei_u": {"c": "a060ff", "cross": "cuts", "n": 3, "great": "rise", "piece": "mask", "k": 0.42, "burst": "dark"},
	"isamu_u": {"c": "48c8ff", "great": "wave", "k": 0.55, "burst": "ice", "soil": true},
	"michiru_u": {"c": "c080ff", "cross": "volley", "piece2": "grand/moth", "n": 16, "k2": 0.3, "great": "burst", "burst": "dark"},
	"kosuke_u": {"c": "50e8a8", "great": "beast", "piece": "eagle", "k": 0.5, "burst": "slash_big", "soil": true},
	"pim_u": {"c": "ff7a30", "cross": "cuts", "n": 3, "great": "burst", "burst": "fire"},
	"kanta_u": {"c": "ffb850", "great": "swing", "piece": "hammer", "k": 0.46, "burst": "rock"},
	"sayo_u": {"c": "80f0d0", "cross": "volley", "piece2": "fx/shard", "n": 20, "great": "burst", "burst": "slash"},
	"daisu_u": {"c": "ff6a1c", "cross": "rift", "great": "burst", "burst": "fire_pillar"},
	"shiho_u": {"c": "60c8ff", "cross": "cuts", "n": 1, "great": "wave", "k": 0.4, "burst": "ice"},
	"yohei_u": {"c": "80f0b0", "great": "rain", "piece2": "grand/blade", "n": 14, "k2": 0.2, "burst": "slash"},
	"genji_u": {"c": "ffb050", "cross": "volley", "piece2": "grand/rock_a", "n": 7, "k2": 0.34, "great": "burst", "burst": "rock"},
	"tetsu_u": {"c": "ff9040", "great": "fireworks", "n": 4, "burst": "fire"},
	"kiku_u": {"c": "a860ff", "cross": "volley", "piece2": "grand/moth", "n": 6, "k2": 0.24, "great": "burst", "burst": "dark"},
	"shun_u": {"c": "60f0b0", "cross": "cuts", "n": 6, "great": "burst", "burst": "slash_big"},
	# for the own side
	"suzune_u": {"c": "ffd870", "bless": "bell", "k": 0.46},
	"senrei_u": {"c": "ff90c8", "bless": "lotus", "k": 0.72},
	"amane_u": {"c": "fff0b0", "bless": "bell", "k": 0.62},
	"chiyo_u": {"c": "ffc860", "bless": "sun", "k": 0.6},
	"ume_u": {"c": "90f0a0", "bless": "lotus", "k": 0.42},
	"ringo_u": {"c": "ff9ab0", "bless": "lotus", "k": 0.42},
	"mayu_u": {"c": "70d0ff", "bless": "wave", "k": 0.4},
	"tamae_u": {"c": "a0e080", "bless": "lotus", "k": 0.46},
}

static func has(id: String) -> bool: return id in ["hagane_u", "ikazu_u", "shirotae_u"] or PLAN.has(id)
static func blesses(id: String) -> bool: return PLAN.has(id) and PLAN[id].has("bless")

static func play(b: Control, id: String, v: UnitView, at: Array) -> void:
	b.fx.gain = 0.55
	Vfx.gain = 0.55
	match id:
		"hagane_u": await _every_blade(b, v, at)
		"ikazu_u":
			await _open(b, v, Color("a0a0ff"))
			await SpiritStrike._drums(b, at, b._middle(at))
		"shirotae_u":
			await _open(b, v, Color("80e0ff"))
			await SpiritStrike._winter(b, at, b._middle(at))
		_:
			var o: Dictionary = PLAN[id]
			if o.has("bless"): await _bless(b, v, at, o)
			else: await _tell(b, v, at, o)

# ---- building blocks ----
static func put(host: Node, n: String, p: Vector2, s: Vector2) -> Painted: return SpiritStrike.piece(host, "/" + n, p, s)

## A summoning circle lying on the ground, turning. It fades in, stays, and fades out.
static func circle(b: Control, foot: Vector2, c: Color, k: float, dur: float) -> void:
	var flat := Node2D.new()
	flat.position = foot
	flat.scale = Vector2(k, k * 0.3)
	b.back.add_child(flat)
	for i in 2:
		var s := put(flat, "circle", Vector2.ZERO, Vector2.ONE * (1.0 - 0.45 * i))
		s.modulate = Color(c.lightened(0.15 + 0.35 * i), 0.0)
		s.material = CanvasItemMaterial.new()
		s.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		var t := s.create_tween()
		t.tween_property(s, "modulate:a", 0.95, 0.18)
		t.parallel().tween_property(s, "rotation", (2.2 if i == 0 else -3.0) * dur, dur)
		t.tween_property(s, "modulate:a", 0.0, 0.3)
	var u := flat.create_tween()
	u.tween_property(flat, "scale", flat.scale, 0.22).from(flat.scale * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	u.tween_interval(dur + 0.1)
	u.tween_callback(flat.queue_free)

## Rolling clouds of dust along the ground: most of them behind the fighters, low ones in front.
static func dust(b: Control, foot: Vector2, wide: float, n: int, k: float, tint := Color.WHITE, life := 1.1) -> void:
	for i in n:
		var u := (i + 0.5) / n * 2.0 - 1.0
		var near := i % 3 == 0
		var s := put(b.fx if near else b.back, "puff_a" if i % 2 else "puff_b", foot + Vector2(u * wide * 0.32, 24 if near else 8), Vector2.ZERO)
		s.offset = Vector2(0, -130)
		s.modulate = Color(tint, 0.0)
		var z := k * randf_range(0.75, 1.15) * (0.42 if near else 1.0)
		var t := s.create_tween().set_parallel()
		t.tween_property(s, "scale", Vector2(z * (1 if randf() < 0.5 else -1), z), life).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "position", s.position + Vector2(u * wide * 0.3, -14), life).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "modulate:a", 0.92, 0.06)
		t.tween_property(s, "modulate:a", 0.0, life * 0.5).set_delay(life * 0.5)
		t.chain().tween_callback(s.queue_free)

## Broken ground under a blow. Slabs jut out for a moment, then sink away.
static func crater(b: Control, foot: Vector2, wide: float, c: Color, stay := 1.3) -> void:
	var k := wide / 1000.0
	var g: Sprite2D = b.fx.spr("glow", foot, Color(c, 0.9), Vector2(1.0, 0.4), Vector2(wide / 64.0, wide / 230.0), stay)
	g.reparent(b.back)
	var s := put(b.back, "crater", foot + Vector2(0, -12), Vector2(k * 0.5, k * 0.2))
	var t := s.create_tween()
	t.tween_property(s, "scale", Vector2(k, k), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(stay)
	t.tween_property(s, "modulate:a", 0.0, 0.5)
	t.tween_callback(s.queue_free)

## Rocks torn from the ground. lift: they hang in the air first; otherwise they are thrown and fall.
static func rocks(b: Control, foot: Vector2, wide: float, n: int, high: float, lift := 0.0) -> void:
	for i in n:
		var p := foot + Vector2(randf_range(-0.5, 0.5) * wide, randf_range(-14, 22))
		var k := randf_range(0.1, 0.34)
		var s := put(b.fx if i % 3 == 0 else b.back, "rock_" + ["a", "b", "c"][i % 3], p, Vector2.ONE * k)
		s.rotation = randf() * TAU
		var up := randf_range(0.45, 1.0) * high
		var t := s.create_tween()
		if lift > 0.0:
			t.tween_property(s, "position:y", p.y - up, lift).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(s, "rotation", s.rotation + randf_range(-1.5, 1.5), lift)
			t.parallel().tween_property(s, "scale", s.scale, lift * 0.4).from(Vector2.ZERO)
			t.tween_property(s, "position", s.position + Vector2((p.x - foot.x) * 2.4, -up - 260), 0.35).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(s, "modulate:a", 0.0, 0.35)
		else:
			var dur := randf_range(0.7, 1.1)
			var far := (p.x - foot.x) * randf_range(1.2, 2.2) + randf_range(-60, 60)
			t.tween_method(func(q: float):
				s.position = p + Vector2(far * q, -4.0 * up * q * (1.0 - q))
				s.rotation += 0.12, 0.0, 1.0, dur)
			t.tween_property(s, "modulate:a", 0.0, 0.25)
		t.tween_callback(s.queue_free)

## A standing column of light: white heart, coloured skirt.
static func column(b: Control, foot: Vector2, wide: float, c: Color, dur := 0.7) -> void:
	var s: Sprite2D = b.fx.spr("pillar", foot + Vector2(0, -330), Color(c, 1), Vector2(wide / 190.0 * 0.3, 1.5), Vector2(wide / 190.0, 1.5), dur)
	s.reparent(b.back)
	b.fx.spr("pillar", foot + Vector2(0, -330), Color(1, 1, 1, 0.9), Vector2(wide / 190.0 * 0.5, 1.5), Vector2(0.02, 1.5), dur * 0.6)

# ---- the skills ----
## Hagane: cuts through, leaps back, and calls every blade he owns. They swirl, they fly, and the greatest one falls from the sky.
static func _every_blade(b: Control, v: UnitView, foes: Array) -> void:
	var red := Color("ff3048")
	var f: Vector2 = b._middle(foes)
	var d: float = b._dir
	var wide := SpiritStrike.span(foes)
	circle(b, v.home + Vector2(0, 4), red, 0.36, 2.6)
	Vfx.energy(b.back, v.home, Vector2(300, 420), red, 0.9, 1.4, 1.0)
	Sound.sfx("buff")
	await b.wait(0.3)
	if b.skipping: return
	# one cut through all of them, and back
	b.cam(f + Vector2(-130 * d, -130), 1.16)
	Sound.sfx("slash")
	b._blink(v, f + Vector2(-150 * d, 4))
	await b.wait(v.swing("attack", 36.0, 2))
	if b.skipping: return
	SpiritStrike.slash(b, f + Vector2(0, -95), Vector2(wide + 160, 300), -0.12 * d, red, 0.5, 0.4)
	b.shake(12)
	for x in foes:
		x.flash()
		b.fx.burst("spark", x.chest(), Color(1, 0.8, 0.75), 12, 560, 0.5, 0.45, 300)
	await b.wait(0.2)
	v.sprite.trailing = false
	v.move_to(v.home, 0.34, Tween.TRANS_SINE, Tween.EASE_OUT, 90.0)
	v.sprite.play("leap", 10.0, false)
	v.ghosting = true
	b.cam(v.home + Vector2(150 * d, -190), 1.08)
	await b.wait(0.36)
	if b.skipping: return
	v.ghosting = false
	v.sprite.play("cast", 16.0, false)
	# the blades rise out of the circle and swirl around him
	Sound.sfx("blades")
	var blades: Array = []
	var turn := [0.0]
	var c := v.home + Vector2(0, -150)
	for i in 16:
		var s := put(b.fx, "blade", v.home, Vector2.ZERO)
		blades.append(s)
	var swirl := func(q: float):
		for i in blades.size():
			if not is_instance_valid(blades[i]) or blades[i].has_meta("gone"): continue
			var s: Painted = blades[i]
			var a := TAU * i / blades.size() + q * 7.0
			var near := 0.5 + 0.5 * sin(a)
			var r := (150.0 + 55.0 * (i % 3)) * minf(1.0, q * 3.2)
			var rise := minf(1.0, q * 2.6)
			s.position = c + Vector2(cos(a) * r, sin(a) * r * 0.34 + (1.0 - rise) * 150 - (i % 4) * 42 + 40)
			s.rotation = -PI / 2 + cos(a) * 0.5
			s.scale = Vector2.ONE * lerpf(0.19, 0.3, near) * rise
			s.z_index = 1 if near > 0.5 else -1
			s.modulate = Color.WHITE.darkened(0.45 * (1.0 - near))
	var spin: Tween = b.fx.create_tween()
	spin.tween_method(swirl, 0.0, 1.0, 1.25)
	Vfx.energy(b.back, v.home, Vector2(380, 520), red, 1.1, 1.8, 1.0)
	await b.wait(0.75)
	if b.skipping:
		for s in blades: s.queue_free()
		return
	# they turn towards the enemy and fly
	b.cam(f + Vector2(-90 * d, -140), 1.04)
	for i in blades.size():
		var s: Painted = blades[i]
		var x: UnitView = foes[i % foes.size()]
		b._later(i * 0.034, func():
			if not is_instance_valid(s): return
			s.set_meta("gone", true)
			s.z_index = 2
			s.modulate = Color.WHITE
			var to: Vector2 = x.chest() + Vector2(randf_range(-34, 34), randf_range(-60, 60))
			var way := (to - s.position).normalized()
			s.scale = Vector2(0.4, 0.34)
			s.rotation = way.angle()
			var t := s.create_tween()
			t.tween_property(s, "position", to, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			b.fx.spr("beam", to - way * 260, Color(1, 0.5, 0.5, 0.8), Vector2(2.0, 0.5), Vector2(8.0, 0.1), 0.26, way.angle(), 0, 0.09)
			t.tween_callback(func():
				x.flash()
				if i % 3 == 0: Sound.sfx("slash")
				b.shake(7)
				b.fx.impact(to, d, red, 0.8)
				b.fx.burst("spark", to, Color(1, 0.75, 0.7), 8, 520, 0.4, 0.45, 300))
			t.tween_property(s, "position", to + way * 520, 0.16)
			t.parallel().tween_property(s, "modulate:a", 0.0, 0.16)
			t.tween_callback(s.queue_free))
	await b.wait(0.72)
	if b.skipping: return
	dust(b, f, wide, 6, 0.42, Color(0.92, 0.84, 0.82), 1.0)
	# a dark ring opens in the sky, a thin line of light marks the place
	Sound.sfx("fall")
	b.cam(f + Vector2(-40 * d, -250), 0.98)
	var sky: Vector2 = f + Vector2(10 * d, -470)
	circle(b, sky, red, 0.62, 0.9)
	circle(b, f + Vector2(0, 6), red, minf(0.9, wide / 900.0), 0.75)
	b.fx.spr("pillar", f + Vector2(10 * d, -230), Color(1, 0.3, 0.35, 1), Vector2(0.02, 1.0), Vector2(0.12, 1.0), 0.7)
	rocks(b, f, wide, 14, 190, 0.62)
	b.shake(8)
	await b.wait(0.56)
	if b.skipping: return
	var great := put(b.back, "colossus", sky + Vector2(0, -900), Vector2(0.52, 0.52))
	great.offset = Vector2(0, -600) # its point is the origin
	great.z_index = 1
	var fall := great.create_tween()
	fall.tween_property(great, "position", f + Vector2(10 * d, 14), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(great, "position", f + Vector2(10 * d, 44), 0.05)
	fall.tween_interval(1.15)
	fall.tween_property(great, "modulate:a", 0.0, 0.4)
	fall.tween_callback(great.queue_free)
	await b.wait(0.2)
	if b.skipping: return
	Sound.sfx("land_cut")
	Sound.sfx("break")
	crater(b, f + Vector2(0, 8), wide * 1.05, red)
	column(b, f + Vector2(10 * d, 0), 420, red, 0.7)
	SpiritStrike.shock(b, f + Vector2(0, 8), 1500, red, 0.95)
	SpiritStrike.shock(b, f + Vector2(0, 8), 900, Color("ffd0c0"), 0.55, true)
	dust(b, f, wide * 1.7, 7, 0.55, Color(0.95, 0.86, 0.84), 1.4)
	rocks(b, f, wide * 0.8, 18, 330)
	for x in foes:
		SpiritStrike.slash(b, x.chest(), Vector2(340, 150), randf_range(-0.9, 0.9), red, 0.45, 0.3)
		b.fx.burst("spark", x.chest(), Color(1, 0.7, 0.6), 18, 760, 0.7, 0.5, 400)
	SpiritStrike.great_blow(b, f + Vector2(0, -80), red, 32)
	for i in 5: b._later(0.25 + i * 0.13, func(): SpiritStrike.bolt(b, f + Vector2(randf_range(-0.4, 0.4) * wide, 10), red, 190, 0.22)) # arcs that linger
	await b.wait(0.08)

# ---- the shared telling ----
static func _open(b: Control, v: UnitView, c: Color) -> void:
	circle(b, v.home + Vector2(0, 4), c, 0.34, 1.3)
	Vfx.energy(b.back, v.home, Vector2(280, 400), c, 0.8, 1.4, 1.0)
	b.fx.burst("spark", v.home + Vector2(0, -20), c.lightened(0.4), 14, 300, 0.8, 0.4, -160, true, 60)
	if not b._swings: v.sprite.play("cast", 20.0, false)
	Sound.sfx("buff")
	await b.wait(0.32)

static func picture(n: String) -> String: return {"ice": "ice_a", "sun": "sun", "moon": "moon"}.get(n, "/" + n)

static func _tell(b: Control, v: UnitView, foes: Array, o: Dictionary) -> void:
	var c := Color(o.c)
	var f: Vector2 = b._middle(foes)
	var wide := SpiritStrike.span(foes) if foes.size() > 1 else 420.0
	await _open(b, v, c)
	if b.skipping: return
	b.cam(f + Vector2(-110 * b._dir, -170), 1.04 if foes.size() > 2 else 1.12)
	await _cross(b, v, foes, o, c, f, wide)
	if b.skipping: return
	await _great(b, v, foes, o, c, f, wide)
	if b.skipping: return
	_land(b, foes, o, c, f, wide)
	await b.wait(0.08)

## Everything that happens the moment the great blow lands.
## What the final blow sounds like: its element, and lighter when only one enemy is struck.
static func landing(o: Dictionary, foes: Array) -> String:
	if o.get("great", "") == "wave" or o.get("piece", "") == "dragon": return "water"
	if foes.size() == 1 and o.get("great", "") == "burst": return "heavy"
	return {"fire": "land_fire", "fire_pillar": "land_fire", "ice": "land_ice", "rock": "land_rock", "dark": "land_dark", "spark": "land_light"}.get(o.burst, "land_cut")

static func _land(b: Control, foes: Array, o: Dictionary, c: Color, f: Vector2, wide: float) -> void:
	Sound.sfx(landing(o, foes))
	SpiritStrike.shock(b, f + Vector2(0, 8), wide * 1.7, c, 0.9)
	if foes.size() > 1: SpiritStrike.shock(b, f + Vector2(0, 8), wide, c.lightened(0.6), 0.55, true)
	if o.get("soil", false):
		crater(b, f + Vector2(0, 8), wide * 0.95, c)
		rocks(b, f, wide * 0.8, 12, 280)
		dust(b, f, wide * 1.4, 6, 0.42, Color(0.8, 0.76, 0.78).lerp(c, 0.12), 1.2)
	column(b, f, minf(460, wide * 0.6), c, 0.6)
	b._tone = c
	for x in foes: b._burst(x, o.burst, foes.size())
	SpiritStrike.great_blow(b, f + Vector2(0, -80), c, 28 if foes.size() > 1 else 22)

static func _cross(b: Control, v: UnitView, foes: Array, o: Dictionary, c: Color, f: Vector2, wide: float) -> void:
	var d: float = b._dir
	var n := int(o.get("n", 1))
	var k2 := float(o.get("k2", 0.34))
	match str(o.get("cross", "")):
		"cuts", "moon":
			if o.cross == "moon":
				var m := SpiritStrike.piece(b.back, "moon", f + Vector2(0, 40), Vector2(0.6, 0.6))
				m.modulate = Color(1, 1, 1, 0) if o.has("red") else Color(0.55, 0.75, 1.5, 0)
				var t := m.create_tween()
				t.tween_property(m, "position:y", f.y - 260, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				t.parallel().tween_property(m, "modulate:a", 1.0, 0.3)
				SpiritStrike.fade(m, 0.5, 2.2)
				Sound.sfx("dark")
				await b.wait(0.45)
				if b.skipping: return
			b._blink(v, f + Vector2(-(130 + wide * 0.12) * d, 4))
			b._moved = true
			for i in n:
				if b.skipping: return
				var t: float = v.swing("attack" if i % 2 == 0 else "attack2", 48.0, 3)
				await b.wait(minf(t, 0.16))
				Sound.sfx("slash")
				var tilt: float = [-0.32, 0.36, -0.06, 0.62, -0.7, 0.12][i % 6]
				SpiritStrike.slash(b, f + Vector2(0, -95), Vector2(wide * 0.9 + 260, 300), tilt * d, c, 0.55, 0.42 if i % 2 == 0 else -0.42)
				b.shake(9)
				for x in foes:
					x.flash()
					b.fx.burst("spark", x.chest(), c.lightened(0.5), 9, 520, 0.5, 0.45, 300)
			await b.wait(0.14)
			b._blink(v, v.home)
			v.sprite.trailing = false
			v.sprite.play("cast", 22.0, false)
			await b.wait(0.12)
		"volley":
			var art: String = o.piece2
			var glow := art.begins_with("fx/")
			for i in n: # they gather above the caster, then fly
				var x: UnitView = foes[i % foes.size()]
				var a := PI + PI * (i + 0.5) / n
				var from: Vector2 = v.home + Vector2(cos(a) * 190, sin(a) * 150 - 130)
				var s := Painted.new()
				s.texture = Db.tex(art)
				s.position = from
				if glow:
					s.modulate = c.lightened(0.25)
					s.material = CanvasItemMaterial.new()
					s.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
				var z := 0.75 if glow else k2
				s.scale = Vector2.ZERO
				b.fx.add_child(s)
				var to: Vector2 = x.chest() + Vector2(randf_range(-40, 40), randf_range(-60, 50))
				var way := (to - from).normalized()
				var lies := art.ends_with("flame") or art.ends_with("shard") # painted standing up
				var t := s.create_tween()
				t.tween_interval(0.001 + i * 0.012)
				t.tween_property(s, "scale", Vector2.ONE * z, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				t.tween_property(s, "position:y", from.y - 14, 0.14 + i * 0.022)
				t.tween_callback(func():
					if glow or art.ends_with("blade"): s.rotation = way.angle() + (PI / 2 if lies else 0.0))
				t.tween_property(s, "position", to, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				t.tween_callback(func():
					x.flash()
					if i % 3 == 0: Sound.sfx({"fx/shard": "ice", "fx/flame": "fire", "grand/rock_a": "rock"}.get(o.piece2, "wind"), 0.12, -5.0)
					b.shake(6)
					b.fx.impact(to, d, c, 0.7)
					b.fx.burst("spark", to, c.lightened(0.4), 7, 460, 0.5, 0.45, 200))
				t.tween_property(s, "modulate:a", 0.0, 0.1)
				t.tween_callback(s.queue_free)
			await b.wait(0.46 + n * 0.034)
		"beam":
			var from := v.chest() + Vector2(60 * d, -10)
			b.fx.gather(from, v.home, c, 0.3)
			await b.wait(0.22)
			Sound.sfx("fire")
			var r := Vfx.make(b.fx, "beam", from, c, 1.5, d, 0.85)
			var aim := (f + Vector2(0, -90) - from)
			r.rotation = aim.angle() if d > 0 else (-aim).angle()
			for i in 4:
				b._later(i * 0.12, func():
					b.shake(9)
					for x in foes:
						x.flash()
						b.fx.burst("spark", x.chest(), c.lightened(0.4), 7, 560, 0.5, 0.45, 200))
			await b.wait(0.6)
		"wave": await _wave(b, v, foes, c, f, wide, float(o.get("k2", 0.5)))
		"rings":
			for i in 3:
				if b.skipping: return
				Sound.sfx("heavy" if i == 2 else "bell")
				for j in 2: b.fx.spr("ring", v.chest(), Color(c, 0.9), b.fx.one(0.1), b.fx.one(3.6 + j), 0.6, 0, 0, j * 0.06)
				for x in foes:
					b._later(0.14, func():
						x.flash()
						b.fx.spr("ring", x.chest(), Color(c.lightened(0.4), 0.9), b.fx.one(1.0), b.fx.one(0.1), 0.3))
				b.shake(6 + i * 3)
				await b.wait(0.24)
		"rift":
			var from := v.home + Vector2(80 * d, 8)
			for i in 7:
				if b.skipping: return
				var p := from.lerp(f, i / 6.0)
				Vfx.make(b.back, "fissure", p, c, 0.9 + i * 0.08, d, 1.2)
				rocks(b, p, 90, 3, 150)
				dust(b, p, 120, 2, 0.2, Color(0.8, 0.74, 0.72), 0.7)
				b.shake(5 + i)
				if i % 2 == 0: Sound.sfx("rock")
				await b.wait(0.06)
		"threads":
			for i in n:
				var a := randf_range(-0.9, 0.9)
				b._later(i * 0.035, func():
					var p := f + Vector2(randf_range(-0.36, 0.36) * wide, -100 + randf_range(-70, 60))
					b.fx.spr("beam", p, c.lightened(0.5), Vector2(0.2, 0.16), Vector2(wide / 36.0, 0.1), 0.9, a)
					if i % 3 == 0: Sound.sfx("slash"))
			await b.wait(0.4 + n * 0.035)
			for x in foes: x.flash()
			b.shake(12)
			await b.wait(0.18) # drawn tight
		"mirrors":
			Sound.sfx("light")
			for i in 6:
				var a := TAU * i / 6 + 0.3
				var p := f + Vector2(cos(a) * wide * 0.5, sin(a) * 60 - 20)
				var s := put(b.back if sin(a) < 0 else b.fx, "mirror", p, Vector2(0.0, 0.42))
				s.offset = Vector2(0, -300)
				var t := s.create_tween()
				t.tween_interval(0.001 + i * 0.05)
				t.tween_property(s, "scale:x", 0.42, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				SpiritStrike.fade(s, 0.3, 1.35)
			await b.wait(0.5)
			for i in 9:
				if b.skipping: return
				var a := TAU * i * 0.38
				var p := f + Vector2(cos(a) * wide * 0.48, sin(a) * 60 - 150)
				var q := f + Vector2(cos(a + 2.4) * wide * 0.48, sin(a + 2.4) * 60 - 150)
				b.fx.spr("beam", (p + q) / 2, c.lightened(0.4), Vector2(p.distance_to(q) / 64.0, 1.2), Vector2(p.distance_to(q) / 64.0, 0.05), 0.4, (q - p).angle())
				foes[i % foes.size()].flash()
				Sound.sfx("light", 0.15, -3.0)
				b.shake(5)
				await b.wait(0.06)
		"still": # all light is drawn into one point, and there is no sound
			for i in 4: b.fx.spr("ring", f + Vector2(0, -110), Color(c, 0.9), b.fx.one(5.0 - i * 0.5), b.fx.one(0.05), 0.6, 0, 0, i * 0.1)
			circle(b, f + Vector2(0, 6), c, minf(0.9, wide / 900.0), 1.3)
			for i in 22:
				var a := randf() * TAU
				var s: Sprite2D = b.fx.spr("spark", f + Vector2(cos(a) * 380, sin(a) * 200 - 100), c.lightened(0.5), b.fx.one(0.7), b.fx.one(0.2), 0.7, 0, 0, i * 0.01)
				s.create_tween().tween_property(s, "position", f + Vector2(0, -110), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			await b.wait(0.75)

static func _wave(b: Control, v: UnitView, foes: Array, c: Color, f: Vector2, wide: float, k: float) -> void:
	var d: float = b._dir
	Sound.sfx("water")
	for i in 2:
		var s := put(b.back if i == 0 else b.fx, "wave", Vector2(v.home.x - 120 * d, f.y + 20 + i * 40), Vector2.ZERO)
		s.offset = Vector2(0, -430)
		var z := k * (1.0 if i == 0 else 0.55)
		s.modulate.a = 0.95
		var t := s.create_tween()
		t.tween_property(s, "scale", Vector2(z * d, z), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(s, "position:x", v.home.x + 120 * d, 0.28)
		t.tween_property(s, "position:x", f.x + (wide * 0.35 + i * 60) * d, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(s, "position:x", f.x + (wide * 0.35 + 460) * d, 0.35)
		t.parallel().tween_property(s, "modulate:a", 0.0, 0.35)
		t.tween_callback(s.queue_free)
	for i in 6: b._later(0.25 + i * 0.07, func(): b.fx.burst("smoke", v.home.lerp(f, i / 5.0), Color(0.8, 0.94, 1, 0.5), 7, 300, 0.8, 0.9, -40, false, 60, false))
	await b.wait(0.62)
	b.shake(16)
	for x in foes:
		x.flash()
		b.fx.burst("spark", x.chest(), Color(0.85, 0.97, 1), 16, 620, 0.7, 0.5, 500)

static func _great(b: Control, v: UnitView, foes: Array, o: Dictionary, c: Color, f: Vector2, wide: float) -> void:
	var d: float = b._dir
	var k := float(o.get("k", 0.7))
	match str(o.great):
		"fall":
			var sky := f + Vector2(0, -470)
			Sound.sfx("fall")
			circle(b, sky, c, 0.6 * minf(1.0, k + 0.3), 0.8)
			circle(b, f + Vector2(0, 6), c, minf(0.85, wide / 950.0), 0.6)
			b.fx.spr("pillar", f + Vector2(0, -230), Color(c, 1), Vector2(0.02, 1.0), Vector2(0.14, 1.0), 0.6)
			if o.get("soil", false): rocks(b, f, wide, 9, 170, 0.5)
			await b.wait(0.46)
			if b.skipping: return
			var s := SpiritStrike.piece(b.back, picture(o.piece), sky + Vector2(0, -620), Vector2.ONE * k)
			var tall := s.texture.get_height() / Painted.SHARP
			s.offset = Vector2(0, -tall / 2 + (60 if o.piece != "sun" else 200))
			var t := s.create_tween()
			t.tween_property(s, "position", f + Vector2(0, 16), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			if o.piece == "sun": t.parallel().tween_property(s, "rotation", 0.6, 0.22)
			t.tween_property(s, "position", f + Vector2(0, 30), 0.05)
			if o.piece == "sun":
				t.tween_property(s, "scale", Vector2.ONE * k * 1.7, 0.25).set_ease(Tween.EASE_OUT)
				t.parallel().tween_property(s, "modulate:a", 0.0, 0.25)
			else:
				t.tween_interval(0.85)
				t.tween_property(s, "modulate:a", 0.0, 0.4)
			t.tween_callback(s.queue_free)
			await b.wait(0.22)
		"swing": # a giant weapon comes down in an arc, turning about its grip
			var s := put(b.back, o.piece, f + Vector2(-(wide * 0.25 + 250 * k) * d, 60), Vector2(k * d, k))
			var tall := s.texture.get_height() / Painted.SHARP
			var side := s.texture.get_width() / Painted.SHARP
			var grip: Vector2 = {"scythe": Vector2(-side * 0.27, -tall * 0.42)}.get(o.piece, Vector2(0, -tall * 0.44))
			s.offset = grip
			s.rotation = -1.0 * d
			s.modulate = Color(1, 1, 1, 0)
			var hook: bool = o.piece == "scythe"
			if hook:
				s.scale.x = -k * d # its blade points at the enemy
				s.rotation = -0.9 * d
			var end := (0.85 if hook else 1.12) * d
			var t := s.create_tween()
			t.tween_property(s, "modulate:a", 1.0, 0.16)
			t.parallel().tween_property(s, "rotation", s.rotation - 0.25 * d, 0.34).set_ease(Tween.EASE_OUT)
			t.tween_property(s, "rotation", end, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_property(s, "rotation", end - 0.05 * d, 0.09)
			t.tween_interval(0.5)
			t.tween_property(s, "modulate:a", 0.0, 0.3)
			t.tween_callback(s.queue_free)
			Vfx.energy(b.back, v.home, Vector2(330, 480), c, 0.8, 0.8, 0.9)
			Sound.sfx("swing")
			if b._swings: v.swing("attack", 26.0)
			await b.wait(0.4)
			if b.skipping: return
			SpiritStrike.slash(b, f + Vector2(-60 * d, -190), Vector2(wide * 0.7 + 420, 560), (0.55 if hook else 0.8) * d, c, 0.55, 0.6)
			await b.wait(0.11)
		"rise":
			circle(b, f + Vector2(0, 6), c, minf(0.9, wide / 900.0), 0.9)
			Sound.sfx("dark" if o.burst == "dark" else "rock")
			rocks(b, f, wide, 9, 150, 0.4)
			b.shake(7)
			await b.wait(0.34)
			if b.skipping: return
			var n := 3 if o.piece == "ice" else 1
			for i in n:
				var s := SpiritStrike.piece(b.back, picture(o.piece), f + Vector2((i - (n - 1) / 2.0) * wide * 0.3, 14 + (i % 2) * 14), Vector2(k, 0.0))
				var tall := s.texture.get_height() / Painted.SHARP
				var floats: bool = o.piece in ["mask", "clock"]
				s.offset = Vector2(0, -tall / 2 + 16)
				var t := s.create_tween()
				if floats:
					s.scale = Vector2.ONE * k * 0.5
					s.modulate.a = 0.0
					t.tween_property(s, "scale", Vector2.ONE * k, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
					t.parallel().tween_property(s, "modulate:a", 1.0, 0.2)
				else:
					t.tween_interval(0.001 + i * 0.06)
					t.tween_property(s, "scale:y", k * 1.14, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
					t.tween_property(s, "scale:y", k, 0.1)
				t.tween_interval(0.35 if o.has("shatter") else 0.8)
				if o.has("shatter"):
					t.tween_property(s, "modulate", Color(2.4, 2.4, 2.6, 1), 0.08)
					t.tween_callback(func(): b.fx.burst("shard", s.position + Vector2(0, -tall * k * 0.5), c.lightened(0.5), 40, 800, 1.0, 0.8, 700, false, tall * k * 0.35, false))
				t.tween_property(s, "modulate:a", 0.0, 0.16 if o.has("shatter") else 0.4)
				t.tween_callback(s.queue_free)
			await b.wait(0.48 if o.piece in ["mask", "clock"] else 0.2 + n * 0.05)
		"beast": # it comes from behind the caster and goes straight through all of them
			var from: Vector2 = v.home + Vector2(-330 * d, -230)
			var s := put(b.fx, o.piece, from, Vector2(k * d, k) * 0.4)
			s.modulate.a = 0.0
			Sound.sfx("roar" if o.piece != "eagle" else "wind")
			var to: Vector2 = f + Vector2(-80 * d, -140)
			var t := s.create_tween()
			t.tween_property(s, "modulate:a", 1.0, 0.14)
			t.parallel().tween_property(s, "scale", Vector2(k * d, k), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(s, "position", v.home + Vector2(-60 * d, -300), 0.4).set_ease(Tween.EASE_OUT)
			t.tween_property(s, "rotation", 0.24 * d, 0.1)
			t.tween_property(s, "position", to, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_property(s, "position", to + Vector2(980 * d, -60), 0.4)
			t.parallel().tween_property(s, "rotation", -0.1 * d, 0.3)
			t.parallel().tween_property(s, "modulate:a", 0.0, 0.2).set_delay(0.2)
			t.tween_callback(s.queue_free)
			for i in 10:
				b._later(0.2 + i * 0.05, func():
					if not is_instance_valid(s): return
					var g := put(b.back, o.piece, s.position, s.scale)
					g.rotation = s.rotation
					g.modulate = Color(c, 0.32)
					SpiritStrike.fade(g, 0.3)
					b.fx.burst("spark", s.position, c.lightened(0.4), 8, 260, 0.7, 0.5, 60, false, 120))
			await b.wait(0.76)
		"tornado":
			Sound.sfx("wind")
			for i in 4: Vfx.energy(b.back if i % 2 == 0 else b.fx, f + Vector2((i - 1.5) * 40, 10), Vector2(wide * (0.42 + 0.12 * i), 620) * k, c if i % 2 == 0 else c.lightened(0.4), 1.5, 2.4 + i * 0.4, 0.95 if i % 2 == 0 else 0.45)
			for i in 26:
				b._later(i * 0.03, func():
					var s := put(b.fx if i % 2 else b.back, "rock_" + ["a", "b", "c"][i % 3], f, Vector2.ONE * randf_range(0.07, 0.2))
					var a0 := randf() * TAU
					var t := s.create_tween()
					t.tween_method(func(q: float):
						var a := a0 + q * 11.0
						s.position = f + Vector2(cos(a) * (60 + q * wide * 0.34), sin(a) * 34 - q * 430 * k)
						s.rotation = a, 0.0, 1.0, 0.95)
					t.parallel().tween_property(s, "modulate:a", 0.0, 0.25).set_delay(0.7)
					t.tween_callback(s.queue_free))
			for i in 5:
				if b.skipping: return
				SpiritStrike.slash(b, f + Vector2(randf_range(-60, 60), -70 - i * 45), Vector2(wide * 0.8, 200), randf_range(-0.25, 0.25), c, 0.4, 0.5 if i % 2 else -0.5)
				for x in foes: x.flash()
				Sound.sfx("slash")
				b.shake(9)
				await b.wait(0.15)
		"rain":
			var n := int(o.get("n", 16))
			var k2 := float(o.get("k2", 0.32))
			circle(b, f + Vector2(0, -480), c, 0.7, 1.2)
			if o.has("sky"): circle(b, f + Vector2(0, 6), c, minf(0.9, wide / 900.0), 1.2)
			Sound.sfx("light")
			await b.wait(0.3)
			for i in n:
				var x: UnitView = foes[i % foes.size()]
				var to: Vector2 = x.home + Vector2(randf_range(-70, 70), randf_range(-10, 14))
				b._later(i * 0.035, func():
					var s := Painted.new()
					s.texture = Db.tex(o.piece2)
					s.position = to + Vector2(-150 * d, -640)
					s.rotation = (Vector2(150 * d, 640)).angle()
					var star: bool = o.piece2.begins_with("fx/")
					s.scale = Vector2(4.2, 1.1) if star else Vector2.ONE * k2
					s.modulate = c.lightened(0.35) if star else Color(1.25, 1.1, 0.7) if o.burst == "spark" else Color.WHITE
					if star:
						s.material = CanvasItemMaterial.new()
						s.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
					s.offset = Vector2(-340 if not star else 0, 0)
					b.fx.add_child(s)
					var t := s.create_tween()
					t.tween_property(s, "position", to, 0.16)
					t.tween_callback(func():
						x.flash()
						b.shake(6)
						if i % 3 == 0: Sound.sfx("slash")
						b.fx.impact(to + Vector2(0, -30), d, c, 0.7)
						SpiritStrike.shock(b, to, 200, c, 0.35))
					if not star: t.tween_interval(0.45)
					t.tween_property(s, "modulate:a", 0.0, 0.16)
					t.tween_callback(s.queue_free))
			await b.wait(0.2 + n * 0.035)
		"fireworks":
			var n := int(o.get("n", 5))
			for i in n:
				if b.skipping: return
				var x: UnitView = foes[i % foes.size()]
				var p: Vector2 = x.chest() + Vector2(randf_range(-60, 60), randf_range(-170, 0))
				var h: Color = [c, Color("ffd040"), Color("ff5aa0"), Color("60d0ff")][i % 4]
				b.fx.shoot("spark", v.chest() + Vector2(0, -120), p, h, 1.2)
				b._later(0.2, func():
					Sound.sfx("fire")
					b.shake(10)
					x.flash()
					b.fx.spr("rays", p, h, b.fx.one(0.1), b.fx.one(1.0), 0.6, randf() * 6)
					b.fx.spr("ring", p, h.lightened(0.4), b.fx.one(0.1), b.fx.one(1.5), 0.5)
					b.fx.burst("spark", p, h.lightened(0.3), 46, 760, 1.1, 0.7, 260)
					b.fx.burst("smoke", p, Color(0.5, 0.42, 0.5, 0.5), 7, 200, 1.0, 1.0, -30, false, 30, false))
				await b.wait(0.13)
			await b.wait(0.24)
		"wave": await _wave(b, v, foes, c, f, wide, k)
		"burst":
			circle(b, f + Vector2(0, 6), c, minf(0.85, wide / 900.0), 0.5)
			for i in 14:
				var a := randf() * TAU
				var s: Sprite2D = b.fx.spr("spark", f + Vector2(cos(a) * 300, sin(a) * 150 - 80), c.lightened(0.4), b.fx.one(0.8), b.fx.one(0.2), 0.32)
				s.create_tween().tween_property(s, "position", f + Vector2(0, -80), 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			await b.wait(0.34)

## A great skill for the own side: something holy stands up behind the team and its light runs through everyone.
static func _bless(b: Control, v: UnitView, allies: Array, o: Dictionary) -> void:
	var c := Color(o.c)
	var f: Vector2 = b._middle(allies)
	var k := float(o.k)
	var wide := SpiritStrike.span(allies)
	await _open(b, v, c)
	if b.skipping: return
	b.cam(f + Vector2(0, -190), 1.04)
	circle(b, f + Vector2(0, 6), c, minf(0.95, wide / 850.0), 1.6)
	Sound.sfx("bell" if o.bless == "bell" else "heal")
	b.fx.spr("rays", f + Vector2(0, -280), Color(c, 0.55), b.fx.one(0.4), b.fx.one(2.4), 1.7, 0, 0.5).reparent(b.back)
	var s := SpiritStrike.piece(b.back, picture(o.bless), f + Vector2(0, 10), Vector2.ONE * k * 0.3)
	var tall := s.texture.get_height() / Painted.SHARP
	s.offset = Vector2(0, -tall / 2)
	s.modulate = Color(1.15, 1.15, 1.15, 0)
	var t := s.create_tween()
	t.tween_property(s, "scale", Vector2.ONE * k, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(s, "modulate:a", 0.9, 0.25)
	if o.bless == "bell":
		for i in 3:
			t.tween_property(s, "rotation", 0.07 * (1 if i % 2 else -1), 0.13)
	else: t.tween_property(s, "scale", Vector2.ONE * k * 1.05, 0.5)
	t.tween_property(s, "modulate:a", 0.0, 0.5)
	t.tween_callback(s.queue_free)
	await b.wait(0.62)
	if b.skipping: return
	for i in 3: b.fx.spr("ring", f + Vector2(0, -150), Color(c, 0.8), b.fx.one(0.2), b.fx.one(4.0 + i), 0.8, 0, 0, i * 0.12)
	for x in allies:
		column(b, x.home, 120, c, 0.9)
		b.fx.spr("ground", x.home, Color(c, 1), b.fx.one(0.2), b.fx.one(0.9), 0.9)
		b.fx.burst("petal", x.home + Vector2(0, -200), c.lightened(0.5), 10, 130, 1.5, 0.55, 120, false, 70, false)
		b.fx.burst("spark", x.home + Vector2(0, -20), c.lightened(0.4), 12, 240, 1.1, 0.45, -90, true, 50)
	await b.wait(0.2)
