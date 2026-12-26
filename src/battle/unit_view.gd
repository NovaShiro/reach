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
var _icons_key := ""

func _init(card: Dictionary, bars: Node2D) -> void:
	u = card
	ring = Sprite2D.new()
	ring.texture = Db.tex("fx/ground")
	ring.modulate = Color("5ac8ff") if u.side == 0 else Color("ff5a4a")
	ring.modulate.a = 0.55
	ring.scale = Vector2(0.44, 0.44) * maxf(1.0, u.scale * 0.95)
	add_child(ring)
	sprite = UnitSprite.new(u.id)
	add_child(sprite)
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
	l.position = Vector2(-90, -23)
	l.size.x = 180
	hud.add_child(l)
	icons = Node2D.new()
	icons.position = Vector2(-w / 2, 20)
	hud.add_child(icons)
	sprite.play("idle", 9.0)
	sprite._t = randf() * 8
	show_state(u.s, true)

func place(p: Vector2, sc: float) -> void:
	home = p
	position = p
	var wraith: bool = u.id in ["hushling", "emberling", "chanter"]
	var s: float = sc * u.scale * (220.0 / 254.0 if wraith else 1.0) * (220.0 / 156.0 if u.id == "gong" else 1.0)
	sprite.scale = Vector2(s, s)
	if u.id == "gong": sprite.position.y = 34
	tall = float(sprite.sheet.py) * s if wraith or u.id in ["gong", "cairn"] else 1.78 * float(sprite.sheet.ppm) * s

func _process(_d: float) -> void:
	var p := position + Vector2(0, -tall - 34)
	hud.position = Vector2(p.x, maxf(p.y, 92.0))

func chest() -> Vector2: return home + Vector2(0, -tall * 0.52)

func area() -> Rect2: return Rect2(home + Vector2(-52 * maxf(1, u.scale), -tall - 30), Vector2(104 * maxf(1, u.scale), tall + 50))

func has(id: String) -> bool: return state.status.any(func(s): return s[0] == id)

func idle() -> void:
	if not dead: sprite.play("idle", 9.0)

func flash() -> void:
	sprite.modulate = Color(3, 2.6, 2.6)
	sprite.create_tween().tween_property(sprite, "modulate", _tint(), 0.25)

func _tint() -> Color:
	return Color(0.6, 0.88, 1.25) if has("freeze") else Color.WHITE

func hurt(dir: float) -> void:
	flash()
	if dead: return
	sprite.play("hurt", 8.0, false)
	var t := create_tween()
	t.tween_property(self, "position", home + Vector2(16 * dir, 0), 0.05)
	t.tween_property(self, "position", home, 0.22)
	t.tween_callback(idle)

func die() -> void:
	if dead: return
	dead = true
	sprite.set_process(true)
	sprite.play("defeat", 6.0, false)
	var t := create_tween()
	t.tween_interval(0.35)
	t.tween_property(self, "modulate:a", 0.0, 0.5)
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
		i.scale = Vector2(0.31, 0.31)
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
