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
	_aura = Vfx.shade("aura", {"col": Db.tint(u), "seed": randf(), "power": 0.0})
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
		r.material.set_shader_parameter("power", 0.0 if dead else (0.85 + flare * 0.5) * _calm)
	aura.position = Vector2(-aura.size.x / 2, sprite.position.y - base_y - aura.size.y + 16)

func chest() -> Vector2: return (position if pulled else home) + Vector2(0, -tall * 0.52)

func area() -> Rect2: return Rect2(home + Vector2(-52 * maxf(1, u.scale), -tall - 30), Vector2(104 * maxf(1, u.scale), tall + 50))

func has(id: String) -> bool: return state.status.any(func(s): return s[0] == id)

func idle() -> void:
	guarding = false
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
	thrown = false
	guarding = false
	ghosting = false
	sprite.position = Vector2(0, base_y)
	sprite.rotation = 0.0
	aura.visible = _burns
	sprite.scale = Vector2(_own, _own) # face the enemy again after striking from behind
	hud.modulate.a = 1.0

func settle() -> void:
	_stop()
	pulled = false
	z_index = 0
	sprite.trailing = false
	position = home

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

## Impact: a short freeze with a shiver, then a slide back and recovery. force 0.5 light, 1 normal, 2 heavy.
func hurt(dir: float, force := 1.0) -> void:
	flash()
	if dead or thrown: return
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
	var back := home + Vector2(34 * force * dir * solid, 0)
	_mv.tween_property(self, "position", back, 0.13).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if force >= 2 and solid == 1.0: _mv.parallel().tween_method(func(k: float): sprite.position.y = base_y - sin(k * PI) * 52, 0.0, 1.0, 0.3)
	_mv.tween_property(self, "position", home, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_mv.tween_callback(idle)

var thrown := false # driven back by a great blow; nothing else moves them until they are up again
var guarding := false
var _pose: Tween

## Shows pictures of the guard one after another: [picture, seconds], ...
func _poses(list: Array, after := Callable()) -> void:
	if _pose: _pose.kill()
	_pose = sprite.create_tween()
	for q in list:
		_pose.tween_callback(sprite.hold.bind(q[0]))
		_pose.tween_interval(q[1])
	if after.is_valid(): _pose.tween_callback(after)

## The weapon goes up; they wait for what is coming.
func guard() -> void:
	if dead or thrown or guarding: return
	guarding = true
	sprite.trailing = false
	if sprite.guards(): _poses([[0, 0.06], [1, 0.07], [2, 0.01]])
	else: sprite.play("hurt", 5.0, false)

func lower() -> void:
	if not guarding: return
	guarding = false
	if dead: return
	if sprite.guards(): _poses([[1, 0.08], [0, 0.08]], idle)
	else: idle()

## Where the raised weapon is.
func shield() -> Vector2: return position + (sprite.point(0).lerp(sprite.point(2), 0.45) if sprite.guards() else Vector2(0, -tall * 0.75))

## A blow on the guard: the arms give, the feet slide back over the ground, and they push up against it again. way: where it pushes. k 0..1.
func block(way: float, k: float) -> void:
	if dead or thrown: return
	guarding = true
	var at := position
	var tint := sprite.modulate
	_stop()
	guarding = true
	position = at
	sprite.modulate = tint.lerp(Color(1.5, 1.45, 1.6), 0.6)
	sprite.create_tween().tween_property(sprite, "modulate", _tint(), 0.18)
	if sprite.guards(): _poses([[3, 0.03], [4, 0.07 + 0.08 * k], [5, 0.06], [2, 0.01]] if k > 0.4 else [[3, 0.09], [5, 0.05], [2, 0.01]])
	else: sprite.play("hurt", 10.0, false)
	var to := Vector2(home.x + clampf(at.x - home.x + way * (8.0 + 26.0 * k), -72.0, 72.0), home.y)
	_mv = create_tween()
	_mv.tween_property(self, "position", to, 0.16 + 0.08 * k).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

## Too much to hold: driven back across the ground behind the guard until it breaks, down on one knee, a breath, and back into line on foot.
## Takes about 1.3 s. each: called while they slide, for the dust under their heels.
func driven(way: float, far: float, each := Callable()) -> void:
	if dead: return
	var at := position
	_stop()
	thrown = true
	position = at
	flash()
	if sprite.guards(): _poses([[3, 0.03], [4, 0.40]])
	else: sprite.play("hurt", 5.0, false)
	var to := home + Vector2(way * far, 0)
	_mv = create_tween()
	_mv.tween_method(func(k: float):
		position = at.lerp(to, 1.0 - pow(1.0 - k, 2.6))
		sprite.rotation = way * 0.05 * (1.0 - k)
		if each.is_valid(): each.call(k), 0.0, 1.0, 0.44)
	_mv.tween_callback(func(): if not dead: sprite.play("defeat", 15.0, false, 4)) # the knee goes
	_mv.tween_interval(0.42)
	_mv.tween_callback(func():
		if dead: return
		if sprite.guards(): _poses([[1, 0.12], [0, 0.10]], idle)
		else: idle())
	_mv.tween_interval(0.14)
	_mv.tween_property(self, "position", home, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_mv.tween_callback(func(): thrown = false)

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
	dead = true
	if _pose: _pose.kill()
	sprite.trailing = false
	ghosting = false
	sprite.set_process(true)
	sprite.play("defeat", 12.0, false)
	var t := create_tween()
	t.tween_interval(0.62)
	t.tween_property(self, "modulate:a", 0.0, 0.45)
	t.parallel().tween_property(hud, "modulate:a", 0.0, 0.4)

func revive() -> void:
	dead = false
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
