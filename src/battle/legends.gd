class_name Legends
## The great skills of the LR fighters. No two may share a way of moving: how the caster starts it, how it crosses the field,
## and how it ends are different for each. Every function ends at the moment the numbers should appear.

const ALL := ["mapmaker_big", "namekeeper_big", "inquisitor_big", "champion_big", "hunter_big", "ashcommander_big", "devourer_foe_big", "vaelthar_foe_big", "azrael_foe_big", "lastangel_big", "second_big", "deeplantern_big", "lastwall_big", "rootgate_big", "dragonfather_big", "orderking_big", "severin_4", "warden_big", "kael_foe_big", "judge_big", "goldcaptain_big", "failed_big", "asahiko_u", "yorunagi_u", "ryusen_u", "homurei_u", "ikazu_u", "senrei_u", "hagane_u", "yumekaze_u", "shijima_u", "kanenari_u", "gouen_u", "reiha_u", "bankoku_u", "amakaze_u", "hoshimi_u", "choir_big", "toma_ux", "seraphine_u", "devourer_big", "belfry_big", "kael_u", "draeven_u", "elyndra_u", "azrael_u", "vaelthar_u", "schism_big", "authority_big", "prisoner_big", "starwave_big", "pageeater_big", "seer_big", "first_big"]
## Finished but not yet approved: seen only in the films (WAITING=1), the game plays the old one.
const WAITING: Array[String] = ["failed_big", "rootgate_big", "seer_big", "prisoner_big", "schism_big", "lastwall_big", "authority_big", "starwave_big", "deeplantern_big", "first_big", "second_big", "lastangel_big", "azrael_foe_big", "vaelthar_foe_big", "devourer_foe_big", "ashcommander_big", "hunter_big", "champion_big", "inquisitor_big", "namekeeper_big", "mapmaker_big"]
static func ready(id: String) -> bool: return id in ALL and (not id in WAITING or OS.has_environment("WAITING"))
static func has(id: String) -> bool: return ready(called(id))
## Enemies who are people you know, or echoes of them, use the same great skills.
const AS := {"dragonfather_big": "draeven_u", "kael_foe_big": "kael_u", "azrael_foe_big": "azrael_u", "vaelthar_foe_big": "vaelthar_u", "toma_foe_big": "toma_ux", "devourer_foe_big": "devourer_big", "echo_gouen_3": "gouen_u", "echo_reiha_3": "reiha_u", "echo_bankoku_3": "bankoku_u", "echo_amakaze_3": "amakaze_u", "echo_hoshimi_3": "hoshimi_u",
	"perfect_seraphine_3": "seraphine_u", "perfect_kael_3": "kael_foe_big", "perfect_draeven_3": "draeven_u", "perfect_elyndra_3": "elyndra_u", "perfect_azrael_3": "azrael_u"}
static func called(id: String) -> String:
	if ready(id): return id
	var other: String = AS.get(id, id)
	return other if ready(other) else AS.get(other, other)

static func play(b: Control, id: String, v: UnitView, at: Array) -> void:
	var f: Vector2 = b._middle(at)
	var wide := SpiritStrike.span(at)
	match called(id):
		"asahiko_u": await _supernova(b, v, at, f, wide)
		"yorunagi_u": await _maelstrom(b, v, at, f, wide)
		"ryusen_u": await _ride(b, v, at, f, wide)
		"homurei_u": await _starfall(b, v, at, f, wide)
		"ikazu_u": await _tempest(b, v, at, f, wide)
		"senrei_u": await _cradle(b, v, at, f, wide)
		"hagane_u": await _sphere(b, v, at, f, wide)
		"yumekaze_u": await _masquerade(b, v, at, f, wide)
		"shijima_u": await _stopped(b, v, at, f, wide)
		"kanenari_u": await _constellation(b, v, at, f, wide)
		"gouen_u": await _kingfall(b, v, at, f, wide)
		"reiha_u": await _voyage(b, v, at, f, wide)
		"bankoku_u": await _conquest(b, v, at, f, wide)
		"amakaze_u": await _last_word(b, v, at, f, wide)
		"hoshimi_u": await _final_stitch(b, v, at, f, wide)
		"toma_ux": await _wheel(b, v, at, f, wide)
		"choir_big": await _high_tide(b, v, at, f, wide)
		"seraphine_u": await Awaken.judgement(b, v, at, f, wide)
		"rootgate_big": await Gatekeeper.shuts(b, v, at, f, wide)
		"lastwall_big": await FallingWall.falls(b, v, at, f, wide)
		"deeplantern_big": await ManyArms.seizes(b, v, at, f, wide)
		"second_big": await Oathkeeper.thrusts(b, v, at, f, wide)
		"lastangel_big": await LastFlight.falls(b, v, at, f, wide)
		"azrael_foe_big": await WholeAgain.ends(b, v, at, f, wide)
		"vaelthar_foe_big": await Orrery.closes(b, v, at, f, wide)
		"devourer_foe_big": await Pounce.leaps(b, v, at, f, wide)
		"ashcommander_big": await Felled.fells(b, v, at, f, wide)
		"hunter_big": await Quarry.shot(b, v, at, f, wide)
		"champion_big": await LastSeal.turns(b, v, at, f, wide)
		"inquisitor_big": await BurningQuestion.asks(b, v, at, f, wide)
		"namekeeper_big": await StruckOut.strikes(b, v, at, f, wide)
		"mapmaker_big": await Survey.stamps(b, v, at, f, wide)
		"orderking_big": await Osric.order(b, v, at, f, wide)
		"dragonfather_big": await Vorgath.saw(b, v, at, f, wide)
		"severin_4": await Bodies.sentence(b, v, at, f, wide)
		"warden_big": await Bodies.lamp(b, v, at, f, wide)
		"judge_big": await Bodies.verdict(b, v, at, f, wide)
		"kael_foe_big": await Bodies.heartbeat(b, v, at, f, wide)
		"goldcaptain_big": await Bodies.peace(b, v, at, f, wide)
		"failed_big": await Bodies.person(b, v, at, f, wide)
		"devourer_big": await Bodies.devour(b, v, at, f, wide)
		"belfry_big": await Bodies.tolls(b, v, at, f, wide)
		"kael_u": await Later.deaths(b, v, at, f, wide)
		"draeven_u": await Later.breath(b, v, at, f, wide)
		"elyndra_u": await Later.futures(b, v, at, f, wide)
		"azrael_u": await Later.kind_end(b, v, at, f, wide)
		"vaelthar_u": await Later.before_stars(b, v, at, f, wide)
		"schism_big": await SevenCrowns.war(b, v, at, f, wide)
		"authority_big": await GreatWheel.rolls(b, v, at, f, wide)
		"prisoner_big": await Unchained.swings(b, v, at, f, wide)
		"starwave_big": await Tide.breaks(b, v, at, f, wide)
		"pageeater_big": await Bodies.leaf(b, v, at, f, wide)
		"seer_big": await Foreseen.strikes(b, v, at, f, wide)
		"first_big": await OneHand.lowers(b, v, at, f, wide)
	unveil(b)

## The air clears after a great skill, and nothing half-finished stays behind if it was skipped.
static func unveil(b: Control) -> void:
	for x in b.get_tree().get_nodes_in_group("veil"):
		x.remove_from_group("veil")
		var t: Tween = x.create_tween()
		t.tween_property(x, "color:a", 0.0, 0.55).set_delay(0.12)
		t.tween_callback(x.queue_free)
	if b.skipping: # nothing half-finished may stay behind
		Nav.unmute()
		for host in [b.back, b.fx]: for x in host.get_children(): x.queue_free()
		for x in b.ground.get_children(): if not x is UnitView: x.queue_free()
		for x in b.views:
			x.sprite.frozen = 0.0
			x.scale = Vector2.ONE
			x.z_index = 0
			x.sprite.rotation = 0.0
			x.sprite.visible = true
			x.sprite.flip = x.turned()
			if not x.dead:
				x.settle()
				x.modulate.a = 1.0
				if x.sprite.anim == "big": x.idle()
			x.sprite.modulate = x._tint()

# ---- building blocks ----
static func put(host: Node, n: String, p: Vector2, s := Vector2.ONE, glow := false) -> Painted: return SpiritStrike.piece(host, "/" + n, p, s, glow)

## The whole scene takes on a colour behind the fighters. play() lets it go at the end.
static func veil(b: Control, c: Color, a: float, over := 0.25) -> void:
	var r := ColorRect.new()
	r.color = Color(c, 0.0)
	r.size = Vector2(4000, 2000)
	r.position = Vector2(-2000, -600)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.back.add_child(r)
	b.back.move_child(r, 0)
	r.add_to_group("veil")
	r.create_tween().tween_property(r, "color:a", a, over)

## A blink of light over everything.
static func blink(b: Control, c: Color, a := 0.7, dur := 0.25) -> void:
	var r := ColorRect.new()
	r.color = Color(c, a)
	r.size = Vector2(4000, 2000)
	r.position = Vector2(-2000, -600)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.z_index = 1 # over a fighter who has been brought to the front, too
	b.fx.add_child(r)
	SpiritStrike.fade(r, dur)

## Takes a fighter off their feet: up, a moment in the air, and down again.
static func lift(x: UnitView, h: float, up: float, hold: float, down: float) -> void:
	if x.dead or x.thrown: return
	var y := x.base_y
	var t := x.sprite.create_tween()
	x.loose.append(t)
	t.tween_property(x.sprite, "position:y", y - h, up).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if hold > 0: t.tween_interval(hold)
	t.tween_property(x.sprite, "position:y", y, down).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

static func leave(x: Node2D, t: Tween, dur := 0.35) -> void:
	t.tween_property(x, "modulate:a", 0.0, dur)
	t.tween_callback(x.queue_free)

## Water thrown up from the ground: it rises, and falls back.
static func splash(b: Control, p: Vector2, wide: float, high: float, up := 0.13, down := 0.3, host: Node = null) -> void:
	var s := put(host if host else b.back, "tide", p, Vector2(wide, 0.0))
	s.offset = Vector2(0, -300)
	var m := ShaderMaterial.new()
	m.shader = load("res://src/battle/shaders/soft.gdshader")
	s.material = m
	var t := s.create_tween()
	t.tween_property(s, "scale:y", high, up).set_ease(Tween.EASE_OUT)
	t.tween_property(s, "scale:y", 0.0, down).set_ease(Tween.EASE_IN)
	t.tween_callback(s.queue_free)

## Something that happens a little later, unless the player has skipped ahead by then.
static func soon(b: Control, t: float, what: Callable) -> void:
	b._later(t, func(): if not b.skipping: what.call())

## A living picture, centred on p. It ends by itself after dur.
static func light(host: Node, file: String, p: Vector2, s: Vector2, c: Color, dur: float, o := {}) -> ColorRect:
	var q := SpiritStrike.light(host, file, Rect2(p - s / 2, s), c, dur, o)
	q.pivot_offset = s / 2
	return q

## Stretches a stream so that it runs from one point to another.
static func aim(q: ColorRect, from: Vector2, to: Vector2, thick: float) -> void:
	q.size = Vector2(from.distance_to(to), thick)
	q.pivot_offset = Vector2(0, thick / 2)
	q.position = from - Vector2(0, thick / 2)
	q.rotation = (to - from).angle()

## Lightning that jumps from one point to another.
static func arc(b: Control, from: Vector2, to: Vector2, c: Color, thick := 190.0, dur := 0.3) -> void:
	var l := from.distance_to(to) + 10.0
	var q := SpiritStrike.light(b.fx, "bolt", Rect2(from - Vector2(thick / 2, 0), Vector2(thick, l)), c, dur, {"fat": 2.6})
	q.pivot_offset = Vector2(thick / 2, 0)
	q.rotation = (to - from).angle() - PI / 2

static func boom(b: Control, p: Vector2, k: float, c: Color, dur := 0.9, host: Node = null) -> void: light(host if host else b.fx, "blast", p, Vector2(k, k), c, dur)

## A burning rock comes down on p. k: the size of its head.
static func meteor(b: Control, from: Vector2, p: Vector2, k: float, c: Color, dur: float, host: Node) -> void:
	var s := Vector2(k * 4.0, k)
	var q := SpiritStrike.light(host, "comet", Rect2(from, s), c, dur + 0.02)
	q.pivot_offset = Vector2(s.x * 0.875, s.y / 2)
	q.rotation = (p - from).angle()
	q.position = from - q.pivot_offset
	q.create_tween().tween_property(q, "position", p - q.pivot_offset, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

## A copy of the fighter that stands among the others and can be moved about.
static func double(b: Control, v: UnitView, p: Vector2, c: Color) -> UnitSprite:
	var e := UnitSprite.new(v.u.look)
	e.material = Db.wash(v.u.id)
	e.scale = v.sprite.scale
	e.flip = v.sprite.flip
	e.position = p
	e.modulate = c
	e.trail_color = v.sprite.trail_color
	b.ground.add_child(e)
	return e

# ---- Asahiko: Daybreak Verdict ----
## A supernova. He leaps and points, and a spark appears right above the enemy. Every light on the field runs into it: it grows, and grows,
## and the larger it is the harder it pulls them in, until it cannot hold itself any longer.
static func _supernova(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var gold := Color("ff9a2c")
	var d: float = b._dir
	var core := f + Vector2(0, -270)
	veil(b, Color("05020c"), 0.72)
	b.cam(core.lerp(v.home, 0.3) + Vector2(0, 70), 1.0)
	Sound.sfx("swing")
	b.fx.dust(v.home, d)
	v._stop()
	v.sprite.play("cast", 11.0, false)
	v._mv = v.create_tween()
	v._mv.tween_property(v.sprite, "position:y", v.base_y - 100, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	v._mv.tween_property(v.sprite, "position:y", v.base_y - 118, 2.2)
	await b.wait(0.3)
	if b.skipping: return
	Sound.sfx("light")
	b.fx.spr("spark", core, Color(1, 0.95, 0.8), b.fx.one(0.2), b.fx.one(2.6), 0.4, 0, 1.0)
	var grow := 1.75
	var sun := light(b.back, "star", core, Vector2(920, 920), gold, 6.0)
	sun.scale = Vector2.ZERO
	var beat := [0.0]
	sun.create_tween().tween_method(func(q: float): # it swells in pulses, each larger than the last
		sun.scale = Vector2.ONE * (0.05 + 0.95 * pow(q, 1.5)) * (1.0 + 0.07 * sin(q * q * 46.0))
		if b.skipping or q - beat[0] < 0.17 - 0.09 * q: return
		beat[0] = q
		b.shake(2.0 + 9.0 * q)
		b.fx.spr("ring", core, Color(1, 0.8, 0.5, 0.85), b.fx.one(3.0 + 3.6 * q), b.fx.one(0.2 + q), 0.42), 0.0, 1.0, grow)
	for i in 80: # the light of the whole field, more and more of it
		var a := randf() * TAU
		var from := core + Vector2(cos(a), sin(a) * 0.6) * randf_range(380, 900)
		soon(b, grow * 0.9 * pow(i / 80.0, 0.7), func():
			var s: Sprite2D = b.fx.spr("beam", from, Color(1, 0.8, 0.45, 0.95), Vector2(1.6, 0.16), Vector2(3.4, 0.05), 0.4, (core - from).angle())
			s.create_tween().tween_property(s, "position", core, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN))
	for i in 3: soon(b, 0.35 + i * 0.5, func(): Sound.sfx("dark", 0.0, -9.0 + 4.0 * i))
	for x: UnitView in foes: # held at first, then dragged, then off their feet
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_method(func(q: float):
			var k := q * q
			x.position = x.home.lerp(f, 0.55 * k) + Vector2(sin(q * 70.0) * 3.0 * q, 0)
			x.sprite.position.y = x.base_y - 95.0 * k * q
			x.sprite.rotation = signf(f.x - x.home.x) * 0.34 * k, 0.0, 1.0, grow)
	await b.wait(grow)
	if b.skipping: return
	Sound.hush(0.25) # full: for one breath it holds, white
	v.sprite.play("attack", 34.0, false)
	var t := sun.create_tween()
	t.tween_property(sun, "scale", Vector2.ONE * 0.8, 0.13).set_ease(Tween.EASE_OUT)
	t.tween_property(sun, "scale", Vector2.ONE * 1.3, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(sun.queue_free)
	await b.wait(0.21)
	if b.skipping: return
	Sound.sfx("land_fire")
	Sound.sfx("break")
	b.cam(core + Vector2(-90 * d, 100), 0.98)
	b.shake(34)
	blink(b, Color(1, 0.96, 0.86), 0.92, 0.3)
	light(b.back, "nova", core, Vector2(1900, 1500), gold, 1.7)
	soon(b, 0.1, func(): light(b.fx, "nova", core, Vector2(1250, 980), Color("ffc070"), 1.0, {"strength": 0.5}))
	soon(b, 0.22, func():
		SpiritStrike.shock(b, f + Vector2(0, 10), 1700, gold, 0.9)
		b.shake(16))
	for x: UnitView in foes:
		x.flash()
		b.fx.burst("flame", x.home, Color(1, 0.6, 0.25, 0.85), 8, 460, 1.0, 0.6, -200, true, 50)
	v._stop()
	v._mv = v.create_tween()
	v._mv.tween_property(v.sprite, "position:y", v.base_y, 0.3).from(v.base_y - 118).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(0.12)

# ---- Yorunagi: Black Tide ----
## The moon drowns. The field goes under black water that carries its reflection; she spins up out of her own coil of water and dives into it.
## The tide turns upward: bands of sea wind into the moon and take the enemy with them, until they hang inside it. Then she cuts the moon.
static func _maelstrom(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("5f82ff")
	var pale := Color("c4d4ff")
	var d: float = b._dir
	var n := foes.size()
	var up := f + Vector2(0, -262) # the heart of the moon
	var big := 218.0
	var field := Rect2(minf(v.home.x, f.x) - 560, f.y - 190, absf(f.x - v.home.x) + 1120, 400)
	veil(b, Color("03051a"), 0.74)
	Sound.sfx("water")
	Sound.sfx("dark")
	b.cam(v.home.lerp(f, 0.45) + Vector2(0, -170), 1.0)
	var sea := SpiritStrike.light(b.back, "flood", field, c, 5.0, {"source": Vector2((v.home.x - field.position.x) / field.size.x, 0.5), "moon": (f.x - field.position.x) / field.size.x, "opening": 0.13})
	# the moon climbs out of the water behind them
	var moon := _moonsea(b.back, up, big, c, false)
	var glass := _moonsea(b.fx, up, big, c, true)
	_glide(moon, "show", 0.0, 1.0, 0.5, 0.1)
	var climb := moon.create_tween()
	climb.tween_property(moon, "position:y", moon.position.y, 1.0).from(moon.position.y + 300).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# her own water winds up around her
	v.sprite.play("cast", 15.0, false)
	for i in 3:
		var turn := i * TAU / 3
		_ribbon(b.fx if i == 1 else b.back, func(u: float): return v.home + Vector2(cos(turn + u * 8.6) * (118 - 62 * u), 14 - 268 * u + sin(turn + u * 8.6) * 26), 64, c, 0.95, i * 0.06)
	b.fx.burst("spark", v.home, pale, 22, 420, 0.7, 0.8, -160, true, 90)
	await b.wait(0.5)
	if b.skipping: return
	# up, once around with the scythe, and down into the reflection
	Sound.sfx("swing")
	v._stop()
	var top := v.home.lerp(f, 0.42)
	v.sprite.play("attack2", 24.0, false)
	v.sprite.trailing = true
	v._mv = v.create_tween()
	v._mv.tween_property(v, "position:x", top.x, 0.34).set_trans(Tween.TRANS_SINE)
	v._mv.parallel().tween_property(v.sprite, "position:y", v.base_y - 300, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	v._mv.parallel().tween_property(v.sprite, "rotation", TAU * d, 0.4).from(0.0)
	light(b.fx, "crescent", top + Vector2(0, -330), Vector2(520, 520), c, 0.55, {"fat": 0.2, "reach": 2.9}).rotation = -0.6 * d
	await b.wait(0.34)
	if b.skipping: return
	v._stop()
	v.sprite.rotation = 0.0
	v._mv = v.create_tween()
	v._mv.tween_property(v, "position", f + Vector2(-90 * d, 0), 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	v._mv.parallel().tween_property(v.sprite, "position:y", v.base_y + 60, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	v._mv.tween_property(v, "modulate:a", 0.0, 0.04)
	await b.wait(0.17)
	if b.skipping: return
	Sound.sfx("water")
	b.shake(12)
	_crown(b, f + Vector2(-90 * d, 8), 1.0, c, 9)
	SpiritStrike.shock(b, f, wide * 1.3, c, 0.6)
	b.cam(f + Vector2(-20 * d, -214), 1.03)
	# the tide turns: everything loose runs up into the moon
	if is_instance_valid(sea): (sea.material as ShaderMaterial).set_shader_parameter("pull", 1.0)
	Sound.sfx("dark")
	_glide(moon, "fill", 0.0, 1.0, 1.0, 0.12)
	_glide(glass, "fill", 0.0, 1.0, 1.0, 0.12)
	_glide(glass, "show", 0.0, 1.0, 0.4, 0.45)
	for i in 6:
		var a := i * TAU / 6 + 0.3
		_ribbon(b.back if i % 2 else b.fx, func(u: float):
			var w := lerpf(wide * 0.62, 40.0, pow(u, 0.6))
			return (f + Vector2(0, 6)).lerp(up + Vector2(0, 90), pow(u, 1.3)) + Vector2(cos(a + u * 5.4) * w, sin(a + u * 5.4) * w * 0.26), 78 if i % 2 else 58, c, 1.15, i * 0.085)
	for i in 26: # drops that fall the wrong way
		var from := f + Vector2(randf_range(-0.6, 0.6) * wide, randf_range(-20, 60))
		var s: Sprite2D = b.fx.spr("spark", from, pale, b.fx.one(0.5), b.fx.one(0.12), 0.7, 0, 0, i * 0.03)
		s.create_tween().tween_property(s, "position", up + Vector2(randf_range(-90, 90), randf_range(-90, 90)), 0.7 + i * 0.03).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	for i in n:
		var x: UnitView = foes[i]
		x._stop()
		x.sprite.play("hurt", 5.0, false)
		var a1 := i * TAU / n + 0.5
		var spot := up + Vector2(cos(a1), sin(a1) * 0.8) * (92.0 if n > 1 else 0.0) + Vector2(0, 62) # feet
		var side := x.home.x - f.x
		x._mv = x.create_tween()
		x._mv.tween_interval(0.1 + i * 0.05)
		x._mv.tween_method(func(q: float):
			var e := q * q * (3.0 - 2.0 * q)
			var w := sin(q * PI) * 150.0
			x.position = Vector2(lerpf(x.home.x, spot.x, e) + sin(q * TAU + side) * w, lerpf(x.home.y, f.y, e))
			x.sprite.position.y = x.base_y + (spot.y - f.y) * e
			x.sprite.rotation = (0.5 if i % 2 else -0.5) * e + sin(q * PI) * 0.5
			x.scale = Vector2.ONE * lerpf(1.0, 0.74 if n > 2 else 0.86, e), 0.0, 1.0, 0.95)
		x._mv.tween_method(func(q: float): # and there they drift
			x.sprite.position.y = x.base_y + spot.y - f.y + sin(q * 4.0 + i) * 7.0
			x.sprite.rotation = (0.5 if i % 2 else -0.5) + sin(q * 3.0 + i) * 0.12, 0.0, 2.0, 2.0)
	await b.wait(1.22)
	if b.skipping: return
	# one breath of nothing, then three cuts
	b.cam(up + Vector2(0, 40), 1.12)
	await b.wait(0.16)
	if b.skipping: return
	b._moved = true
	v._stop()
	v.modulate.a = 1.0
	var way := [-0.55, 0.62, -0.55 + PI]
	for i in 3:
		if b.skipping: return
		var a: float = way[i] if d > 0 else PI - way[i]
		var dir := Vector2.from_angle(a)
		var from := up - dir * 430
		v.position = Vector2(from.x, f.y)
		v.sprite.position.y = v.base_y + from.y - f.y + 90
		v.sprite.flip = dir.x < 0
		v.sprite.play("attack" if i % 2 else "attack2", 40.0, false, 3)
		v.sprite.trailing = true
		v._mv = v.create_tween().set_parallel()
		v._mv.tween_property(v, "position:x", f.x + dir.x * 430, 0.13)
		v._mv.tween_property(v.sprite, "position:y", v.base_y + dir.y * 430 + up.y - f.y + 90, 0.13)
		Sound.sfx("slash")
		b.shake(8 + i * 5)
		var cut := light(b.fx, "crescent", up, Vector2(720, 720) * (0.86 + i * 0.1), pale, 0.5, {"fat": 0.16, "reach": 1.5})
		cut.rotation = a - PI / 2 + (0.0 if i % 2 else PI)
		_scar(b, up - dir * big * 1.35, up + dir * big * 1.35, 9.0 + i * 5.0, 0.85 - i * 0.17)
		for x: UnitView in foes: x.flash()
		await b.wait(0.17)
	if b.skipping: return
	# she is already standing on the water, her back to it
	v._stop()
	v.position = f + Vector2(-(wide * 0.5 + 90) * d, 34)
	v.sprite.position.y = v.base_y
	v.sprite.flip = v.u.side == 1
	v.sprite.play("idle", 6.0)
	SpiritStrike.shock(b, v.position, 260, c, 0.6)
	b.cam(f + Vector2(-20 * d, -210), 1.0)
	await b.wait(0.24)
	if b.skipping: return
	# the moon comes apart
	Sound.sfx("land_dark")
	blink(b, Color("dfe8ff"), 0.55, 0.3)
	_glide(moon, "split", 0.0, 0.55, 0.42, 0.0, Tween.TRANS_BACK)
	_glide(glass, "split", 0.0, 0.55, 0.42, 0.0, Tween.TRANS_BACK)
	b.shake(16)
	b.fx.burst("spark", up, pale, 46, 900, 1.0, 0.7, 700, true, 120)
	await b.wait(0.3)
	if b.skipping: return
	# and all the sea that was in it falls
	for q in [moon, glass]: if is_instance_valid(q):
		var t: Tween = q.create_tween()
		t.tween_property(q, "position:y", q.position.y + 330, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(q, "modulate:a", 0.0, 0.1).set_delay(0.26)
		t.tween_callback(q.queue_free)
		_glide(q, "split", 0.55, 1.5, 0.34)
		_glide(q, "show", 1.0, 0.0, 0.12, 0.24)
	Sound.sfx("water")
	var fall := light(b.fx, "stream", f, Vector2(10, 10), c, 0.95, {"solid": 0.92, "spread": 0.85})
	aim(fall, up + Vector2(0, -130), f + Vector2(0, 26), minf(wide * 0.95, 620))
	for x: UnitView in foes:
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_interval(0.06)
		x._mv.tween_property(x.sprite, "position:y", x.base_y, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		x._mv.parallel().tween_property(x, "position", x.home, 0.22)
		x._mv.parallel().tween_property(x, "scale", Vector2.ONE, 0.22)
		x._mv.parallel().tween_property(x.sprite, "rotation", 0.0, 0.22)
	await b.wait(0.28)
	if b.skipping: return
	SpiritStrike.great_blow(b, f + Vector2(0, -60), pale, 30)
	Sound.sfx("land_rock")
	Sound.sfx("water")
	SpiritStrike.shock(b, f + Vector2(0, 10), wide * 1.9, c, 0.8)
	SpiritStrike.shock(b, f + Vector2(0, 10), wide * 1.2, pale, 0.55, true)
	_crown(b, f + Vector2(0, 12), 1.9, c, 15)
	for i in 9: # the wave that runs out to both sides
		var k := absf(i - 4.0) / 4.0
		soon(b, k * 0.16, func(): splash(b, f + Vector2((i - 4) / 4.0 * wide * 0.72, 16 - k * 26), 0.26 + 0.05 * k, 0.62 - 0.3 * k, 0.12, 0.42))
	b.fx.burst("spark", f + Vector2(0, -420), pale, 80, 320, 1.6, 0.35, 900, false, wide * 0.6) # rain
	b.fx.burst("spark", f, Color.WHITE, 40, 1200, 0.9, 0.6, 1000, true, 160)
	await b.wait(0.08)

static func _moonsea(host: Node, p: Vector2, r: float, c: Color, front: bool) -> ColorRect:
	var s := Vector2.ONE * r * 3.4
	var q := light(host, "moonsea", p, s, c, 6.0, {"front": 1.0 if front else 0.0, "show": 0.0, "seed": 0.37})
	return q

## Moves one number of a living picture.
static func _glide(q: ColorRect, k: String, from: float, to: float, dur: float, wait := 0.0, how := Tween.TRANS_SINE) -> void:
	if not is_instance_valid(q): return
	var m := q.material as ShaderMaterial
	var t := q.create_tween()
	if wait > 0.0: t.tween_interval(wait)
	t.tween_method(func(x: float): m.set_shader_parameter(k, x), from, to, dur).set_trans(how).set_ease(Tween.EASE_OUT if how == Tween.TRANS_BACK else Tween.EASE_IN_OUT)

## A band of water that shoots along a path (0..1 -> place), flows, and runs out of its far end.
static func _ribbon(host: Node, path: Callable, thick: float, c: Color, dur: float, wait := 0.0, dark := 1.0) -> Line2D:
	var l := Line2D.new()
	l.width = thick
	l.texture_mode = Line2D.LINE_TEXTURE_STRETCH
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	l.texture = Db.tex("fx/spark")
	var pts := PackedVector2Array()
	for i in 41: pts.append(path.call(i / 40.0))
	l.points = pts
	var m := Vfx.shade("ribbon", {"col": c, "seed": randf(), "head": 0.0, "tail": -0.25, "dark": dark})
	l.material = m
	host.add_child(l)
	var t := l.create_tween()
	if wait > 0.0: t.tween_interval(wait)
	t.tween_method(func(k: float):
		m.set_shader_parameter("t", k * dur)
		m.set_shader_parameter("head", minf(1.12, k * 2.1))
		m.set_shader_parameter("tail", -0.25 + 1.4 * smoothstep(0.4, 1.0, k)), 0.0, 1.0, dur)
	t.tween_callback(l.queue_free)
	return l

## Water struck from above: tongues of it leap out in a ring, curl over and fall.
static func _crown(b: Control, p: Vector2, k: float, c: Color, n: int) -> void:
	for i in n:
		var a := (i + randf_range(-0.2, 0.2)) / n * TAU
		var out := Vector2(cos(a), sin(a) * 0.36)
		var h := randf_range(110, 190) * k
		var far := randf_range(95, 150) * k
		_ribbon(b.back if out.y < 0 else b.fx, func(u: float): return p + out * (22 * k + far * u) + Vector2(0, -h * 4 * u * (1 - u) * (1.0 - 0.25 * u)), 30 * sqrt(k), c, randf_range(0.42, 0.6), randf() * 0.04, 0.7)

## A hair of light that stays in the air where a blade went through.
static func _scar(b: Control, from: Vector2, to: Vector2, thick: float, stay: float) -> void:
	for x in [[thick * 3.2, Color(0.45, 0.6, 1.0, 0.5)], [thick, Color(1, 1, 1, 1)]]:
		var l := Line2D.new()
		l.points = PackedVector2Array([from, from.lerp(to, 0.25), from.lerp(to, 0.5), from.lerp(to, 0.75), to])
		l.width_curve = Curve.new()
		for q in [[0.0, 0.0], [0.5, 1.0], [1.0, 0.0]]: l.width_curve.add_point(Vector2(q[0], q[1]))
		l.width = x[0]
		l.default_color = x[1]
		l.material = CanvasItemMaterial.new()
		l.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		b.fx.add_child(l)
		var t := l.create_tween()
		t.tween_property(l, "width", x[0] * 0.45, stay)
		t.tween_property(l, "width", 0.0, 0.14)
		t.tween_callback(l.queue_free)

# ---- Ryusen: Dragon Flood ----
## He rides. The river dragon bursts out of the ground under his feet, carries him across the sky, stops above the enemy,
## and its breath, a whole river, walks along their line from one end to the other.
static func _ride(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("38c8f0")
	var d: float = b._dir
	veil(b, Color("03263c"), 0.5)
	Sound.sfx("water")
	light(b.back, "whirl", v.home + Vector2(0, 8), Vector2(420, 150), c, 1.3)
	b.cam(v.home.lerp(f, 0.35) + Vector2(0, -230), 0.99)
	v.sprite.play("cast", 16.0, false)
	await b.wait(0.18)
	if b.skipping: return
	var path := Curve2D.new()
	path.bake_interval = 12.0
	var mouth := f + Vector2(-(wide * 0.5 + 110) * d, -330)
	var pts: Array[Vector2] = [v.home + Vector2(-40 * d, 260), v.home + Vector2(-10 * d, -60), v.home + Vector2(-150 * d, -330), v.home + Vector2(30 * d, -520), f + Vector2(-60 * d, -500), f + Vector2(250 * d, -400), f + Vector2(120 * d, -270), f + Vector2(-170 * d, -330), mouth + Vector2(-190 * d, -40), mouth + Vector2(-150 * d, 80), mouth]
	for i in pts.size():
		var h := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]) / 6.0
		if i == pts.size() - 1: h = Vector2(40 * d, 6)
		path.add_point(pts[i], -h, h)
	var stop := path.get_baked_length()
	var under := path.get_closest_offset(v.home + Vector2(0, 20))
	var n := 30
	var lag: Array[float] = [0.0]
	for i in range(1, n): lag.append(lag[-1] + (84.0 if i == 1 else 60.0 * lerpf(1.0, 0.5, pow(float(i) / n, 1.6))))
	var body: Array[Painted] = []
	for i in range(n - 1, -1, -1):
		var k := 0.52 if i == 0 else 0.4 * lerpf(1.0, 0.5, pow(float(i) / n, 1.6))
		var s := put(b.fx if i == 0 else b.back, "d_head" if i == 0 else ("d_tail" if i == n - 1 else "d_seg"), Vector2.ZERO, Vector2(k * (0.62 if i > 0 and i < n - 1 else 1.0), k))
		s.offset = Vector2(110, -40) if i == 0 else (Vector2(-160, 0) if i == n - 1 else Vector2(0, -15))
		s.visible = false
		body.push_front(s)
	var at := [0.0, 0.0] # how far the head has come, and the time
	var seat := 3 # the piece he stands on
	v._stop()
	var swim := func(q: float):
		at[1] = q
		for i in n:
			var o: float = at[0] - lag[i]
			var s: Painted = body[i]
			if not is_instance_valid(s): return
			s.visible = o > under * 0.6
			if not s.visible: continue
			var p := path.sample_baked(o, true)
			var dir := path.sample_baked(o + 9.0, true) - path.sample_baked(o - 9.0, true)
			p += dir.orthogonal().normalized() * sin(q * 5.0 - i * 0.42) * (5.0 + i * 0.7) # it never stops moving
			s.position = p
			s.rotation = dir.angle()
			s.scale.y = absf(s.scale.y) * (1.0 if dir.x >= 0 else -1.0)
			if i == 0 and o > stop - 4.0: # it looks at them
				s.rotation = 0.42 * d if d > 0 else PI - 0.42
			if i == seat and not b.skipping:
				v.position = p + Vector2(0, 0)
				v.sprite.position.y = v.base_y - 30.0
	b._moved = true
	var beat: Tween = b.fx.create_tween()
	beat.tween_method(swim, 0.0, 4.2, 4.2)
	var go: Tween = b.fx.create_tween()
	go.tween_method(func(q: float): at[0] = q, 0.0, stop, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	soon(b, 0.18, func():
		Sound.sfx("roar")
		b.shake(14)
		v.sprite.play("idle", 13.0)
		b.fx.burst("spark", v.home, Color(0.7, 0.95, 1), 40, 900, 1.1, 0.5, 900, true, 90))
	soon(b, 0.75, func(): b.cam(f + Vector2(-190 * d, -230), 1.0))
	await b.wait(1.2)
	if b.skipping: return
	# it draws breath
	var maw := func() -> Vector2: return body[0].position + Vector2(205, 30 * d).rotated(body[0].rotation) if is_instance_valid(body[0]) else mouth
	var lips: Vector2 = maw.call()
	b.fx.gather(lips, lips, c, 0.3)
	light(b.fx, "star", lips, Vector2(170, 170), c, 0.36)
	v.sprite.play("cast", 20.0, false)
	await b.wait(0.32)
	if b.skipping: return
	Sound.sfx("water")
	Sound.sfx("wind")
	var pour := 1.05
	var jet := light(b.fx, "stream", lips, Vector2(10, 10), c, pour, {"solid": 0.8, "spread": 0.3})
	var row := foes.duplicate()
	row.sort_custom(func(x, y): return x.home.x * d < y.home.x * d)
	var x0: float = row[0].home.x - 90 * d
	var x1: float = row[-1].home.x + 110 * d
	var struck := {}
	var last := [0.0]
	jet.create_tween().tween_method(func(q: float):
		if b.skipping: return
		var w := smoothstep(0.08, 0.86, q)
		var to := Vector2(lerpf(x0, x1, w), f.y + 6)
		if is_instance_valid(body[0]): body[0].rotation = (0.78 - 0.42 * w) if d > 0 else PI - (0.78 - 0.42 * w)
		aim(jet, maw.call(), to, 230)
		if q - last[0] > 0.055:
			last[0] = q
			b.shake(8)
			boom(b, to + Vector2(0, -40), 250, Color("9ae8ff"), 0.5, b.back)
			b.fx.burst("spark", to, Color(0.75, 0.96, 1), 14, 820, 0.8, 0.5, 900, true, 50)
			splash(b, to + Vector2(randf_range(-40, 40), 8), 0.22, 0.34 + 0.2 * w, 0.12, 0.34)
			SpiritStrike.shock(b, to, 330, c, 0.45)
		for x: UnitView in row:
			if struck.has(x) or (to.x - x.home.x) * d < -50: continue
			struck[x] = true
			x.flash()
			Sound.sfx("heavy", 0.1, -4.0)
			lift(x, 120, 0.2, 0.05, 0.22), 0.0, 1.0, pour)
	await b.wait(pour * 0.92)
	if b.skipping: return
	Sound.sfx("land_ice")
	b.shake(22)
	for s in body: # the river goes back to being water
		if not is_instance_valid(s): continue
		soon(b, body.find(s) * 0.012, func():
			if not is_instance_valid(s): return
			b.fx.burst("spark", s.position, Color(0.6, 0.92, 1), 7, 260, 1.0, 0.45, 800, false, 30)
			SpiritStrike.fade(s, 0.16))
	soon(b, 0.03, func(): beat.kill())
	await b.wait(0.08)

# ---- Homurei: Thousand Wings ----
## A rain of burning stars. She burns up and is gone into the sky; the sky catches fire and falls down piece by piece.
## The last and largest piece is she herself.
static func _starfall(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("ff7a1c")
	var d: float = b._dir
	veil(b, Color("2a0606"), 0.62)
	Sound.sfx("fire")
	b.cam(v.home + Vector2(120 * d, -260), 1.08)
	v._stop()
	v.sprite.play("cast", 18.0, false)
	Vfx.energy(b.back, v.home, Vector2(300, 420), c, 0.7, 1.6, 1.3)
	for side in [-1.0, 1.0]: # wings, one beat
		var s := put(b.back, "wing", v.home + Vector2(side * 8, -110), Vector2(0.04 * side, 0.04))
		s.offset = Vector2(380, -380)
		s.rotation = side * 0.9
		var t := s.create_tween()
		t.tween_property(s, "scale", Vector2(0.42 * side, 0.42), 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(s, "rotation", side * -0.25, 0.26)
		t.tween_property(s, "rotation", side * 0.7, 0.1)
		leave(s, t, 0.08)
	await b.wait(0.38)
	if b.skipping: return
	Sound.sfx("swing")
	b.shake(12)
	var chest := v.chest()
	meteor(b, chest, chest + Vector2(260 * d, -900), 150, c, 0.36, b.fx) # up and away
	boom(b, v.home + Vector2(0, -60), 380, c, 0.7, b.back)
	Grand.dust(b, v.home, 320, 4, 0.24, Color(0.7, 0.55, 0.5), 0.8)
	v.modulate.a = 0.0
	b.cam(f + Vector2(-150 * d, -260), 0.98)
	var sky := light(b.back, "clouds", Vector2(0, 90), Vector2(2100, 460), Color("ff6a20"), 5.2, {"dark": Color("2a0a0c")})
	b.back.move_child(sky, 1)
	var glow := func(a: float): if is_instance_valid(sky): sky.create_tween().tween_method(func(q: float): sky.material.set_shader_parameter("flash", q), a, 0.0, 0.25)
	await b.wait(0.4)
	if b.skipping: return
	var n := 11
	for i in n:
		if b.skipping: return
		var x: UnitView = foes[(i * 2 + 1) % foes.size()]
		var near := i % 3 != 1
		var k := randf_range(90, 130) if near else randf_range(60, 85)
		var p: Vector2 = x.home + Vector2(randf_range(-120, 120), randf_range(4, 26) if near else randf_range(-70, -30))
		var from := p + Vector2((-430 - randf() * 260) * d, -900)
		var fly := randf_range(0.3, 0.4)
		meteor(b, from, p, k, c, fly, b.fx if near else b.back)
		b.fx.spr("ground", p, Color(1, 0.35, 0.1, 0.9), b.fx.one(1.1), b.fx.one(0.3), fly).reparent(b.back)
		soon(b, fly, func():
			Sound.sfx("rock" if i % 2 else "fire", 0.1, -2.0)
			b.shake(11)
			boom(b, p + Vector2(0, -k * 0.7), k * 3.1, c, 0.85, b.fx if near and i % 2 else b.back)
			SpiritStrike.shock(b, p, k * 4.2, c, 0.4)
			Grand.rocks(b, p, 90, 4, 190)
			glow.call(0.6)
			if absf(p.x - x.home.x) < 90:
				x.flash()
				lift(x, 44, 0.1, 0.0, 0.14))
		await b.wait(0.13 - i * 0.005)
	await b.wait(0.42)
	if b.skipping: return
	# a breath of stillness, and the shadow of something large
	Sound.sfx("roar")
	b.cam(f + Vector2(-60 * d, -230), 1.0)
	b.fx.spr("ground", f, Color(1, 0.3, 0.1, 1), b.fx.one(0.4), Vector2(wide / 130.0, wide / 230.0), 0.75).reparent(b.back)
	glow.call(1.2)
	await b.wait(0.16)
	meteor(b, f + Vector2(-640 * d, -800), f + Vector2(0, -40), 330, Color("ff8a28"), 0.42, b.fx)
	await b.wait(0.42)
	if b.skipping: return
	Sound.sfx("land_fire")
	Sound.sfx("land_rock")
	blink(b, Color(1, 0.75, 0.4), 0.65, 0.25)
	b.shake(36)
	SpiritStrike.great_blow(b, f + Vector2(0, -80), c, 34)
	Grand.crater(b, f + Vector2(0, 10), wide * 1.05, c)
	boom(b, f + Vector2(0, -170), 1050, c, 1.35, b.back)
	for i in 5: soon(b, 0.06 + i * 0.05, func(): boom(b, f + Vector2((i - 2) * wide * 0.2, -40 - (i % 2) * 30), 330, c, 0.9, b.fx if i % 2 else b.back))
	Grand.rocks(b, f, wide * 0.8, 20, 430)
	SpiritStrike.shock(b, f + Vector2(0, 10), wide * 2.0, c, 0.8)
	for x: UnitView in foes: x.flash()
	b._moved = true # she stands up in the middle of it
	v.position = f + Vector2(-150 * d, 16)
	v.modulate.a = 1.0
	v.sprite.modulate = Color(3.0, 1.8, 0.9, 1)
	v.sprite.create_tween().tween_property(v.sprite, "modulate", Color.WHITE, 0.5)
	v.sprite.play("cast", 20.0, false, 4)
	await b.wait(0.12)

# ---- Ikazu: Sky Encore ----
## A thunderstorm. The clouds close, the lightning strikes him, and he becomes it: he jumps from enemy to enemy as a bolt,
## strikes walk over the field, and he comes down out of the cloud with both sticks and all of it at once.
static func _tempest(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var gold := Color("ffe860")
	var c := Color("9a86ff")
	var d: float = b._dir
	veil(b, Color("0a0820"), 0.66)
	Sound.sfx("wind")
	b.cam(Vector2(0, 330), 0.98)
	var sky := light(b.back, "clouds", Vector2(0, 100), Vector2(2100, 500), c, 5.2)
	b.back.move_child(sky, 1)
	var glow := func(a: float): if is_instance_valid(sky): sky.create_tween().tween_method(func(q: float): sky.material.set_shader_parameter("flash", q), a, 0.0, 0.28)
	v.sprite.play("cast", 13.0, false)
	await b.wait(0.42)
	for i in 3: # it answers him: once, twice, and the third time it hits
		if b.skipping: return
		glow.call(0.7 + 0.3 * i)
		Sound.sfx("thunder", 0.08, -6.0 + 3.0 * i)
		if i < 2: arc(b, Vector2(-500 + i * 700, 60), Vector2(-180 + i * 760, 170), c, 220, 0.25)
		await b.wait(0.15)
	if b.skipping: return
	Sound.sfx("land_thunder")
	b.shake(20)
	blink(b, Color(0.85, 0.85, 1), 0.4, 0.14)
	b.cam(v.home + Vector2(130 * d, -180), 1.1)
	for i in 3: SpiritStrike.bolt(b, v.home + Vector2(i * 14 - 14, 4), gold if i else c, 420 + i * 90, 0.4 + i * 0.08)
	SpiritStrike.shock(b, v.home, 620, gold, 0.5)
	v.sprite.modulate = Color(3.4, 3.2, 2.0)
	Vfx.energy(b.back, v.home, Vector2(320, 420), gold, 0.6, 2.6, 1.2)
	await b.wait(0.3)
	if b.skipping: return
	# he is the lightning now
	v.modulate.a = 0.0
	b.cam(f + Vector2(-60 * d, -170), 1.06)
	var from := v.chest()
	var n := maxi(6, foes.size() * 2)
	for i in n:
		if b.skipping: return
		var x: UnitView = foes[(i * 2 + i / foes.size()) % foes.size()]
		var to := x.chest() + Vector2(0, randf_range(-20, 20))
		for j in 2: arc(b, from, to, gold if j == 0 else c, 130 + 90 * j, 0.3 + j * 0.06)
		b._echo(v, x.home + Vector2(-70 * d * (1 if i % 2 == 0 else -1), 2), gold, 1.0 if i % 2 == 0 else -1.0, 1.0, 0.24, "attack" if i % 2 else "attack2")
		x.flash()
		lift(x, 40, 0.07, 0.0, 0.12)
		b.fx.burst("spark", to, Color(1, 0.95, 0.6), 12, 640, 0.5, 0.45, 200)
		Sound.sfx("thunder" if i % 3 == 0 else "slash", 0.12, -5.0)
		b.shake(8)
		from = to
		await b.wait(0.085)
	# and is gone again, up into the cloud
	arc(b, from, Vector2(f.x, 90), gold, 260, 0.35)
	b.cam(f + Vector2(-30 * d, -230), 0.99)
	for i in 9:
		if b.skipping: return
		var p := Vector2(lerpf(f.x - wide * 0.62 * d, f.x + wide * 0.55 * d, i / 8.0), f.y + randf_range(-70, 40))
		SpiritStrike.bolt(b, p, c if i % 3 else gold, randf_range(240, 380), 0.34)
		SpiritStrike.shock(b, p, 260, c, 0.35)
		b.fx.burst("spark", p, Color(0.85, 0.85, 1), 7, 520, 0.5, 0.4, 500, true, 20)
		glow.call(0.8)
		if i % 2 == 0: Sound.sfx("thunder", 0.15, -4.0)
		b.shake(7)
		await b.wait(0.062)
	await b.wait(0.12)
	if b.skipping: return
	b._moved = true
	v.modulate.a = 1.0
	v.sprite.modulate = Color(2.4, 2.3, 1.6)
	v.position = f + Vector2(-70 * d, 6)
	v._stop()
	v._mv = v.create_tween()
	v._mv.tween_property(v.sprite, "position:y", v.base_y, 0.2).from(v.base_y - 620.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	v.sprite.play("attack", 40.0, false)
	v.sprite.trailing = true
	await b.wait(0.2)
	if b.skipping: return
	Sound.sfx("land_thunder")
	Sound.sfx("heavy")
	b.shake(34)
	glow.call(1.6)
	blink(b, Color(0.95, 0.93, 1), 0.7, 0.2)
	v.sprite.create_tween().tween_property(v.sprite, "modulate", Color.WHITE, 0.5)
	for i in 4: SpiritStrike.bolt(b, f + Vector2((i - 1.5) * 26, 14), [gold, c, Color.WHITE, gold][i], [620.0, 900.0, 420.0, 760.0][i], 0.7 + 0.1 * i)
	arc(b, f + Vector2(0, -760), f + Vector2(0, 10), gold, 520, 0.6)
	for x: UnitView in foes: # it runs out over the ground to every one of them
		for j in 2: soon(b, j * 0.14, func(): arc(b, f + Vector2(0, -10), x.home + Vector2(0, -20), gold if j else c, 210, 0.35))
		x.flash()
		soon(b, 0.06, func(): SpiritStrike.bolt(b, x.home + Vector2(0, 6), c, 300, 0.4))
	for i in 2: SpiritStrike.shock(b, f + Vector2(0, 8), wide * (1.2 + 0.6 * i), gold if i else c, 0.6 + 0.2 * i, i == 0)
	b.fx.burst("spark", f + Vector2(0, -30), Color(1, 0.95, 0.65), 70, 1100, 1.1, 0.5, 600, false, 120)
	await b.wait(0.1)

# ---- Gouen: Kingfall ----
## No weapon, only his body: he runs at them head down, one kick throws them all into the air, he jumps after them,
## and both fists together drive the whole row back into the ground.
static func _kingfall(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("ff7a24")
	var hot := Color("ffd080")
	var d: float = b._dir
	veil(b, Color("140805"), 0.62)
	b.cam(v.home + Vector2(90 * d, -170), 1.16)
	v._stop()
	v.sprite.play("attack2", 12.0, false) # down into the starting crouch
	v.sprite.frozen = 0.45
	Sound.sfx("fire")
	Vfx.energy(b.back, v.home, Vector2(320, 380), c, 0.7, 1.6, 0.9)
	b.fx.gather(v.home + Vector2(0, -60), v.home, c, 0.35)
	light(b.back, "pool", v.home + Vector2(0, 8), Vector2(420, 110), c, 1.0)
	await b.wait(0.42)
	if b.skipping: return
	# the charge: the ground bursts where each foot has been
	b._moved = true
	var from := v.home
	var gate := Vector2(f.x - (wide * 0.5 + 40) * d, f.y + 12)
	var run := 0.36
	v.sprite.frozen = 0.0
	v.sprite.play("dash", 22.0, true)
	v.sprite.trail_color = c
	v.sprite.trailing = true
	Sound.sfx("roar")
	SpiritStrike.shock(b, from, 520, c, 0.45)
	Grand.rocks(b, from, 160, 7, 150)
	b.shake(12)
	b.cam(gate + Vector2(-20 * d, -150), 1.12)
	v._mv = v.create_tween()
	v._mv.tween_property(v, "position", gate, run).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for i in 5:
		var q := (i + 1) / 5.0
		soon(b, run * sqrt(q), func():
			var p := from.lerp(gate, q)
			Sound.sfx("heavy", 0.1, -8.0)
			b.fx.dust(p, d)
			b.fx.burst("flame", p, Color(1, 0.55, 0.2), 6, 320, 0.6, 0.5, -60, true, 24)
			light(b.back, "pool", p + Vector2(0, 8), Vector2(190, 52), c, 1.1))
	await b.wait(run)
	if b.skipping: return
	# in under them, and the kick
	v.sprite.play("attack2", 34.0, false, 2)
	var under := f + Vector2(-70 * d, 12)
	v._stop()
	v._mv = v.create_tween()
	v._mv.tween_property(v, "position", under, 0.12).set_ease(Tween.EASE_OUT)
	b.fx.dust(gate, d)
	Sound.sfx("swing")
	await b.wait(0.12)
	if b.skipping: return
	Sound.sfx("heavy")
	Sound.sfx("land_fire")
	b.shake(26)
	blink(b, Color(1, 0.86, 0.6), 0.22, 0.12)
	v.z_index = 5 # he is what this is about: nobody stands in front of him
	SpiritStrike.slash(b, under + Vector2(80 * d, -150), Vector2(560 * d, 260), -1.05 * d, hot, 0.36, 0.9)
	SpiritStrike.slash(b, under + Vector2(60 * d, -130), Vector2(480 * d, 230), -1.05 * d, c, 0.52, 0.9)
	SpiritStrike.shock(b, f + Vector2(0, 8), wide * 1.2, c, 0.55)
	Grand.rocks(b, f, wide, 12, 300)
	b.cam(f + Vector2(-20 * d, -210), 1.0)
	var up := 0.24
	var hang := 0.63
	var fall := 0.1
	for x: UnitView in foes:
		x.flash()
		lift(x, 175 + 18 * (foes.find(x) % 3), up, hang, fall)
		light(b.back, "blast", x.chest(), Vector2(210, 210), c, 0.34)
		Vfx.energy(b.back, x.home, Vector2(170, 420), c, 0.6, 0.7, 0.8)
		b.fx.burst("spark", x.chest(), Color(1, 0.72, 0.3), 16, 860, 0.7, 0.5, 700, true)
		var t := x.sprite.create_tween() # knocked back in the air, still turning
		t.tween_property(x.sprite, "rotation", 0.5 * d, up + hang * 0.6).set_ease(Tween.EASE_OUT)
		t.tween_property(x.sprite, "rotation", 0.0, hang * 0.4 + fall)
	await b.wait(0.26)
	if b.skipping: return
	# he goes after them, and over them
	var high := 250.0 # over their heads, and still on the screen
	v._stop()
	v._mv = v.create_tween()
	v._mv.tween_property(v.sprite, "position:y", v.base_y - high, 0.27).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	v._mv.parallel().tween_property(v, "position:x", f.x - 56 * d, 0.27)
	v.sprite.play("cast", 12.0, false, 1)
	Sound.sfx("wind")
	SpiritStrike.shock(b, under, 420, hot, 0.4)
	b.fx.dust(under, d)
	b.cam(f + Vector2(-20 * d, -300), 1.12)
	await b.wait(0.24)
	if b.skipping: return
	# one breath at the top, both fists over his head, and they catch fire
	v.sprite.frozen = 0.36
	var crown := Vector2(f.x - 80 * d, f.y - high - 250)
	light(b.back, "star", crown, Vector2(210, 210), c, 0.5)
	for i in 2: b.fx.spr("ring", crown, Color(hot, 0.9), b.fx.one(3.0 - i), b.fx.one(0.1), 0.22, 0, 0, i * 0.07)
	Sound.sfx("fire")
	await b.wait(0.32)
	if b.skipping: return
	v.sprite.frozen = 0.0
	v.sprite.play("cast", 40.0, false, 4)
	await b.wait(0.05)
	if b.skipping: return
	# down: through them, and with them
	Sound.sfx("heavy")
	b.shake(18)
	var mid := f + Vector2(0, -300)
	b.fx.spr("ring", mid, Color(hot, 1), Vector2(0.4, 0.12), Vector2(wide / 90.0, wide / 300.0), 0.3)
	light(b.back, "blast", mid, Vector2(380, 380), c, 0.3)
	for i in 5: b.fx.spr("beam", Vector2(f.x + (i - 2) * wide * 0.16, f.y - 230), Color(hot if i % 2 else c, 0.9), Vector2(3.0, 0.7), Vector2(8.0, 0.08), 0.3, PI / 2)
	b.cam(f + Vector2(-20 * d, -150), 1.08)
	v._stop()
	v._mv = v.create_tween()
	v._mv.tween_property(v.sprite, "position:y", v.base_y, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(0.1)
	if b.skipping: return
	Sound.sfx("land_fire")
	Sound.sfx("land_rock")
	b.shake(38)
	blink(b, Color(1, 0.9, 0.7), 0.3, 0.14)
	v.sprite.frozen = 0.3 # fists in the ground
	v.sprite.trailing = false
	Grand.crater(b, f, wide * 1.1, c)
	Grand.rocks(b, f, wide * 1.15, 20, 400)
	Grand.dust(b, f, wide, 9, 0.62, Color(0.62, 0.5, 0.46))
	boom(b, f + Vector2(0, -50), clampf(wide * 0.6, 380, 560), c, 0.6, b.back)
	for i in 3: SpiritStrike.shock(b, f + Vector2(0, 8), wide * (0.9 + 0.4 * i), hot if i == 1 else c, 0.45 + 0.16 * i, false)
	for x: UnitView in foes:
		x.flash()
		Vfx.energy(b.back, x.home, Vector2(190, 420), c, 0.6, 0.6, 1.2) # fire answers from below, one crack under each
	b.fx.burst("spark", f + Vector2(0, -30), Color(1, 0.75, 0.35), 70, 1150, 1.1, 0.55, 800, false, 120)
	await b.wait(0.08)
	var back := v.create_tween() # his own, so that a skip cannot lose it
	back.tween_interval(0.6)
	back.tween_callback(func(): v.z_index = 0)

# ---- Senrei: Lotus Unfolding ----
## Two great hands close around every ally, hold them for a moment like something precious, and open.
## What was in them flies out: a river of petals that winds across the whole field and through the enemy.
static func _cradle(b: Control, v: UnitView, allies: Array, _f: Vector2, wide: float) -> void:
	var pink := Color("ff90c8")
	var gold := Color("ffd890")
	var d: float = b._dir
	var f: Vector2 = b._middle(allies)
	veil(b, Color("3a1630"), 0.46)
	Sound.sfx("heal")
	v._stop()
	v.sprite.play("cast", 12.0, false)
	v._mv = v.create_tween() # she floats up, seated on nothing
	v._mv.tween_property(v.sprite, "position:y", v.base_y - 56, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	v._mv.tween_interval(1.5)
	v._mv.tween_property(v.sprite, "position:y", v.base_y, 0.3).set_trans(Tween.TRANS_SINE)
	b.cam(f + Vector2(30 * d, -150), 1.06)
	var row := allies.duplicate()
	row.sort_custom(func(x, y): return x.home.distance_squared_to(v.home) < y.home.distance_squared_to(v.home))
	var reach := SpiritStrike.span(allies) - 420.0
	for j in 4: # two behind them, and the heels of two before
		var side := -1.0 if j % 2 == 0 else 1.0
		var front := j > 1
		var s := put(b.fx if front else b.back, "hand", f + Vector2(side * (reach * 0.5 + (70 if front else 30)), 150 if front else 90), Vector2.ZERO)
		var k := 0.5 if front else 1.02
		s.offset = Vector2(0, -330)
		s.modulate = Color(1, 0.94, 0.94, 0) if front else Color(0.74, 0.64, 0.74, 0)
		s.rotation = side * 1.5
		var t := s.create_tween()
		t.tween_property(s, "scale", Vector2(k * side, k), 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(s, "modulate:a", 0.8 if front else 1.0, 0.15)
		t.parallel().tween_property(s, "rotation", side * 0.7, 0.34)
		t.tween_property(s, "rotation", side * (-0.55 if front else -0.16), 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT) # they close
		t.tween_interval(0.46)
		t.tween_property(s, "rotation", side * 1.3, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT) # and open
		t.parallel().tween_property(s, "modulate:a", 0.0, 0.42)
		t.tween_callback(s.queue_free)
	for i in row.size():
		var x: UnitView = row[i]
		soon(b, i * 0.1, func():
			Sound.sfx("light", 0.1, -8.0)
			Vfx.make(b.back, "lotus", x.home + Vector2(0, 6), pink, 0.85, 1, 1.7)
			var warm := light(b.fx, "star", x.chest(), Vector2(200, 200), gold, 1.35)
			warm.scale = Vector2.ZERO
			var u := warm.create_tween()
			u.tween_property(warm, "scale", Vector2.ONE * 0.4, 0.75).from(Vector2.ZERO).set_trans(Tween.TRANS_SINE)
			u.tween_property(warm, "scale", Vector2.ONE * 0.62, 0.4 - i * 0.06)
			u.tween_property(warm, "scale", Vector2.ZERO, 0.12))
	await b.wait(1.36)
	if b.skipping: return
	Sound.sfx("bell")
	b.shake(8)
	for x: UnitView in allies:
		for j in 2: b.fx.spr("ring", x.chest(), Color(1, 0.8, 0.75, 0.9), b.fx.one(0.2), b.fx.one(1.8 + j), 0.6, 0, 0, j * 0.08)
		b.fx.spr("pillar", x.home + Vector2(0, -200), Color(1, 0.86, 0.7, 0.8), Vector2(0.9, 1.2), Vector2(0.3, 1.3), 1.0)
		b.fx.burst("petal", x.chest(), Color(1, 0.75, 0.9), 16, 420, 1.5, 0.6, 90, false, 30, false)
	var foes: Array = b.views.filter(func(x): return x.u.side != v.u.side and not x.dead)
	if not foes.is_empty():
		var g: Vector2 = b._middle(foes)
		var far := SpiritStrike.span(foes)
		b.cam(f.lerp(g, 0.55) + Vector2(0, -170), 0.99)
		Sound.sfx("wind")
		for i in 130: # the river
			var o := randf_range(-1, 1)
			var from: Vector2 = allies[i % allies.size()].chest()
			var s := Sprite2D.new()
			s.texture = Db.tex("fx/petal")
			s.modulate = Color(randf_range(0.8, 1.0), randf_range(0.42, 0.78), randf_range(0.6, 0.85), 0)
			s.position = from
			var size := randf_range(0.26, 0.6)
			(b.fx if i % 3 else b.back).add_child(s)
			var spin := randf_range(5, 12)
			var t := s.create_tween()
			t.tween_interval(0.001 + i * 0.0035)
			t.tween_method(func(q: float):
				var p: Vector2
				if q < 0.62: # over the gap in one long wave
					var e := q / 0.62
					p = from.lerp(g + Vector2(-far * 0.42 * d, -90), e) + Vector2(0, -170 * sin(e * PI) + 60 * sin(e * TAU * 1.2) + o * 46 * (0.4 + e))
				else: # then around them
					var e := (q - 0.62) / 0.38
					var a := PI + e * TAU * 0.95
					p = g + Vector2(cos(a) * far * 0.42 * d, sin(a) * 62 - 90 - e * 90 + o * 46)
				s.position = p
				s.rotation = q * spin
				s.scale = Vector2(size * (0.4 + 0.6 * absf(cos(q * spin * 1.4))), size)
				s.modulate.a = minf(q * 12.0, 1.0) * smoothstep(1.0, 0.88, q), 0.0, 1.0, 1.15)
			t.tween_callback(s.queue_free)
		soon(b, 0.62, func():
			for x in foes: b.fx.spr("ring", x.chest(), Color(1, 0.6, 0.8, 0.7), b.fx.one(1.4), b.fx.one(0.2), 0.5))
		await b.wait(0.75)

# ---- Hagane: Every Blade ----
## A cage. He throws every sword he owns into the sky. For a moment nothing. Then they are all around the enemy, a turning ball of points,
## and close layer by layer. He is already behind them, putting his own away; the cuts only show when it clicks.
static func _sphere(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var red := Color("ff3048")
	var d: float = b._dir
	veil(b, Color("16040a"), 0.6)
	b.cam(v.home + Vector2(90 * d, -240), 1.08)
	v._stop()
	v.sprite.play("cast", 16.0, false)
	Sound.sfx("blades")
	for i in 34: # a fountain of steel
		soon(b, 0.12 + i * 0.012, func():
			var a := -PI / 2 + randf_range(-0.5, 0.5)
			var way := Vector2(cos(a), sin(a))
			var from := v.home + Vector2(randf_range(-40, 40), -120)
			var s := put(b.fx if i % 2 else b.back, "blade", from, Vector2(0.05, 0.24))
			s.rotation = a
			var t := s.create_tween()
			t.tween_property(s, "position", from + way * 1000, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.parallel().tween_property(s, "scale", Vector2(0.4, 0.28), 0.14)
			t.tween_callback(s.queue_free))
	await b.wait(0.66)
	if b.skipping: return
	for i in 7: b.fx.spr("spark", Vector2(f.x + randf_range(-500, 300), randf_range(-20, 110)), Color(1, 0.85, 0.85), b.fx.one(0.1), b.fx.one(0.9), 0.3, 0, 1.0, i * 0.03) # they turn, far up
	await b.wait(0.22)
	if b.skipping: return
	Sound.sfx("blades")
	var heart := f + Vector2(0, -110)
	b.cam(heart + Vector2(-50 * d, 0), 1.05)
	var rx := wide * 0.56
	var ry := 300.0
	var n := 54
	var balls: Array = [] # [sprite, where on the ball, layer]
	for i in n: # evenly spread over a ball
		var y := 1.0 - 2.0 * (i + 0.5) / n
		var r := sqrt(1.0 - y * y)
		var a := i * 2.39996
		var s := put(b.fx if sin(a) > 0 else b.back, "blade", heart, Vector2.ZERO)
		s.offset = Vector2(180, 0) # its point is the origin
		balls.append([s, Vector3(cos(a) * r, y, sin(a) * r), i % 3])
	var shut := [0.0, 0.0, 0.0]
	var turn := func(q: float):
		for e in balls:
			if not is_instance_valid(e[0]): continue
			var s: Painted = e[0]
			var p: Vector3 = (e[1] as Vector3).rotated(Vector3.UP, q * 2.6 + q * q * 1.6)
			var z := p.z
			var home := z > 0
			if home != (s.get_parent() == b.fx): s.reparent(b.fx if home else b.back)
			var in_: float = shut[e[2]]
			var come := minf(q * 3.2, 1.0)
			var out := lerpf(1.7, 1.0, 1.0 - pow(1.0 - come, 3.0)) * (1.0 - in_)
			var dirv := Vector2(p.x * rx, p.y * ry * 0.8 + z * 46)
			s.position = heart + dirv * out
			s.rotation = (-dirv).angle()
			var long := clampf(dirv.length() / rx, 0.35, 1.0)
			s.scale = Vector2(0.44 * long, 0.4) * lerpf(0.72, 1.12, (z + 1) / 2) * come
			s.offset = Vector2(-300, 0)
			s.modulate = Color.WHITE.darkened(0.5 * (1.0 - z) / 2) * Color(1, 1, 1, come)
	var spin: Tween = b.fx.create_tween()
	spin.tween_method(turn, 0.0, 1.15, 1.5)
	await b.wait(0.82)
	for layer in 3:
		if b.skipping: return
		Sound.sfx("slash")
		Sound.sfx("heavy", 0.08, -6.0)
		b.fx.create_tween().tween_method(func(q: float): shut[layer] = q, 0.0, 1.35, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		soon(b, 0.12, func():
			b.shake(13)
			for x: UnitView in foes:
				x.flash()
				b.fx.burst("spark", x.chest(), Color(1, 0.75, 0.7), 10, 700, 0.5, 0.5, 200)
			b.fx.spr("ring", heart, Color(red, 0.9), b.fx.one(0.5), b.fx.one(4.0 + layer), 0.4)
			for e in balls: if e[2] == layer and is_instance_valid(e[0]): SpiritStrike.fade(e[0], 0.12))
		await b.wait(0.2)
	if b.skipping: return
	# he has already walked through
	b._blink(v, f + Vector2((wide * 0.5 - 40) * d, 10))
	b._moved = true
	v.sprite.scale.x = -absf(v.sprite.scale.x)
	v.sprite.scale.x *= -1.0
	v.sprite.play("attack", 30.0, false, 8)
	Sound.sfx("swing")
	b.cam(f + Vector2(30 * d, -120), 1.12)
	for x: UnitView in foes: x.sprite.frozen = 0.5
	await b.wait(0.36)
	if b.skipping: return
	Sound.sfx("tick", 0.0) # click
	await b.wait(0.1)
	blink(b, Color(0.03, 0, 0.02), 0.9, 0.45)
	for i in 22: # and now the cuts are there, all of them
		var p := heart + Vector2(randf_range(-0.42, 0.42) * wide, randf_range(-90, 90))
		var a := randf_range(-1.2, 1.2)
		b.fx.spr("beam", p, Color(1, 0.9, 0.9), Vector2(3.0, 0.3), Vector2(13.0, 0.03), 0.42, a, 0, i * 0.008)
		b.fx.spr("beam", p, Color(red, 1), Vector2(3.0, 0.9), Vector2(12.0, 0.1), 0.5, a, 0, i * 0.008)
	Sound.sfx("land_cut")
	b.shake(28)
	for x: UnitView in foes:
		x.sprite.frozen = 0.0
		x.flash()
		for j in 2: SpiritStrike.slash(b, x.chest(), Vector2(420, 130), randf_range(-1.1, 1.1), red, 0.5, 0.25)
		b.fx.burst("spark", x.chest(), Color(1, 0.35, 0.35), 26, 820, 0.9, 0.55, 700, false, 30)
	await b.wait(0.08)

# ---- Yumekaze: Nine Nightmares ----
## There are nine of her. They run a ring around the enemy, then through them from every side, and nobody can say which one was real.
## Where they meet, something else opens its eyes.
static func _masquerade(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("d050f0")
	var d: float = b._dir
	veil(b, Color("0c0218"), 0.82)
	Sound.sfx("dark")
	b.cam(v.home.lerp(f, 0.35) + Vector2(0, -170), 1.05)
	v._stop()
	v.sprite.play("cast", 20.0, false)
	await b.wait(0.2)
	if b.skipping: return
	b.fx.burst("flame", v.home + Vector2(0, -60), Color(0.8, 0.35, 1, 0.9), 26, 420, 0.8, 0.6, -240, true, 50)
	v.modulate.a = 0.0
	var all: Array[UnitSprite] = []
	var ax := wide * 0.52
	var ay := 96.0
	for i in 9:
		var e := double(b, v, v.home, Color(1.0, 0.82, 1.12))
		e.play("dash", 18.0)
		e._t = i * 0.7
		all.append(e)
	var ring := func(q: float):
		for i in 9:
			var e := all[i]
			if not is_instance_valid(e) or e.has_meta("gone"): continue
			var a := PI + i * TAU / 9.0 * minf(q * 1.6, 1.0) + q * TAU * 1.15
			var out := smoothstep(0.0, 0.3, q - i * 0.012)
			var seat := f + Vector2(cos(a) * ax * d, sin(a) * ay)
			var was := e.position
			e.position = v.home.lerp(seat, out) + Vector2(0, -90 * sin(out * PI))
			if absf(e.position.x - was.x) > 0.4: e.scale.x = absf(e.scale.x) * signf(e.position.x - was.x) * (-1.0 if e.flip else 1.0)
			if int(q * 60) % 3 == i % 3 and q < 0.99: e.ghost(Color(0.75, 0.3, 1), 0.16, b.ground)
	Sound.sfx("wind")
	b.fx.create_tween().tween_method(ring, 0.0, 1.0, 1.05)
	soon(b, 0.25, func(): b.cam(f + Vector2(-20 * d, -130), 1.07))
	for i in 9: soon(b, 0.4 + i * 0.06, func(): b.fx.burst("flame", all[i].position, Color(0.8, 0.35, 1, 0.7), 5, 220, 0.6, 0.45, -160, true, 20))
	await b.wait(1.07)
	for i in 9: # one after another, straight across to the other side
		if b.skipping: return
		var e := all[(i * 4) % 9]
		e.set_meta("gone", true)
		var x: UnitView = foes[i % foes.size()]
		var from := e.position
		var way := (x.home - from).normalized()
		var to := x.home + way * 300
		e.scale.x = absf(e.scale.x) * (1.0 if way.x >= 0 else -1.0) * (-1.0 if e.flip else 1.0)
		e.play("attack2" if i % 2 else "attack", 50.0, false, 4)
		e.trailing = true
		var t := e.create_tween()
		t.tween_method(func(q: float):
			e.position = from.lerp(to, q)
			e.ghost(Color(0.8, 0.35, 1), 0.2, b.ground), 0.0, 1.0, 0.16)
		t.tween_property(e, "modulate:a", 0.0, 0.12)
		t.tween_callback(e.queue_free)
		soon(b, 0.07, func():
			x.flash()
			lift(x, 26, 0.06, 0.0, 0.1)
			b.shake(8)
			Sound.sfx("slash", 0.12, -2.0)
			SpiritStrike.slash(b, x.chest(), Vector2(360, 170), (way * Vector2(1, 0.7)).angle() if way.x > 0 else (-way * Vector2(1, 0.7)).angle(), c, 0.4, 0.5 if i % 2 else -0.5)
			b.fx.burst("petal", x.chest(), Color(1, 0.6, 0.95), 6, 420, 1.0, 0.5, 100, false, 20, false))
		await b.wait(0.085)
	await b.wait(0.16)
	if b.skipping: return
	var top := put(b.back, "fox_top", f + Vector2(0, -270), Vector2.ONE * 0.6)
	top.modulate = Color(0.84, 0.78, 0.86, 0)
	var jaw := put(b.fx, "fox_jaw", f + Vector2(0, 250), Vector2.ONE * 0.8)
	jaw.modulate.a = 0.0
	var t := top.create_tween()
	t.tween_property(top, "modulate:a", 1.0, 0.22)
	t.parallel().tween_property(top, "position:y", f.y - 350, 0.36).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(top, "scale", Vector2.ONE * 0.86, 0.36)
	t.tween_property(top, "position:y", f.y - 215, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_interval(0.2)
	leave(top, t, 0.4)
	var u := jaw.create_tween()
	u.tween_property(jaw, "position:y", f.y + 190, 0.36)
	u.parallel().tween_property(jaw, "modulate:a", 0.94, 0.25)
	u.tween_property(jaw, "position:y", f.y + 40, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	u.tween_interval(0.08)
	leave(jaw, u, 0.22)
	Sound.sfx("roar")
	b.cam(f + Vector2(-10 * d, -210), 1.0)
	await b.wait(0.43)
	if b.skipping: return
	Sound.sfx("land_dark")
	b.shake(28)
	blink(b, Color(0.05, 0, 0.1), 0.85, 0.3)
	for x: UnitView in foes:
		x.flash()
		b.fx.burst("flame", x.home + Vector2(0, -30), Color(0.9, 0.35, 1, 0.85), 16, 520, 1.0, 0.6, -240, false, 50)
	for i in 14: # the dream comes apart in moths
		var s := put(b.fx, "moth", f + Vector2(randf_range(-0.35, 0.35) * wide, randf_range(-260, -20)), Vector2.ONE * 0.2)
		var w := s.create_tween().set_parallel()
		w.tween_property(s, "position", s.position + Vector2(randf_range(-300, 300), -randf_range(200, 460)), 1.2).set_ease(Tween.EASE_OUT)
		w.tween_method(func(q: float): s.scale.x = 0.2 * absf(cos(q * 26.0)) + 0.03, 0.0, 1.0, 1.2)
		w.tween_property(s, "modulate:a", 0.0, 0.5).set_delay(0.7)
		w.chain().tween_callback(s.queue_free)
	soon(b, 0.1, func(): # the real one never left
		v.create_tween().tween_property(v, "modulate:a", 1.0, 0.25)
		b.fx.burst("flame", v.home, Color(0.8, 0.35, 1, 0.8), 14, 320, 0.8, 0.5, -220, true, 40))
	await b.wait(0.1)

# ---- Shijima: Quiet Hour ----
## Time stops, for everyone but him. He walks, not hurrying, through the middle of them and leaves a mark on each.
## Behind them he closes his hand, and the hour itself falls into a hole.
static func _stopped(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("b0a8ff")
	var d: float = b._dir
	veil(b, Color("3a3850"), 0.72)
	v._stop()
	v.sprite.play("cast", 22.0, false)
	Sound.sfx("fall")
	Nav.mute(3.6)
	Sound.hush(2.3)
	# the clock lies on the ground beneath everything
	var face := Node2D.new()
	face.position = f + Vector2(-160 * d, 0)
	face.scale = Vector2(1.5, 0.45)
	b.back.add_child(face)
	var dial := put(face, "dial", Vector2.ZERO, Vector2.ONE * 0.4)
	dial.modulate.a = 0.0
	var hand := put(face, "dialhand", Vector2.ZERO, Vector2.ONE)
	hand.offset = Vector2(0, -250)
	hand.rotation = -PI / 2
	hand.scale = Vector2(0.55, 1.0)
	var t := dial.create_tween()
	t.tween_property(dial, "scale", Vector2.ONE * 1.05, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(dial, "modulate:a", 0.8, 0.2)
	b.fx.spr("ring", v.chest(), Color(0.9, 0.9, 1), b.fx.one(0.2), b.fx.one(14), 0.7)
	b.cam(v.home.lerp(f, 0.4) + Vector2(0, -130), 1.08)
	await b.wait(0.28)
	if b.skipping: return
	for x: UnitView in b.views: if x != v and not x.dead: x.sprite.frozen = 3.4
	var still: Array = [] # dust and splinters hang where they were
	for i in 46:
		var s: Sprite2D = Sprite2D.new()
		s.texture = Db.tex("fx/" + ("shard" if i % 3 else "spark"))
		s.position = f + Vector2(randf_range(-0.95, 0.6) * wide * d, randf_range(-380, 10))
		s.rotation = randf() * TAU
		s.scale = Vector2.ONE * randf_range(0.08, 0.24)
		s.modulate = Color(0.85, 0.84, 1, 0)
		(b.fx if i % 2 else b.back).add_child(s)
		s.create_tween().tween_property(s, "modulate:a", randf_range(0.4, 0.9), 0.15)
		still.append(s)
	# the walk
	var row := foes.duplicate()
	row.sort_custom(func(x, y): return x.home.x * d < y.home.x * d)
	b._moved = true
	var end := Vector2(row[-1].home.x + 150 * d, f.y + 12)
	v.sprite.play("idle", 13.0)
	var go := 1.35
	v._mv = v.create_tween()
	v._mv.tween_property(v, "position", end, go)
	b.cam(f + Vector2(-30 * d, -130), 1.1)
	var marks: Array = []
	var steps := 9
	for i in steps:
		if b.skipping: return
		Sound.sfx("tick", 0.0)
		v.sprite.ghost(Color(0.75, 0.72, 1), 0.7)
		var w := hand.create_tween()
		w.tween_property(hand, "rotation", -PI / 2 - (i + 1) * PI / steps, 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		for x: UnitView in row:
			if x.has_meta("mark") or (v.position.x - x.home.x) * d < -30: continue
			x.set_meta("mark", true)
			for j in 3:
				var l := ColorRect.new()
				l.color = Color(1, 1, 1, 0.95)
				l.size = Vector2(250, 2.6)
				l.pivot_offset = l.size / 2
				l.position = x.chest() - l.size / 2 + Vector2(randf_range(-20, 20), (j - 1) * 34)
				l.rotation = randf_range(-1.0, 1.0)
				l.scale.x = 0.0
				b.fx.add_child(l)
				l.create_tween().tween_property(l, "scale:x", 1.0, 0.1)
				marks.append(l)
		await b.wait(go / steps)
	for x in row: x.remove_meta("mark")
	if b.skipping: return
	# he closes his hand
	v._stop()
	v.sprite.play("cast", 20.0, false)
	var heart := f + Vector2(0, -230)
	b.cam(heart + Vector2(0, 60), 1.02)
	var hole := light(b.back, "hole", heart, Vector2(760, 760), c, 4.0)
	hole.create_tween().tween_method(func(q: float): hole.material.set_shader_parameter("open", q), 0.02, 1.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sound.sfx("dark")
	await b.wait(0.3)
	if b.skipping: return
	for s in still + marks: # what hung in the air begins to fall, sideways
		var from: Vector2 = s.position + (s.size / 2 if s is ColorRect else Vector2.ZERO)
		var off := from - heart
		var u: Tween = s.create_tween()
		u.tween_method(func(q: float):
			var p := heart + off.rotated(q * q * 4.0) * (1.0 - q)
			s.position = p - (s.size / 2 if s is ColorRect else Vector2.ZERO)
			s.rotation += 0.08
			s.scale = s.scale * 0.985, 0.0, 1.0, randf_range(0.45, 0.62)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		u.tween_callback(s.queue_free)
	for x: UnitView in foes:
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_interval(0.08)
		x._mv.tween_property(x, "position", x.home.lerp(Vector2(f.x, x.home.y), 0.5), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		x._mv.parallel().tween_property(x.sprite, "position:y", x.base_y - 150, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		x._mv.parallel().tween_property(x, "scale", Vector2(0.72, 1.12), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		x._mv.parallel().tween_property(x.sprite, "rotation", signf(f.x - x.home.x) * 0.5, 0.5)
	b.shake(6)
	await b.wait(0.6)
	if b.skipping: return
	hole.create_tween().tween_method(func(q: float): if is_instance_valid(hole): hole.material.set_shader_parameter("open", q), 1.0, 0.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	soon(b, 0.2, func(): hole.queue_free())
	await b.wait(0.24) # the longest moment
	Nav.unmute()
	for x: UnitView in b.views: x.sprite.frozen = 0.0
	if b.skipping: return
	SpiritStrike.fade(face, 0.3)
	Sound.sfx("break")
	Sound.sfx("land_ice")
	b.shake(28)
	blink(b, Color(0.9, 0.9, 1), 0.5, 0.18)
	var glass := put(b.fx, "crack", heart + Vector2(0, 40), Vector2.ONE * 0.4)
	t = glass.create_tween()
	t.tween_property(glass, "scale", Vector2.ONE * 1.25, 0.07).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.14)
	leave(glass, t, 0.3)
	b.fx.burst("shard", heart, Color(0.95, 0.93, 1), 70, 1300, 1.3, 0.9, 800, false, 60, false)
	for i in 3: b.fx.spr("ring", heart, Color(c.lightened(0.3 * i), 0.9), b.fx.one(0.1), b.fx.one(6.0 + i * 2), 0.5, 0, 0, i * 0.05)
	for x: UnitView in foes:
		x._stop()
		x.position = x.home
		x._mv = x.create_tween()
		x._mv.tween_property(x.sprite, "position:y", x.base_y, 0.1).from(x.base_y - 150.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		x.create_tween().tween_property(x, "scale", Vector2.ONE, 0.1)
		x.flash()
		for j in 3: SpiritStrike.slash(b, x.chest() + Vector2(0, j * 22 - 22), Vector2(320, 110), randf_range(-1.3, 1.3), c, 0.4, 0.15)
	await b.wait(0.11)

# ---- Kanenari: Every Name Rings ----
## Seven bells hang in the sky. He strikes once; the sound leaps from bell to bell and leaves a line behind it, and the lines are a star.
## When the star is whole, it opens, and what it lets through stands on the enemy like a tower.
static func _constellation(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("ffc040")
	var d: float = b._dir
	veil(b, Color("140a24"), 0.66)
	var own: Array = b.views.filter(func(x): return x.u.side == v.u.side and not x.dead)
	var heart := f + Vector2(0, -400)
	var rx := maxf(330.0, wide * 0.44)
	var ry := 118.0
	var at: Array[Vector2] = []
	for i in 7:
		var a := -PI / 2 + i * TAU / 7.0
		at.append(heart + Vector2(cos(a) * rx, sin(a) * ry))
	b.cam(v.home.lerp(f, 0.55) + Vector2(0, -260), 0.98)
	v._stop()
	v.sprite.play("cast", 14.0, false)
	var bells: Array[Painted] = []
	for i in 7:
		var s := put(b.back, "bell", at[i], Vector2.ZERO)
		s.offset = Vector2(0, 340) # it hangs from its loop
		var far := (sin(-PI / 2 + i * TAU / 7.0) + 1.0) / 2.0
		s.modulate = Color(0.62, 0.55, 0.7).lerp(Color.WHITE, far)
		var t := s.create_tween()
		t.tween_interval(0.001 + i * 0.045)
		t.tween_property(s, "scale", Vector2.ONE * lerpf(0.13, 0.19, far), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		soon(b, i * 0.045, func(): b.fx.spr("spark", at[i], Color(1, 0.9, 0.6), b.fx.one(0.2), b.fx.one(1.4), 0.4, 0, 1.0))
		bells.append(s)
	Sound.sfx("light")
	await b.wait(0.52)
	if b.skipping: return
	Sound.sfx("swing")
	await b.wait(minf(v.swing("attack", 32.0), 0.35))
	if b.skipping: return
	b.shake(10)
	for j in 2: b.fx.spr("ring", v.chest(), Color(c, 1), b.fx.one(0.1), b.fx.one(3.0 + j), 0.5, 0, 0, j * 0.06)
	for x in own: b.fx.spr("ground", x.home, Color(c, 1), b.fx.one(0.2), b.fx.one(0.9), 0.8)
	var mid := Vector2(0, 32)
	var web: Array[Line2D] = []
	var run := func(from: Vector2, to: Vector2, dur: float, keep: bool):
		for w in 2:
			var l := Line2D.new()
			l.width = 16.0 if w == 0 else 4.0
			l.default_color = Color(c, 0.4) if w == 0 else Color(1, 0.95, 0.8)
			l.material = CanvasItemMaterial.new()
			l.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			l.points = [from, from]
			b.back.add_child(l)
			var t := l.create_tween()
			t.tween_method(func(q: float): l.set_point_position(1, from.lerp(to, q)), 0.0, 1.0, dur)
			if keep: web.append(l)
			else: SpiritStrike.fade(l, 0.4, dur)
		var s: Sprite2D = b.fx.spr("spark", from, Color(1, 0.95, 0.75), b.fx.one(1.5), b.fx.one(1.5), dur + 0.1)
		s.create_tween().tween_property(s, "position", to, dur)
	run.call(v.chest(), at[0] + mid, 0.13, false)
	await b.wait(0.13)
	b.cam(f + Vector2(-50 * d, -290), 1.0)
	for i in 8: # every third bell: seven strokes make the star
		if b.skipping: return
		var k := i * 3 % 7
		var s := bells[k]
		Sound.sfx("bell" if i % 2 == 0 else "light", 0.0, -5.0)
		b.fx.spr("ring", at[k] + mid, Color(1, 0.9, 0.6), b.fx.one(0.1), b.fx.one(1.1), 0.4)
		var glow := s.modulate
		var t := s.create_tween()
		t.tween_property(s, "modulate", glow, 0.35).from(Color(2.2, 1.9, 1.3))
		var sw := s.create_tween()
		for j in 4: sw.tween_property(s, "rotation", 0.32 * (1 if j % 2 else -1) / (j + 1), 0.12).set_trans(Tween.TRANS_SINE)
		if i == 7: break
		run.call(at[k] + mid, at[(i + 1) * 3 % 7] + mid, 0.1, true)
		await b.wait(0.1)
	if b.skipping: return
	# the star is whole
	var gate := Node2D.new()
	gate.position = heart + mid
	gate.scale = Vector2(rx / 450.0, ry / 450.0) * 1.16
	b.back.add_child(gate)
	var disc := put(gate, "circle", Vector2.ZERO, Vector2.ONE, true)
	disc.modulate = Color(c, 0)
	disc.create_tween().tween_property(disc, "modulate:a", 0.9, 0.15)
	disc.create_tween().tween_property(disc, "rotation", 2.4, 1.6)
	for l in web: l.create_tween().tween_property(l, "width", l.width * 1.7, 0.2)
	Grand.circle(b, f + Vector2(0, 8), c, wide / 1000.0, 1.3)
	Sound.sfx("fall")
	for x: UnitView in foes: b.fx.spr("pillar", x.home + Vector2(0, -230), Color(1, 0.86, 0.5, 0.9), Vector2(0.05, 1.3), Vector2(0.2, 1.3), 0.5)
	await b.wait(0.38)
	if b.skipping: return
	Sound.sfx("land_light")
	b.shake(26)
	blink(b, Color(1, 0.94, 0.78), 0.55, 0.25)
	var tower := light(b.back, "stream", f, Vector2(10, 10), Color("e0941c"), 1.0, {"solid": 0.7, "spread": 0.9, "white": 0.35})
	aim(tower, heart + mid, f + Vector2(0, 46), wide * 0.98)
	for i in 3: soon(b, i * 0.16, func():
		SpiritStrike.shock(b, f + Vector2(0, 10), wide * 1.5, c, 0.6)
		b.shake(14)
		Sound.sfx("bell", 0.0, -2.0)
		for x: UnitView in foes:
			x.flash()
			b.fx.burst("spark", x.home, Color(1, 0.9, 0.6), 10, 620, 0.9, 0.45, -200, true, 50))
	for i in 22: # names, carried up in the light
		soon(b, i * 0.028, func():
			var s := put(b.fx if i % 2 else b.back, "slip", f + Vector2(randf_range(-0.36, 0.36) * wide, 10), Vector2(0.14, 0.14))
			s.modulate = Color(1.5, 1.35, 1.0)
			var spin := randf_range(6, 11)
			var t := s.create_tween()
			t.tween_property(s, "position:y", heart.y + 60, randf_range(0.5, 0.8)).set_ease(Tween.EASE_IN)
			t.parallel().tween_method(func(q: float): s.scale.x = 0.14 * cos(q * spin), 0.0, 1.0, 0.7)
			t.parallel().tween_property(s, "modulate:a", 0.0, 0.2).set_delay(0.45)
			t.tween_callback(s.queue_free))
	for x in own: b.fx.burst("spark", x.home, Color(1, 0.88, 0.5), 10, 260, 1.1, 0.4, -140, true, 40)
	soon(b, 0.8, func(): for x in bells + web + [gate]: if is_instance_valid(x): SpiritStrike.fade(x, 0.4))
	await b.wait(0.42)

# ---- The Drowned Choir: High Tide ----
## The whole sea. The water draws back under everyone's feet, stands up behind the bell, hangs there for a breath, and comes down over the team.
static func _high_tide(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("4cc0c4")
	var d: float = b._dir
	veil(b, Color("031a24"), 0.62)
	b.cam(v.home.lerp(f, 0.45) + Vector2(0, -190), 0.94)
	v.sprite.play("cast", 13.0, false)
	Sound.sfx("wind")
	for i in 7: # the shallow water runs away from the team, back to the bell
		var p := f.lerp(v.home, i / 6.0) + Vector2(0, randf_range(-30, 40))
		soon(b, i * 0.05, func():
			var q := light(b.back, "stream", p, Vector2(520, 60), c.darkened(0.5), 0.6, {"solid": 0.4, "white": 0.12, "spread": 0.9})
			if d > 0: q.rotation = PI)
	await b.wait(0.45)
	if b.skipping: return
	Sound.sfx("roar")
	var size := Vector2(1500, 720)
	var waves: Array[ColorRect] = []
	for k in 2: # one wall behind the fighters, and low foam in front of them
		var m := Vfx.shade("swell", {"col": c if k == 0 else c.lightened(0.15), "seed": k * 0.37, "solid": 0.92 if k == 0 else 0.5})
		var q := Vfx.quad(m, size * (1.0 if k == 0 else 0.62))
		q.pivot_offset = q.size / 2
		if d > 0: q.scale.x = -1.0
		(b.back if k == 0 else b.fx).add_child(q)
		waves.append(q)
	var set_wave := func(x: float, high: float, curl: float, q: float):
		for k in 2:
			if not is_instance_valid(waves[k]): return
			var m: ShaderMaterial = waves[k].material
			m.set_shader_parameter("t", q)
			m.set_shader_parameter("high", high if k == 0 else high * 0.42)
			m.set_shader_parameter("curl", curl)
			var s := waves[k].size
			waves[k].position = Vector2(x - s.x / 2 - d * s.x * 0.26, f.y + (46 if k == 0 else 78) - s.y)
	var x0 := v.home.x - d * 60
	var x1 := f.x + d * (wide * 0.5 + 330)
	var rise := 0.62
	var hang := 0.2
	var run := 0.62
	var all := rise + hang + run
	var hit := {}
	b.shake(9)
	var go: Tween = b.fx.create_tween()
	go.tween_method(func(q: float):
		if b.skipping: return
		var a := smoothstep(0.0, rise, q)
		var r := clampf((q - rise - hang) / run, 0.0, 1.0)
		var way := r * r * (1.6 - 0.6 * r)
		var x := lerpf(x0, x1, way)
		set_wave.call(x, a * (1.0 - 0.25 * smoothstep(0.75, 1.0, r)), 0.35 * a + 0.65 * smoothstep(rise, rise + hang + 0.2, q), q)
		for y: UnitView in foes:
			if hit.has(y) or r <= 0.0 or (x - y.home.x) * d < -60: continue
			hit[y] = true
			y.flash()
			Sound.sfx("water", 0.1, -3.0)
			lift(y, 130, 0.2, 0.12, 0.26)
			boom(b, y.chest(), 330, Color("9ae8e4"), 0.55, b.back)
			b.fx.burst("spark", y.chest(), Color(0.8, 0.97, 1), 16, 760, 0.9, 0.5, 900, true, 60), 0.0, all, all)
	soon(b, rise + hang * 0.5, func():
		Sound.sfx("ult")
		b.cam(f + Vector2(-60 * d, -170), 1.0))
	soon(b, rise + hang + run * 0.55, func(): b.shake(26))
	await b.wait(all - 0.1)
	if b.skipping: return
	Sound.sfx("land_ice")
	SpiritStrike.shock(b, f, wide + 260, c, 0.7)
	for i in 5: # columns of spray where it breaks
		var p := f + Vector2((i - 2) * wide * 0.2, 14)
		soon(b, absf(i - 2) * 0.05, func():
			Vfx.energy(b.back, p, Vector2(240, 470 - absf(i - 2) * 80), Color("3aa8b0"), 0.7, 0.3, 0.9)
			b.fx.burst("spark", p, Color(0.8, 0.97, 1), 14, 900, 0.9, 0.6, 1100, true, 40))
	for q in waves: SpiritStrike.fade(q, 0.4, 0.06)
	await b.wait(0.08)


# ---- Toma, last form ----
## An unbroken wall of black fire along the ground, laid back by its own wind. run: seconds to reach the end, burn: seconds it needs to die down.
static func wake(host: Node, from: Vector2, to: Vector2, high: float, c: Color, run: float, burn: float) -> void:
	var d := 1.0 if to.x >= from.x else -1.0
	var long := from.distance_to(to) * 1.12
	var q := light(host, "blackwake", from.lerp(to, 0.5) + Vector2(0, -high * 0.38), Vector2(long, high), c, run + burn + 0.1, {"ratio": long / high})
	q.pivot_offset = Vector2(long / 2, high * 0.88)
	q.rotation = ((to - from) * d).angle()
	q.scale.x = d
	var m: ShaderMaterial = q.material
	var t := q.create_tween()
	t.tween_method(func(k: float): m.set_shader_parameter("head", k), 0.05, 0.96, run).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_method(func(k: float): m.set_shader_parameter("tail", k); m.set_shader_parameter("strong", 1.0 - 0.25 * k), 0.0, 1.05, burn).set_trans(Tween.TRANS_SINE)

## He does not run in: he cuts the air where he stands, and the cut itself crosses the field as black fire.
## n: 0 the low sword, straight up; 1 the sword from his shoulder, out of the full turn the first blow gave him.
static func fang(b: Control, v: UnitView, x: UnitView, n: int) -> void:
	var c := Color("ff4418")
	var d := 1.0 if x.home.x >= v.home.x else -1.0
	var to := x.chest()
	var from := v.chest() + Vector2(74 * d, -14)
	b.cam(v.home + Vector2(150 * d, -130), 1.32)
	var hit: float = v.swing("attack" if n % 2 == 0 else "attack2", 30.0 if n % 2 == 0 else 19.0, 1 if n % 2 == 0 else 0)
	Sound.sfx("swing")
	# the fire gathers on the blade while it is raised
	light(b.back, "blackfire", v.home + Vector2(-10 * d, -150), Vector2(330, 360), c, hit + 0.4)
	for i in 14:
		var a := randf() * TAU
		var s: Sprite2D = b.fx.spr("spark", from + Vector2(cos(a), sin(a)) * randf_range(90, 170), Color(1, 0.5, 0.25), b.fx.one(0.5), b.fx.one(0.1), hit + 0.02)
		s.create_tween().tween_property(s, "position", from, hit).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(hit)
	if b.skipping: return
	Sound.sfx("slash")
	Sound.sfx("fire")
	Sound.sfx("dark", 0.0, -6.0)
	b.shake(7)
	var lean := (-0.22 if n % 2 == 0 else 0.10) * d
	var way := (to - from).angle()
	b.cam(from.lerp(to, 0.62) + Vector2(0, 0), 1.12)
	b.fx.burst("spark", from, Color(1, 0.62, 0.3), 16, 620, 0.8, 0.4, 500, true, 60)
	var time := clampf(from.distance_to(to) / 1500.0, 0.2, 0.42)
	var moon := light(b.fx, "getsuga", from, Vector2(470, 470), c, time + 0.42)
	moon.rotation = way + lean
	moon.scale = Vector2(0.5, 0.62)
	var fly := moon.create_tween()
	fly.tween_property(moon, "position", to - moon.size / 2, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	fly.parallel().tween_property(moon, "scale", Vector2.ONE, time * 0.8).set_ease(Tween.EASE_OUT)
	fly.tween_property(moon, "position", to - moon.size / 2 + (to - from).normalized() * 190, 0.34).set_ease(Tween.EASE_OUT)
	fly.parallel().tween_property(moon, "scale", Vector2(1.15, 1.3), 0.34)
	fly.parallel().tween_method(func(k: float): (moon.material as ShaderMaterial).set_shader_parameter("gone", k), 0.0, 1.0, 0.34)
	wake(b.back, v.home + Vector2(40 * d, 6), x.home + Vector2(10 * d, 6), 250, c, time, 0.55)
	await b.wait(time)
	if b.skipping: return
	Sound.sfx("land_fire")
	b.shake(13)
	light(b.back, "blackfire", x.home + Vector2(0, -170), Vector2(380, 420) * clampf(x.tall / 210.0, 0.8, 1.5), c, 1.0)
	light(b.fx, "blackfire", x.home + Vector2(0, -74), Vector2(300, 210), c, 0.8)
	SpiritStrike.shock(b, x.home, 380, c, 0.5)
	_scar(b, to + Vector2.from_angle(way + lean + PI / 2) * 190, to - Vector2.from_angle(way + lean + PI / 2) * 190, 9, 0.12)
	b.fx.burst("flame", to, Color(1, 0.36, 0.16, 0.9), 9, 480, 0.9, 0.5, -160, true, 40)
	b.fx.burst("spark", to, Color(1, 0.75, 0.45), 20, 760, 0.7, 0.45, 700, true, 30)

## The Wheel of the Last Bell. A leap, and he lies down on the air and turns, faster and faster, winding his own fire around himself,
## until he is a wheel of it hanging over the enemy. Then the wheel comes down.
static func _wheel(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := Color("ff5418")
	var d: float = b._dir
	veil(b, Color("0c0206"), 0.2)
	var front: float = foes.map(func(x: UnitView): return x.home.x * d).min() * d
	var stand := Vector2(front - 118 * d, f.y + 26)
	var rear := v.home + Vector2(-125 * d, 0)
	rear.x = clampf(rear.x, -900.0, 900.0)
	# The picture stands still while he crosses it: only so can his speed be seen.
	b.cam(rear.lerp(stand, 0.52) + Vector2(0, -260), 0.97)
	v._stop()
	v.sprite.frozen = 99.0 # the frames are turned by hand from here
	v.hud.modulate.a = 0.0
	var own: Vector2 = v.sprite.scale
	var show := func(i: int) -> void:
		var k: int = int(v.sprite.sheet.an.cast[0]) + i
		if v.sprite.anim != "cast": v.sprite.play("cast", 24.0, false)
		if v.sprite.frame != k:
			v.sprite.frame = k
			v.sprite.queue_redraw()
	# one step back, already wound up, to make room
	show.call(1)
	Sound.sfx("swing")
	b.fx.dust(v.home, -d)
	v.move_to(rear, 0.24, Tween.TRANS_QUAD, Tween.EASE_OUT, 20.0)
	await b.wait(0.32)
	if b.skipping: return
	# one spinning leap: exactly three turns from the ground behind him to the ground in front of them
	Sound.sfx("land_fire", 0.0, -5.0)
	Sound.sfx("wind")
	b.fx.dust(rear, d)
	b.shake(8)
	SpiritStrike.shock(b, rear, 300, c, 0.35)
	v._stop()
	v.hud.modulate.a = 0.0
	v.aura.visible = false # the light on the ground does not fly with him
	var fly := 1.18
	var spun := 0.93 # the third turn is complete here; the last moment is the drop onto his feet
	var chest: float = v.tall * 0.52
	var at := func(q: float) -> Vector2: return rear.lerp(stand, pow(clampf(q, 0.0, 1.0), 1.12)) + Vector2(0, -chest - 1180.0 * clampf(q, 0.0, 1.0) * (1.0 - clampf(q, 0.0, 1.0)))
	var turned := func(q: float) -> float: return 3.0 * TAU * minf(q / spun, 1.0)
	var trail := func(host: Node, thick: float) -> Line2D:
		var l := Line2D.new()
		l.width = thick
		l.texture_mode = Line2D.LINE_TEXTURE_STRETCH
		l.joint_mode = Line2D.LINE_JOINT_ROUND
		l.texture = Db.tex("fx/spark")
		l.material = Vfx.shade("blackribbon", {"col": Color("ff4a14"), "seed": randf()})
		host.add_child(l)
		return l
	# angle of each blade in the first picture of the turn, how far its middle and its point are from his chest, and where the end of its fire coils
	var blades := [[deg_to_rad(211.7), 0.62, 1.0, 0.66, trail.call(b.fx, 100.0)], [deg_to_rad(185.7), 0.46, 0.73, 0.46, trail.call(b.back, 90.0)]]
	var ghost := [0.0]
	v._mv = v.create_tween()
	v._mv.tween_method(func(q: float):
		var grow := 1.0 + 0.16 * sin(PI * q)
		var a: float = turned.call(q)
		var i := roundi(a / (PI / 4.0))
		var rest := 0.0
		if q < spun:
			show.call(3 + i % 8)
			rest = (a - i * PI / 4.0) * d # what lies between two pictures
		else: show.call(11)
		var here: Vector2 = at.call(q)
		var foot := Vector2(here.x, lerpf(rear.y, stand.y, q))
		v.position = foot
		v.sprite.scale = own * grow
		v.sprite.rotation = rest
		v.sprite.position = here - foot - Vector2(0, -chest * grow).rotated(rest) + Vector2(0, v.base_y)
		# the fire: longer and thicker with every turn, drawn back into the steel as he comes down
		var full := smoothstep(0.02, 0.70, q)
		var back := smoothstep(0.76, 0.97, q)
		var long := (0.9 + 4.9 * full) * (1.0 - back)
		for x in blades:
			var l: Line2D = x[4]
			var pts := PackedVector2Array()
			for k in 45:
				var u := k / 44.0
				var s := long * u # how far behind the blade, as an angle
				var was: Vector2 = at.call(q - s / (3.0 * TAU) * spun)
				var r: float = lerpf(lerpf(x[2], x[1], exp(-s * 3.5)), x[3], u * u * full) * v.tall * grow
				r = lerpf(x[2] * 0.55 * v.tall * grow, r, smoothstep(0.0, 0.32, s)) # it starts along the steel and runs off the point
				var g: float = x[0] + a - s - 0.14
				pts.append(here.lerp(was, 0.5) + Vector2(cos(g) * d, sin(g)) * r)
			l.points = pts
			l.width = lerpf(70.0, 165.0, full) * (1.0 - 0.6 * back)
			l.visible = back < 0.99
			l.material.set_shader_parameter("t", q * fly)
			l.material.set_shader_parameter("len", maxf(1.0, long * 1.15))
		if q - ghost[0] > 0.045 and q < spun:
			ghost[0] = q
			v.sprite.ghost(Color(1.0, 0.36, 0.12), 0.2), 0.0, 1.0, fly)
	for k in 3: soon(b, fly * spun * k / 3.0, func(): Sound.sfx("swing"))
	for k in 12:
		soon(b, fly * (0.12 + 0.055 * k), func(): b.fx.burst("flame", v.position + Vector2(0, -chest), Color(1, 0.4, 0.16, 0.8), 2, 220, 0.7, 0.4, 200, true, 90))
	for x: UnitView in foes: # they brace
		soon(b, fly * 0.72, func(): if not b.skipping and not x.dead: x.sprite.play("hurt", 5.0, false))
	soon(b, fly * 0.8, func(): Sound.hush(0.25))
	await b.wait(fly)
	for x in blades: if is_instance_valid(x[4]): x[4].queue_free()
	if b.skipping: return
	b._moved = true
	v._stop()
	v.sprite.position.x = 0.0
	v.aura.visible = true
	v.position = stand
	# his feet touch the ground and the swords come round in the same instant
	Sound.sfx("land_rock")
	Sound.sfx("bell")
	b.fx.dust(stand, d)
	SpiritStrike.shock(b, stand, 460, c, 0.45)
	# and the blow lets all of it go at once
	show.call(12)
	v.sprite.scale = own
	soon(b, 1.0, func(): v.sprite.frozen = 0.0)
	v.move_to(stand + Vector2(64 * d, 0), 0.14, Tween.TRANS_EXPO, Tween.EASE_OUT)
	var from := stand + Vector2(110 * d, -96)
	b.cam(f + Vector2(-40 * d, -150), 1.06)
	Sound.sfx("heavy")
	Sound.sfx("fire")
	Sound.sfx("land_fire")
	b.shake(26)
	blink(b, Color(1, 0.62, 0.36), 0.5, 0.2)
	b.fx.burst("spark", from, Color(1, 0.7, 0.4), 30, 1100, 0.9, 0.5, 500, true, 60)
	for i in 3: # three black crescents, one inside the other, opening as they go
		soon(b, i * 0.07, func():
			var side := 860.0 - i * 170.0
			var moon := light(b.fx if i else b.back, "getsuga", from, Vector2(side, side), c, 0.85)
			moon.rotation = (0.0 if d > 0 else PI) + [0.0, -0.3, 0.3][i] * d
			moon.scale = Vector2(0.3, 0.3)
			var t := moon.create_tween()
			var far: Vector2 = f + Vector2((wide * 0.5 + 60) * d, -110) - moon.size / 2
			t.tween_property(moon, "position", far, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.parallel().tween_property(moon, "scale", Vector2(1.0, 1.12), 0.48).set_ease(Tween.EASE_OUT)
			t.tween_property(moon, "position", far + Vector2(170 * d, 0), 0.4)
			t.parallel().tween_method(func(k: float): (moon.material as ShaderMaterial).set_shader_parameter("gone", k), 0.0, 1.0, 0.4))
	for i in 3: # black fire rolls out over the ground in a widening fan
		var y := f.y + (i - 1) * 74.0
		wake(b.back if i < 2 else b.fx, stand + Vector2(70 * d, -4 + i * 6), Vector2(f.x + (wide * 0.5 + 170) * d, y), [400, 350, 210][i], c, 0.3 + i * 0.03, 0.7)
	await b.wait(0.16)
	if b.skipping: return
	Vfx.make(b.back, "fissure", f + Vector2(0, 10), c, 2.4, d, 1.3)
	SpiritStrike.shock(b, f + Vector2(0, 10), wide * 1.7, c, 0.8)
	for x: UnitView in foes:
		x.flash()
		x.sprite.rotation = 0.0
		lift(x, randf_range(70, 120), 0.13, 0.05, 0.22)
	b.fx.burst("rock", f, Color(0.5, 0.36, 0.34), 16, 720, 0.9, 0.7, 1300, false, 120)
	b.fx.burst("spark", f, Color(1, 0.8, 0.5), 40, 1200, 0.9, 0.6, 900, true, 140)

# ---- Reiha ----
## Her colours change with her form, and so do her ship, her anchor and her chain.
static func _reiha(v: UnitView) -> Dictionary:
	var form := str(v.u.look).trim_prefix("reiha")
	return {"form": form, "c": Color({"": "2fb4b8", "_2": "4cc4ac", "_3": "7a66f0"}.get(form, "2fb4b8"))}

## Where the picture of a fighter has its hand at this moment, on the battlefield. Her sheets keep it where others keep the blade.
static func _hand(v: UnitView) -> Vector2:
	var q: Array = v.sprite.sheet.tip[v.sprite.frame]
	return v.transform * (v.sprite.transform * Vector2(q[0] * (-1.0 if v.sprite.flip else 1.0), q[1]))

## A length of chain. Lay it with _lay().
static func _chain(host: Node, form: String, thick := 17.0) -> Line2D:
	var l := Line2D.new()
	l.width = thick
	l.texture = Db.tex("grand/reiha_chain" + form)
	l.texture_mode = Line2D.LINE_TEXTURE_TILE
	l.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	host.add_child(l)
	return l

## slack: how far it hangs; snake: how far it still whips from side to side.
static func _lay(l: Line2D, a: Vector2, b: Vector2, slack: float, snake := 0.0, turn := 0.0) -> void:
	var pts := PackedVector2Array()
	var n := (b - a).normalized().orthogonal()
	for i in 33:
		var u := i / 32.0
		pts.append(a.lerp(b, u) + Vector2(0, slack * 4.0 * u * (1.0 - u)) + n * sin(u * 15.0 - turn) * snake * sin(u * PI))
	l.points = pts

static func _tideline(host: Node, c: Color, thick: float) -> Line2D:
	var l := Line2D.new()
	l.width = thick
	l.texture_mode = Line2D.LINE_TEXTURE_STRETCH
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	l.texture = PlaceholderTexture2D.new()
	l.material = Vfx.shade("tideribbon", {"col": c, "seed": randf()})
	host.add_child(l)
	return l

## Lets a line of water fall apart where it is.
static func _spill(l: Line2D, dur := 0.35) -> void:
	if not is_instance_valid(l): return
	var m: ShaderMaterial = l.material
	var t := l.create_tween()
	t.tween_method(func(k: float): m.set_shader_parameter("gone", k), 0.0, 1.0, dur)
	t.parallel().tween_property(l, "modulate:a", 0.0, dur).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(l, "position:y", l.position.y + 26, dur).set_ease(Tween.EASE_IN)
	t.tween_callback(l.queue_free)

## The sea breaks through under p: strands of it twist round each other, climb, curl over and fall apart.
static func geyser(b: Control, p: Vector2, wide: float, high: float, c: Color, dur := 0.8, host: Node = null, n := 3) -> void:
	var from := randf() * TAU
	for i in n:
		var thick: float = wide * [0.27, 0.17, 0.23, 0.19, 0.17][i]
		var l := _tideline(host if host else (b.fx if i == 1 else b.back), c if i == 1 else c.darkened(0.2), thick)
		var m: ShaderMaterial = l.material
		m.set_shader_parameter("pale", 0.6 if i == 1 else 0.42)
		var out := -1.0 if i % 2 else 1.0
		var tall: float = high * [1.0, 0.62, 0.80, 0.92, 0.55][i]
		var turn := from + TAU * i / n
		var at := func(u: float, q: float) -> Vector2:
			var bend := smoothstep(0.55, 1.0, u)
			return p + Vector2(wide * (0.15 * (1.0 - bend * 0.6) * sin(turn + u * 6.0 - q * 5.0) + out * bend * bend * (0.20 + 0.05 * i)), -tall * sin(minf(u * 1.12, 1.0) * PI * 0.5) + tall * 0.22 * bend * bend)
		var t := l.create_tween()
		t.tween_method(func(q: float):
			var head := 1.0 - pow(1.0 - minf(q / 0.34, 1.0), 2.4)
			var tail := 0.62 * smoothstep(0.42, 1.0, q)
			var pts := PackedVector2Array()
			for k in 26: pts.append(at.call(lerpf(head, minf(tail, head * 0.9), k / 25.0), q) + Vector2(0, tall * 0.30 * smoothstep(0.55, 1.0, q)))
			l.points = pts
			m.set_shader_parameter("len", maxf(1.0, tall * (head - tail) / thick * 1.3))
			m.set_shader_parameter("gone", smoothstep(0.50, 1.0, q))
			m.set_shader_parameter("t", q * dur), 0.0, 1.0, dur)
		t.tween_callback(l.queue_free)

## Hook and Haul. She slings the anchor round her head and lets it go. It passes the enemy who hides at the back, bites from behind,
## and she throws her weight into the chain: they are torn off their feet and land in front of her line.
static func haul(b: Control, v: UnitView, x: UnitView) -> void:
	var r := _reiha(v)
	var c: Color = r.c
	var d := 1.0 if x.home.x >= v.home.x else -1.0
	var heavy: bool = str(x.u.rank) == "boss" or x.tall > 290.0
	var hit: float = v.swing("attack", 25.0)
	v.sprite.trailing = false
	Sound.sfx("swing")
	# water climbs after the iron while it goes round
	var whirl := _tideline(b.back, c, 74.0)
	var arc_ := []
	var wind := whirl.create_tween()
	wind.tween_method(func(q: float):
		if v.sprite.frame >= int(v.sprite.sheet.an.attack[0]) + 3:
			var i: int = v.sprite.frame
			var tip: Array = v.sprite.sheet.tip[i]
			if tip[0] != tip[2]:
				var o := Vector2((tip[0] * 0.35 + tip[2] * 0.65) * (-1.0 if v.sprite.flip else 1.0), tip[1] * 0.35 + tip[3] * 0.65)
				var w: Vector2 = v.transform * (v.sprite.transform * o)
				if arc_.is_empty() or w.distance_to(arc_[0]) > 14.0: arc_.push_front(w)
		if arc_.size() > 2:
			var cv := Curve2D.new()
			for i in arc_.size():
				var tan: Vector2 = (arc_[maxi(i - 1, 0)] - arc_[mini(i + 1, arc_.size() - 1)]) / 5.0
				cv.add_point(arc_[i], tan, -tan)
			whirl.points = cv.tessellate_even_length(4, 14.0)
			whirl.material.set_shader_parameter("len", maxf(1.0, cv.get_baked_length() / 74.0))
		whirl.material.set_shader_parameter("t", q * hit), 0.0, 1.0, hit)
	soon(b, hit * 0.55, func(): Sound.sfx("wind", 0.0, -5.0))
	await b.wait(hit)
	_spill(whirl, 0.3)
	if b.skipping: return
	# let go
	Sound.sfx("slash")
	Sound.sfx("water", 0.0, -3.0)
	b.shake(6)
	b.fx.dust(v.home, d)
	var iron := Node2D.new()
	b.fx.add_child(iron)
	var pic := put(iron, "reiha_anchor" + r.form, Vector2.ZERO, Vector2.ONE * 0.78)
	pic.offset = Vector2(0, 150) # it turns about its heavy end
	var ring := Vector2(0, 318 * 0.78)
	var chain := _chain(b.fx, r.form)
	b.fx.move_child(chain, iron.get_index())
	var wake_ := _tideline(b.back, c, 120.0)
	var from := _hand(v)
	var to := x.chest() + Vector2(78 * d, 6)
	var time := clampf(from.distance_to(to) / 1900.0, 0.2, 0.36)
	var side := Vector2(0, -92)
	var path := func(q: float) -> Vector2: return from.lerp(to, q) + side * 4.0 * q * (1.0 - q)
	var fly := iron.create_tween()
	fly.tween_method(func(q: float):
		var p: Vector2 = path.call(q)
		iron.position = p
		iron.rotation = (PI / 2 + TAU * (q - 1.0)) * d # one full turn, and the flukes come round behind the enemy
		_lay(chain, _hand(v), p + ring.rotated(iron.rotation), 34.0 * q, 30.0 * (1.0 - q * 0.5), q * 9.0)
		var pts := PackedVector2Array()
		for i in 25: pts.append(path.call(maxf(q - i / 24.0 * 0.75, 0.0)) + Vector2(0, sin(i * 0.5 - q * 9.0) * i * 0.9))
		wake_.points = pts
		wake_.material.set_shader_parameter("len", 1.0 + 4.0 * q)
		wake_.material.set_shader_parameter("t", q * time), 0.0, 1.0, time)
	await b.wait(time)
	if b.skipping: return
	# it bites, and the chain snaps straight
	_spill(wake_, 0.3)
	Sound.sfx("heavy")
	Sound.sfx("crit", 0.0, -6.0)
	b.shake(9)
	x.sprite.play("hurt", 5.0, false)
	x.flash()
	b.fx.burst("spark", to, Color("d8fff8"), 14, 560, 0.6, 0.35, 600, true, 24)
	light(b.fx, "crescent", x.chest() + Vector2(24 * d, 0), Vector2(300, 300), c, 0.35, {"fat": 0.22}).scale.x = -d
	v.sprite.play("attack2", 20.0, false)
	var hook := iron.rotation
	var tight := func(slack: float, quiver: float, q: float) -> void:
		_lay(chain, _hand(v), iron.position + ring.rotated(iron.rotation), slack, quiver, q)
	var snap := iron.create_tween()
	snap.tween_method(func(q: float):
		iron.position = to - Vector2(30 * d * smoothstep(0.0, 0.3, q), 0)
		x.sprite.position.x = -10.0 * d * smoothstep(0.0, 0.3, q)
		tight.call(34.0 * pow(1.0 - q, 4.0), 9.0 * (1.0 - q) * sin(q * 60.0), 0.0), 0.0, 1.0, 0.28)
	for i in 9: # water shaken off the links
		var p: Vector2 = from.lerp(to, (i + 0.5) / 9.0)
		soon(b, 0.05 + i * 0.008, func(): b.fx.burst("spark", p, Color(c.lightened(0.55), 0.9), 3, 170, 0.45, 0.25, 700, false, 10))
	await b.wait(0.28)
	if b.skipping: return
	# the haul
	Sound.sfx("swing")
	Sound.sfx("wind", 0.0, -4.0)
	b.shake(8)
	var start := x.position
	var gap := absf(x.home.x - v.home.x)
	var land := Vector2(x.home.x - d * (56.0 if heavy else clampf(gap - 250.0, 90.0, 420.0)), lerpf(x.home.y, v.home.y, 0.0 if heavy else 0.55))
	var high := 26.0 if heavy else 170.0
	var trail := _tideline(b.back, c, 110.0)
	var tow := 0.27
	x.pulled = true
	x.z_index = 1
	var pull := x.create_tween()
	pull.tween_method(func(q: float):
		x.position = start.lerp(land, q)
		x.sprite.position = Vector2(0, x.base_y - high * 4.0 * q * (1.0 - q))
		x.sprite.rotation = -d * (0.12 if heavy else 0.95) * sin(q * PI)
		var body: Vector2 = x.position + x.sprite.position + Vector2(0, -x.tall * 0.52)
		iron.position = body + Vector2(46 * d, 0)
		iron.rotation = hook - d * 0.25 * sin(q * PI)
		tight.call(0.0, 0.0, 0.0)
		var pts := PackedVector2Array()
		for i in 21:
			var u := maxf(q - i / 20.0 * 0.8, 0.0)
			pts.append(start.lerp(land, u) + Vector2(20 * d, x.base_y - high * 4.0 * u * (1.0 - u) - x.tall * 0.5))
		trail.points = pts
		trail.material.set_shader_parameter("len", 1.0 + 2.5 * q)
		trail.material.set_shader_parameter("t", q * tow), 0.0, 1.0, tow).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(tow)
	_spill(trail, 0.3)
	if b.skipping: return
	# down
	x.sprite.position = Vector2(0, x.base_y)
	x.sprite.rotation = 0.0
	Sound.sfx("land_rock")
	Sound.sfx("water")
	b.shake(15)
	light(b.back, "pool", land + Vector2(0, 8), Vector2(420, 142), c, 1.1)
	geyser(b, land + Vector2(0, 10), 330, 330, c, 0.75)
	_crown(b, land + Vector2(0, 8), 0.9, c, 9)
	SpiritStrike.shock(b, land, 400, c, 0.45)
	b.fx.burst("rock", land, Color(0.34, 0.38, 0.42), 8, 460, 0.7, 0.4, 1200, false, 40)
	b.fx.burst("spark", land + Vector2(0, -30), Color("d8fff8"), 22, 640, 0.7, 0.4, 1100, true, 50)
	# the anchor lets go and comes home into her hand
	v.sprite.frozen = 0.16
	var off := iron.position
	var turn := iron.rotation
	var home_ := iron.create_tween()
	home_.tween_interval(0.05)
	home_.tween_method(func(q: float):
		var hand := v.home + Vector2(-34 * d, -v.tall * 1.45)
		iron.position = off.lerp(hand, q) + Vector2(0, -120 * 4.0 * q * (1.0 - q))
		iron.rotation = lerpf(turn, -(TAU + 0.6) * d + PI / 2 * d, q)
		tight.call(60.0 * sin(q * PI), 10.0 * sin(q * PI), q * 12.0)
		chain.modulate.a = 1.0 - smoothstep(0.75, 1.0, q), 0.0, 1.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	home_.tween_callback(func():
		Sound.sfx("tick")
		b.fx.burst("spark", iron.position, Color("d8fff8"), 8, 300, 0.4, 0.3, 500, false, 20)
		chain.queue_free()
		iron.queue_free())

## The Last Voyage. She drops anchor, and the field is sea. Her drowned ship breaks out of it under her feet, runs the whole line down with
## its ram, and dives; she leaps from the bow as it goes and brings the anchor down in front of them.
static func _voyage(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var r := _reiha(v)
	var c: Color = r.c
	var d: float = b._dir
	veil(b, Color(c.darkened(0.93), 1.0), 0.5)
	var front: float = foes.map(func(x: UnitView): return x.home.x * d).min() * d
	var stand := Vector2(front - 205 * d, f.y + 22)
	b.cam(v.home.lerp(f, 0.42) + Vector2(0, -215), 0.92)
	v._stop()
	v.sprite.frozen = 99.0 # the frames are turned by hand from here
	v.hud.modulate.a = 0.0
	var own: Vector2 = v.sprite.scale
	var show := func(i: int) -> void:
		var k: int = int(v.sprite.sheet.an.cast[0]) + i
		if v.sprite.anim != "cast": v.sprite.play("cast", 24.0, false)
		if v.sprite.frame != k:
			v.sprite.frame = k
			v.sprite.queue_redraw()
	# the anchor goes up, and down
	show.call(0)
	Sound.sfx("swing")
	light(b.back, "energy", v.home + Vector2(0, -150), Vector2(300, 380), c, 0.5, {"strength": 0.7})
	await b.wait(0.26)
	if b.skipping: return
	show.call(1)
	Sound.sfx("land_rock")
	Sound.sfx("heavy")
	Sound.sfx("water")
	b.shake(18)
	var foot := v.home + Vector2(74 * d, 10)
	SpiritStrike.shock(b, foot, 620, c, 0.6)
	splash(b, foot, 0.5, 0.34)
	_crown(b, foot, 1.0, c, 10)
	b.fx.burst("rock", foot, Color(0.34, 0.38, 0.42), 10, 520, 0.8, 0.5, 1200, false, 40)
	# the sea runs out from there over the whole field
	var field := Rect2(-1150, f.y - 215, 2300, 470)
	SpiritStrike.light(b.back, "flood", field, c, 4.4, {"source": Vector2((foot.x - field.position.x) / field.size.x, 0.5), "moon": -4.0, "opening": 0.12})
	await b.wait(0.12)
	if b.skipping: return
	show.call(2)
	# something very large comes up from below: its lights show first
	var deep := light(b.back, "pool", v.home + Vector2(-150 * d, 16), Vector2(900, 260), c.lightened(0.2), 1.0)
	deep.scale = Vector2(0.3, 0.3)
	deep.create_tween().tween_property(deep, "scale", Vector2.ONE, 0.5).set_ease(Tween.EASE_OUT)
	await b.wait(0.2)
	if b.skipping: return
	show.call(3)
	Sound.sfx("roar", 0.0, -3.0)
	Sound.sfx("dark", 0.0, -4.0)
	for i in 4: soon(b, i * 0.05, func(): b.shake(6 + i * 2))
	await b.wait(0.16)
	if b.skipping: return
	# ---- the ship. Its place is the place on the bow where she stands.
	var k := 1.28
	var info: Dictionary = Db.props["reiha_ship" + r.form]
	var pix := Vector2(info.w, info.h) / Painted.SHARP
	var bow := Vector2(info.bow[0], info.bow[1])
	var ram: Vector2 = (Vector2(info.ram[0], info.ram[1]) - bow) * pix * k
	var ship := Node2D.new()
	b.back.add_child(ship)
	var pic := put(ship, "reiha_ship" + r.form, Vector2.ZERO, Vector2(k * d, k))
	pic.offset = (Vector2(0.5, 0.5) - bow) * pix
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var skin := Vfx.shade("seahull", {"col": c, "wet": 1.0})
	pic.material = skin
	var line := v.home.y + 30.0 # the waterline
	var deck := 14.0 # her feet stand a little into the picture
	# the wave she pushes in front of her, one half behind the fighters and foam before them
	var waves := []
	for i in 2:
		var m := Vfx.shade("bowwave", {"col": c if i == 0 else c.lightened(0.10), "seed": i * 0.41, "solid": 1.0 if i == 0 else 0.9})
		var q := Vfx.quad(m, Vector2(820, 300) if i == 0 else Vector2(700, 125))
		q.pivot_offset = q.size / 2
		if d < 0: q.scale.x = -1.0
		(b.back if i == 0 else b.fx).add_child(q)
		waves.append(q)
	var rise := 0.62
	var run := 0.62
	var top := ram.y - 6.0 # with the bow this high the ram skims the water
	var target := Vector2(front - (ram.x - 26.0) * d, stand.y - top)
	var p0 := v.home + Vector2(-26 * d, 520)
	var p1 := v.home + Vector2(36 * d, -top - 74)
	var clock := [0.0, 0.0]
	var steer := func(p: Vector2, turn: float, wet: float, high: float, time: float) -> void:
		if not is_instance_valid(ship): return
		ship.position = p
		ship.rotation = turn * d
		var g: Transform2D = ship.get_global_transform()
		skin.set_shader_parameter("water", (b.back.get_global_transform() * Vector2(0, line)).y)
		skin.set_shader_parameter("unit", g.get_scale().y)
		skin.set_shader_parameter("wet", wet)
		skin.set_shader_parameter("t", time)
		var nose: Vector2 = p + Vector2(ram.x * d, ram.y).rotated(turn * d)
		for i in 2:
			var w: ColorRect = waves[i]
			var m: ShaderMaterial = w.material
			m.set_shader_parameter("high", high * (1.0 if i == 0 else 0.8))
			m.set_shader_parameter("t", time)
			w.position = Vector2(nose.x - w.size.x / 2 + (-w.size.x * 0.34 + 48) * d, line + (4 if i == 0 else 34) - w.size.y)
	var aboard := [false]
	steer.call(p0, -0.52, 1.0, 0.0, 0.0)
	Sound.sfx("water")
	Sound.sfx("land_ice")
	b.cam(v.home.lerp(f, 0.35) + Vector2(0, -330), 0.80)
	v._mv = v.create_tween()
	v._mv.tween_method(func(q: float):
		var e := 1.0 - pow(1.0 - q, 2.6)
		var p: Vector2 = Vector2(lerpf(p0.x, p1.x, q), lerpf(p0.y, p1.y, e))
		var turn := lerpf(-0.52, -0.13, q * q)
		steer.call(p, turn, 1.0 - 0.35 * q, 0.55 * smoothstep(0.35, 1.0, q), q * rise)
		if p.y + deck <= v.home.y: # the deck has reached her feet and lifts her
			if not aboard[0]:
				aboard[0] = true
				v._stop()
				v.aura.visible = false
				v.hud.modulate.a = 0.0
				b._moved = true
				b.shake(16)
			v.position = Vector2(p.x, v.home.y)
			v.sprite.position = Vector2(0, p.y + deck - v.home.y + v.base_y)
			v.sprite.rotation = turn * d * 0.55
			show.call(3 if q < 0.62 else 4), 0.0, 1.0, rise)
	# where she breaks through
	for i in 3:
		soon(b, 0.10 + i * 0.10, func():
			var p: Vector2 = v.home + Vector2((150 - i * 190) * d, 24)
			_crown(b, p, 1.7 - i * 0.2, c, 11)
			geyser(b, p + Vector2(0, 14), 340, 300 - i * 40, c, 0.6, b.back, 2)
			b.fx.burst("spark", p, Color("d8fff8"), 24, 900, 1.0, 0.45, 1100, true, 110)
			b.shake(17))
	soon(b, 0.3, func(): Sound.sfx("rock"))
	await b.wait(rise)
	if b.skipping: return
	# ---- full ahead
	Sound.sfx("wind")
	Sound.sfx("roar")
	Sound.sfx("bell", 0.0, -4.0)
	v._mv.kill()
	var ghost := [0.0]
	b.cam(v.home.lerp(f, 0.62) + Vector2(0, -290), 0.84)
	v._mv = v.create_tween()
	v._mv.tween_method(func(q: float):
		var e := pow(q, 1.7)
		var p := Vector2(lerpf(p1.x, target.x, e), lerpf(p1.y, target.y, smoothstep(0.0, 0.8, q)) - 10.0 * sin(q * 11.0) * (1.0 - q))
		var turn := lerpf(-0.13, 0.02, smoothstep(0.0, 0.7, q)) + 0.012 * sin(q * 13.0)
		steer.call(p, turn, 0.65 * (1.0 - q * 0.75), 0.55 + 0.45 * q, rise + q * run)
		v.position = Vector2(p.x, lerpf(v.home.y, stand.y, q))
		v.sprite.position = Vector2(0, p.y + deck - v.position.y + v.base_y)
		v.sprite.rotation = turn * d * 0.55
		show.call(5 + int(q * run * 14.0) % 3)
		if q - ghost[0] > 0.10: # foam torn off along her side
			ghost[0] = q
			_crown(b, Vector2(p.x + ram.x * 0.55 * d, line + 14), 0.95, c, 6)
			b.fx.burst("spark", Vector2(p.x + ram.x * d, line - 40), Color("d8fff8"), 10, 700, 0.7, 0.4, 900, true, 40), 0.0, 1.0, run)
	for x: UnitView in foes: soon(b, run * 0.45, func(): if not x.dead: x.sprite.play("hurt", 4.0, false))
	await b.wait(run)
	if b.skipping: return
	# ---- the ram goes home: the front of the wave throws them up, and she leaves the bow
	Sound.sfx("land_rock")
	Sound.sfx("break")
	Sound.sfx("heavy")
	b.shake(26)
	blink(b, c.lightened(0.6), 0.35, 0.18)
	var air := 0.60
	for x: UnitView in foes:
		x.flash()
		lift(x, randf_range(150, 215), 0.22, 0.10, 0.27)
		soon(b, absf(x.home.x - front) / 2600.0, func(): _crown(b, x.home + Vector2(0, 8), 1.15, c, 8); b.fx.burst("spark", x.home, Color("d8fff8"), 14, 760, 0.8, 0.4, 1000, true, 40))
	b.fx.burst("rock", Vector2(front, f.y), Color(0.32, 0.30, 0.30), 16, 760, 0.9, 0.6, 1200, false, 90)
	# the ship goes on down, bow first, and the water closes over her
	var end := ship.position
	var dive := ship.create_tween()
	dive.tween_method(func(q: float):
		var e := q * q
		steer.call(end + Vector2(150 * d * (1.0 - pow(1.0 - q, 2.0)), 660 * e), 0.02 + 0.40 * smoothstep(0.0, 0.9, q), 0.2, 1.0 - smoothstep(0.25, 0.8, q), rise + run + q), 0.0, 1.0, 0.95)
	dive.tween_callback(func():
		ship.queue_free()
		for w in waves: if is_instance_valid(w): w.queue_free())
	# up from the bow, over, and down
	show.call(8)
	v._mv.kill()
	var off := Vector2(v.position.x, v.position.y + v.sprite.position.y)
	var arc_ := func(q: float) -> Vector2: return off.lerp(stand, q) + Vector2(0, -1180.0 * q * (1.0 - q))
	var hold := 0.07
	await b.wait(hold)
	if b.skipping: return
	Sound.sfx("swing")
	b.cam(stand + Vector2(70 * d, -265), 0.90)
	var tail := _tideline(b.fx, c, 130.0)
	v._mv = v.create_tween()
	v._mv.tween_method(func(q: float):
		var p: Vector2 = arc_.call(q)
		v.position = Vector2(p.x, stand.y)
		v.sprite.position = Vector2(0, p.y - stand.y + v.base_y)
		v.sprite.rotation = d * lerpf(-0.24, 0.20, smoothstep(0.1, 0.9, q))
		show.call(9 if q < 0.74 else 10)
		var pts := PackedVector2Array()
		for i in 25:
			var u: float = q - i / 24.0 * 0.62
			var w: Vector2 = arc_.call(maxf(u, 0.0))
			pts.append(w + Vector2((-150 + 210 * smoothstep(0.55, 1.0, u)) * d, -205 - 60 * smoothstep(0.5, 0.85, u)))
		tail.points = pts
		tail.material.set_shader_parameter("len", 1.0 + 3.4 * minf(q * 1.6, 1.0))
		tail.material.set_shader_parameter("t", q * air), 0.0, 1.0, air).set_trans(Tween.TRANS_LINEAR)
	soon(b, air * 0.62, func(): Sound.hush(0.22))
	await b.wait(air)
	_spill(tail, 0.4)
	if b.skipping: return
	# ---- the blow
	v._stop()
	v.sprite.scale = own
	v.hud.modulate.a = 0.0
	v.position = stand
	show.call(11)
	soon(b, 0.16, func(): show.call(12))
	soon(b, 1.0, func(): v.sprite.frozen = 0.0)
	var p := Vector2(front - 6 * d, f.y + 26)
	b.cam(f + Vector2(-50 * d, -170), 1.04)
	Sound.sfx("land_rock")
	Sound.sfx("land_ice")
	Sound.sfx("water")
	Sound.sfx("bell")
	b.shake(30)
	blink(b, c.lightened(0.7), 0.5, 0.2)
	SpiritStrike.shock(b, p, 620, c, 0.5)
	Vfx.make(b.back, "fissure", p, c, 2.3, d, 1.2)
	_crown(b, p, 1.9, c, 13)
	geyser(b, p + Vector2(0, 16), 460, 560, c, 0.85, null, 4)
	b.fx.burst("rock", p, Color(0.34, 0.38, 0.42), 20, 860, 0.9, 0.7, 1300, false, 110)
	b.fx.burst("spark", p, Color("d8fff8"), 44, 1150, 1.0, 0.5, 1000, true, 130)
	# from there the sea bursts up under one after another, and chains hold whoever comes down
	for x: UnitView in foes:
		var late := 0.04 + absf(x.home.x - front) / 1500.0
		soon(b, late, func():
			geyser(b, x.home + Vector2(0, 14), 290 * clampf(x.tall / 210.0, 0.8, 1.6), 390 * clampf(x.tall / 210.0, 0.8, 1.6), c, 0.75)
			_crown(b, x.home + Vector2(0, 8), 1.1, c, 8)
			b.shake(12)
			lift(x, randf_range(90, 130), 0.13, 0.06, 0.2))
		soon(b, late + 0.30, func():
			for i in 2:
				var s := -1.0 if i else 1.0
				var l := _chain(b.back if i else b.fx, r.form, 15.0)
				var root := x.home + Vector2(118 * s, 26 - 40 * i)
				var end_ := x.home + Vector2(-74 * s, -x.tall * 0.86)
				var t := l.create_tween()
				t.tween_method(func(q: float): _lay(l, root, root.lerp(end_, q), 0.0, 26.0 * (1.0 - q), q * 8.0), 0.02, 1.0, 0.11)
				t.tween_interval(0.42)
				t.tween_property(l, "modulate:a", 0.0, 0.22)
				t.tween_callback(l.queue_free)
			Sound.sfx("tick"))
	await b.wait(0.2)

# ---- Bankoku ----
const WAR := Color("ff3418") # his power is war itself
const WARGOLD := Color("ffc070")

## Where the point of his glaive is at this moment, on the battlefield.
static func _point(v: UnitView) -> Vector2:
	var q: Array = v.sprite.sheet.tip[v.sprite.frame]
	return v.transform * (v.sprite.transform * Vector2(q[2] * (-1.0 if v.sprite.flip else 1.0), q[3]))

## Sparks and a glowing groove where steel is dragged over stone. Returns the groove; feed it with _drag().
static func _groove(b: Control, thick := 15.0) -> Line2D:
	var l := Line2D.new()
	l.width = thick
	l.default_color = Color(1.0, 0.36, 0.12)
	l.texture = Db.tex("fx/spark")
	l.texture_mode = Line2D.LINE_TEXTURE_STRETCH
	l.material = CanvasItemMaterial.new()
	l.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	b.back.add_child(l)
	return l

static func _drag(b: Control, v: UnitView, l: Line2D, floor_: float, d: float) -> void:
	if not is_instance_valid(l): return
	var p := Vector2(_point(v).x, floor_)
	if l.get_point_count() and l.points[-1].distance_to(p) < 9.0: return
	l.add_point(p)
	b.fx.burst("spark", p, Color(1, 0.78, 0.42), 5, 560, 0.55, 0.34, 1100, true, 8)
	for i in 2:
		var a := PI + randf_range(0.12, 0.85) if d > 0 else -randf_range(0.12, 0.85)
		var s: Sprite2D = b.fx.spr("beam", p, Color(1, 0.72, 0.34), Vector2(randf_range(0.35, 0.8), 0.05), Vector2(0.1, 0.02), 0.22, a)
		s.create_tween().tween_property(s, "position", p + Vector2.from_angle(a) * randf_range(70, 170), 0.22).set_ease(Tween.EASE_OUT)

## Sky Piercer. He runs with the glaive dragging behind him, plants his feet, and rips it out of the ground. The cut goes on alone,
## up through the enemy and into the sky.
static func pierce(b: Control, v: UnitView, x: UnitView) -> void:
	var c := WAR
	var d := 1.0 if x.home.x >= v.home.x else -1.0
	var heavy: bool = str(x.u.rank) == "boss" or x.tall > 290.0
	var to := x.home + Vector2(-(150.0 + 0.22 * x.tall) * d, 8)
	b._moved = true
	var groove := _groove(b)
	Sound.sfx("swing")
	b.fx.dust(v.home, d)
	var run: float = maxf(v.dash_to(to) * 1.35, 0.2)
	v.move_to(to, run, Tween.TRANS_SINE, Tween.EASE_IN)
	v.ghosting = true
	Sound.sfx("tick", 0.1, -6.0)
	var scrape := groove.create_tween()
	scrape.tween_method(func(_q: float): _drag(b, v, groove, v.position.y + 10, d), 0.0, 1.0, run)
	await b.wait(run)
	if b.skipping: return
	# feet down, the weight goes back over the blade
	b.fx.dust(to, d)
	var fps := 27.0
	var hit: float = v.swing("attack", fps, 2)
	Sound.sfx("crit", 0.0, -9.0)
	var dig := groove.create_tween()
	dig.tween_method(func(q: float): if q < 0.55: _drag(b, v, groove, to.y + 10, d), 0.0, 1.0, hit)
	soon(b, hit * 0.62, func(): Sound.sfx("swing"))
	await b.wait(hit)
	if b.skipping: return
	# up
	var foot := Vector2(lerpf(to.x, x.home.x, 0.55), x.home.y + 12)
	Sound.sfx("heavy")
	Sound.sfx("slash")
	Sound.sfx("wind", 0.0, -5.0)
	b.shake(13)
	var fade_ := groove.create_tween()
	fade_.tween_property(groove, "width", 0.0, 0.5)
	fade_.parallel().tween_property(groove, "modulate:a", 0.0, 0.5)
	fade_.tween_callback(groove.queue_free)
	Vfx.make(b.back, "fissure", foot, c, 0.8, d, 0.8)
	SpiritStrike.shock(b, foot, 360, c, 0.4)
	b.fx.burst("rock", foot, Color(0.36, 0.26, 0.26), 12, 760, 0.7, 0.45, 1500, false, 50)
	b.fx.burst("spark", foot, WARGOLD, 22, 920, 0.8, 0.45, 900, true, 30)
	var way := deg_to_rad(-66.0)
	var size := 520.0 * clampf(x.tall / 210.0, 0.95, 1.35)
	for i in 2: # the cut, and its shadow a breath behind it
		var moon := light(b.back if i else b.fx, "warcut", foot, Vector2(size, size) * (1.0 - 0.18 * i), c, 0.62)
		var m: ShaderMaterial = moon.material
		moon.rotation = way if d > 0 else PI - way
		if d < 0: moon.scale.y = -1.0
		var sy := moon.scale.y
		var dir := Vector2(cos(way) * d, sin(way))
		var from := foot + dir * 45.0 - moon.size / 2
		var end := x.chest() + dir * (x.tall * 0.5 + 330.0) - moon.size / 2
		moon.position = from
		moon.scale = Vector2(0.30, 0.42 * sy)
		var t := moon.create_tween()
		if i: t.tween_interval(0.06)
		t.tween_property(moon, "position", end, 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(moon, "scale", Vector2(1.05, 1.1 * sy), 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.parallel().tween_method(func(k: float): m.set_shader_parameter("gone", k), 0.0, 1.0, 0.30).set_delay(0.20)
	for i in 9: # what it tears loose follows it up
		var from := foot + Vector2(randf_range(-70, 70), 0)
		var s: Sprite2D = b.fx.spr("beam", from, Color(1, 0.34, 0.16, 0.9), Vector2(0.5, 0.07), Vector2(2.2, 0.02), 0.34, way if d > 0 else PI - way, 0, i * 0.012)
		s.create_tween().tween_property(s, "position", from + Vector2(cos(way) * d, sin(way)) * randf_range(260, 460), 0.36).set_ease(Tween.EASE_OUT)
	await b.wait(0.07)
	if b.skipping: return
	if not heavy: soon(b, 0.07, func(): lift(x, 96, 0.13, 0.04, 0.2))

## One of his banners bursts out of the ground. size 1 is twice the height of a man.
static func _banner(b: Control, p: Vector2, size: float, kind: int, dim: Color, stay: float, d: float) -> void:
	var info: Dictionary = Db.props["bankoku_banner%d" % kind]
	var h := 400.0 * size
	var tex: Texture2D = Db.tex("grand/bankoku_banner%d" % kind)
	var s := Sprite2D.new()
	s.texture = tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.centered = false
	s.offset = -Vector2(info.foot[0], 1.0) * tex.get_size()
	var k := h / tex.get_height()
	var m := Vfx.shade("warbanner", {"pole": info.foot[0], "seed": randf(), "dim": dim, "gust": 0.0, "bar": 0.215 if kind == 1 else 0.22, "hem": 0.68 if kind == 1 else 0.6})
	s.material = m
	s.position = p
	s.scale = Vector2(k * d, 0.0)
	s.rotation = randf_range(-0.07, 0.07) - 0.03 * d
	b.back.add_child(s)
	b.fx.burst("rock", p, Color(0.30, 0.22, 0.24) * Color(dim, 1.0), 6, 420 * size, 0.55, 0.4, 1300, false, 20)
	SpiritStrike.shock(b, p, 230.0 * size, WAR, 0.4)
	var t := s.create_tween()
	t.tween_property(s, "scale:y", k * 1.12, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(s, "scale:y", k, 0.10).set_trans(Tween.TRANS_SINE)
	var w := s.create_tween()
	w.tween_method(func(q: float):
		m.set_shader_parameter("t", q)
		m.set_shader_parameter("gust", smoothstep(0.02, 0.3, q))
		m.set_shader_parameter("gone", smoothstep(stay, stay + 0.7, q)), 0.0, stay + 0.7, stay + 0.7)
	w.tween_callback(s.queue_free)

## One Against Ten Thousand. The foot of the glaive comes down and his banners take the field. His horse rises out of the fire under him;
## he rides through their line and they are thrown into the air, turns, rides through it again beneath them, and leaves the saddle in front
## of them. When they come down the blade is already there, and what it cuts does not stop at them.
static func _conquest(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := WAR
	var d: float = b._dir
	var form := str(v.u.look).trim_prefix("bankoku")
	veil(b, Color("1c060c"), 0.10)
	var front: float = foes.map(func(x: UnitView): return x.home.x * d).min() * d
	var rear: float = foes.map(func(x: UnitView): return x.home.x * d).max() * d
	var lane := f.y + 26.0
	var stand := Vector2(front - 178 * d, lane)
	b.cam(v.home.lerp(f, 0.35) + Vector2(0, -220), 0.94)
	v._stop()
	v.sprite.frozen = 99.0 # the pictures are turned by hand from here
	v.hud.modulate.a = 0.0
	var own: Vector2 = v.sprite.scale
	var facing: bool = v.sprite.flip
	var show := func(i: int) -> void:
		var n: int = int(v.sprite.sheet.an.cast[0]) + i
		if v.sprite.anim != "cast": v.sprite.play("cast", 24.0, false)
		if v.sprite.frame != n:
			v.sprite.frame = n
			v.sprite.queue_redraw()
	# ---- the glaive goes up, and its foot comes down
	show.call(0)
	Sound.sfx("swing")
	b.fx.gather(v.home + Vector2(20 * d, -210), v.home, c, 0.24)
	await b.wait(0.27)
	if b.skipping: return
	show.call(1)
	Sound.sfx("land_rock")
	Sound.sfx("heavy")
	Sound.sfx("bell", 0.0, -3.0)
	b.shake(20)
	var foot := v.home + Vector2(30 * d, 10)
	SpiritStrike.shock(b, foot, 720, c, 0.55)
	Vfx.make(b.back, "fissure", foot, c, 1.3, d, 1.4)
	b.fx.burst("rock", foot, Color(0.34, 0.25, 0.26), 12, 620, 0.8, 0.5, 1200, false, 40)
	b.fx.burst("spark", foot, WARGOLD, 26, 900, 0.8, 0.45, 900, true, 40)
	# the banners, one after another away from him, the far ones smaller and darker
	var flags := [[-300, -118, 0.80, 2], [-90, -148, 0.72, 1], [130, -112, 0.86, 1], [330, -152, 0.70, 2], [520, -116, 0.84, 1], [735, -146, 0.74, 2], [930, -108, 0.88, 1], [1120, -140, 0.76, 2]]
	for i in flags.size():
		var z: Array = flags[i]
		var p := Vector2(v.home.x + float(z[0]) * d, 490.0 + float(z[1]))
		if absf(p.x) > 1010.0: continue
		soon(b, 0.05 + absf(p.x - v.home.x) / 3000.0, func():
			_banner(b, p, z[2], z[3], Color(0.42, 0.36, 0.40).lerp(Color(0.66, 0.60, 0.61), (z[2] - 0.7) / 0.2), 3.0 + randf() * 0.2, d)
			b.shake(7)
			if i % 2: Sound.sfx("rock", 0.1, -8.0))
	await b.wait(0.16)
	if b.skipping: return
	show.call(2)
	await b.wait(0.26)
	if b.skipping: return
	# ---- the horse
	var info: Dictionary = Db.props["bankoku_horse" + form]
	var tex: Texture2D = Db.tex("grand/bankoku_horse" + form)
	var cell := Vector2(tex.get_width() / 4.0, tex.get_height() / 3.0)
	var big := 1.22
	var k: float = own.y * float(v.sprite.sheet.ppm) / float(info.ppm) * float(info.w) / cell.x * big
	var saddle := Vector2(0, -124.0 * big) # how high it lifts the soles of his feet
	var horse := Sprite2D.new()
	horse.texture = tex
	horse.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	horse.hframes = 4
	horse.vframes = 3
	horse.frame = 9
	horse.centered = false
	horse.offset = -Vector2(info.feet[0], info.feet[1]) * cell
	var skin := Vfx.shade("warhorse", {"heat": 1.0, "floor_y": info.feet[1]})
	horse.material = skin
	horse.scale = Vector2(k * d, k)
	horse.position = v.home + Vector2(0, 6)
	horse.z_index = 0
	b.ground.add_child(horse)
	b.ground.move_child(horse, 0)
	b._moved = true
	show.call(3)
	v.aura.visible = false
	Sound.sfx("roar")
	Sound.sfx("fire")
	Sound.sfx("land_fire", 0.0, -4.0)
	Vfx.energy(b.back, v.home + Vector2(0, 6), Vector2(520, 460), c, 0.6, 1.2, 0.8)
	b.fx.burst("flame", v.home, Color(1, 0.4, 0.15, 0.9), 16, 420, 1.1, 0.6, -260, true, 120)
	var rise := 0.30
	var up := horse.create_tween()
	var offs := horse.offset
	var deep := cell.y * 0.78
	up.tween_method(func(q: float):
		var e := 1.0 - pow(1.0 - q, 2.2)
		horse.offset = offs + Vector2(0, deep * (1.0 - e))
		skin.set_shader_parameter("floor_y", float(info.feet[1]) + 0.02 - 0.78 * (1.0 - e))
		skin.set_shader_parameter("heat", 1.0 - 0.45 * q)
		skin.set_shader_parameter("t", q * rise)
		v.sprite.scale = own * lerpf(1.0, big, q)
		v.sprite.position = Vector2(0, v.base_y) + saddle * maxf(0.0, (e - 0.45) / 0.55), 0.0, 1.0, rise)
	await b.wait(rise)
	if b.skipping: return
	# in the saddle: it rears
	v.sprite.visible = false
	horse.frame = 8
	horse.offset = offs
	skin.set_shader_parameter("floor_y", 2.0)
	b.shake(14)
	Sound.sfx("roar", 0.0, -2.0)
	blink(b, Color(1, 0.5, 0.3), 0.16, 0.14)
	light(b.back, "blast", v.home + Vector2(20 * d, -190), Vector2(620, 620), c, 0.4)
	SpiritStrike.shock(b, v.home, 560, c, 0.45)
	var cool := horse.create_tween()
	cool.tween_method(func(q: float): skin.set_shader_parameter("heat", q), 0.6, 0.0, 0.4)
	var tip_ := horse.create_tween()
	tip_.tween_property(horse, "rotation", -0.07 * d, 0.16).set_ease(Tween.EASE_OUT)
	tip_.tween_property(horse, "rotation", 0.05 * d, 0.10).set_ease(Tween.EASE_IN)
	await b.wait(0.27)
	if b.skipping: return
	# ---- when each of them is thrown, thrown again, cut, and let fall (seconds from the start of the charge)
	var go := 0.52
	var turn := 0.20
	var back_ := 0.40
	var leap_ := 0.40
	var far := rear + 150 * d
	var start := horse.position
	var cut := go + turn + back_ * 0.86 + leap_ + 0.13
	var fall := cut + 0.26
	var ride := func(q: float) -> float: return lerpf(start.x, far, pow(q, 1.55))
	for x: UnitView in foes:
		var q1 := pow(clampf(absf(x.home.x - 70 * d - start.x) / absf(far - start.x), 0.0, 1.0), 1.0 / 1.55)
		var t1 := go * q1
		var t2 := go + turn + back_ * 0.86 * clampf(absf(far - x.home.x) / absf(far - (stand.x + 60 * d)), 0.0, 1.0)
		var heavy: bool = str(x.u.rank) == "boss" or x.tall > 290.0
		var m := (0.34 if heavy else 1.0) * randf_range(0.92, 1.08)
		var lean := randf_range(0.35, 0.7) * (0.25 if heavy else 1.0) * d
		x._stop()
		x._mv = x.create_tween()
		x._mv.tween_method(func(t: float):
			if x.dead or b.skipping or t < t1: return
			var h := 0.0
			if t < t2: h = lerpf(0.0, 90.0, (t - t1) / (t2 - t1)) + 4.0 * 165.0 * (t - t1) * (t2 - t) / pow(t2 - t1, 2.0)
			elif t < cut: h = lerpf(90.0, 58.0, (t - t2) / (cut - t2)) + 4.0 * 190.0 * (t - t2) * (cut - t) / pow(cut - t2, 2.0)
			else: h = 58.0 * (1.0 - pow(clampf((t - fall) / 0.13, 0.0, 1.0), 2.0))
			x.sprite.position.y = x.base_y - h * m
			var r := lerpf(0.0, -lean, clampf((t - t1) / 0.25, 0.0, 1.0))
			if t > t2: r = lerpf(-lean, lean * 0.7, clampf((t - t2) / 0.3, 0.0, 1.0))
			if t > fall: r = lerpf(lean * 0.7, 0.0, clampf((t - fall) / 0.13, 0.0, 1.0))
			x.sprite.rotation = r, 0.0, fall + 0.14, fall + 0.14)
		for w: float in [t1, t2]:
			var p := x.home + Vector2(0, -50.0 - (100.0 * m if w == t2 else 0.0))
			soon(b, w, func(): _trampled(b, x, p, c))
	# ---- the charge
	Sound.sfx("wind")
	Sound.sfx("rock")
	b.cam(f + Vector2(-10 * d, -225), 0.92)
	var stride := [0.0]
	var gallop := func(p: Vector2, face: float, time: float, dt: float) -> void:
		if not is_instance_valid(horse): return
		horse.position = p
		horse.scale.x = k * face
		horse.frame = int(time * 26.0) % 8
		v.position = Vector2(p.x, lane)
		if time - stride[0] > 0.055: # every hoof leaves fire
			stride[0] = time
			b.fx.dust(p + Vector2(-60 * face, 4), face)
			b.fx.burst("flame", p + Vector2(randf_range(-90, 60) * face, 0), Color(1, 0.42, 0.16, 0.8), 3, 200, 0.7, 0.4, -120, true, 24)
			b.fx.burst("rock", p + Vector2(-40 * face, 0), Color(0.30, 0.22, 0.24), 3, 420, 0.45, 0.4, 1300, false, 20)
			b.shake(4)
	horse.rotation = 0.0
	var charge := horse.create_tween()
	var ghost := [0.0]
	charge.tween_method(func(q: float):
		var p := Vector2(ride.call(q), lerpf(start.y, lane, smoothstep(0.0, 0.5, q)))
		gallop.call(p, d, q * go, 0.0)
		if q - ghost[0] > 0.14:
			ghost[0] = q
			_shade(horse, 0.30), 0.0, 1.0, go)
	wake(b.back, start + Vector2(60 * d, 4), Vector2(far, lane + 4), 210, c, go, 0.8)
	for i in 5: soon(b, i * 0.10, func(): Sound.sfx("rock", 0.12, -7.0))
	await b.wait(go)
	if b.skipping: return
	# ---- it wheels round on its hind legs
	horse.frame = 8
	horse.position = Vector2(far, lane)
	b.fx.dust(horse.position, d)
	b.fx.burst("rock", horse.position + Vector2(50 * d, 0), Color(0.34, 0.25, 0.26), 10, 520, 0.7, 0.4, 1200, false, 60)
	Sound.sfx("roar", 0.0, -5.0)
	var wheel := horse.create_tween()
	wheel.tween_property(horse, "scale:x", -k * d, turn * 0.7).set_trans(Tween.TRANS_SINE)
	wheel.parallel().tween_property(horse, "position:x", far + 46 * d, turn * 0.6).set_ease(Tween.EASE_OUT)
	await b.wait(turn)
	if b.skipping: return
	# ---- and back through them, under their feet
	Sound.sfx("wind")
	stride[0] = 0.0
	ghost[0] = 0.0
	var off_at := stand.x + 60 * d
	var out := Vector2(off_at - 900 * d, lane)
	var charge2 := horse.create_tween()
	charge2.tween_method(func(q: float):
		var p := Vector2(lerpf(far + 46 * d, off_at, pow(q, 1.2)), lane)
		gallop.call(p, -d, q * back_, 0.0)
		if q - ghost[0] > 0.16:
			ghost[0] = q
			_shade(horse, 0.30), 0.0, 1.0, back_ * 0.86)
	wake(b.back, Vector2(far, lane + 6), Vector2(off_at, lane + 6), 190, c, back_ * 0.86, 0.7)
	await b.wait(back_ * 0.86)
	if b.skipping: return
	# ---- he leaves the saddle; the horse runs on and burns out
	var on := horse.create_tween()
	on.tween_method(func(q: float):
		horse.position = Vector2(lerpf(off_at, out.x, q), lane)
		horse.frame = 9 + int(q * 0.6 * 16.0) % 3
		skin.set_shader_parameter("t", q * 0.6)
		skin.set_shader_parameter("heat", q * 0.7)
		skin.set_shader_parameter("gone", smoothstep(0.08, 0.92, q)), 0.0, 1.0, 0.6)
	on.tween_callback(horse.queue_free)
	v.sprite.visible = true
	v.sprite.flip = not facing # still looking the way he rode
	show.call(7)
	Sound.sfx("swing")
	b.cam(stand.lerp(f, 0.5) + Vector2(0, -205), 1.02)
	var off := Vector2(off_at, lane) + saddle
	v._stop()
	v.hud.modulate.a = 0.0
	v.aura.visible = false
	v._mv = v.create_tween()
	v._mv.tween_method(func(q: float):
		var p := off.lerp(stand, q) + Vector2(0, -4.0 * 120.0 * q * (1.0 - q))
		v.position = Vector2(p.x, lane)
		v.sprite.position = Vector2(0, p.y - lane + v.base_y)
		v.sprite.scale = own * lerpf(big, 1.0, q)
		if q > 0.24: # he comes round to face them, already wound up
			v.sprite.flip = facing
			show.call(8)
			v.sprite.rotation = 0.10 * d * (q - 0.24), 0.0, 1.0, leap_)
	soon(b, leap_ * 0.75, func(): Sound.hush(0.18))
	await b.wait(leap_)
	if b.skipping: return
	v._stop()
	v.sprite.scale = own
	v.sprite.flip = facing
	v.hud.modulate.a = 0.0
	v.position = stand
	show.call(9)
	Sound.sfx("land_rock")
	b.fx.dust(stand, d)
	b.fx.dust(stand, -d)
	SpiritStrike.shock(b, stand, 420, c, 0.4)
	b.shake(10)
	await b.wait(0.10)
	if b.skipping: return
	# ---- one sweep
	show.call(10)
	soon(b, 0.05, func(): show.call(11))
	soon(b, 0.20, func(): show.call(12))
	Sound.sfx("slash")
	Sound.sfx("swing")
	var waist := stand.y - 122.0
	var reach := (absf(rear - stand.x) + 300.0 + 270.0) / 2.0 # from the point behind him to past the last of them
	var mid := Vector2(stand.x + (reach - 270.0) * d, waist)
	for i in 2:
		var q := light(b.back if i == 0 else b.fx, "reap", mid, Vector2(reach * 2.0, reach * 0.62), c, 0.62, {"near": float(i), "seed": 0.3})
		q.scale.x = d
		q.rotation = -0.035 * d
	var step := v.create_tween()
	step.tween_property(v, "position:x", stand.x + 34 * d, 0.08).set_ease(Tween.EASE_OUT)
	await b.wait(0.05)
	if b.skipping: return
	# everything stands still, and there is only a line
	for x: UnitView in foes: x.flash()
	var y0 := waist - 40.0
	for z in [[13.0, Color(1.0, 0.24, 0.10, 0.9)], [4.0, Color(1, 0.97, 0.9)]]:
		var l := Line2D.new()
		l.points = PackedVector2Array([Vector2(-1500 * d, y0 + 52), Vector2(0, y0), Vector2(1500 * d, y0 - 52)])
		l.width = z[0]
		l.default_color = z[1]
		l.material = CanvasItemMaterial.new()
		l.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		b.fx.add_child(l)
		var t := l.create_tween()
		t.tween_property(l, "width", float(z[0]) * 0.55, 0.22)
		t.tween_property(l, "width", 0.0, 0.10)
		t.tween_callback(l.queue_free)
	await b.wait(0.21)
	if b.skipping: return
	# ---- and the sky comes away from the earth
	Sound.sfx("break")
	Sound.sfx("land_rock")
	Sound.sfx("land_fire")
	Sound.sfx("bell")
	b.shake(34)
	blink(b, Color(1, 0.72, 0.5), 0.26, 0.14)
	var sky := Rect2(-1500, y0 - 900, 3000, 1400)
	var sm := Vfx.shade("sundered", {"col": c, "line": 900.0 / 1400.0, "slope": -104.0 / 1400.0 * d})
	var world_ := Vfx.quad(sm, sky.size)
	world_.position = sky.position
	b.back.add_child(world_)
	b.back.move_child(world_, _veils(b))
	var split := world_.create_tween()
	split.tween_method(func(q: float):
		var a := 1.0 - pow(1.0 - minf(q / 0.16, 1.0), 3.0)
		var z := smoothstep(0.52, 1.0, q)
		sm.set_shader_parameter("slip", 0.034 * d * a * (1.0 - z))
		sm.set_shader_parameter("open", 0.030 * a * (1.0 - z))
		sm.set_shader_parameter("glow", a * (1.0 - z))
		sm.set_shader_parameter("t", q), 0.0, 1.0, 1.15)
	split.tween_callback(world_.queue_free)
	for i in 2: # the cut goes on over their heads and is gone
		var moon := light(b.fx if i == 0 else b.back, "warcut", f + Vector2(0, -100), Vector2(620, 620) * (1.0 - 0.2 * i), c, 0.5)
		var mm: ShaderMaterial = moon.material
		moon.scale = Vector2(0.7 * d, 0.7)
		var t := moon.create_tween()
		t.tween_property(moon, "position:x", moon.position.x + (wide * 0.5 + 260) * d, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(moon, "scale", Vector2(1.15 * d, 1.25), 0.3)
		t.parallel().tween_method(func(q: float): mm.set_shader_parameter("gone", q), 0.0, 1.0, 0.32).set_delay(0.12)
	SpiritStrike.shock(b, f + Vector2(0, 14), wide * 1.6, c, 0.7)
	Vfx.make(b.back, "fissure", f + Vector2(0, 12), c, 2.2, d, 1.2)
	b.fx.burst("rock", f, Color(0.34, 0.25, 0.26), 20, 820, 0.9, 0.7, 1300, false, 150)
	b.fx.burst("spark", f + Vector2(0, -100), WARGOLD, 46, 1250, 0.9, 0.5, 700, true, 160)
	soon(b, 1.0, func(): v.sprite.frozen = 0.0)
	v.aura.visible = true
	await b.wait(0.12)

## A horse goes through somebody.
static func _trampled(b: Control, x: UnitView, p: Vector2, c: Color) -> void:
	if x.dead: return
	x.sprite.play("hurt", 3.0, false)
	x.flash()
	Sound.sfx("heavy", 0.1, -3.0)
	b.shake(13)
	light(b.fx, "blast", p, Vector2(330, 330), c, 0.3)
	b.fx.burst("rock", x.home, Color(0.34, 0.25, 0.26), 7, 560, 0.7, 0.4, 1300, false, 40)
	b.fx.burst("spark", p, WARGOLD, 16, 820, 0.8, 0.4, 900, true, 30)

const EMBER := Color("ff7a1e") # her fire
const EMBERGOLD := Color("ffd080")

static func glow_() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m

## The mouth of her musket and the way it points, at this moment.
static func _muzzle(v: UnitView) -> Array:
	var p := _point(v)
	return [p, (p - _hand(v)).normalized()]

## The flash of a shot: tongues of fire out of the mouth, a ring, and the smoke of black powder.
static func _flash(b: Control, p: Vector2, way: Vector2, k: float) -> void:
	var a := way.angle()
	light(b.fx, "blast", p + way * 34 * k, Vector2(230, 230) * k, EMBER, 0.34)
	for q in [[0.0, 1.7, 0.30], [0.42, 0.95, 0.20], [-0.42, 0.95, 0.20], [0.95, 0.6, 0.14], [-0.95, 0.6, 0.14]]:
		var dir := Vector2.from_angle(a + float(q[0]))
		var s: Sprite2D = b.fx.spr("flame", p + dir * 62 * k * float(q[1]), Color(1, 0.72, 0.34), Vector2(q[2], q[1]) * k * 0.5, Vector2(float(q[2]) * 0.3, float(q[1]) * 1.25) * k, 0.17, a + float(q[0]) + PI / 2)
		s.create_tween().tween_property(s, "position", p + dir * 105 * k * float(q[1]), 0.17).set_ease(Tween.EASE_OUT)
	b.fx.spr("glow", p, Color(1, 0.9, 0.7), b.fx.one(1.4 * k), b.fx.one(0.3), 0.14)
	b.fx.burst("spark", p, EMBERGOLD, int(16 * k), 760 * k, 0.6, 0.3, 700, true, 10)
	for i in int(6 * k):
		var s: Sprite2D = b.fx.spr("smoke", p, Color(0.42, 0.34, 0.33, 0.55), Vector2(0.25, 0.25) * k, Vector2(0.9, 0.9) * k * randf_range(0.8, 1.2), randf_range(0.6, 1.0), randf() * TAU, 0.6, i * 0.015, false)
		s.create_tween().tween_property(s, "position", p + way * randf_range(60, 190) * k + Vector2(randf_range(-26, 26), -randf_range(10, 80)) * k, 0.9).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

## The line a bullet leaves in the air. It is there at once, and burns out slowly.
static func _tracer(b: Control, from: Vector2, to: Vector2, thick: float, fly: float, burn: float, host: Node = null) -> ColorRect:
	var m := Vfx.shade("tracer", {"col": EMBER, "seed": randf(), "len": from.distance_to(to) / thick, "head": 0.0, "gone": 0.0})
	var q := Vfx.quad(m, Vector2(10, thick))
	aim(q, from, to, thick)
	(host if host else b.fx).add_child(q)
	var t := q.create_tween()
	t.tween_method(func(k: float): m.set_shader_parameter("head", k * 1.02), 0.0, 1.0, maxf(fly, 0.01))
	t.tween_method(func(k: float):
		m.set_shader_parameter("gone", k)
		m.set_shader_parameter("t", k * burn), 0.0, 1.0, burn)
	t.tween_callback(q.queue_free)
	return q

## Turns her a little, so that the barrel really points at the place.
static func _train(v: UnitView, to: Vector2, most: float) -> void:
	var z := _muzzle(v)
	var off := wrapf((to - (z[0] as Vector2)).angle() - (z[1] as Vector2).angle(), -PI, PI)
	v.sprite.rotation = clampf(v.sprite.rotation + off, -most, most)

## Dead Eye. She takes aim, everything in her goes still, and she fires once.
static func dead_eye(b: Control, v: UnitView, x: UnitView) -> void:
	var d := 1.0 if x.home.x >= v.home.x else -1.0
	var fps := 17.0
	var hit: float = v.swing("attack", fps)
	v.sprite.trailing = false
	v.z_index = 1 # nobody stands in front of her while she shoots
	soon(b, hit + 0.75, func(): v.z_index = 0)
	Sound.sfx("tick", 0.1, -3.0)
	b.fx.dust(v.home, -d)
	await b.wait(hit * 0.42)
	if b.skipping: return
	# aiming: the sights close on him
	var spot := x.chest() + Vector2(0, -x.tall * 0.10)
	for i in 2:
		var s := b.fx.spr("ring", spot, Color(1.0, 0.36, 0.16), b.fx.one(1.5 - 0.5 * i), b.fx.one(0.28), hit * 0.55, 0, 0.8 - 1.6 * i) as Sprite2D
		s.z_index = 1
	for i in 4:
		var way := Vector2.from_angle(i * PI / 2)
		var s: Sprite2D = b.fx.spr("beam", spot + way * 120, Color(1.0, 0.45, 0.2), Vector2(0.34, 0.035), Vector2(0.16, 0.03), hit * 0.55, way.angle())
		s.create_tween().tween_property(s, "position", spot + way * 34, hit * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var turn := v.sprite.create_tween()
	turn.tween_method(func(_q: float): if not b.skipping: _train(v, spot, 0.16), 0.0, 1.0, hit * 0.5)
	soon(b, hit * 0.30, func():
		Sound.sfx("tick", 0.0)
		Sound.hush(0.12))
	soon(b, hit * 0.46, func():
		if is_instance_valid(v): b.fx.spr("glow", _muzzle(v)[0], EMBER, b.fx.one(0.1), b.fx.one(0.7), hit * 0.14))
	await b.wait(hit * 0.58)
	if b.skipping: return
	# the shot
	turn.kill()
	var z := _muzzle(v)
	var from: Vector2 = z[0]
	var way := (spot - from).normalized()
	Sound.sfx("heavy")
	Sound.sfx("crit")
	Sound.sfx("land_fire", 0.05, -5.0)
	b.shake(12)
	_flash(b, from, way, 1.0)
	var end := spot + way * 900.0
	_tracer(b, from + way * 14, end, 54, 0.05, 0.85)
	v.position = v.home # the kick runs through her and into the ground
	var kick := v.create_tween()
	kick.tween_property(v, "position:x", v.home.x - 26 * d, 0.06).set_ease(Tween.EASE_OUT)
	kick.tween_property(v, "position:x", v.home.x, 0.30).set_trans(Tween.TRANS_SINE)
	kick.parallel().tween_property(v.sprite, "rotation", 0.0, 0.26)
	b.fx.dust(v.home, d)
	await b.wait(0.045)
	if b.skipping: return
	# in at the front, out at the back
	light(b.fx, "blast", spot, Vector2(250, 250), EMBER, 0.42)
	b.fx.spr("rays", spot, Color(1, 0.8, 0.5), b.fx.one(0.3), b.fx.one(1.5), 0.2, randf())
	for i in 11:
		var a := way.angle() + randf_range(-0.30, 0.30)
		var s: Sprite2D = b.fx.spr("beam", spot + way * 20, Color(1, randf_range(0.45, 0.8), 0.28), Vector2(0.3, 0.07), Vector2(randf_range(0.9, 1.9), 0.02), 0.26, a)
		s.create_tween().tween_property(s, "position", spot + Vector2.from_angle(a) * randf_range(120, 330), 0.26).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	b.fx.burst("spark", spot + way * 30, EMBERGOLD, 24, 900, 0.7, 0.5, 900, true, 16)

## The Last Word. She springs into the air over her own ground, takes aim at the middle of them, and everything that burns in her is drawn
## down the barrel into one small round. The shot throws her back to where she stood. The round splits, and every piece finds somebody, goes
## through him and on into the floor: five pins, between which her seal draws itself. Then it goes off, with everybody in it.
static func _last_word(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := EMBER
	var d: float = b._dir
	veil(b, Color("140406"), 0.42)
	v._stop()
	v.z_index = 1
	v.sprite.frozen = 99.0 # the pictures are turned by hand from here
	v.hud.modulate.a = 0.0
	var own: Vector2 = v.sprite.scale
	var show := func(i: int) -> void:
		var n: int = int(v.sprite.sheet.an.cast[0]) + i
		if v.sprite.anim != "cast": v.sprite.play("cast", 24.0, false)
		if v.sprite.frame != n:
			v.sprite.frame = n
			v.sprite.queue_redraw()
	var goal := f + Vector2(0, 4)
	# ---- she sinks down, and her aura stands up round her
	show.call(0)
	b.cam(v.home.lerp(f, 0.36) + Vector2(0, -265), 0.90)
	Sound.sfx("fire")
	Sound.sfx("swing")
	Vfx.energy(b.back, v.home + Vector2(0, 8), Vector2(430, 520), c, 0.62, 1.2, 1.1)
	b.fx.burst("flame", v.home, Color(1, 0.45, 0.16, 0.8), 12, 300, 0.8, 0.5, -300, true, 90)
	await b.wait(0.26)
	if b.skipping: return
	# ---- up
	show.call(1)
	Sound.sfx("wind")
	Sound.sfx("heavy", 0.0, -4.0)
	b.shake(12)
	b.fx.dust(v.home, d)
	b.fx.dust(v.home, -d)
	SpiritStrike.shock(b, v.home, 520, c, 0.45)
	b.fx.burst("rock", v.home, Color(0.34, 0.24, 0.24), 10, 520, 0.6, 0.45, 1200, false, 40)
	var high := 262.0
	var ahead := 118.0
	var place := func(px: float, h: float) -> void:
		v.position = Vector2(px, v.home.y)
		v.sprite.position = Vector2(0, v.base_y - h)
	var rise := 0.40
	v.ghosting = true
	v._mv = v.create_tween()
	v._mv.tween_method(func(q: float):
		var e := 1.0 - pow(1.0 - q, 2.4)
		place.call(v.home.x + ahead * d * q, high * e)
		if q > 0.62: show.call(2), 0.0, 1.0, rise)
	await b.wait(rise)
	if b.skipping: return
	v.ghosting = false
	# ---- she hangs there, aims, and loads
	v.aura.visible = false # it is going into the gun
	show.call(3)
	place.call(v.home.x + ahead * d, high)
	_train(v, goal, 0.5)
	b.cam(v.position + Vector2(150 * d, -high - v.tall * 0.30), 1.5) # close to her while she loads
	var load := 1.22
	var body := func() -> Vector2: return v.transform * (v.sprite.position + Vector2(0, -v.tall * 0.5))
	var hang := v.sprite.create_tween()
	var tilt: float = v.sprite.rotation
	hang.tween_method(func(q: float):
		if b.skipping: return
		v.sprite.position.y = v.base_y - high - 12.0 * sin(q * PI) - 5.0 * q
		show.call(5 if q > 0.80 else 3 + int(q * 11.0) % 2)
		v.sprite.rotation = tilt + (sin(q * 130.0) * 0.006 * q if q < 0.86 else 0.0), 0.0, 1.0, load + 0.16)
	Sound.sfx("ult")
	Sound.sfx("fire", 0.0, -4.0)
	var mouth: Vector2 = _muzzle(v)[0]
	var way: Vector2 = _muzzle(v)[1]
	# her aura burns up round her one last time...
	var cloak := light(b.ground, "energy", body.call() + Vector2(0, -50), Vector2(400, 470), c, load, {"strength": 1.15, "twist": 1.5})
	b.ground.move_child(cloak, 0)
	cloak.create_tween().tween_property(cloak, "scale", Vector2(0.45, 0.5), load).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# ...and runs off her into the barrel
	var pull := light(b.fx, "inhale", mouth, Vector2(620, 620), c, load + 0.02, {"power": 0.0})
	_glide(pull, "power", 0.0, 1.0, load * 0.45)
	pull.create_tween().tween_property(pull, "scale", Vector2(0.42, 0.42), load * 0.4).set_delay(load * 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for i in 13:
		var a0 := i * 2.4
		var r0 := randf_range(70, 135)
		var up := randf_range(-95, 80)
		var bend := randf_range(-95, 95)
		var wait := 0.03 + i * load * 0.055
		soon(b, wait, func():
			var at: Vector2 = body.call()
			_ribbon(b.fx if i % 2 else b.back, func(u: float):
				var e := u * u * (3.0 - 2.0 * u)
				var ring := Vector2(cos(a0 + u * 4.2) * r0, up + sin(a0 + u * 4.2) * r0 * 0.36) * (1.0 - e)
				return at.lerp(mouth, e) + ring + way.orthogonal() * bend * sin(u * PI) * u, 42 - i, c if i % 3 else Color("ffb040"), 0.52, 0.0, 0.25))
	for i in 5: # rings of light tighten on the mouth
		soon(b, load * (0.16 + 0.155 * i), func():
			var s: Sprite2D = b.fx.spr("ring", mouth, Color(1, 0.62, 0.26), b.fx.one(2.5 - 0.25 * i), b.fx.one(0.10), 0.24)
			s.rotation = way.angle()
			Sound.sfx("tick", 0.0, -6.0 + i))
	# the barrel glows from the lock to the mouth
	var grip := _hand(v)
	var glow := Line2D.new()
	glow.points = PackedVector2Array([grip.lerp(mouth, 0.16), mouth])
	glow.width = 9
	glow.default_color = Color(1.0, 0.42, 0.12, 0.0)
	glow.material = CanvasItemMaterial.new()
	glow.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	b.fx.add_child(glow)
	var gt := glow.create_tween()
	gt.tween_property(glow, "default_color", Color(1.0, 0.50, 0.16, 0.85), load * 0.9)
	gt.tween_property(glow, "default_color", Color(1.0, 0.86, 0.55, 1.0), load * 0.1 + 0.14)
	# the round: it grows at the mouth out of all that light, is pressed together, and slips in
	var seed_ := light(b.fx, "star", mouth + way * 26, Vector2(120, 120), Color("ffe2c0"), load + 0.02)
	seed_.scale = Vector2(0.1, 0.1)
	var st := seed_.create_tween()
	st.tween_property(seed_, "scale", Vector2(0.95, 0.95), load * 0.66).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	st.tween_property(seed_, "scale", Vector2(0.20, 0.20), load * 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	st.tween_property(seed_, "position", seed_.position - way * 60, load * 0.10)
	st.parallel().tween_property(seed_, "scale", Vector2(0.02, 0.02), load * 0.10)
	for i in 6: soon(b, load * i / 6.0, func(): b.shake(3 + i))
	await b.wait(load)
	if b.skipping: return
	Sound.sfx("tick")
	Sound.hush(0.14)
	b.fx.spr("rays", mouth, Color(1, 0.86, 0.6), b.fx.one(0.9), b.fx.one(0.1), 0.13)
	await b.wait(0.14)
	if b.skipping: return
	# ---- the shot
	hang.kill()
	show.call(6)
	glow.queue_free()
	Sound.sfx("heavy")
	Sound.sfx("crit")
	Sound.sfx("land_thunder", 0.0, -3.0)
	b.shake(20)
	blink(b, Color(1, 0.75, 0.45), 0.20, 0.10)
	_flash(b, mouth, way, 1.9)
	var off := v.position.x
	var from_h: float = v.base_y - v.sprite.position.y
	var back_ := 0.46
	v._mv = v.create_tween()
	v._mv.tween_method(func(q: float): # the kick carries her up, back, and down on her own ground
		place.call(lerpf(off, v.home.x, 1.0 - pow(1.0 - q, 1.7)), from_h * (1.0 - q * q) + 4.0 * 46.0 * q * (1.0 - q))
		v.sprite.rotation = tilt * (1.0 - q) - 0.30 * d * sin(q * PI)
		if q > 0.34: show.call(7), 0.0, 1.0, back_)
	v._mv.tween_callback(func():
		if b.skipping: return
		show.call(8)
		v.sprite.rotation = 0.0
		v.aura.visible = true
		Sound.sfx("land_rock", 0.0, -9.0)
		b.fx.dust(v.home, -d)
		b.fx.dust(v.home, d)
		b.shake(7))
	# ---- the round leaves the barrel, and cracks open
	var split := mouth + way * 150.0
	_tracer(b, mouth, split, 80, 0.05, 0.5)
	b.cam(f + Vector2(-110 * d, -285), 0.86)
	await b.wait(0.06)
	if b.skipping: return
	Sound.sfx("break")
	Sound.sfx("light", 0.0, -4.0)
	light(b.fx, "nova", split, Vector2(430, 430), c, 0.42)
	b.fx.burst("shard", split, EMBERGOLD, 12, 620, 0.5, 0.35, 300, true, 8)
	var alive: Array = foes.filter(func(x: UnitView): return not x.dead)
	if alive.is_empty(): alive = foes
	var many := 5
	var fan := 0.34 # they spread out over the enemies...
	var hang_ := 0.13 # ...hold still, each with its eye on somebody...
	var dive := 0.13 # ...and strike
	# five pieces: the five pins of her seal
	var arm := clampf(wide * 0.5 + 130.0, 245.0, 350.0)
	const FLAT := 0.40
	var pins: Array[Vector2] = []
	for k in 5: pins.append(goal + Vector2.from_angle(-PI / 2 + k * TAU / 5.0) * arm * Vector2(1, FLAT))
	var seal := light(b.back, "crest", goal, Vector2(arm, arm * FLAT) * 2.0 * 1.12 / 0.80, c, 3.4)
	var holes: Array[Vector2] = pins.duplicate()
	var needles: Array[Sprite2D] = []
	holes.sort_custom(func(p, q): return p.x < q.x) # everybody gets the pin on his side, so the paths do not tangle
	alive.sort_custom(func(p, q): return p.home.x < q.home.x)
	for i in many:
		var x: UnitView = alive[mini(i * alive.size() / 5, alive.size() - 1)] # against fewer enemies the pieces share them
		var again: int = i - ceili(alive.find(x) * 5.0 / alive.size())
		var spot := x.chest() + Vector2(12.0 * again * (1 if i % 2 else -1), 26.0 - 16.0 * again if again > 0 else 0.0)
		var fall_ := Vector2((0.62 + 0.25 * again) * d, 1.0).normalized()
		var hole := holes[i]
		var top := spot - fall_ * (250.0 + 30.0 * (i % 3))
		var side := lerpf(-1.0, 1.0, float(i) / maxf(many - 1, 1))
		var road := Curve2D.new()
		var gap := split.distance_to(top)
		road.add_point(split, Vector2.ZERO, way.rotated((side * 0.75 - 0.62) * d) * minf(210.0, gap * 0.5))
		road.add_point(top, Vector2(-minf(125.0, gap * 0.4) * d, -16), Vector2(42 * d, 8))
		road.add_point(spot, -fall_ * 110.0, fall_ * 95.0) # through him
		road.add_point(hole, Vector2(0, -120)) # and down into its place
		var far := road.get_baked_length()
		var turn_ := road.get_closest_offset(top) / far
		var body_ := road.get_closest_offset(spot) / far
		var line := Line2D.new() # its trail: her aura, burning behind it all the way
		line.width = 104
		line.texture_mode = Line2D.LINE_TEXTURE_STRETCH
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.texture = Db.tex("fx/spark")
		line.points = road.get_baked_points()
		var m := Vfx.shade("tracer", {"col": c, "seed": randf(), "len": far / 104.0, "head": 0.0, "gone": 0.0})
		line.material = m
		b.fx.add_child(line)
		var bit := Node2D.new() # the fragment itself
		for q in [["glow", Color(1, 0.55, 0.22, 0.9), Vector2(0.85, 0.55)], ["beam", Color(1, 0.86, 0.55), Vector2(0.42, 0.16)], ["glow", Color.WHITE, Vector2(0.34, 0.14)]]:
			var e := Sprite2D.new()
			e.texture = Db.tex("fx/" + q[0])
			e.modulate = q[1]
			e.scale = q[2] / b.fx.SHARP
			e.material = glow_()
			bit.add_child(e)
		b.fx.add_child(bit)
		var late := 0.028 * i
		var go := func(k: float) -> void:
			var at := far * k
			bit.position = road.sample_baked(at)
			bit.rotation = (road.sample_baked(minf(at + 4.0, far)) - road.sample_baked(maxf(at - 4.0, 0.0))).angle()
			m.set_shader_parameter("head", k * 1.012)
			m.set_shader_parameter("t", k * 0.8)
		go.call(0.0)
		var fly := bit.create_tween()
		fly.tween_method(go, 0.0, turn_ * 0.97, fan).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		fly.tween_method(go, turn_ * 0.97, turn_, hang_ + late)
		fly.tween_method(go, turn_, 1.0, dive).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fly.tween_callback(bit.queue_free)
		var burn := line.create_tween()
		burn.tween_method(func(k: float): m.set_shader_parameter("gone", k * 0.32), 0.0, 1.0, fan + hang_ + late + dive)
		burn.tween_method(func(k: float):
			m.set_shader_parameter("gone", k)
			m.set_shader_parameter("t", 0.8 + k), 0.32, 1.0, 0.62)
		burn.tween_callback(line.queue_free)
		soon(b, fan + late * 0.5, func(): # a glint as it finds him
			b.fx.spr("rays", top, Color(1, 0.85, 0.6), b.fx.one(0.12), b.fx.one(0.5), 0.14, randf())
			Sound.sfx("tick", 0.1, -5.0))
		soon(b, fan + hang_ + late + dive * sqrt((body_ - turn_) / (1.0 - turn_)), func(): # in at the front, out at the back
			Sound.sfx("crit", 0.12, -3.0)
			b.shake(14)
			var ring := b.fx.spr("ring", spot, Color(1, 0.82, 0.55), Vector2(0.10, 0.34), Vector2(0.55, 1.75), 0.26, fall_.angle()) as Sprite2D
			ring.create_tween().tween_property(ring, "position", spot + fall_ * 40.0, 0.26)
			b.fx.spr("glow", spot, Color(1, 0.94, 0.82), b.fx.one(0.9), b.fx.one(0.25), 0.62)
			for n in 7:
				var a := fall_.angle() + randf_range(-0.34, 0.34)
				var s: Sprite2D = b.fx.spr("beam", spot + fall_ * 16, Color(1, randf_range(0.42, 0.8), 0.28), Vector2(0.25, 0.07), Vector2(randf_range(0.7, 1.4), 0.02), 0.24, a)
				s.create_tween().tween_property(s, "position", spot + Vector2.from_angle(a) * randf_range(100, 230), 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			if x.dead or again > 0: return
			x._stop()
			x.sprite.play("hurt", 3.0, false)
			x.hud.modulate.a = 0.0
			x.sprite.modulate = Color(1.25, 0.46, 0.34) # lit red by what went through him
			x._mv = x.create_tween()
			x._mv.tween_property(x, "position", x.home + Vector2(20 * d, 0), 0.07).set_ease(Tween.EASE_OUT)
			x._mv.tween_method(func(q: float): if not b.skipping: x.sprite.position.x = sin(q * 60.0) * 2.6 * q, 0.0, 1.0, 1.2))
		soon(b, fan + hang_ + late + dive, func(): # and into the ground behind him, which breaks
			Sound.sfx("land_rock", 0.1, -4.0)
			Vfx.make(b.back, "fissure", hole, c, 0.55, d, 1.9)
			for q in [["beam", Color(1, 0.80, 0.45), Vector2(0.95, 0.42), -78.0], ["glow", Color(1, 0.55, 0.22, 0.9), Vector2(0.8, 0.8), -14.0]]: # it stays there, a pin of light
				var e := Sprite2D.new()
				e.texture = Db.tex("fx/" + q[0])
				e.modulate = q[1]
				e.scale = q[2] / b.fx.SHARP
				e.rotation = PI / 2 if q[0] == "beam" else 0.0
				e.material = glow_()
				e.position = hole + Vector2(0, q[3])
				b.back.add_child(e)
				needles.append(e)
			SpiritStrike.shock(b, hole, 230, c, 0.35)
			b.fx.burst("rock", hole, Color(0.32, 0.22, 0.22), 9, 460, 0.7, 0.42, 1300, false, 16)
			b.fx.burst("spark", hole, EMBERGOLD, 12, 620, 0.6, 0.36, 900, true, 10)
			b.fx.dust(hole, d))
	Sound.sfx("wind", 0.0, -3.0)
	soon(b, fan + hang_, func(): Sound.sfx("swing"))
	await b.wait(fan)
	if b.skipping: return
	show.call(9)
	await b.wait(hang_ + dive + 0.028 * many)
	if b.skipping: return
	# ---- the pins are set. Light runs from one to the next, and the seal closes round them
	Sound.sfx("light")
	Sound.sfx("blades", 0.0, -5.0)
	b.cam(f + Vector2(-30 * d, -235), 0.98)
	_glide(seal, "draw", 0.0, 1.0, 0.62)
	soon(b, 0.34, func():
		Sound.sfx("bell", 0.0, -5.0)
		b.shake(9))
	for hole in holes: b.fx.spr("ring", hole, Color(1, 0.72, 0.4), Vector2(0.2, 0.08), Vector2(1.2, 0.46), 0.3)
	await b.wait(0.66)
	if b.skipping: return
	# ---- nobody can move. It burns brighter, and brighter
	Sound.sfx("ult", 0.0, -5.0)
	Sound.hush(0.30)
	_glide(seal, "heat", 0.0, 1.0, 0.36)
	for n in 3: b.fx.spr("ring", goal, Color(1, 0.62, 0.28, 0.8), Vector2(5.0, 5.0 * FLAT), Vector2(0.6, 0.6 * FLAT), 0.2, 0, 0, 0.08 * n)
	for i in 4: soon(b, i * 0.09, func(): b.shake(4 + i * 3))
	b.cam(f + Vector2(-30 * d, -290), 0.88)
	await b.wait(0.36)
	if b.skipping: return
	show.call(10)
	# ---- then everything she put into that round comes back up
	_glide(seal, "fade", 1.0, 0.0, 0.9, 0.5)
	for e in needles: if is_instance_valid(e): e.queue_free()
	var huge := arm * 2.3 # the heart of it
	var mast := light(b.back, "skylance", goal, Vector2(huge, 1080), c, 1.35, {"ratio": 1080.0 / huge})
	mast.position = goal + Vector2(-huge / 2, -1080 + 40)
	light(b.fx, "nova", goal + Vector2(0, -70), Vector2(1000, 1000), c, 0.55)
	Sound.sfx("break")
	Sound.sfx("land_fire")
	Sound.sfx("land_rock")
	Sound.sfx("land_thunder")
	Sound.sfx("bell", 0.0, -2.0)
	b.shake(44)
	blink(b, Color(1, 0.93, 0.80), 0.72, 0.26)
	SpiritStrike.shock(b, goal, wide * 1.3 + 800, c, 0.8)
	for i in holes.size():
		var hole: Vector2 = holes[i]
		var first := false
		soon(b, 0.03 * i, func():
			var fat := 330.0 if first else 220.0
			var tower := (760.0 if first else 500.0) * randf_range(0.88, 1.1)
			var lance := light(b.back, "skylance", hole, Vector2(fat, tower), c, 1.05, {"ratio": tower / fat})
			lance.position = hole + Vector2(-fat / 2, -tower + 12)
			lance.pivot_offset = Vector2(fat / 2, tower - 12)
			lance.rotation = randf_range(-0.05, 0.05) + 0.10 * (hole.x - goal.x) / 300.0
			var ph := 470.0 * randf_range(0.9, 1.15)
			var pl := light(b.back, "plume", hole, Vector2(300, ph), c, 2.5, {"ratio": ph / 300.0, "lean": randf_range(-0.2, 0.2)})
			pl.position = hole + Vector2(-150, -ph + 12)
			pl.modulate.a = 0.0
			pl.create_tween().tween_property(pl, "modulate:a", 1.0, 0.3).set_delay(0.22)
			b.back.move_child(pl, lance.get_index())
			light(b.fx, "blast", hole + Vector2(0, -30), Vector2(260, 260) if first else Vector2(180, 180), c, 0.55)
			b.fx.burst("rock", hole, Color(0.32, 0.22, 0.22), 10, 900, 1.0, 0.65, 1300, false, 40)
			b.fx.burst("spark", hole, EMBERGOLD, 18, 1200, 0.9, 0.45, 800, true, 30)
			SpiritStrike.shock(b, hole, 420, EMBERGOLD, 0.5))
	for i in 8: # embers drift over the field for a while
		soon(b, 0.25 + i * 0.12, func(): b.fx.burst("glow", goal + Vector2(randf_range(-0.6, 0.6) * (wide + 300), randf_range(-360, -90)), Color(1, 0.50, 0.18), 7, 70, 1.3, 0.10, 60, true, 130))
	for x: UnitView in foes:
		if x.dead: continue
		var heavy: bool = str(x.u.rank) == "boss" or x.tall > 290.0
		var out := -d # it went off behind them
		var h := randf_range(150, 215) * (0.3 if heavy else 1.0)
		var lean := out * randf_range(0.5, 0.95) * (0.25 if heavy else 1.0)
		x._stop()
		x.position = x.home
		x.sprite.modulate = x._tint()
		x.sprite.play("hurt", 3.0, false)
		x.flash()
		x._mv = x.create_tween()
		x._mv.tween_method(func(q: float):
			if x.dead or b.skipping: return
			x.sprite.position.y = x.base_y - 4.0 * h * q * (1.0 - q)
			x.position.x = x.home.x + out * 44.0 * sin(q * PI)
			x.sprite.rotation = lean * sin(q * PI), 0.0, 1.0, 0.78)
		x._mv.tween_callback(func():
			if not x.dead and not b.skipping: x.settle()
			b.fx.dust(x.home, out)
			Sound.sfx("fall", 0.1, -8.0))
	soon(b, 0.95, func(): show.call(11))
	soon(b, 1.5, func():
		v.sprite.frozen = 0.0
		v.z_index = 0)
	await b.wait(0.16)

# ---- Hoshimi: Red Thread, The Final Stitch ----
const FATE := Color("ff3448") # the red thread
const STARGOLD := Color("ffc24a") # the threads of the loom

## A thread of light. Lay it with _lay(), or give it any points.
static func _strand(host: Node, c: Color, thick := 26.0) -> Line2D:
	var l := Line2D.new()
	l.width = thick
	l.texture = Db.tex("fx/spark")
	l.texture_mode = Line2D.LINE_TEXTURE_STRETCH
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	l.material = Vfx.shade("thread", {"col": c, "seed": randf(), "len": 20.0})
	host.add_child(l)
	return l

static func _dial(l: CanvasItem, k: String, x: float) -> void: (l.material as ShaderMaterial).set_shader_parameter(k, x)

## The thread burns away from the place where it was cut.
static func _sever(l: Line2D, at: float, dur := 0.4) -> void:
	if not is_instance_valid(l): return
	_dial(l, "cut", at)
	var t := l.create_tween()
	t.tween_method(func(k: float): _dial(l, "gone", k), 0.01, 1.0, dur)
	t.tween_callback(l.queue_free)

## Pain runs down the thread from one fighter to another who is sewn to them.
static func tug(b: Control, from: UnitView, to: UnitView) -> void:
	if b.skipping or from == to: return
	var l := _strand(b.fx, FATE, 30.0)
	_lay(l, from.chest(), to.chest(), 26.0, 5.0, randf() * TAU)
	_dial(l, "heat", 1.0)
	var t := l.create_tween()
	t.tween_method(func(k: float): _dial(l, "head", k), 0.0, 1.0, 0.09)
	t.tween_method(func(k: float): _dial(l, "tail", k), 0.0, 1.02, 0.22)
	t.tween_callback(l.queue_free)

## Where a picture of hers has the needle's eye and tip (or, once it has left, her near and far hand).
static func _mark(v: UnitView, anim: String, i: int, far := false) -> Vector2:
	var q: Array = v.sprite.sheet.tip[int(v.sprite.sheet.an[anim][0]) + i]
	var o := 2 if far else 0
	return v.transform * (v.sprite.transform * Vector2(q[o] * (-1.0 if v.sprite.flip else 1.0), q[o + 1]))

## Her needle as a thing of its own. Its middle is the origin, its tip to the right. Placed where the picture has it.
static func _needle(b: Control, v: UnitView, host: Node) -> Node2D:
	var n := Node2D.new()
	host.add_child(n)
	var pic := put(n, "hoshimi_needle" + ("_3" if str(v.u.look).ends_with("_3") else ""), Vector2.ZERO)
	pic.offset = Vector2(90.0 / Painted.SHARP, 0)
	pic.scale = Vector2.ONE * v.tall / 1.78 / 312.5
	n.set_meta("k", pic.scale.x)
	return n

const EYE := 417.0 / Painted.SHARP # from the middle back to the eye of the needle, and on to its tip
const TIP := 512.0 / Painted.SHARP

static func _eye(n: Node2D) -> Vector2: return n.position - Vector2.from_angle(n.rotation) * EYE * float(n.get_meta("k")) * n.scale.x

## Puts the needle where the picture shows it.
static func _match(n: Node2D, eye: Vector2, tip: Vector2) -> void:
	var k: float = n.get_meta("k")
	n.rotation = (tip - eye).angle()
	n.scale = Vector2.ONE * eye.distance_to(tip) / ((EYE + TIP) * k)
	n.position = eye.lerp(tip, EYE / (EYE + TIP))

static func _turner(v: UnitView, anim: String) -> Callable: # her pictures are turned by hand
	return func(i: int) -> void:
		var n: int = int(v.sprite.sheet.an[anim][0]) + i
		if v.sprite.anim != anim: v.sprite.play(anim, 24.0, false)
		if v.sprite.frame != n:
			v.sprite.frame = n
			v.sprite.queue_redraw()

## The needle comes home and takes its place behind her again. quick: seconds.
static func _homecoming(b: Control, v: UnitView, n: Node2D, last: Callable, dur: float) -> void:
	var from := n.position
	var turn := n.rotation
	var size := n.scale.x
	var eye := _mark(v, "idle", 0)
	var tip := _mark(v, "idle", 0, true)
	var goal := eye.lerp(tip, EYE / (EYE + TIP))
	var small := eye.distance_to(tip) / ((EYE + TIP) * float(n.get_meta("k")))
	var d := 1.0 if goal.x < from.x else -1.0
	var rest := (tip - eye).angle()
	var spin := fposmod(rest - turn, TAU) if d < 0.0 else -fposmod(turn - rest, TAU)
	var trail := _strand(b.back, STARGOLD, 22.0)
	var t := n.create_tween()
	var at := func(q: float) -> void:
		n.position = from.lerp(goal, q) + Vector2(0, -210.0 * 4.0 * q * (1.0 - q) * 0.5)
		n.rotation = turn + spin * smoothstep(0.0, 1.0, q)
		n.scale = Vector2.ONE * lerpf(size, small, q)
	t.tween_method(func(q: float):
		var was := PackedVector2Array()
		for i in 17:
			at.call(maxf(q - 0.32 * (16 - i) / 16.0, 0.0))
			was.append(_eye(n))
		if is_instance_valid(trail):
			trail.points = was
			trail.modulate.a = 1.0 - smoothstep(0.6, 1.0, q), 0.0, 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func():
		if is_instance_valid(trail): trail.queue_free()
		n.queue_free()
		if b.skipping: return
		b.fx.spr("rays", goal, Color(1, 0.86, 0.55, 0.8), b.fx.one(0.2), b.fx.one(0.7), 0.2, randf())
		Sound.sfx("tick", 0.0, -4.0)
		last.call())

static func _at_rest(v: UnitView, anim: String) -> void: # she breathes again, unless something has happened to her meanwhile
	if v.sprite.anim == anim and not v.dead:
		v.sprite.frozen = 0.0
		v.idle()
	v.z_index = 0

## Red Thread. The needle swings up over her and flies: through one enemy, round, and through another. Then she takes the thread in both hands and pulls.
static func red_thread(b: Control, v: UnitView, foes: Array) -> void:
	var list: Array = foes.filter(func(x: UnitView): return not x.dead)
	if list.is_empty(): list = foes
	list.sort_custom(func(p, q): return absf(p.home.x - v.home.x) < absf(q.home.x - v.home.x))
	var one: UnitView = list[0]
	var two: UnitView = list[-1]
	var alone := one == two
	var d := 1.0 if one.home.x >= v.home.x else -1.0
	v._stop()
	v.z_index = 1
	v.sprite.frozen = 99.0
	var show := _turner(v, "attack")
	Sound.sfx("wind", 0.0, -5.0)
	var i := 0
	for wait in [0.055, 0.055, 0.05, 0.05, 0.10]: # up over her head, and it takes aim
		show.call(i)
		if i == 3:
			Sound.sfx("tick")
			b.fx.spr("rays", _point(v), Color(1, 0.5, 0.5), b.fx.one(0.1), b.fx.one(0.7), 0.16, randf())
		i += 1
		await b.wait(wait)
		if b.skipping: return
	# ---- it flies
	var eye := _hand(v)
	var tip := _point(v)
	var n := _needle(b, v, b.fx)
	n.z_index = 1
	_match(n, eye, tip)
	var start := n.position
	var small := n.scale.x
	show.call(5)
	Sound.sfx("swing")
	Sound.sfx("slash")
	b.fx.dust(v.home, d)
	light(b.fx, "blast", start, Vector2(170, 170), FATE, 0.3)
	var a := one.chest() + Vector2(0, -one.tall * 0.04)
	var c := two.chest() + Vector2(0, -two.tall * 0.02)
	var road := Curve2D.new()
	road.bake_interval = 6.0
	road.add_point(start, Vector2.ZERO, Vector2.from_angle(n.rotation) * 170.0)
	if alone: # through him, into the ground behind, up again, and through him once more
		road.add_point(a, Vector2(-120 * d, -34), Vector2(100 * d, 30))
		road.add_point(one.home + Vector2(150 * d, 6), Vector2(-20 * d, -80), Vector2(-30 * d, 100))
		road.add_point(one.home + Vector2(-110 * d, 6), Vector2(40 * d, 70), Vector2(-40 * d, -110))
		road.add_point(a + Vector2(0, -16), Vector2(-90 * d, -90), Vector2(110 * d, 70))
		road.add_point(a + Vector2(210 * d, -60), Vector2(-60 * d, 30), Vector2.ZERO)
	else:
		var out := (c - a)
		var low := 1.0 if out.y >= 0.0 else -1.0
		road.add_point(a, Vector2(-130 * d, -20), Vector2(150 * d, 14))
		road.add_point(a + Vector2(230 * d, -40 * low) + out * 0.35, Vector2(-40 * d, 60 * low), Vector2(50 * d, -95 * low))
		road.add_point(c, Vector2(150 * d, -40 * low), Vector2(-150 * d, 40 * low))
		road.add_point(c + Vector2(-190 * d, 36 * low), Vector2(60 * d, 30 * low), Vector2(-70 * d, -40))
		road.add_point(a.lerp(c, 0.5) + Vector2(20 * d, -maxf(one.tall, two.tall) * 0.5 - 170), Vector2(-150 * d, 60), Vector2.ZERO)
	var far := road.get_baked_length()
	var at_a := road.get_closest_offset(a)
	var at_c := far * 0.62
	var best := INF
	for q in 60: # the second enemy, wherever the road goes through him
		var o := lerpf(at_a + 120.0, far - 60.0, q / 59.0)
		var gap := road.sample_baked(o).distance_to(c if not alone else a + Vector2(0, -16))
		if gap < best:
			best = gap
			at_c = o
	var red := _strand(b.fx, FATE, 30.0)
	b.fx.move_child(red, n.get_index())
	_dial(red, "thin", 0.13)
	var hand := func() -> Vector2: return _hand(v)
	var fly := 0.36 if not alone else 0.40
	var sewn := func(x: UnitView, p: Vector2, way: Vector2, loud: float) -> void: # in at one side, out at the other
		Sound.sfx("crit", 0.1, loud)
		Sound.sfx("bell", 0.2, -8.0)
		b.shake(7)
		light(b.fx, "blast", p, Vector2(190, 190), FATE, 0.32)
		b.fx.spr("ring", p, Color(1, 0.55, 0.55), Vector2(0.08, 0.30), Vector2(0.40, 1.35), 0.24, way.angle())
		b.fx.burst("spark", p, Color("ffb0a8"), 12, 620, 0.5, 0.36, 500, true, 14)
		for k in 6:
			var s: Sprite2D = b.fx.spr("beam", p + way * 16, Color(1, 0.45, 0.45), Vector2(0.25, 0.06), Vector2(randf_range(0.6, 1.2), 0.02), 0.22, way.angle() + randf_range(-0.3, 0.3))
			s.create_tween().tween_property(s, "position", p + way.rotated(randf_range(-0.3, 0.3)) * randf_range(80, 190), 0.22).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		if x.dead: return
		x._stop()
		x.sprite.play("hurt", 4.0, false)
		x.sprite.frozen = 3.0
		x.flash()
		x.position = x.home + Vector2(way.x * 9.0, 0)
	var passed := [false, false]
	var go := n.create_tween()
	go.tween_method(func(k: float):
		if b.skipping: return
		var o := far * k
		n.position = road.sample_baked(o)
		n.rotation = (road.sample_baked(minf(o + 10.0, far)) - road.sample_baked(maxf(o - 10.0, 0.0))).angle()
		n.scale = Vector2.ONE * lerpf(small, 0.92, minf(k * 5.0, 1.0))
		if not passed[0] and o >= at_a:
			passed[0] = true
			sewn.call(one, a, Vector2.from_angle(n.rotation), -2.0)
		if not passed[1] and o >= at_c:
			passed[1] = true
			sewn.call(two, road.sample_baked(at_c), Vector2.from_angle(n.rotation), 0.0)
		show.call(6 if k < 0.3 else 7 if k < 0.55 else 8)
		var pts := PackedVector2Array([hand.call()])
		var back := maxf(o - EYE * float(n.get_meta("k")) * n.scale.x, 1.0)
		var many := 64
		for q in many + 1: pts.append(road.sample_baked(back * q / many) + (Vector2(0, 5.0 * sin(q * 0.9 - k * 26.0)) if q > 4 and q < many - 4 else Vector2.ZERO))
		red.points = pts
		_dial(red, "len", maxf(o, 60.0) / 30.0), 0.0, 1.0, fly).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await b.wait(fly)
	if b.skipping: return
	# ---- she closes both hands on it: the slack runs out of the thread
	show.call(9)
	Sound.sfx("tick")
	var loose := red.points.duplicate()
	var idx_a := clampi(roundi((at_a / far) * 64.0) + 1, 2, 60)
	var idx_c := clampi(roundi((at_c / far) * 64.0) + 1, idx_a + 2, 63)
	var body := func(x: UnitView, dy: float) -> Vector2: return x.position + x.sprite.position + Vector2(0, dy - x.tall * 0.54).rotated(x.sprite.rotation)
	var tight := func(k: float, hum: float, phase: float) -> void: # k: 0 as it flew, 1 straight from hand to enemy to enemy to needle
		var pa: Vector2 = body.call(one, 0.0)
		var pc: Vector2 = body.call(two, 0.0 if not alone else 14.0)
		var ends := [hand.call(), pa, pc, _eye(n)]
		var stops := [0, idx_a, idx_c, 65]
		var pts := PackedVector2Array()
		for q in 66:
			var g := 0 if q < idx_a else (1 if q < idx_c else 2)
			var u: float = float(q - stops[g]) / maxf(stops[g + 1] - stops[g], 1)
			var from: Vector2 = ends[g]
			var to: Vector2 = ends[g + 1]
			var p := from.lerp(to, u) + (to - from).normalized().orthogonal() * hum * sin(u * PI) * sin(u * 9.0 + phase)
			pts.append((loose[mini(q, loose.size() - 1)] as Vector2).lerp(p, k))
		red.points = pts
	var draw := red.create_tween()
	draw.tween_method(func(k: float):
		if b.skipping: return
		tight.call(k, 7.0 * k, k * 30.0)
		_dial(red, "heat", k), 0.0, 1.0, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(0.15)
	if b.skipping: return
	# ---- and pulls
	Sound.sfx("heavy", 0.0, -3.0)
	Sound.sfx("swing")
	Sound.sfx("blades", 0.0, -6.0)
	b.fx.dust(v.home, -d)
	b.shake(6)
	var bulk := func(x: UnitView) -> bool: return str(x.u.rank) == "boss" or x.tall > 290.0
	var pull := 0.15
	var meet := one.home.lerp(two.home, 0.5)
	if bulk.call(one) and not bulk.call(two): meet = one.home.lerp(two.home, 0.18)
	elif bulk.call(two) and not bulk.call(one): meet = one.home.lerp(two.home, 0.82)
	var gap := 0.0 if alone else clampf((one.tall + two.tall) * 0.085, 26.0, 60.0)
	var side := 1.0 if two.home.x > one.home.x else -1.0
	var starts := {one: one.position, two: two.position}
	for x: UnitView in ([one] if alone else [one, two]):
		if x.dead: continue
		x.pulled = true
		x.z_index = 1
	var haul_ := v.create_tween()
	haul_.tween_method(func(k: float):
		if b.skipping: return
		show.call(10 if k < 0.45 else 11)
		if alone:
			var h := (18.0 if bulk.call(one) else 74.0) * sin(minf(k * 1.25, 1.0) * PI)
			one.position = (starts[one] as Vector2) + Vector2(-34 * d * k, 0)
			one.sprite.position = Vector2(0, one.base_y - h)
			one.sprite.rotation = -d * (0.10 if bulk.call(one) else 0.95) * smoothstep(0.3, 1.0, k)
		else:
			for x: UnitView in [one, two]:
				if x.dead: continue
				var goal := meet + Vector2(gap * side * (-1.0 if x == one else 1.0), 0)
				x.position = (starts[x] as Vector2).lerp(goal, k)
				x.sprite.position = Vector2(0, x.base_y - (8.0 if bulk.call(x) else 46.0) * sin(k * PI * 0.8))
				x.sprite.rotation = (0.05 if bulk.call(x) else 0.30) * side * (1.0 if x == one else -1.0) * k
		tight.call(1.0, 3.0, k * 40.0), 0.0, 1.0, pull).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await b.wait(pull)
	if b.skipping: return
	# ---- they meet
	show.call(12)
	var hit: Vector2 = one.position + Vector2(0, -24) if alone else (body.call(one, 0.0) as Vector2).lerp(body.call(two, 0.0), 0.5)
	Sound.sfx("heavy")
	Sound.sfx("land_rock", 0.0, -4.0)
	Sound.sfx("bell", 0.0, -3.0)
	b.shake(16)
	light(b.fx, "nova", hit, Vector2(380, 380), FATE, 0.42)
	light(b.fx, "blast", hit, Vector2(330, 330), Color("ff6a5a"), 0.45)
	b.fx.spr("rays", hit, Color(1, 0.85, 0.75), b.fx.one(0.3), b.fx.one(1.7), 0.22, randf())
	b.fx.burst("spark", hit, Color("ffc0a8"), 26, 820, 0.7, 0.45, 900, true, 24)
	SpiritStrike.shock(b, (one.position if alone else meet) + Vector2(0, 4), 360, FATE, 0.42)
	for x: UnitView in ([one] if alone else [one, two]):
		if x.dead: continue
		x.sprite.frozen = 0.0
		x.sprite.position = Vector2(0, x.base_y)
		x.sprite.rotation = 0.0
	if alone:
		b.fx.dust(one.position, d)
		b.fx.dust(one.position, -d)
		b.fx.burst("rock", one.position, Color(0.32, 0.26, 0.30), 8, 420, 0.6, 0.4, 1200, false, 30)
	_sever(red, 0.72, 0.42)
	soon(b, 0.20, func(): show.call(13))
	soon(b, 0.30, func(): show.call(14))
	_homecoming(b, v, n, func(): _at_rest(v, "attack"), 0.46)

## The Final Stitch. She sends her needle up into the night, and it draws the loom there. Threads come down and take hold of everybody. She plays
## them: left, right, high into the sky, all into one knot. Then a pair of shears, one cut, and the needle comes down after them.
static func _final_stitch(b: Control, v: UnitView, foes: Array, f: Vector2, wide: float) -> void:
	var c := STARGOLD
	var d: float = b._dir
	veil(b, Color("0a0620"), 0.66)
	v._stop()
	v.z_index = 1
	v.sprite.frozen = 99.0
	v.hud.modulate.a = 0.0
	var show := _turner(v, "cast")
	var alive: Array = foes.filter(func(x: UnitView): return not x.dead)
	if alive.is_empty(): alive = foes
	alive.sort_custom(func(p, q): return p.home.x < q.home.x)
	var goal := f + Vector2(0, 6)
	const R := 262.0 # the loom
	var hub := goal + Vector2(0, -505)
	var mine := str(v.u.look).ends_with("_3") # in her last form she wears it on her back
	# ---- she gathers the threads
	show.call(0)
	b.cam(v.home.lerp(f, 0.42) + Vector2(0, -300), 0.86)
	Sound.sfx("wind", 0.0, -3.0)
	Sound.sfx("light", 0.0, -6.0)
	Vfx.energy(b.back, v.home + Vector2(0, 8), Vector2(420, 480), c, 0.55, 0.8, 0.8)
	for i in 5: # loose light runs in to her
		var a0 := i * TAU / 5.0
		_ribbon(b.fx if i % 2 else b.back, func(u: float): return v.home + Vector2(0, -v.tall * 0.45) + Vector2(cos(a0 + u * 3.0) * 210.0, sin(a0 + u * 3.0) * 90.0 - 40.0 * u) * (1.0 - u), 20, c, 0.34, i * 0.02, 0.1)
	await b.wait(0.30)
	if b.skipping: return
	# ---- up
	var n := _needle(b, v, b.fx)
	n.z_index = 1
	_match(n, _hand(v), _point(v))
	var start := n.position
	var turn0 := n.rotation
	var small := n.scale.x
	show.call(1)
	Sound.sfx("swing")
	Sound.sfx("ult", 0.0, -4.0)
	b.shake(8)
	b.fx.dust(v.home, d)
	b.fx.dust(v.home, -d)
	SpiritStrike.shock(b, v.home, 420, c, 0.4)
	var loom := Sprite2D.new()
	loom.texture = Db.tex("grand/hoshimi_loom")
	loom.material = Vfx.shade("loom", {"show": 0.0, "turn": 0.0})
	var full := R / 819.0
	loom.position = hub
	loom.scale = Vector2.ONE * full
	b.back.add_child(loom)
	var halo := Node2D.new() # a piece of deeper night behind it, with stars
	halo.position = hub
	b.back.add_child(halo)
	for i in 26:
		var g := Sprite2D.new()
		g.texture = Db.tex("fx/glow" if i == 0 else "fx/spark")
		g.material = glow_()
		if i == 0:
			g.modulate = Color("5a3cc8")
			g.scale = Vector2.ONE * R * 2.7 / g.texture.get_width()
		else:
			g.position = Vector2.from_angle(randf() * TAU) * sqrt(randf()) * R * 0.74
			g.modulate = Color(0.86, 0.84, 1.0, randf_range(0.35, 0.9))
			g.scale = Vector2.ONE * randf_range(0.10, 0.26)
		halo.add_child(g)
	halo.modulate.a = 0.0
	b.back.move_child(halo, loom.get_index())
	halo.create_tween().tween_property(halo, "modulate:a", 0.45, 0.9)
	var spin := loom.create_tween()
	spin.tween_property(loom, "rotation", 1.9 * d, 9.0)
	var gold := _strand(b.fx, c, 26.0)
	b.fx.move_child(gold, n.get_index())
	var hand := func() -> Vector2: return _point(v)
	var top := hub + Vector2(0, -R)
	var climb := 0.34
	var ring_ := 0.50
	if mine: # it leaves her back and grows into the sky
		_dial(loom, "show", 1.0)
		var from := v.home + Vector2(-60 * d, -v.tall * 1.05)
		var gt := loom.create_tween()
		gt.tween_method(func(k: float):
			loom.position = from.lerp(hub, k) + Vector2(0, -60 * sin(k * PI))
			loom.scale = Vector2.ONE * lerpf(0.70 * v.tall / 1.78 / 819.0, full, k), 0.0, 1.0, climb + ring_ * 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	var road := Curve2D.new()
	road.add_point(start, Vector2.ZERO, Vector2(-30 * d, -160))
	road.add_point(top, Vector2(-250 * d, 0), Vector2.ZERO)
	var far := road.get_baked_length()
	var up := n.create_tween()
	up.tween_method(func(k: float):
		if b.skipping: return
		var o := far * k
		n.position = road.sample_baked(o)
		var way := (road.sample_baked(minf(o + 10.0, far)) - road.sample_baked(maxf(o - 10.0, 0.0))).angle()
		n.rotation = lerp_angle(turn0, way, minf(k * 3.0, 1.0))
		n.scale = Vector2.ONE * lerpf(small, 0.8, k)
		if k > 0.4: show.call(2)
		var pts := PackedVector2Array([hand.call()])
		for q in 25: pts.append(road.sample_baked(o * q / 24.0))
		gold.points = pts, 0.0, 1.0, climb).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	up.tween_method(func(k: float): # once round: where it has been, there is the rim
		if b.skipping: return
		var a := -PI / 2 + TAU * k * d
		n.position = hub + Vector2.from_angle(a) * R
		n.rotation = a + PI / 2 * d
		if not mine: _dial(loom, "show", k)
		_dial(loom, "turn", -loom.rotation / TAU if d > 0 else 0.0)
		_lay(gold, hand.call(), _eye(n), 60.0 * (1.0 - k), 8.0, k * 20.0), 0.0, 1.0, ring_).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if d < 0 and not mine: loom.scale.x *= -1.0
	soon(b, climb, func(): Sound.sfx("blades", 0.0, -3.0))
	for i in 12: soon(b, climb + ring_ * (0.08 + i * 0.075), func(): # each sign on the rim lights up as the needle goes by
		b.fx.spr("glow", n.position, Color(1, 0.86, 0.5), b.fx.one(0.3), b.fx.one(1.3), 0.26)
		Sound.sfx("tick", 0.0, -8.0 + i * 0.5))
	b.cam(goal + Vector2(-70 * d, -330), 0.72)
	await b.wait(climb + ring_)
	if b.skipping: return
	_dial(loom, "show", 1.0)
	_dial(loom, "awake", 1.0)
	Sound.sfx("bell", 0.0, -1.0)
	light(b.fx, "nova", hub, Vector2(R, R) * 2.9, c, 0.5)
	b.shake(9)
	# the needle waits over it, tip down
	var wait_at := hub + Vector2(0, -R - 120)
	var park := n.create_tween()
	var pr := n.rotation
	park.tween_method(func(k: float):
		n.position = top.lerp(wait_at, k)
		n.rotation = lerpf(pr, pr + fposmod(PI / 2 - pr, TAU), k), 0.0, 1.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	gold.queue_free()
	# ---- the threads come down
	show.call(3)
	var st := {} # where everybody hangs: p on the ground, h over it, r turned
	for x: UnitView in alive: st[x] = {"p": x.home, "h": 0.0, "r": 0.0}
	var bulk := func(x: UnitView) -> bool: return str(x.u.rank) == "boss" or x.tall > 290.0
	var strings: Array = [] # [line, enemy, place on the loom, place on the body, from when]
	for i in alive.size():
		for k in (3 if alive.size() > 1 else 5):
			var l := _strand(b.fx if k == 1 else b.back, c, 24.0)
			_dial(l, "head", 0.0)
			strings.append([l, alive[i], (i + 0.5) / alive.size() * 0.8 + 0.1 + (k - 1) * 0.035, Vector2([-26, 4, 30, -40, 44][k], [-0.60, -0.84, -0.62, -0.30, -0.34][k])])
	var cords: Array = []
	for k in 4: # and from the loom to her fingers
		var l := _strand(b.fx, c, 20.0)
		_dial(l, "head", 0.0)
		cords.append([l, 0.56 + k * 0.05 if d < 0 else 0.44 - k * 0.05, k % 2])
	var tension := [0.0]
	var phase := [0.0]
	var spot_on := func(u: float) -> Vector2: return hub + Vector2(cos(PI * (1.0 - u)) * R * 0.97, sin(PI * (1.0 - u)) * R * 0.80)
	var where := func(x: UnitView, o: Vector2) -> Vector2: return x.position + x.sprite.position + Vector2(o.x * x.tall / 210.0, o.y * x.tall).rotated(x.sprite.rotation)
	var knot := [0.0] # 1: all the threads run through one place over them
	var over := hub + Vector2(0, -R * 0.30)
	var tick := func(_q: float) -> void:
		if b.skipping: return
		phase[0] += 0.7
		for x: UnitView in alive:
			if x.dead: continue
			var s: Dictionary = st[x]
			var mid := Vector2(0, -x.tall * 0.5)
			x.position = s.p
			x.sprite.rotation = s.r
			x.sprite.position = Vector2(0, x.base_y - float(s.h)) + mid - mid.rotated(s.r)
		for q in strings:
			var from: Vector2 = spot_on.call(q[2])
			from = from.lerp(over, knot[0])
			_lay(q[0], from, where.call(q[1], q[3]), 14.0 * (1.0 - tension[0]), 2.0 + 5.0 * (1.0 - tension[0]), phase[0] + q[2] * 20.0)
			_dial(q[0], "heat", tension[0])
		for q in cords:
			var from: Vector2 = spot_on.call(q[1])
			_lay(q[0], from.lerp(over, knot[0]), _point(v) if q[2] else _hand(v), 30.0 * (1.0 - tension[0]), 6.0, phase[0] * 0.8 + q[1] * 30.0)
			_dial(q[0], "heat", tension[0] * 0.6)
	var rig := Node2D.new()
	b.fx.add_child(rig)
	rig.create_tween().tween_method(tick, 0.0, 1.0, 60.0)
	tick.call(0.0)
	var drop := 0.20
	for i in strings.size() + cords.size():
		var l: Line2D = strings[i][0] if i < strings.size() else cords[i - strings.size()][0]
		var t := l.create_tween()
		t.tween_interval(0.012 * i)
		t.tween_method(func(k: float): _dial(l, "head", k), 0.0, 1.0, drop).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	Sound.sfx("light")
	Sound.sfx("wind", 0.0, -4.0)
	b.cam(goal + Vector2(-60 * d, -300), 0.76)
	await b.wait(drop + 0.012 * strings.size() * 0.5)
	if b.skipping: return
	var move := func(x: UnitView, p: Vector2, h: float, r: float, dur: float, arc_ := 0.0, trans := Tween.TRANS_CUBIC, ease_ := Tween.EASE_IN) -> void:
		var s: Dictionary = st[x]
		var was: Dictionary = s.duplicate()
		var t := rig.create_tween()
		t.tween_method(func(k: float):
			s.p = (was.p as Vector2).lerp(p, k)
			s.h = lerpf(was.h, h, k) + arc_ * sin(k * PI)
			s.r = lerpf(was.r, r, k), 0.0, 1.0, dur).set_trans(trans).set_ease(ease_)
	for x: UnitView in alive: # caught: off their feet, like puppets
		if x.dead: continue
		x._stop()
		x.pulled = true
		x.hud.modulate.a = 0.0
		x.sprite.play("hurt", 4.0, false)
		x.sprite.frozen = 99.0
		x.flash()
		b.fx.spr("ring", x.chest(), Color(1, 0.85, 0.5), b.fx.one(1.2), b.fx.one(0.2), 0.18)
		move.call(x, x.home, 20.0 if bulk.call(x) else 58.0, randf_range(-0.12, 0.12), 0.22, 0.0, Tween.TRANS_BACK, Tween.EASE_OUT)
	Sound.sfx("tick")
	Sound.sfx("crit", 0.0, -5.0)
	b.shake(10)
	rig.create_tween().tween_method(func(k: float): tension[0] = k, 0.0, 0.75, 0.2)
	await b.wait(0.30)
	if b.skipping: return
	# ---- she plays them. Two by two they are thrown into one another: to the left with one partner, to the right with the next
	var count := alive.size()
	var chord := func(notes: float) -> void: # the strings sing
		Sound.sfx("blades", 0.0, notes)
		Sound.sfx("bell", 0.25, notes - 5.0)
	var crash := func(p: Vector2, k: float) -> void:
		light(b.fx, "blast", p, Vector2(290, 290) * k, c, 0.4)
		light(b.fx, "nova", p, Vector2(260, 260) * k, Color("ffe0a0"), 0.3)
		b.fx.spr("rays", p, Color(1, 0.95, 0.8), b.fx.one(0.2), b.fx.one(1.2 * k), 0.2, randf())
		b.fx.burst("spark", p, Color("ffe2a0"), int(16 * k), 760, 0.6, 0.4, 700, true, 20)
	for beat in 2:
		show.call(4 + beat)
		chord.call(-2.0 + beat)
		Sound.sfx("swing")
		var lean := -d if beat == 0 else d
		b.cam(goal + Vector2(-60 * d + 46 * lean, -300), 0.80)
		var time := 0.24 if beat == 0 else 0.27
		var groups: Array = []
		var order: Array = alive.duplicate()
		if beat == 1 and count > 2: order.push_back(order.pop_front())
		while not order.is_empty():
			var g: Array = [order.pop_front()]
			if not order.is_empty(): g.append(order.pop_front())
			if order.size() == 1: g.append(order.pop_front())
			groups.append(g)
		for g: Array in groups:
			var m := Vector2.ZERO
			for x: UnitView in g: m += x.home / g.size()
			m += Vector2(lean * 70.0, 0)
			var h := 120.0 if beat == 0 else 165.0
			for i in g.size():
				var x: UnitView = g[i]
				var off := (i - (g.size() - 1) / 2.0) * 58.0
				var heavy: bool = bulk.call(x)
				move.call(x, x.home.lerp(m, 0.25) if heavy else m + Vector2(off, 0), h * (0.35 if heavy else 1.0), lean * (0.10 if heavy else 0.55) * (1.0 if i % 2 else -1.0), time, 40.0 if g.size() > 1 else 0.0)
			var spot: Vector2 = m + Vector2(0, -h - 105.0)
			soon(b, time, func():
				if g.size() > 1: crash.call(spot, 1.0)
				else: # nobody to be thrown into: the ground will do
					crash.call(g[0].home + Vector2(lean * 70, -30), 1.0)
					b.fx.dust(g[0].home + Vector2(lean * 70, 0), lean))
			if g.size() == 1: move.call(g[0], g[0].home + Vector2(lean * 70, 0), 0.0, lean * (0.12 if bulk.call(g[0]) else 0.9), time, 130.0)
		soon(b, time, func():
			Sound.sfx("heavy", 0.1, -1.0)
			Sound.sfx("crit", 0.1, -4.0)
			b.shake(17))
		await b.wait(time + 0.07)
		if b.skipping: return
	# ---- up, all of them, round and round in front of the loom
	show.call(6)
	chord.call(1.0)
	Sound.sfx("wind")
	Sound.sfx("ult", 0.0, -6.0)
	b.cam(hub + Vector2(-60 * d, 120), 0.80)
	var lift_ := 0.62
	for i in count:
		var x: UnitView = alive[i]
		if x.dead: continue
		var s: Dictionary = st[x]
		var was: Dictionary = s.duplicate()
		var heavy: bool = bulk.call(x)
		var a0 := PI * (1.0 - (i + 0.5) / count)
		var rad := (150.0 if count > 1 else 70.0)
		var t := rig.create_tween()
		t.tween_method(func(k: float):
			var e := 1.0 - pow(1.0 - k, 2.2)
			var a := a0 + d * TAU * 0.95 * k * k * (3.0 - 2.0 * k)
			var goal_ := hub + Vector2(cos(a) * rad, sin(a) * rad * 0.72) # where the middle of the body should be
			var ground_ := Vector2(goal_.x, x.home.y)
			s.p = (was.p as Vector2).lerp(ground_, e)
			s.h = lerpf(was.h, (x.home.y - x.tall * 0.5 - goal_.y) * (0.55 if heavy else 1.0), e)
			s.r = float(was.r) + d * (0.4 if heavy else TAU) * k, 0.0, 1.0, lift_)
	var web := halo.create_tween()
	web.tween_property(halo, "modulate:a", 0.75, lift_)
	rig.create_tween().tween_method(func(k: float): tension[0] = k, 0.75, 1.0, lift_)
	await b.wait(lift_)
	if b.skipping: return
	# ---- into one knot
	show.call(7)
	chord.call(2.0)
	b.cam(hub + Vector2(-40 * d, 90), 0.92)
	for i in count:
		var x: UnitView = alive[i]
		if x.dead: continue
		var a := i * TAU / count
		var body := hub + Vector2(0, 52) + Vector2(cos(a), sin(a) * 0.7) * (34.0 if count > 1 else 0.0)
		var heavy: bool = bulk.call(x)
		move.call(x, Vector2(body.x, x.home.y), (x.home.y - x.tall * 0.5 - body.y) * (0.62 if heavy else 1.0), float(st[x].r) + d * (0.1 if heavy else 0.5) * (1 if i % 2 else -1), 0.17)
	rig.create_tween().tween_method(func(k: float): knot[0] = k, 0.0, 1.0, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await b.wait(0.17)
	if b.skipping: return
	var heart := hub + Vector2(0, 52)
	crash.call(heart, 1.8)
	Sound.sfx("heavy")
	Sound.sfx("land_thunder", 0.0, -6.0)
	b.shake(22)
	var bonds: Array = [] # thread winds round and round them
	for i in 6:
		var tilt := -0.6 + i * 0.24
		var l := _strand(b.fx, c, 26.0)
		var pts := PackedVector2Array()
		for q in 41:
			var a := q / 40.0 * TAU * 1.5 + i
			pts.append(heart + Vector2(cos(a) * 118.0, sin(a) * 30.0).rotated(tilt) + Vector2(0, (i - 2.5) * 26.0))
		l.points = pts
		_dial(l, "heat", 0.8)
		_dial(l, "head", 0.0)
		l.create_tween().tween_method(func(k: float): _dial(l, "head", k), 0.0, 1.0, 0.16).set_delay(i * 0.02)
		bonds.append(l)
	await b.wait(0.24)
	if b.skipping: return
	# ---- one hand holds them all. It goes quiet. The shears open
	show.call(8)
	Sound.hush(0.42)
	Sound.sfx("tick")
	var held := (_hand(v) + _point(v)) / 2.0
	var line := (held - over).normalized()
	var cut_at := over.lerp(held, 0.44) # between the knot and her hand: everything hangs on this one place
	var shears := Node2D.new()
	var up_ := Vector2(line.y, -line.x) * (1.0 if line.x < 0 else -1.0) # they come from below, straight across the threads
	if up_.y > 0: up_ = -up_
	var ready_ := cut_at - up_ * 205.0
	shears.position = ready_ - up_ * 90.0
	shears.rotation = up_.angle()
	shears.scale = Vector2.ONE * 0.80
	shears.modulate = Color(1.25, 1.15, 1.0, 0.0)
	shears.z_index = 1
	b.fx.add_child(shears)
	var jaws: Array = []
	for i in 2:
		var j := Node2D.new()
		j.scale.y = 1.0 if i else -1.0
		shears.add_child(j)
		var pic := put(j, "hoshimi_shear", Vector2.ZERO)
		pic.offset = Vector2(84, 56) / Painted.SHARP # turned on its pin
		jaws.append(j)
	var gape := func(a: float) -> void:
		jaws[0].rotation = a
		jaws[1].rotation = -a
	gape.call(0.04)
	var ot := shears.create_tween()
	ot.tween_property(shears, "modulate:a", 1.0, 0.10)
	ot.parallel().tween_property(shears, "position", ready_, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	ot.parallel().tween_method(gape, 0.04, 0.46, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	b.fx.spr("glow", cut_at, Color(1, 0.86, 0.55, 0.7), b.fx.one(0.6), b.fx.one(3.2), 0.4)
	b.cam(cut_at.lerp(hub, 0.30) + Vector2(0, 40), 0.98)
	await b.wait(0.46)
	if b.skipping: return
	# ---- snip
	show.call(9)
	var close := shears.create_tween()
	close.tween_method(gape, 0.46, -0.02, 0.05)
	await b.wait(0.05)
	if b.skipping: return
	Sound.sfx("crit")
	Sound.sfx("slash")
	Sound.sfx("break")
	b.shake(26)
	blink(b, Color(1, 0.97, 0.90), 0.55, 0.16)
	b.fx.spr("beam", cut_at, Color(1, 0.94, 0.78), Vector2(6, 0.5), Vector2(22, 0.04), 0.22, up_.angle())
	b.fx.spr("rays", cut_at, Color(1, 0.94, 0.78), b.fx.one(0.3), b.fx.one(1.5), 0.2, randf())
	b.fx.burst("shard", cut_at, Color("ffe6b0"), 20, 900, 0.6, 0.4, 600, true, 20)
	for q in strings: _sever(q[0], 0.0, 0.34)
	for q in cords: _sever(q[0], 0.44, 0.45)
	for l in bonds: _sever(l, randf(), 0.22)
	rig.queue_free()
	var fold := shears.create_tween()
	fold.tween_property(shears, "modulate:a", 0.0, 0.24).set_delay(0.10)
	fold.tween_callback(shears.queue_free)
	_glide_mat(loom, "broken", 0.0, 1.0, 0.85, 0.04)
	halo.create_tween().tween_property(halo, "modulate:a", 0.0, 0.5)
	for i in 10: # pieces of the loom
		var a := i * TAU / 10.0
		b.fx.burst("spark", hub + Vector2.from_angle(a) * R, Color("ffcf70"), 5, 240, 0.9, 0.4, 500, true, 24)
	await b.wait(0.13) # nothing holds them any more, and for a moment they do not know it
	if b.skipping: return
	# ---- down, and the needle after them
	show.call(10)
	Sound.sfx("fall", 0.0, 0.0)
	Sound.sfx("wind", 0.0, -2.0)
	b.cam(goal + Vector2(-60 * d, -190), 0.92)
	var down := 0.24
	for i in count:
		var x: UnitView = alive[i]
		if x.dead: continue
		var s: Dictionary = st[x]
		var was: Dictionary = s.duplicate()
		var land := goal.lerp(x.home, 0.62)
		x.ghosting = true
		x._mv = x.create_tween()
		x._mv.tween_method(func(k: float):
			if b.skipping or x.dead: return
			var mid := Vector2(0, -x.tall * 0.5)
			var r := lerpf(was.r, snappedf(float(was.r), TAU) + 1.1 * (1 if i % 2 else -1) * (0.1 if bulk.call(x) else 1.0), k)
			x.position = (was.p as Vector2).lerp(land, k)
			x.sprite.rotation = r
			x.sprite.position = Vector2(0, x.base_y - float(was.h) * (1.0 - k)) + mid - mid.rotated(r), 0.0, 1.0, down).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var stuck := goal + Vector2(0, -TIP * float(n.get_meta("k")) * 1.5 + 26)
	var tail := _strand(b.back, c, 60.0)
	var fall := n.create_tween()
	fall.tween_method(func(k: float):
		n.position = wait_at.lerp(stuck, k)
		n.rotation = PI / 2
		n.scale = Vector2.ONE * lerpf(0.8, 1.5, k)
		tail.points = PackedVector2Array([wait_at + Vector2(0, -260), wait_at.lerp(n.position, 0.5), n.position])
		_dial(tail, "heat", 1.0), 0.0, 1.0, down).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await b.wait(down)
	if b.skipping: return
	# ---- the last stitch
	Sound.sfx("land_rock")
	Sound.sfx("land_thunder")
	Sound.sfx("heavy")
	Sound.sfx("bell", 0.0, 0.0)
	b.shake(44)
	blink(b, Color(1, 0.92, 0.74), 0.62, 0.26)
	light(b.fx, "nova", goal + Vector2(0, -60), Vector2(1050, 1050), c, 0.6)
	light(b.fx, "blast", goal + Vector2(0, -40), Vector2(620, 620), c, 0.6)
	SpiritStrike.shock(b, goal, wide * 1.3 + 760, c, 0.8)
	Vfx.make(b.back, "fissure", goal, c, 1.5, d, 2.2)
	var pillar := light(b.back, "skylance", goal, Vector2(330, 980), c, 0.95, {"ratio": 980.0 / 330.0})
	pillar.position = goal + Vector2(-165, -980 + 30)
	b.fx.burst("rock", goal, Color(0.30, 0.26, 0.34), 20, 900, 1.0, 0.6, 1300, false, 70)
	b.fx.burst("spark", goal, Color("ffe0a0"), 40, 1200, 1.0, 0.5, 900, true, 50)
	_sever(tail, 0.2, 0.4)
	# seams run out over the ground from the needle, stitch by stitch, and close in a star
	for i in 8:
		var a := i * TAU / 8.0 + 0.2
		var reach := (wide * 0.5 + 210.0) * (1.0 if i % 2 else 0.66)
		var seam := _strand(b.back, c, 40.0)
		_dial(seam, "heat", 1.0)
		_dial(seam, "head", 0.0)
		var pts := PackedVector2Array()
		for q in 15: pts.append(goal + Vector2(cos(a), sin(a) * 0.36) * reach * q / 14.0 + Vector2(0, (6.0 if q % 2 else -6.0) * (1.0 if q > 0 and q < 14 else 0.0)))
		seam.points = pts
		var t := seam.create_tween()
		t.tween_method(func(k: float): _dial(seam, "head", k), 0.0, 1.0, 0.16)
		t.tween_interval(0.5)
		t.tween_callback(func(): _sever(seam, 1.0, 0.7))
	for x: UnitView in alive:
		if x.dead: continue
		x._stop()
		x.sprite.frozen = 0.0
		x.position = goal.lerp(x.home, 0.62)
		b.fx.dust(x.position, 1.0)
		b.fx.dust(x.position, -1.0)
	for i in 7: # what is left of the loom comes down as slow sparks
		soon(b, 0.15 + i * 0.13, func(): b.fx.burst("glow", hub + Vector2(randf_range(-1, 1) * R, randf_range(-0.6, 0.9) * R), Color(1, 0.78, 0.36), 6, 60, 1.5, 0.09, 120, true, 110))
	soon(b, 0.42, func(): show.call(11))
	soon(b, 0.62, func():
		show.call(12)
		if not is_instance_valid(n): return
		Sound.sfx("blades", 0.0, -8.0)
		b.fx.burst("spark", goal + Vector2(0, -20), Color("ffe0a0"), 10, 420, 0.5, 0.36, 700, true, 16)
		_homecoming(b, v, n, func(): _at_rest(v, "cast"), 0.52))
	await b.wait(0.05)

static func _glide_mat(q: CanvasItem, k: String, from: float, to: float, dur: float, wait := 0.0) -> void:
	var t := q.create_tween()
	if wait > 0.0: t.tween_interval(wait)
	t.tween_method(func(x: float): _dial(q, k, x), from, to, dur)

## How many veils lie at the bottom of the back layer: what is put after them is drawn over the scene only.
static func _veils(b: Control) -> int:
	var n := 0
	for x in b.back.get_children(): if x.is_in_group("veil"): n = x.get_index() + 1
	return n

## An afterimage of a picture that moves.
static func _shade(s: Sprite2D, a: float) -> void:
	var g := Sprite2D.new()
	g.texture = s.texture
	g.hframes = s.hframes
	g.vframes = s.vframes
	g.frame = s.frame
	g.centered = false
	g.offset = s.offset
	g.transform = s.transform
	g.texture_filter = s.texture_filter
	g.modulate = Color(1.0, 0.30, 0.14, a)
	s.get_parent().add_child(g)
	s.get_parent().move_child(g, 0)
	var t := g.create_tween()
	t.tween_property(g, "modulate:a", 0.0, 0.26)
	t.tween_callback(g.queue_free)

# ---- their ordinary blows ----
## One small thing each, laid over the plain effect of the element.
static func touch(b: Control, v: UnitView, at: Array) -> void:
	if not v.u.id + "_u" in ALL: return
	var d: float = b._dir
	for x: UnitView in at:
		var p := x.chest()
		match str(v.u.id):
			"asahiko": # a small sunrise behind the wound
				var s := put(b.back, "sunwheel", p, Vector2.ONE * 0.08)
				var t := s.create_tween()
				t.tween_property(s, "scale", Vector2.ONE * 0.36, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				t.parallel().tween_property(s, "rotation", 1.2 * d, 0.6)
				leave(s, t, 0.25)
			"yorunagi": # two crescents of black water, one each way, the tide leaping under them, and the moon in the puddle
				var c := Color("5f82ff")
				light(b.back, "pool", x.home + Vector2(0, 8), Vector2(330, 112), c, 1.15)
				var one := light(b.fx, "crescent", p + Vector2(-34 * d, 0), Vector2(400, 400), c, 0.55, {"fat": 0.34})
				one.rotation = 0.35 * d
				one.scale.x = d
				_scar(b, p + Vector2(-190 * d, 74), p + Vector2(200 * d, -92), 8, 0.12)
				_crown(b, x.home + Vector2(0, 8), 0.72, c, 8)
				SpiritStrike.shock(b, x.home, 300, c, 0.5)
				soon(b, 0.11, func():
					var two := light(b.fx, "crescent", p + Vector2(10 * d, -10), Vector2(330, 330), Color("8fb0ff"), 0.5, {"fat": 0.2, "reach": 1.7})
					two.rotation = (0.35 + PI * 0.86) * d
					two.scale.x = d
					_scar(b, p + Vector2(170 * d, 70), p + Vector2(-180 * d, -86), 6, 0.1)
					b.shake(7))
				var rise := x.home + Vector2(70 * d, 10)
				_ribbon(b.fx, func(u: float): return rise + Vector2(sin(u * 5.2) * 74 * d - 60 * d * u, -290 * u), 46, c, 0.75, 0.06)
				b.fx.burst("spark", p, Color("c4d4ff"), 18, 620, 0.6, 0.5, 900, true, 40)
			"ryusen": # the dragon's head snaps out along the thrust
				var s := put(b.fx, "d_head", p + Vector2(-190 * d, -10), Vector2(0.3 * d, 0.3))
				s.modulate = Color(1.1, 1.15, 1.2, 0)
				var t := s.create_tween()
				t.tween_property(s, "modulate:a", 0.95, 0.05)
				t.parallel().tween_property(s, "position", p + Vector2(30 * d, 0), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				t.tween_property(s, "position:x", p.x + 110 * d, 0.2).set_ease(Tween.EASE_OUT)
				t.parallel().tween_property(s, "modulate:a", 0.0, 0.2)
				t.tween_callback(s.queue_free)
			"homurei":
				for i in 5:
					var s := put(b.fx, "feather", p, Vector2.ONE * 0.17)
					var a := (i - 2) * 0.42 + (0.0 if d > 0 else PI)
					s.rotation = a
					var t := s.create_tween()
					t.tween_property(s, "position", p + Vector2(cos(a), sin(a)) * 170, 0.3).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
					leave(s, t, 0.25)
			"ikazu":
				var s := put(b.fx, "stick", p + Vector2(-230 * d, -210), Vector2(0.4 * d, 0.4))
				s.offset = Vector2(430, 0)
				s.rotation = -0.5 * d
				var t := s.create_tween()
				t.tween_property(s, "rotation", 0.72 * d, 0.07).set_ease(Tween.EASE_IN)
				t.tween_property(s, "rotation", 0.3 * d, 0.14)
				leave(s, t, 0.15)
				SpiritStrike.bolt(b, x.home, Color("ffe860"), 260, 0.28)
			"senrei":
				var s := put(b.fx, "hand", p + Vector2(-60 * d, 0), Vector2.ONE * 0.12)
				s.modulate = Color(1.2, 1.1, 1.0, 0.85)
				var t := s.create_tween()
				t.tween_property(s, "scale", Vector2.ONE * 0.34, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				t.parallel().tween_property(s, "position", p, 0.16)
				leave(s, t, 0.25)
				b.fx.burst("petal", p, Color(1, 0.7, 0.86), 8, 300, 1.0, 0.5, 90, false, 20, false)
			"hagane": # two of his swords join in
				for i in 2:
					var a := (0.7 if i else -0.7)
					var way := Vector2(cos(a) * d, sin(a))
					var s := Grand.put(b.fx, "blade", p - way * 260, Vector2(0.36, 0.3))
					s.rotation = way.angle()
					var t := s.create_tween()
					t.tween_property(s, "position", p + way * 30, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
					t.tween_property(s, "position", p + way * 260, 0.13)
					t.parallel().tween_property(s, "modulate:a", 0.0, 0.13)
					t.tween_callback(s.queue_free)
			"yumekaze":
				var s := put(b.fx, "tail", x.home + Vector2(-40 * d, 20), Vector2(0.18 * d, 0.0))
				s.offset = Vector2(0, -540)
				s.rotation = -0.6 * d
				var t := s.create_tween()
				t.tween_property(s, "scale:y", 0.34, 0.08).set_ease(Tween.EASE_OUT)
				t.parallel().tween_property(s, "rotation", 0.7 * d, 0.2)
				t.tween_property(s, "scale:y", 0.0, 0.14)
				t.tween_callback(s.queue_free)
			"shijima":
				var s := put(b.back, "dial", p, Vector2.ONE * 0.36)
				s.rotation = -0.5
				var t := s.create_tween()
				for i in 3: t.tween_property(s, "rotation", -0.5 + (i + 1) * 0.26, 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				leave(s, t, 0.25)
				Sound.sfx("tick", 0.0)
			"kanenari":
				for i in 2: b.fx.spr("ring", p, Color(1, 0.82, 0.4), b.fx.one(0.1), b.fx.one(1.6 + i), 0.5, 0, 0, i * 0.07)
				var s := put(b.fx, "slip", p + Vector2(0, -20), Vector2(0.0, 0.24))
				var t := s.create_tween()
				t.tween_property(s, "scale:x", 0.24, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				t.tween_interval(0.12)
				t.tween_property(s, "scale", Vector2(0.02, 0.7), 0.18)
				t.parallel().tween_property(s, "modulate", Color(3, 2.4, 1.2, 0), 0.18)
				t.tween_callback(s.queue_free)
				Sound.sfx("light", 0.08, -4.0)
			"gouen": # the blow leaves a hot dent in the air
				light(b.fx, "blast", p, Vector2(250, 250), Color("ff7a24"), 0.35)
				b.fx.spr("ring", p, Color(1, 0.75, 0.4), b.fx.one(0.1), b.fx.one(1.7), 0.26)
				b.fx.burst("spark", p, Color(1, 0.7, 0.3), 14, 700, 0.6, 0.5, 700)
				Sound.sfx("heavy", 0.08, -5.0)
