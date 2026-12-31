class_name UnitView
extends Node2D
## One fighter on the battlefield, plus its floating bars (kept on a separate top layer).
## Shows only what battle events say; it never reads or changes the combat engine.
var u: Dictionary # the card from Combatant.card()
var sprite: UnitSprite
var ring: Sprite2D
var hud: Node2D
var hp: Bar
var res: Bar
var en: Bar
var icons: Node2D
var home := Vector2.ZERO
var state: Dictionary
var dead := false
var tall := 200.0
var aura: ColorRect
var _aura: ShaderMaterial
var storm: Array = [] # lightning behind and in front of the body
var _calm := 1.0 # it sinks away while its owner acts, so the move itself can be seen
var ceiling := 0.0 # the highest line of the battlefield that this screen shows
var _own := 1.0 # the size the picture is shown at
var flare := 0.0 # extra aura while powering up, fades by itself
var _power := 0.0
var ghosting := false
var _burns := true # an aura stands behind it
var base_y := 0.0
var pulled := false # dragged out of their place; they come back by themselves
var _mv: Tween
var _ghost_t := 0.0
var _icons_key := ""

func _init(card: Dictionary, bars: Node2D) -> void:
	u = card
	ring = Sprite2D.new()
	ring.texture = Db.tex("fx/ground")
	ring.modulate = Color("5ac8ff") if u.side == 0 else Color("ff5a4a")
	ring.modulate.a = 0.55
	ring.scale = Vector2(0.44, 0.44) / Fx.SHARP * maxf(1.0, u.scale * 0.95)
	add_child(ring)
	_aura = Vfx.shade("aura", {"col": Color("a8281c") if u.look == "severin" else Color("a84a1c") if u.look == "goldcaptain" else Db.tint(u), "seed": randf(), "power": 0.0})
	aura = Vfx.quad(_aura, Vector2(10, 10))
	add_child(aura)
	sprite = UnitSprite.new(u.look)
	sprite.material = Db.wash(u.id)
	sprite.flip = turned()
	if u.storm:
		storm = [Storm.half(true, 1.0, u.look), Storm.half(false, 1.0, u.look)]
		add_child(storm[0])
	add_child(sprite)
	if u.storm: add_child(storm[1])
	sprite.trail_color = Db.tint(u).lightened(0.25)
	hud = Node2D.new()
	bars.add_child(hud)
	var w := 96.0 if u.rank == "" else 150.0
	hp = Bar.new(Color("62e070") if u.side == 0 else Color("f0564a"), Vector2(w, 11))
	hp.position = Vector2(-w / 2, 0)
	hud.add_child(hp)
	if u.side == 0:
		en = Bar.new(Color("ffc23a"), Vector2(w, 7))
		en.position = Vector2(-w / 2, 10)
		hud.add_child(en)
	elif u.max_resolve > 0:
		res = Bar.new(Color("ffe04a"), Vector2(w, 9))
		res.position = Vector2(-w / 2, 10)
		hud.add_child(res)
	var l := UI.label(("Lv%d " % u.lv) + str(u.name), 15, Color.WHITE, false, 5)
	UI.center(l)
	l.position = Vector2(-190, -23)
	l.size.x = 380
	hud.add_child(l)
	icons = Node2D.new()
	icons.position = Vector2(-w / 2, 20)
	hud.add_child(icons)
	sprite.play("idle", 13.0)
	sprite._t = randf() * 12
	show_state(u.s, true)

## Fighters are drawn facing right, enemies facing left.
func turned() -> bool: return u.side == 1 and Db.heroes.has(str(u.look).get_slice("_", 0))

## A creature: it has no blade, and its sheet has its own measure.
func beast() -> bool: return not sprite.sheet.has("tip") and not u.look in ["hushling", "emberling", "chanter", "gong", "cairn"]
## Too large to run about.
func rooted() -> bool: return u.look == "gong" or beast() and u.rank == "boss"

func place(p: Vector2, sc: float) -> void:
	home = p
	position = p
	var beast := beast()
	var wraith: bool = u.look in ["hushling", "emberling", "chanter"]
	var s: float = sc * u.scale * (220.0 / 254.0 if wraith else 1.0) * (220.0 / 156.0 if u.look == "gong" else 1.0) * sprite.fit()
	if beast: s = sc * u.scale * 220.18 / float(sprite.sheet.ppm)
	if beast and rooted() and sprite.sheet.has("fr"): # the greatest of them fill the picture, but keep their heads in it
		var high := 1.0
		for i in int(sprite.sheet.an.idle[1]): high = maxf(high, -float(sprite.sheet.fr[int(sprite.sheet.an.idle[0]) + i][5]))
		s = minf(s, (p.y - ceiling - 4.0) / high)
	sprite.scale = Vector2(s, s)
	_own = s
	base_y = 34.0 if u.look == "gong" else 0.0
	sprite.position.y = base_y
	tall = float(sprite.sheet.py) * s if wraith or beast or u.look in ["gong", "cairn"] else 1.78 * float(sprite.sheet.ppm) * s
	aura.size = Vector2(maxf(150.0, tall * 0.92), tall * 1.45)
	_burns = not beast or u.look in ["eel", "shell", "lure", "choir"]
	aura.visible = _burns # it burns inside its own ribs

func _process(d: float) -> void:
	if ghosting:
		_ghost_t -= d
		if _ghost_t <= 0.0:
			_ghost_t = 0.024
			sprite.ghost(sprite.trail_color)
	if u.rank == "boss": hud.position = position + Vector2(0, 40) # at its feet: nothing may cover that face
	else: hud.position = Vector2(position.x, maxf(position.y - tall - 34, 92.0))
	hud.visible = dead or modulate.a > 0.05

	flare = move_toward(flare, 0.0, d * 0.9)
	# Every fighter smoulders. It grows with Resonance, and elites and bosses always burn.
	var want: float = 0.2 + 0.6 * state.energy / 100.0 if u.side == 0 else {"": 0.15, "elite": 0.6, "boss": 0.8}[u.rank]
	_power = lerpf(_power, 0.0 if dead else minf(want + flare, 1.0), 1.0 - exp(-d * 9.0))
	_aura.set_shader_parameter("power", _power)
	if storm: _calm = move_toward(_calm, 0.0 if sprite.anim in ["attack", "attack2", "cast", "dash"] else 1.0, d * 6.0)
	for r in storm:
		Storm.fit(r, sprite.position - Vector2(0, base_y), tall)
		r.material.set_shader_parameter("power", 0.0 if dead or thrown else (0.85 + flare * 0.5) * _calm)
	aura.position = Vector2(-aura.size.x / 2, sprite.position.y - base_y - aura.size.y + 16)

func chest() -> Vector2: return (position if pulled else home) + Vector2(0, -tall * 0.52)

func area() -> Rect2: return Rect2(home + Vector2(-52 * maxf(1, u.scale), -tall - 30), Vector2(104 * maxf(1, u.scale), tall + 50))

func has(id: String) -> bool: return state.status.any(func(s): return s[0] == id)

func idle() -> void:
	guarding = false
	_held = false
	if _pose: _pose.kill()
	if not dead: sprite.play("idle", 13.0)

func flash() -> void:
	sprite.modulate = Color(1.75, 1.6, 1.6)
	sprite.create_tween().tween_property(sprite, "modulate", _tint(), 0.25)

func _tint() -> Color:
	return Color(0.6, 0.88, 1.25) if has("freeze") else Color.WHITE

## Every body movement goes through here, so a new one always replaces the old one cleanly.
func move_to(p: Vector2, dur: float, trans := Tween.TRANS_QUAD, ease_ := Tween.EASE_IN_OUT, hop := 0.0) -> void:
	_stop()
	_mv = create_tween().set_parallel()
	_mv.tween_property(self, "position", p, dur).set_trans(trans).set_ease(ease_)
	if hop > 0: _mv.tween_method(func(k: float): sprite.position.y = base_y - sin(k * PI) * hop, 0.0, 1.0, dur)

func _stop() -> void:
	if _mv: _mv.kill()
	if _pose: _pose.kill()
	for t in loose: t.kill()
	loose.clear()
	thrown = false
	guarding = false
	ghosting = false
	sprite.position = Vector2(0, base_y)
	sprite.rotation = 0.0
	aura.visible = _burns
	aura.modulate.a = 1.0
	sprite.scale = Vector2(_own, _own) # face the enemy again after striking from behind
	hud.modulate.a = 1.0

func settle() -> void:
	_stop()
	pulled = false
	z_index = 0
	sprite.trailing = false
	position = home
	if not dead and (on_guard() or sprite.anim in ["fall", "dash"]): idle()

## Runs in, leaving afterimages. Returns how long it takes.
func dash_to(p: Vector2) -> float:
	var dur := clampf(position.distance_to(p) / 2700.0, 0.1, 0.24)
	move_to(p, dur, Tween.TRANS_QUAD, Tween.EASE_IN)
	sprite.play("dash", 18.0)
	if not sprite.sheet.an.has("dash"): sprite.rotation = 0.16 * signf(p.x - position.x)
	ghosting = true
	return dur

## Springs back home and settles.
func leap_home() -> void:
	sprite.trailing = false
	sprite.frozen = 0.0
	if sprite.anim == "big": # a great boss walks back in its own time; the way back is part of its blow
		var rest := sprite.left()
		if rest > 0.12:
			move_to(home, rest, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
			_mv.chain().tween_callback(idle)
			return
	if position.distance_to(home) < 4: idle(); return
	move_to(home, 0.3, Tween.TRANS_SINE, Tween.EASE_OUT, 46.0)
	sprite.play("leap", 9.0, false)
	ghosting = true
	_mv.chain().tween_callback(func(): ghosting = false; idle())

## Starts a swing part-way in, so combos flow. Returns the time until the blade lands.
func swing(anim: String, fps := 38.0, from := 0) -> float:
	if sprite.length(anim if sprite.sheet.an.has(anim) else "attack") < 15: fps *= 0.8
	sprite.play(anim, fps, false, from)
	sprite.trailing = true
	ghosting = false
	sprite.rotation = 0.0
	return maxf(0.03, (sprite.hit_frame(anim) - from) / fps)

## Impact. Whoever has a guard takes it on the guard, or is knocked down if the blow is too much for them (fell). Everyone else: a short freeze
## with a shiver, then a slide back and recovery. force 0.5 light, 1 normal, 2 heavy. landed: called when they strike the ground.
func hurt(dir: float, force := 1.0, fell := false, landed := Callable()) -> void:
	flash()
	if dead or thrown: return
	if able() or falls(): sprite.frozen = 0.0
	if falls() and (pulled or fell and u.rank != "boss"):
		if pulled: # they were already dragged off their feet
			pulled = false
			z_index = 0
			knock(dir, 0.0, landed, position)
		else: knock(dir, randf_range(96.0, 136.0), landed)
		return
	if able() and not pulled:
		block(dir, clampf(force * 0.62, 0.3, 1.0))
		return
	sprite.play("hurt", 13.0, false)
	if pulled:
		get_up(0.16)
		return
	_stop()
	var stop := 0.045 * force
	sprite.frozen = stop
	var solid := 0.35 if u.rank == "boss" else 1.0
	var from := position
	_mv = create_tween()
	for i in 2: _mv.tween_property(self, "position", from + Vector2(5 * force * (1 if i == 0 else -1), 0), stop / 2)
	var back := home + Vector2(34 * force * dir * solid if coming == "brace" else 0.0, 0)
	_mv.tween_property(self, "position", back, 0.13).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if force >= 2 and solid == 1.0: _mv.parallel().tween_method(func(k: float): sprite.position.y = base_y - sin(k * PI) * 52, 0.0, 1.0, 0.3)
	_mv.tween_property(self, "position", home, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_mv.tween_callback(idle)

var thrown := false # knocked down; nothing else moves them until they stand in line again
var guarding := false
var loose: Array[Tween] = [] # what lifts them off the ground; a new movement ends it
var scrape := Callable() # (where, which way, how hard): the ground under feet or a back that is driven over it
var drag := 0.0 # the next thing that knocks them down pulls them this far along the line
var coming := "brace" # where the attack comes from: only what comes straight at them (brace) moves them off their place
var _how := "brace" # which guard: see UnitSprite.GUARDS
var _held := false # until the attack is over, not only for this one blow
var _pose: Tween

func falls() -> bool: return sprite.sheet.an.has("fall") and not has("freeze")

## Can they put up a guard at all?
func able() -> bool: return sprite.guards() and not dead and not has("freeze") and not has("stun")

func on_guard() -> bool: return sprite.anim in UnitSprite.GUARDS

## Shows pictures of a guard or a fall one after another: [picture, seconds], ... It gives way to anything else that is played meanwhile.
func _poses(what: String, list: Array, after := Callable()) -> void:
	if _pose: _pose.kill()
	var t := sprite.create_tween()
	_pose = t
	sprite.hold(list[0][0], what)
	for n in list.size():
		if n > 0: t.tween_callback(func():
			if sprite.anim != what: t.kill()
			else: sprite.hold(list[n][0], what))
		t.tween_interval(list[n][1])
	if after.is_valid(): t.tween_callback(func(): if sprite.anim == what: after.call())

## The guard that fits what is coming goes up, and stays up until the attack is over.
func guard(how := "guard") -> void:
	coming = how
	if not able() or thrown or pulled or guarding and _how == how: return
	var had := on_guard()
	guarding = true
	_held = true
	_how = how
	sprite.trailing = false
	_poses(how, [[1, 0.06], [2, 0.01]] if had else [[0, 0.05], [1, 0.06], [2, 0.01]])

## Danger over: the weapon comes down, and they step back to their place. over false: the attack goes on, only this blow is past.
func lower(over := true) -> void:
	if over:
		coming = "brace"
		drag = 0.0
	if dead or thrown: return
	if sprite.anim == "fall": return idle() # lifted, and then not struck
	var up := on_guard()
	if not guarding and not up: return
	guarding = false
	_held = false
	if position.distance_to(home) > 1.0:
		var at := position
		_stop()
		position = at
		_mv = create_tween()
		_mv.tween_property(self, "position", home, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if up: _poses(_how, [[1, 0.07], [0, 0.07]], idle)
	if over: _how = "brace"

## Where the raised weapon is.
func shield() -> Vector2: return position + (sprite.point(0).lerp(sprite.point(2), 0.45) if on_guard() else Vector2(0, -tall * 0.75))

## A blow on the guard: the arms give, the feet slide back over the ground, and they push up against it again. way: where it pushes. k 0..1.
## slide false: whoever calls this moves them.
func block(way: float, k: float, slide := true) -> void:
	if not able() or thrown: return
	var tint := sprite.modulate
	if slide:
		var at := position
		_stop()
		position = at
	guarding = true
	sprite.trailing = false
	sprite.modulate = tint.lerp(Color(1.5, 1.45, 1.6), 0.6)
	sprite.create_tween().tween_property(sprite, "modulate", _tint(), 0.18)
	var list := [[3, 0.03], [4, 0.07 + 0.08 * k], [5, 0.06], [2, 0.01]] if k > 0.4 else [[3, 0.09], [5, 0.05], [2, 0.01]]
	if _held: _poses(_how, list)
	else:
		list[-1][1] = 0.16
		_poses(_how, list, lower.bind(false))
	if not slide: return
	var solid := 0.4 if u.rank == "boss" else 1.0
	var to := Vector2(home.x + clampf(position.x - home.x + way * (8.0 + 26.0 * k) * solid, -72.0, 72.0), home.y) if coming == "brace" else home
	var at := position
	_mv = create_tween()
	for i in 2: _mv.tween_property(self, "position", at + Vector2((4.0 + 4.0 * k) * (way if i == 0 else -way * 0.5), 0), 0.016 + 0.012 * k) # weapon on weapon: neither gives
	if scrape.is_valid(): _mv.tween_callback(func(): scrape.call(position, way, k))
	_mv.tween_property(self, "position", to, 0.13 + 0.08 * k).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if k > 0.7 and scrape.is_valid(): _mv.parallel().tween_callback(func(): scrape.call(position, way, k * 0.6)).set_delay(0.06)

## Too much to hold. The guard breaks, they are swept off their feet, strike the ground, slide, lie there for a moment, and get up:
## knees under them, over onto one knee, the weapon set down, and a run back into line. About 1.7 s.
## far: how far it throws them. landed: called with the place where they strike the ground. to: where they come down, if not by far.
func knock(way: float, far: float, landed := Callable(), to := Vector2.INF) -> void:
	if thrown or not falls(): return
	var at := position
	var up := base_y - sprite.position.y # already in the air?
	_stop()
	position = at
	thrown = true
	aura.visible = false # knocked out of them; it comes back when they stand
	var high := 48.0 + far * 0.46
	var fly := 0.32 + minf(up, 120.0) * 0.0008
	if drag != 0.0: # hauled off their feet, toward whoever did it
		to = home + Vector2(drag, 0)
		way = signf(drag)
		far = 40.0
		high = 34.0
		fly = 0.30
		drag = 0.0
	if to == Vector2.INF and coming != "brace": # from the sky it drives them into the ground where they stand; from the ground it throws them straight up
		to = home
		far = 0.0
		high = 14.0 if coming == "guard" else 88.0
		fly = 0.22 if coming == "guard" else 0.38
	if to == Vector2.INF: to = Vector2(clampf(at.x + way * far, home.x - 150.0, home.x + 150.0), home.y)
	_poses("fall", [[0, 0.07], [1, fly * 0.14 + 0.02], [2, fly * 0.24], [3, fly * 0.22], [4, fly * 0.24], [5, fly * 0.16], [6, 0.05], [7, 0.07], [8, 0.05], [9, 0.20 + randf() * 0.26]], _rise)
	_mv = create_tween()
	for i in 4: _mv.tween_property(self, "position", at + Vector2((10.0 - i * 2.0) * (way if i % 2 == 0 else -way), 0), 0.017) # the blow goes in
	_mv.tween_method(func(k: float):
		position = at.lerp(to, k)
		sprite.position.y = base_y - up * (1.0 - k * k) - 4.0 * high * k * (1.0 - k), 0.0, 1.0, fly + 0.03)
	_mv.tween_callback(func(): if landed.is_valid(): landed.call(position))
	var told := [0.0]
	_mv.tween_method(func(k: float): # a small bounce, and the slide runs out
		if far > 0.0 and k >= told[0] and k < 0.7 and scrape.is_valid():
			told[0] += 0.2
			scrape.call(position, way, 0.5)
		position = to + Vector2(way * (0.34 * far + 6.0) * (1.0 - pow(1.0 - k, 3.0)), 0)
		sprite.position.y = base_y - (sin(minf(1.0, k * 2.4) * PI) * 13.0), 0.0, 1.0, 0.30)

func _rise() -> void:
	if dead: return
	aura.visible = _burns
	aura.modulate.a = 0.0
	aura.create_tween().tween_property(aura, "modulate:a", 1.0, 0.5).set_delay(0.3)
	_poses("fall", [[10, 0.045], [11, 0.06], [12, 0.045], [13, 0.07], [14, 0.045], [15, 0.09], [16, 0.045], [17, 0.06]], func():
		if dead: return
		var gap := absf(position.x - home.x)
		var run: bool = gap > 40.0 and (home.x - position.x) * sprite.scale.x * (-1.0 if sprite.flip else 1.0) > 0.0
		if run: sprite.play("dash", 18.0)
		else: _poses("fall", [[18, 0.05], [19, 0.06]], idle)
		var t := create_tween()
		if _mv: _mv.kill()
		_mv = t
		t.tween_property(self, "position", home, 0.12 + gap * 0.0010).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT if not run else Tween.EASE_OUT)
		t.tween_callback(func():
			thrown = false
			if run and not dead: _poses("fall", [[18, 0.05], [19, 0.06]], idle)))

## Lies there for a moment after being dragged, then leaps back into line.
func get_up(lie := 0.05) -> void:
	_stop()
	_mv = create_tween()
	_mv.tween_property(self, "position", position + Vector2(7, 0), 0.03)
	_mv.tween_property(self, "position", position, 0.03)
	_mv.tween_interval(lie)
	_mv.tween_callback(func(): pulled = false; z_index = 0)
	var from := position
	_mv.tween_method(func(k: float):
		position = from.lerp(home, k)
		sprite.position.y = base_y - sin(k * PI) * 64, 0.0, 1.0, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_mv.tween_callback(idle)

func die() -> void:
	if dead: return
	var down: bool = falls() and u.rank != "boss"
	if down: # they fall, and do not get up again
		var y := sprite.anim
		if thrown and (y != "fall" or sprite._t > 9.5): thrown = false # already on their way back
		pulled = false
		z_index = 0
		knock(1.0 if u.side == 1 else -1.0, 84.0)
	dead = true
	sprite.trailing = false
	ghosting = false
	sprite.set_process(true)
	if not down:
		if _pose: _pose.kill()
		sprite.play("defeat", 12.0, false)
	var t := create_tween()
	t.tween_interval(1.0 if down else 0.62)
	t.tween_property(self, "modulate:a", 0.0, 0.45)
	t.parallel().tween_property(hud, "modulate:a", 0.0, 0.4)

func revive() -> void:
	dead = false
	_stop()
	for n in [self, hud]: n.create_tween().tween_property(n, "modulate:a", 1.0, 0.4)
	idle()

## Health, energy, Resolve and effect icons with turns left, from an event snapshot.
func show_state(s: Dictionary, now := false) -> void:
	state = s
	hp.put(float(s.hp) / u.max_hp, now)
	if en: en.put(s.energy / 100.0, now)
	if res: res.put(float(s.resolve) / u.max_resolve, now)
	if s.hp <= 0 and now: die()
	sprite.set_process(dead or not has("freeze"))
	if not dead: sprite.modulate = _tint()
	var key := str(s.status)
	if key == _icons_key: return
	_icons_key = key
	for c in icons.get_children(): c.queue_free()
	var x := 0.0
	for e in s.status:
		if e[0] == "steadfast": continue
		var i := Sprite2D.new()
		i.texture = Db.tex("icons/st_" + e[0])
		i.centered = false
		i.scale = Vector2.ONE * 22.3 / i.texture.get_width()
		i.position = Vector2(x, 0)
		icons.add_child(i)
		var n := UI.label(str(e[1]), 13, Color.WHITE, false, 5)
		n.position = Vector2(x + 13, 8)
		icons.add_child(n)
		if e[2] > 1:
			var k := UI.label("x%d" % e[2], 12, UI.GOLD, false, 5)
			k.position = Vector2(x, -7)
			icons.add_child(k)
		x += 26
