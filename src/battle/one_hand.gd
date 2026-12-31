class_name OneHand
## The First Existence, Everything, Quietly. It raises one hand, and out of the dark above them comes another, the same one, as large as the sky. It lowers it.
## Three times the weight comes down, and nobody shouts; the third time the hand lies flat on the floor.

const PALE := Color("d8c8ff")

static func lowers(b: Control, v: UnitView, foes: Array, f: Vector2, w: float) -> void:
	var d: float = b._dir
	var one := Blow.open(b, v, Color("010108"), 0.62, Color(0.9, 0.85, 1.0))
	var line := Bosses._lined(foes, d)
	b.cam(v.home.lerp(f, 0.12) + Vector2(0, -one * 2.0), 1.08)
	Sound.sfx("wind", 0.0, -4.0)
	Sound.sfx("bell", 0.0, -6.0)
	for i in 26: b._later(0.15 + i * 0.045, func(): # the stars behind it come out over the whole field
		if b.skipping: return
		var p := Vector2(lerpf(v.home.x, f.x, randf_range(-0.2, 1.4)), f.y - randf_range(180, 560))
		var s: Sprite2D = b.fx.spr("spark", p, Color(PALE, 0.8), Vector2(0.03, 0.03), Vector2(0.16, 0.16), 2.4)
		b.fx.move_child(s, 0))
	var hand := _hand(b, f, d)
	var state := {"on": true}
	_tidy(b, v, hand, state)
	await Bodies._till(b, v, 0.95)
	if b.skipping: return
	b.cam(f.lerp(v.home, 0.34) + Vector2(0, -300), 0.90)
	for x: UnitView in line: b._later(randf() * 0.2, func(): if not b.skipping and not x.dead: x.guard("guard"))
	_moves(hand, f + Vector2(0, -470), 0.72, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	hand.create_tween().tween_property(hand, "modulate:a", 1.0, 0.6)
	var shade := FallingWall._shadow(b, f, w)
	var heights := [-268.0, -168.0]
	for n in 2:
		var hit: float = [1.985, 2.725][n]
		await Bodies._till(b, v, hit - 0.24)
		if b.skipping: return
		_moves(hand, f + Vector2(0, heights[n]), 0.25, Tween.TRANS_QUAD, Tween.EASE_IN)
		await Bodies._till(b, v, hit)
		if b.skipping: return
		_weighs(b, f, w, n)
		b.tick(n)
		for x: UnitView in line: if not x.dead:
			x.flash()
			x._poses("guard", [[3, 0.05], [4, [0.30, 0.42][n]], [3, 0.12], [2, 1.0]])
			b.fx.burst("smoke", x.position, Color(0.50, 0.48, 0.60, 0.55), 3, 240, 0.4, 0.6, -10, true, 26, false)
		await b.wait(0.10)
		if b.skipping: return
		_moves(hand, f + Vector2(0, heights[n] - [18.0, 26.0][n]), 0.40, Tween.TRANS_SINE, Tween.EASE_IN_OUT) # they hold it, for now
	b.cam(f.lerp(v.home, 0.18) + Vector2(0, -230), 1.0)
	await Bodies._till(b, v, 3.28)
	if b.skipping: return
	Sound.sfx("wind", 0.0, 8.0)
	_moves(hand, f + Vector2(0, 20), 0.18, Tween.TRANS_QUAD, Tween.EASE_IN)
	await Bodies._till(b, v, 3.455)
	if b.skipping: return
	shade.queue_free()
	Sound.sfx("dark", 0.0, 8.0)
	Sound.sfx("land_dark", 0.0, 8.0)
	Legends.blink(b, Color("f0e8ff"), 0.30, 0.22)
	Blow.quake(b, f + Vector2(0, 8), w + 230.0, PALE, 1.45, true)
	for i in 9: # light, between its fingers
		var a := lerpf(-2.9, -0.25, i / 8.0)
		var s: Sprite2D = b.fx.spr("beam", f + Vector2(cos(a) * 170.0, sin(a) * 40.0), Color(PALE, 0.7), Vector2(0.3, 0.16), Vector2(1.0, 0.03), 0.5, a)
		s.create_tween().tween_property(s, "position", f + Vector2(cos(a), sin(a) * 0.8) * 420.0, 0.5).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	for x: UnitView in line: if not x.dead:
		x.flash()
		x.coming = "guard"
	_lifts(b, v, hand, state, f)

static func _hand(b: Control, f: Vector2, d: float) -> Node2D:
	var n := Node2D.new()
	n.position = f + Vector2(-90 * d, -900)
	n.modulate = Color(1, 1, 1, 0)
	var s := Sprite2D.new()
	s.texture = Db.tex("grand/sky_hand")
	s.centered = false
	s.offset = Vector2(-470, -1850)
	s.scale = Vector2(-0.60 * d, 0.60) # it is drawn reaching to the left
	n.add_child(s)
	var g := Sprite2D.new()
	g.texture = Db.tex("fx/glow")
	g.material = b.fx._add
	g.modulate = Color(PALE.darkened(0.45), 0.30)
	g.scale = Vector2(900, 700) / float(g.texture.get_width())
	g.position = Vector2(0, -200)
	n.add_child(g)
	n.move_child(g, 0)
	b.fx.add_child(n)
	return n

static func _moves(n: Node2D, to: Vector2, dur: float, how: int, end: int) -> void:
	if n.has_meta("way") and (n.get_meta("way") as Tween).is_valid(): (n.get_meta("way") as Tween).kill()
	var t := n.create_tween()
	t.tween_property(n, "position", to, dur).set_trans(how).set_ease(end)
	n.set_meta("way", t)

## The weight of it, on the floor round them.
static func _weighs(b: Control, f: Vector2, w: float, n: int) -> void:
	b.shake(20 + 14 * n)
	Sound.sfx("dark", 0.0, 3.0 + 3.0 * n)
	Sound.sfx("rock", 0.0, 3.0 + 3.0 * n)
	Grand.crater(b, f + Vector2(0, 8), w + 60.0 + 80.0 * n, Color(PALE, 0.18), 0.9, Color(0.58, 0.55, 0.64))
	Grand.rocks(b, f, w * 0.5, 4 + 3 * n, 130.0 + 40.0 * n)
	Legends.light(b.back, "shock", f + Vector2(0, 4), Vector2(w * 1.5 + 200.0, w * 0.42 + 60.0), PALE, 0.7)

static func _lifts(b: Control, v: UnitView, hand: Node2D, state: Dictionary, f: Vector2) -> void:
	await Bodies._till(b, v, 3.86)
	if not b.skipping and is_instance_valid(hand):
		_moves(hand, f + Vector2(0, -760), 1.0, Tween.TRANS_QUAD, Tween.EASE_IN)
		hand.create_tween().tween_property(hand, "modulate:a", 0.0, 0.9).set_delay(0.1)
		Sound.sfx("wind", 0.0, 0.0)
	await Bodies._till(b, v, 4.90)
	state.on = false
	if is_instance_valid(hand): hand.queue_free()
	await Blow.close(b, v, 5.96)

static func _tidy(b: Control, _v: UnitView, hand: Node2D, state: Dictionary) -> void:
	while state.on and not b.skipping: await b.get_tree().process_frame
	if state.on and is_instance_valid(hand): hand.queue_free()
