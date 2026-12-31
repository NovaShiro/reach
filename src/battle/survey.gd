class_name Survey
extends Node2D
## The Mapmaker, Not to Scale. He handles the land as one handles a sheet. The foot of his staff holds down one corner of it. He shakes it out, and a wave of standing earth goes through them;
## he jerks it back, and it comes home from behind. Then he bends, takes hold of it from below, and lifts: hills, woods, river and all, the country behind them stands up on its edge, and he folds it down.

const EARTH := Color(0.86, 0.86, 0.90)
const DUST := Color(0.40, 0.38, 0.35, 0.8)

static var _cut := {} # how the pictures lie in b_land.webp

var battle: Control
var tex: Texture2D = Db.tex("grand/b_land") ## held here: what is only drawn is let go of too early
var at := Vector2.ZERO ## the edge it turns over
var k := 1.0
var turn := 4.0 ## degrees: 4 lies flat, face up .. 176 lies flat, face down
var on := 0.0
var hole := 0.0
var front: Node2D ## it is drawn there once it hangs over them
var rag := PackedFloat32Array()

static func stamps(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var dir: float = b._dir
	var one := Blow.open(b, v, Color("0c1114"), 0.30, Color(0.90, 1.0, 0.94))
	var line := Bosses._lined(foes, dir)
	var s := Survey.new()
	s.battle = b
	if _cut.is_empty(): _cut = JSON.parse_string(FileAccess.get_file_as_string("res://data/land.json"))
	s.at = f + Vector2(0, -78)
	s.k = (w + 130.0) / (5.0 * float(_cut.unit))
	for i in 41: s.rag.append(randf_range(-1.0, 1.0))
	b.back.add_child(s)
	s.front = Node2D.new()
	b.fx.add_child(s.front)
	s.front.draw.connect(func(): if s.turn > 104.0: s._land(s.front))
	s.tree_exiting.connect(func(): if is_instance_valid(s.front): s.front.queue_free())
	b.cam(v.home + Vector2(60 * dir, -one * 1.05), 1.30)
	Sound.sfx("paper", 0.0, 0.0)
	Blow.guard(b, line, "brace", 0.05)
	await Bodies._till(b, v, 0.565)
	if b.skipping: return s.queue_free()
	var key := Vector2(Blow.at(v, 0, 0.60).x, f.y + 6.0) # the corner that is held down
	Sound.sfx("heavy", 0.0, 4.0)
	Sound.sfx("rock", 0.0, 2.0)
	b.shake(18)
	Grand.crater(b, key, 190.0, Color("c8e0d0", 0.2), 3.0, Color(0.60, 0.60, 0.58))
	Grand.rocks(b, key, 60, 5, 150.0)
	b._later(0.22, func(): if not b.skipping: b.cam(f.lerp(v.home, 0.30) + Vector2(0, -150), 1.02))
	var far := f.x + (w * 0.5 + 170.0) * dir
	for n in 2: # shaken out; and back
		await Bodies._till(b, v, [1.10, 1.88][n])
		if b.skipping: return s.queue_free()
		Sound.sfx("swing", 0.0, 6.0)
		Sound.sfx("rock", 0.0, 6.0 + 2.0 * n)
		Sound.sfx("land_rock", 0.0, 3.0)
		if n == 0: s._wave(key.x + 60.0 * dir, far, f.y, dir, 0.38, 1.0)
		else: s._wave(far, key.x + 120.0 * dir, f.y, -dir, 0.36, 1.25)
		await b.wait([0.15, 0.06][n])
		if b.skipping: return s.queue_free()
		b.shake(20 + 8 * n)
		Sound.sfx("hit", 0.0, 4.0)
		var order := line.duplicate()
		if n: order.reverse()
		Blow.land(b, order, n, dir if n == 0 else -dir, 0.6 + 0.2 * n, "root", 0.14, 34.0 + 22.0 * n)
		for i in order.size(): b._later(0.001 + 0.14 * i / maxf(1.0, order.size() - 1.0), func(): if not b.skipping: _heave(b, order[i], 46.0 + 20.0 * n))
	# he bends down for it
	await Bodies._till(b, v, 2.42)
	if b.skipping: return s.queue_free()
	Sound.sfx("rock", 0.0, 1.0)
	Legends.veil(b, Color("020404"), 0.16, 0.4)
	s.create_tween().tween_property(s, "on", 1.0, 0.05)
	s.create_tween().tween_property(s, "hole", 1.0, 0.2)
	for i in 7: b._later(i * 0.03, func():
		if b.skipping: return
		var p := s.at + Vector2(s.k * 2.4 * float(_cut.unit) * (i / 3.0 - 1.0), 0)
		b.fx.burst("smoke", p, DUST, 3, 200, 0.6, 0.8, -30, true, 34, false)
		Grand.rocks(b, p, 70, 1, 90.0))
	# up it comes, slowly at first; nobody was meant to be able to do this
	await Bodies._till(b, v, 2.54)
	if b.skipping: return s.queue_free()
	Sound.sfx("land_dark", 0.0, 4.0)
	Sound.sfx("rock", 0.0, 8.0)
	b.cam(f.lerp(v.home, 0.24) + Vector2(0, -205), 0.98)
	b.shake(22)
	for x: UnitView in line: b._later(0.16 + randf() * 0.1, func(): if not b.skipping and not x.dead: x.guard("guard"))
	s.create_tween().tween_property(s, "turn", 88.0, 0.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	for i in 16: b._later(0.05 + i * 0.045, func(): # what was not fast on it comes down its face
		if b.skipping: return
		var p := s.at + Vector2(randf_range(-1.0, 1.0) * s.k * 2.3 * float(_cut.unit), -randf_range(0.1, 0.8) * s._high())
		b.fx.burst("rock", p, Color(0.40, 0.38, 0.36), 2, 90, 0.8, 0.5, 900, true, 14, false)
		if i % 3 == 0: b.fx.burst("smoke", p, DUST, 2, 60, 0.7, 0.8, 260, true, 34, false))
	await Bodies._till(b, v, 3.16)
	if b.skipping: return s.queue_free()
	# it stands. It leans
	Sound.sfx("rock", 0.0, 3.0)
	s.create_tween().tween_property(s, "turn", 97.0, 0.17).set_trans(Tween.TRANS_SINE)
	await Bodies._till(b, v, 3.325)
	if b.skipping: return s.queue_free()
	Sound.sfx("wind", 0.0, 8.0)
	Sound.sfx("swing", 0.0, 9.0)
	s.create_tween().tween_property(s, "turn", 176.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	b.cam(f.lerp(v.home, 0.20) + Vector2(0, -160), 1.0)
	await Bodies._till(b, v, 3.475)
	if b.skipping: return s.queue_free()
	Legends.blink(b, Color("e8e4dc"), 0.24, 0.10)
	Sound.sfx("crit", 0.0, 4.0)
	Sound.sfx("break", 0.0, 7.0)
	Sound.sfx("land_dark", 0.0, 8.0)
	s._shatters(f)
	Blow.quake(b, f + Vector2(0, 14), w + 300.0, Color("c8c0b0"), 1.35)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "guard" # from above
	s._ends(v)

func _ends(v: UnitView) -> void:
	var b := battle
	on = 0.0
	create_tween().tween_property(self, "hole", 0.0, 0.5).set_delay(0.15)
	await Bodies._till(b, v, 4.85)
	if is_inside_tree(): queue_free()
	await Blow.close(b, v, 5.28)

## The ground under one of them goes up and is gone again.
static func _heave(b: Control, x: UnitView, high: float) -> void:
	if x.dead or x.thrown: return
	var t := x.sprite.create_tween()
	t.tween_property(x.sprite, "position:y", x.base_y - high, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(x.sprite, "position:y", x.base_y, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func(): if not b.skipping: b._scrape(x.position, 1.0, 0.3))

## Standing earth that runs from one place to another: every crest is up for a moment, and falls back behind the next.
func _wave(from: float, to: float, y: float, way: float, dur: float, size: float) -> void:
	var n := 9
	for row in 2:
		for i in n:
			var u := (i + 0.5 * row) / n
			var p := Vector2(lerpf(from, to, u), y + (-64.0 if row == 0 else 66.0) + randf_range(-14, 14))
			var big := size * (0.62 + 0.38 * sin(minf(1.0, u * 1.4) * PI * 0.5)) * randf_range(0.80, 1.15) * (1.0 if row == 0 else 0.40)
			Bosses.rise(battle, "b_ridge", p, big * 1.15, 0.075, 0.03, {"sink": 0.17, "lean": randf_range(-0.10, 0.10), "near": row == 1, "flip": way > 0.0, "tint": EARTH, "wait": u * dur, "deep": 0.04})
			if i % 2 == 0: battle._later(u * dur + 0.03, func():
				if battle.skipping: return
				battle.fx.burst("smoke", p, DUST, 3, 210, 0.7, 0.9, -40, true, 40, false)
				battle.shake(9))

## It breaks over them, and the pieces go out along the floor.
func _shatters(f: Vector2) -> void:
	var q: Array = _cut.at[-1]
	for i in 12:
		var c := i % 6
		var part := Vector2(float(q[2]) / 6.0, float(q[3]) / 2.0)
		var s := Sprite2D.new()
		s.texture = tex
		s.region_enabled = true
		s.region_rect = Rect2(Vector2(float(q[0]) + c * part.x, float(q[1]) + (i / 6) * part.y), part)
		s.scale = Vector2.ONE * k
		s.position = at + (Vector2(float(q[4]) + (c + 0.5) * part.x, float(q[5]) + (i / 6 + 0.5) * part.y)) * k
		s.modulate = EARTH
		battle.fx.add_child(s)
		var out := Vector2((c - 2.5) * randf_range(60, 105), randf_range(-150, -50))
		var from := s.position
		var spin := randf_range(-1.1, 1.1)
		var t := s.create_tween()
		t.tween_method(func(u: float):
			s.position = from + Vector2(out.x * u, out.y * sin(minf(1.0, u * 1.25) * PI) + 40.0 * u)
			s.rotation = spin * u
			s.scale = Vector2.ONE * k * (1.0 - 0.55 * u)
			s.modulate.a = 1.0 - smoothstep(0.45, 1.0, u), 0.0, 1.0, randf_range(0.42, 0.62))
		t.tween_callback(s.queue_free)
	battle.fx.burst("smoke", f, DUST, 26, 640, 0.8, 1.0, -30, true, 60, false)

func _process(_dt: float) -> void:
	if battle.skipping:
		front.visible = false
		return Blow.over(self)
	queue_redraw()
	front.queue_redraw()

## How far its far edge stands above the near one now, in px.
func _high() -> float: return absf(cos(deg_to_rad(turn - 72.0))) * 3.5 * float(_cut.unit) * k

func _draw() -> void:
	if hole > 0.01: # where it was: raw, and dark
		var wide := k * 2.42 * float(_cut.unit)
		var ring := PackedVector2Array()
		for i in 21: ring.append(at + Vector2(lerpf(-wide, wide, i / 20.0), 12.0 + 9.0 * rag[i]))
		for i in 20: ring.append(at + Vector2(lerpf(wide, -wide, i / 19.0) * 0.93, -(3.5 * 0.31 * float(_cut.unit) * k) * 0.62 + 12.0 * rag[20 + i]))
		draw_colored_polygon(ring, Color(0.025, 0.022, 0.026, 0.92 * hole))
		draw_polyline(ring, Color(0.36, 0.34, 0.31, 0.8 * hole), 4.0, true)
	if turn <= 104.0: _land(self)

func _land(host: Node2D) -> void:
	if on <= 0.01: return
	var i := clampi(roundi((turn - float(_cut.first)) / float(_cut.step)), 0, _cut.at.size() - 1)
	var q: Array = _cut.at[i]
	var was := cos(deg_to_rad(float(_cut.first) + i * float(_cut.step) - 72.0))
	var now := cos(deg_to_rad(turn - 72.0))
	var tall := clampf(now / was, 0.86, 1.16) if absf(was) > 0.3 else 1.0 # between two pictures it is stretched to where it would be
	host.draw_set_transform(at, 0.0, Vector2(k, k * tall))
	var lit := lerpf(0.70, 1.0, smoothstep(10.0, 60.0, turn))
	host.draw_texture_rect_region(tex, Rect2(float(q[4]), float(q[5]), float(q[2]), float(q[3])), Rect2(float(q[0]), float(q[1]), float(q[2]), float(q[3])), Color(EARTH.r * lit, EARTH.g * lit, EARTH.b * lit, on))
	host.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
