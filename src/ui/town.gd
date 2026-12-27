extends Control
## Kanedera plaza: tap to walk, tap people to talk, cross the bridge to go adventuring.
const NPC := {"suzune": Vector2(1090, 400), "daigo": Vector2(720, 640), "shiori": Vector2(1560, 430), "akane": Vector2(1940, 850), "rin": Vector2(330, 800)}
const BRIDGE := Vector2(1840, 400)
const SOLID := [[Vector2(930, 335), 210.0], [Vector2(230, 700), 60.0], [Vector2(2130, 800), 60.0], [Vector2(1290, 1010), 40.0], [Vector2(730, 860), 40.0], [Vector2(1720, 640), 40.0]]
## Everything that has nothing to do with fighting lives top left, under the currencies: picture, name, page. New ones go into this list.
const TABS := [["events", "Events", "events"], ["recruit", "Recruit", "recruit"], ["shop", "Shop", "shop"]]
const FIGHT := [["fighters", "Fighters", "fighter"], ["blades", "Blades", "blades"], ["pets", "Pets", "companions"], ["formation", "Formation", "team"], ["trials", "Trials", "trials"], ["adventure", "Adventure", "map"]]
var args := {}
var tabs: HBoxContainer
var fold: Button
var world: Node2D
var people := {}
var hero: UnitSprite
var goal := Vector2.INF
var on_arrive := Callable()
var back_view := false
var _mark: Sprite2D
static var last_pos := Vector2(1180, 640)

func _ready() -> void:
	Sound.music("town")
	world = Node2D.new()
	add_child(world)
	_sprite("bg/town_ground", Vector2.ZERO, world, false).scale = Vector2.ONE / 1.6
	_mark = _sprite("fx/ground", Vector2.ZERO, world, true)
	_mark.modulate = Color(1, 0.85, 0.5, 0)
	var ys := Node2D.new()
	ys.y_sort_enabled = true
	world.add_child(ys)
	for p in [["hall", 480, 480, 1.0], ["pavilion", 930, 380, 0.85], ["bridge", 1860, 430, 0.95], ["maple", 230, 720, 1.0], ["maple", 2130, 820, 1.0], ["pine", 90, 1180, 1.0], ["pine", 2320, 1230, 1.05], ["lamp", 1290, 1020, 1.0], ["lamp", 730, 870, 1.0], ["lamp", 1720, 650, 1.0], ["bush", 170, 1010, 0.8], ["bush", 2200, 1080, 0.8], ["maple", 1290, 150, 0.8]]:
		var t := Db.tex("bg/" + p[0])
		var s := Sprite2D.new()
		s.texture = t
		s.centered = false
		s.offset = Vector2(-t.get_width() / 2.0, -t.get_height() * 0.94)
		s.scale = Vector2(p[3], p[3]) / 2.0 # painted at double size
		s.position = Vector2(p[1], p[2])
		ys.add_child(s)
	var gate := UI.label("To the road", 22, UI.GOLD, true, 8)
	gate.position = BRIDGE + Vector2(-60, 40)
	world.add_child(gate)
	hero = _person("toma", last_pos, ys)
	for id in NPC:
		if Game.s.heroes.has(id):
			people[id] = _person(id, NPC[id], ys)
			people[id].flip = last_pos.x < NPC[id].x
			var n := UI.label(Db.unit_name(id).get_slice(" ", 0), 20, Color("ffe9b8"), false, 7)
			n.position = Vector2(-60, -222)
			n.size.x = 120
			UI.center(n)
			people[id].add_child(n)
			n.scale = Vector2.ONE / people[id].scale.x
			n.position = Vector2(-60, -218) / people[id].scale.x
	var lf := CPUParticles2D.new()
	lf.texture = Db.tex("fx/petal")
	lf.amount = 46
	lf.lifetime = 9.0
	lf.preprocess = 9.0
	lf.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	lf.emission_rect_extents = Vector2(1300, 60)
	lf.position = Vector2(1300, -60)
	lf.direction = Vector2(-0.4, 1)
	lf.gravity = Vector2(-6, 6)
	lf.initial_velocity_min = 80
	lf.initial_velocity_max = 150
	lf.angular_velocity_min = -120
	lf.angular_velocity_max = 160
	lf.angle_max = 360
	lf.scale_amount_min = 0.2 / Fx.SHARP
	lf.scale_amount_max = 0.45 / Fx.SHARP
	lf.color = Color("e8743a")
	world.add_child(lf)
	_hud()
	_camera(1.0)
	if Events.can_claim() and not Game.s.cleared.is_empty(): _daily.call_deferred()

## The first visit of the day opens the login page; claiming stays one tap.
func _daily() -> void:
	if Nav.screen == self and Nav.overlays.is_empty() and not Game.has_meta("greeted"):
		Game.set_meta("greeted", true)
		Nav.go("ui/events", {"tab": "login"})

func _sprite(path: String, pos: Vector2, parent: Node, mid: bool) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Db.tex(path)
	s.centered = mid
	s.position = pos
	parent.add_child(s)
	return s

func _person(id: String, pos: Vector2, parent: Node) -> UnitSprite:
	var u := UnitSprite.new(Game.look(id) if id == Game.HERO else id, "field")
	u.position = pos
	u.scale = Vector2(0.62, 0.62) * u.fit()
	u.play("idle_f", 4.0)
	parent.add_child(u)
	return u

func _hud() -> void:
	var m := UI.safe(self, 14)
	var v := UI.vbox(8)
	v.mouse_filter = MOUSE_FILTER_IGNORE
	m.add_child(v)
	var top := UI.hbox(10)
	top.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_child(top)
	var id := UI.panel("dark", 10)
	id.get_theme_stylebox("panel").set_content_margin(SIDE_RIGHT, 20)
	var h := UI.hbox(12)
	h.add_child(UI.card("toma", 82, "", func(): Nav.go("ui/fighter", {"id": "toma"})))
	var nv := UI.vbox(0)
	nv.add_child(UI.label("Toma Hibiki", 22, UI.GOLD, true))
	nv.add_child(UI.label("Lv %d" % int(Game.s.heroes.toma.lv), 19))
	nv.add_child(UI.label("Team power %s" % UI.commas(Game.team_power()), 19, UI.DIM))
	h.add_child(nv)
	id.add_child(h)
	id.size_flags_vertical = SIZE_SHRINK_BEGIN
	top.add_child(id)
	var mid := UI.vbox(6)
	mid.mouse_filter = MOUSE_FILTER_IGNORE
	top.add_child(mid)
	var money := UI.wallet(["gold", "coins", "marks"])
	money.size_flags_horizontal = SIZE_SHRINK_BEGIN
	mid.add_child(money)
	mid.add_child(_tabs())
	top.add_child(UI.gap())
	var right := UI.vbox(8)
	right.mouse_filter = MOUSE_FILTER_IGNORE
	top.add_child(right)
	var gear := UI.icon_button("icons/gear", "", func(): Nav.open(load("res://src/ui/settings.gd").new()), 52)
	gear.size_flags_horizontal = SIZE_SHRINK_END
	gear.custom_minimum_size.y = 56
	right.add_child(gear)
	var st := Game.next_stage()
	var q := UI.button("", func(): Nav.go("ui/map"), "dark", 19, Vector2(310, 78))
	q.size_flags_horizontal = SIZE_SHRINK_END
	q.text = "Main story\n%s  %s" % [st.id, st.name] if not st.is_empty() else "Chapter 1 complete\nReplay any battle"
	q.alignment = HORIZONTAL_ALIGNMENT_LEFT
	for s in ["normal", "hover", "pressed"]:
		var b := UI.box("dark", 10)
		b.content_margin_left = 24
		q.add_theme_stylebox_override(s, b)
	right.add_child(q)
	v.add_child(UI.gap())
	var bot := UI.hbox(2)
	bot.mouse_filter = MOUSE_FILTER_IGNORE
	bot.alignment = BoxContainer.ALIGNMENT_END
	for x in FIGHT:
		var b := UI.icon_button("places/go_" + x[0], x[1], func(): Nav.go("ui/" + x[2]), 124 if x[0] == "adventure" else 104)
		b.size_flags_vertical = SIZE_SHRINK_END
		bot.add_child(b)
	v.add_child(bot)

## The row of tabs, and the arrow that folds it away. The choice is remembered.
func _tabs() -> Control:
	var row := UI.hbox(0)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	tabs = UI.hbox(0)
	tabs.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_child(tabs)
	for x in TABS:
		var b := UI.icon_button("places/go_" + x[0], x[1], func(): Nav.go("ui/" + x[2]), 78)
		tabs.add_child(b)
		if x[0] == "events" and Events.waiting(): b.add_child(_dot(Vector2(70, 8)))
	fold = Button.new()
	fold.custom_minimum_size = Vector2(52, 78)
	fold.set_meta("word", "fold tabs")
	for s in ["normal", "hover", "pressed", "focus"]: fold.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	fold.draw.connect(func():
		var m := Vector2(27, 39)
		fold.draw_circle(m, 19, Color(0.07, 0.04, 0.1, 0.92), true, -1, true)
		fold.draw_arc(m, 19, 0, TAU, 48, Color("d8a94a"), 2.5, true)
		var d := -1.0 if tabs.visible else 1.0
		fold.draw_polyline([m + Vector2(-4 * d, -8), m + Vector2(4.5 * d, 0), m + Vector2(-4 * d, 8)], Color("ffe2a0"), 3.5, true)
		if not tabs.visible and Events.waiting(): fold.draw_circle(m + Vector2(15, -15), 6.5, Color("ff5a3c"), true, -1, true))
	UI.press(fold, func(): _fold(not bool(Game.setting("tabs"))))
	row.add_child(fold)
	tabs.visible = bool(Game.setting("tabs"))
	return row

## After the settings window, which can also show or hide them.
func show_tabs() -> void:
	if tabs.visible != bool(Game.setting("tabs")): _fold(bool(Game.setting("tabs")))

func _dot(at: Vector2) -> Control:
	var c := Control.new()
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.position = at
	c.draw.connect(func():
		c.draw_circle(Vector2.ZERO, 8.5, Color(0.1, 0.02, 0.05), true, -1, true)
		c.draw_circle(Vector2.ZERO, 6.5, Color("ff5a3c"), true, -1, true))
	return c

func _fold(open: bool) -> void:
	Game.set_setting("tabs", open)
	Sound.sfx("open" if open else "back")
	tabs.visible = true
	var t := create_tween().set_parallel()
	for i in tabs.get_child_count():
		var b: Control = tabs.get_child(i)
		var wait := i * 0.04 if open else (tabs.get_child_count() - 1 - i) * 0.03
		b.pivot_offset = Vector2(0, 39)
		if open:
			b.scale = Vector2(0.4, 0.4)
			b.modulate.a = 0.0
		t.tween_property(b, "scale", Vector2.ONE if open else Vector2(0.4, 0.4), 0.18).set_delay(wait).set_trans(Tween.TRANS_BACK if open else Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(b, "modulate:a", 1.0 if open else 0.0, 0.14).set_delay(wait)
	t.chain().tween_callback(func():
		tabs.visible = open
		fold.queue_redraw())
	fold.queue_redraw()

static func walkable(p: Vector2) -> bool:
	if p.x < 60 or p.x > 2340 or p.y > 1310: return false
	if p.x < 1000 and p.y < 510: return p.x > 780 and p.y > 420 and p.x < 1000
	if p.y < 250: return false
	if p.x > 1340 and p.y < 235 + (p.x - 1340) * 0.392: return false
	for s in SOLID:
		var d: Vector2 = p - s[0]
		if Vector2(d.x, d.y * 2.2).length() < s[1]: return false
	return true

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	var p: Vector2 = (e.position - world.position) / world.scale
	on_arrive = Callable()
	for id in people:
		if Rect2(NPC[id] + Vector2(-55, -215), Vector2(110, 230)).has_point(p):
			goal = NPC[id] + Vector2(-95 if hero.position.x < NPC[id].x else 95, 26)
			on_arrive = _talk.bind(id)
			return
	if Rect2(BRIDGE + Vector2(-240, -330), Vector2(500, 420)).has_point(p):
		goal = Vector2(1770, 470)
		on_arrive = func(): Nav.go("ui/map")
		return
	goal = p
	_mark.position = p
	_mark.scale = Vector2(0.45, 0.45) / Fx.SHARP
	var t := create_tween()
	t.tween_property(_mark, "modulate:a", 0.9, 0.05)
	t.tween_property(_mark, "modulate:a", 0.0, 0.5)

func _process(dt: float) -> void:
	if goal != Vector2.INF and Nav.overlays.is_empty():
		var d := goal - hero.position
		var step := d.normalized() * minf(330.0 * dt, d.length())
		step.y *= 0.8
		var ok := false
		for s in [step, Vector2(step.x, 0), Vector2(0, step.y)]:
			if s.length() > 0.0001 and walkable(hero.position + s):
				hero.position += s
				ok = true
				break
		if absf(d.x) > 6: hero.flip = d.x < 0
		back_view = d.y < -absf(d.x) * 0.35
		if d.length() < 7 or not ok: _arrive(d.length())
		else: hero.play("walk_b" if back_view else "walk_f", 12.0)
	last_pos = hero.position
	_camera(1.0 - exp(-dt * 6.0))

func _arrive(left: float) -> void:
	goal = Vector2.INF
	hero.play("idle_b" if back_view else "idle_f", 4.0)
	hero.queue_redraw()
	var cb := on_arrive
	on_arrive = Callable()
	if cb.is_valid() and left < 160: cb.call()

func _camera(k: float) -> void:
	var z := maxf(1.0, maxf(size.x / 2400.0, size.y / 1350.0))
	world.scale = Vector2(z, z)
	var want := size / 2 - (hero.position + Vector2(0, -80)) * z
	want = want.clamp(size - Vector2(2400, 1350) * z, Vector2.ZERO)
	world.position = want if k >= 1.0 else world.position.lerp(want, k)

func _talk(id: String) -> void:
	people[id].flip = hero.position.x < people[id].position.x
	people[id].queue_redraw()
	var l: Array = Db.heroes[id].lines
	var out := [[id, l[randi() % l.size()]]]
	var st := Game.next_stage()
	if id == "suzune":
		out.append([id, "The road is open to %s. I will ring for you when you leave." % st.name if not st.is_empty() else "All the names are home, for now. Thank you, Toma."])
	Nav.open(Dialogue.new(out))

func on_back() -> void:
	UI.confirm("Return to the title screen?", "Your progress is saved.", "Return", func(): Game.save(); Nav.go("ui/title"))
