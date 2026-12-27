extends Place
## Formation: drag partners from the left into the slots, or tap one to read about them.
## Three Support and three Assault places and one Vanguard: Toma and up to five partners.
const PER_PAGE := 8
const ORDER := [2, 1, 0] # columns from left to right: the Vanguard stands nearest the enemy
var args := {} # optional: run = the battle being prepared for
var pick := ""
var leaf := 0 # which page of the roster is open
var _grid: GridContainer
var _pages: Label
var _mid: Control
var _right: Control
var slots := {} # Vector2i(row, lane) -> Slot
var cards := {} # id -> Card

## A roster portrait. Tap to read, drag to place.
class Card extends VBoxContainer:
	var id := ""
	var b: Button
	func _init(id_: String, page_: Control) -> void:
		id = id_
		add_theme_constant_override("separation", -2)
		var own: Dictionary = Game.s.heroes[id]
		b = UI.card(id, 100, "Lv %d" % int(own.lv), func(): page_.info(id), id == page_.pick)
		b.set_drag_forwarding(func(_p): return Card.drag(b, id), Callable(), Callable())
		add_child(b)
		if Game.in_team(id):
			var t := ColorRect.new()
			t.color = Color(0.62, 0.1, 0.08, 0.92)
			t.size = Vector2(66, 18)
			t.position = Vector2(26, 8)
			t.mouse_filter = MOUSE_FILTER_IGNORE
			b.add_child(t)
			var l := UI.center(UI.label("Hero" if id == Game.HERO else "In battle", 13, Color("ffe9b8"), false, 4))
			l.size = t.size
			t.add_child(l)
		add_child(UI.center(UI.label(Db.CLASS_NAME[Db.heroes[id]["class"]], 14, UI.DIM)))
	static func drag(from: Control, hero: String) -> Variant:
		var hold := Control.new()
		hold.z_index = 50
		var c := UI.card(hero, 92)
		c.modulate.a = 0.9
		c.position = Vector2(-46, -46)
		hold.add_child(c)
		from.set_drag_preview(hold)
		Sound.sfx("tap")
		return {"hero": hero}

## One place on the field.
class Slot extends Control:
	var row := 0
	var lane := 0
	var page_: Control
	var over := false
	func _init(r: int, l: int, p: Control) -> void:
		row = r
		lane = l
		page_ = p
		size = Vector2(250, 138)
		mouse_exited.connect(func(): over = false; queue_redraw())
	func _draw() -> void:
		var fits: bool = page_.pick != "" and int(FormationManager.CLASS_ROW[Db.heroes[page_.pick]["class"]]) == row
		var c := Vector2(size.x / 2, size.y - 26)
		var col: Color = [Color("ff6a62"), Color("ffb050"), Color("64b0ff")][row]
		var lit := fits or over
		for k in 3:
			var pts := PackedVector2Array()
			for i in 48: pts.append(c + Vector2(cos(i * TAU / 48) * (84 - k * 13), sin(i * TAU / 48) * (25 - k * 4)))
			draw_colored_polygon(pts, Color(col, 0.10 + (0.12 if over else 0.0)))
			pts.append(pts[0])
			if k < 2: draw_polyline(pts, Color(Color("ffe9a0") if lit else col, [0.95, 0.4][k]), 3.0 if lit and k == 0 else 1.8, true)
		for i in 12:
			var a := i * TAU / 12
			draw_line(c + Vector2(cos(a) * 71, sin(a) * 21), c + Vector2(cos(a) * 84, sin(a) * 25), Color(col, 0.7), 1.5, true)
	func _get_drag_data(_p: Vector2) -> Variant:
		var id := Game.at(row, lane)
		return null if id == "" else Card.drag(self, id)
	func _can_drop_data(_p: Vector2, d: Variant) -> bool:
		over = d is Dictionary and d.has("hero")
		queue_redraw()
		return over
	func _drop_data(_p: Vector2, d: Variant) -> void:
		over = false
		page_.place(d.hero, row, lane)
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not get_viewport().gui_is_dragging():
			var id := Game.at(row, lane)
			if id != "":
				Sound.sfx("tap")
				page_.info(id)
			elif page_.pick != "" and not Game.in_team(page_.pick): page_.place(page_.pick, row, lane)

func _ready() -> void:
	open("places/war")
	pick = Game.s.team[0].id
	_t("Formation", 24, 10, 260, 40, UI.GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	if args.has("run"):
		page.add_child(Kit.button("Enemy", Vector2(236, 14), Vector2(110, 52), _enemy, "dark", 19))
		page.add_child(Kit.button("Fight", Vector2(356, 10), Vector2(164, 60), func(): Nav.go("battle/battle", {"run": args.run}), "red", 26))
	page.add_child(Kit.button("Teamwork", Vector2(1294, 14), Vector2(138, 50), _teamwork, "dark", 18))
	page.add_child(Kit.button("?", Vector2(1442, 14), Vector2(56, 50), _help, "dark", 24))
	corner([], on_back)
	# the fighters stand first, so the sheets at the sides stay on top
	_mid = Control.new()
	_mid.mouse_filter = MOUSE_FILTER_IGNORE
	page.add_child(_mid)
	# left: everyone you have
	var lp := _sheet(16, 82, 262, 624)
	lp.set_drag_forwarding(Callable(), func(_p, d): return d is Dictionary and d.has("hero") and Game.in_team(d.hero), func(_p, d): take_out(d.hero))
	_t("Drag partners into place", 16, 88, 262, 16, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.position = Vector2(19, 34)
	_grid.add_theme_constant_override("h_separation", 24)
	_grid.add_theme_constant_override("v_separation", 6)
	lp.add_child(_grid) # inside the sheet, so a fighter can be dropped anywhere on it
	page.add_child(Kit.button("<", Vector2(34, 652), Vector2(62, 44), func(): _turn(-1), "dark", 22))
	page.add_child(Kit.button(">", Vector2(198, 652), Vector2(62, 44), func(): _turn(1), "dark", 22))
	_pages = _t("", 96, 658, 102, 19, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	# right: the fighter you picked
	_sheet(1290, 82, 294, 624)
	_right = Control.new()
	_right.position = Vector2(1290, 82)
	_right.mouse_filter = MOUSE_FILTER_IGNORE
	page.add_child(_right)
	fill()

## Your fighters, the ones in battle first, then the strongest.
func roster() -> Array:
	var ids: Array = Game.s.heroes.keys()
	var pw := {}
	for id in ids: pw[id] = Game.power(id) + (1000000 if Game.in_team(id) else 0)
	ids.sort_custom(func(a, b): return pw[a] > pw[b])
	return ids

func _turn(n: int) -> void:
	leaf = posmod(leaf + n, _count())
	fill()

func _count() -> int: return ceili(Game.s.heroes.size() / float(PER_PAGE))

func _clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

## Who acts first in round 1, worked out by the real engine.
func turn_order() -> Dictionary:
	var foes: Array = Game.foes(args.run.fights[0]) if args.has("run") and not args.run.fights.is_empty() else []
	var b := CombatManager.new().setup({"team": Game.battle_team(), "foes": foes, "seed": 1}, Db.combat)
	b.round_n = 1
	var out := {}
	for i in InitiativeManager.order(b): if b.units[i].side == 0: out[b.units[i].id] = out.size() + 1
	return out

func fill() -> void:
	_clear(_grid)
	cards.clear()
	leaf = mini(leaf, _count() - 1)
	for id in roster().slice(leaf * PER_PAGE, (leaf + 1) * PER_PAGE):
		var c := Card.new(id, self)
		cards[id] = c
		_grid.add_child(c)
	_pages.text = "%d / %d" % [leaf + 1, _count()]
	_field()
	_show()

func _field() -> void:
	_clear(_mid)
	slots.clear()
	var bl := _blade_slot()
	bl.position = Vector2(548, 14)
	_mid.add_child(bl)
	_mid.add_child(Kit.text("Battle Power", Vector2(772, 8), Vector2(200, 24), 17, UI.DIM, HORIZONTAL_ALIGNMENT_LEFT, Color("14060c"), false))
	_mid.add_child(Kit.text(UI.commas(Game.team_power()), Vector2(772, 28), Vector2(200, 44), 34, UI.GOLD, HORIZONTAL_ALIGNMENT_LEFT, Color("14060c"), true, 8))
	_mid.add_child(Kit.button("Recommended", Vector2(966, 14), Vector2(168, 50), _recommend, "gold", 18))
	var order := turn_order()
	for lane in 3: # from the back to the front, so nearer fighters stand before farther ones
		for row in ORDER:
			if row == 0 and lane != 1: continue
			var foot: float = [370.0, 510.0, 652.0][lane]
			var x: float = [1108.0, 780.0, 452.0][row]
			x += (x - 780) * 0.12 * (foot - 236) / 524
			var s := Slot.new(row, lane, self)
			s.position = Vector2(x - 125, foot - 112)
			slots[Vector2i(row, lane)] = s
			_mid.add_child(s)
			_place_unit(s, order)
	for row in 3:
		var x: float = [1108.0, 780.0, 452.0][row]
		_mid.add_child(Kit.text(Db.formation.rows[row].name, Vector2(x - 90, 126), Vector2(180, 40), 27, Color("fff0d0"), HORIZONTAL_ALIGNMENT_CENTER, Color("14060c"), true, 9))
		x += (x - 780) * 0.12
		_mid.add_child(Kit.text(["-12% damage taken", "+12% damage", "+15% healing, +6 Resonance"][row], Vector2(x - 160, 684), Vector2(320, 24), 16, UI.GOOD, HORIZONTAL_ALIGNMENT_CENTER, Color("0c060c"), false, 7))

## The spirit blade you carry. It has no place on the field, so it sits above it.
func _blade_slot() -> Button:
	Spirits.own()
	var id: String = Game.s.blade
	var b := Kit.press(Vector2(208, 52), Vector2.ZERO, func(): Nav.go("ui/blades", {"back": "ui/team"}))
	var p := UI.rect(Db.tex("blades/%s_card" % id), Vector2(104, 52), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	b.add_child(p)
	b.add_child(Kit.text(Spirits.blade(id).name, Vector2(108, 2), Vector2(100, 26), 17, SpiritPic.GLOW[id].lightened(0.4)))
	b.add_child(Kit.text("Blade Lv %d" % int(Game.s.blades[id].lv), Vector2(108, 26), Vector2(100, 22), 14, UI.DIM, HORIZONTAL_ALIGNMENT_LEFT, Color("14060c"), false, 4))
	return b

func _place_unit(s: Slot, order: Dictionary) -> void:
	var id := Game.at(s.row, s.lane)
	if id == "": return
	var u := UnitSprite.new(Game.look(id))
	u.play("idle")
	var bolts := [Storm.half(true, 0.8, Game.look(id)), Storm.half(false, 0.8, Game.look(id))] if Storm.on(id) else []
	if not bolts.is_empty(): s.add_child(bolts[0])
	s.add_child(u)
	if not bolts.is_empty(): s.add_child(bolts[1])
	var n := UI.label(str(order.get(id, "")), 19, Color("fff4cc"), true, 7)
	s.add_child(n)
	var nm := UI.center(UI.label(Db.unit_name(id).get_slice(" ", 0), 14, Color.WHITE, false, 5))
	s.add_child(nm)
	var star := UI.label("★", 17, Color("ffd24a"), false, 6)
	star.visible = int(FormationManager.CLASS_ROW[Db.heroes[id]["class"]]) == s.row
	s.add_child(star)
	u.scale = Vector2.ONE * [0.34, 0.37, 0.4][s.lane] * u.fit()
	u.position = Vector2(125, 114)
	for r in bolts: Storm.fit(r, u.position, 1.78 * float(u.sheet.ppm) * u.scale.y)
	n.position = Vector2(26, 92)
	star.position = Vector2(206, 94)
	nm.position = Vector2(45, 121)
	nm.size.x = 160
	for l in [n, nm, star]: l.z_index = 1 # above the fighters standing nearer

func _show() -> void:
	_clear(_right)
	var d: Dictionary = Db.heroes[pick]
	var box := Control.new()
	box.position = Vector2(6, 40)
	box.size = Vector2(282, 440)
	box.clip_contents = true
	box.mouse_filter = MOUSE_FILTER_IGNORE
	_right.add_child(box)
	var rays := UI.pic("fx/rays", Vector2.ZERO)
	rays.modulate = Color(Db.tint(d), 0.5)
	box.add_child(rays)
	UI.full(rays)
	var art := UI.pic("units/%s_full" % Game.look(pick), Vector2.ZERO)
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	box.add_child(art)
	art.position = Vector2(-79, 0)
	art.size = Vector2(440, 440)
	if Storm.on(pick): Storm.wrap(box, art, 0.9, Game.look(pick))
	_right.add_child(Kit.text("Toma + Partners %d/%d" % [Game.partners(), Game.PARTNERS], Vector2(0, 6), Vector2(294, 30), 19, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	_right.add_child(Kit.fitted(Kit.text(d.name, Vector2(8, 482), Vector2(278, 38), 27, Color("fff0cc"), HORIZONTAL_ALIGNMENT_CENTER), 270))
	_right.add_child(Kit.text("%s   %s   Lv %d" % [UI.RARITY_NAME[int(d.rarity)], Db.CLASS_NAME[d["class"]], int(Game.s.heroes[pick].lv)], Vector2(8, 518), Vector2(278, 26), 17, UI.RARITY[int(d.rarity)], HORIZONTAL_ALIGNMENT_CENTER, Color("14060c"), false))
	var on := Game.in_team(pick)
	var fixed: bool = pick == Game.HERO and on
	var b := Kit.button("Always in battle" if fixed else "Take Out" if on else "Put In", Vector2(20, 556), Vector2(254, 52), func(): if on: take_out(pick) else: put_in(pick), "grey" if fixed else "dark" if on else "gold", 21)
	b.disabled = fixed
	_right.add_child(b)

## The card with everything about one fighter.
func info(id: String) -> void:
	pick = id
	fill()
	var d: Dictionary = Db.heroes[id]
	var t := Game.stats(id)
	var o := UI.overlay(820)
	var v: VBoxContainer = o.get_meta("body")
	v.add_theme_constant_override("separation", 8)
	var h := UI.hbox(18)
	v.add_child(h)
	h.add_child(UI.card(id, 132, "Lv %d" % int(Game.s.heroes[id].lv)))
	var a := UI.vbox(1)
	a.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(a)
	a.add_child(UI.label(d.name, 28, UI.GOLD, true))
	var place := "Not in battle"
	for x in Game.s.team: if x.id == id: place = "%s column" % Db.formation.rows[int(x.col)].name
	a.add_child(UI.label("%s   %s   %s" % [UI.RARITY_NAME[int(d.rarity)], Db.CLASS_NAME[d["class"]], place], 18, UI.RARITY[int(d.rarity)]))
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 12)
	for k in [["Health", "hp"], ["Speed", "spd"], ["Damage rate", "critdmg"], ["Phys. Attack", "patk"], ["Phys. Defence", "pdef"], ["Crit Chance", "crit"], ["Spirit Attack", "satk"], ["Spirit Defence", "sdef"], ["Evasion", "eva"]]:
		g.add_child(UI.label(k[0], 16, UI.DIM))
		g.add_child(UI.label(UI.stat_text(k[1], t[k[1]]), 18))
	a.add_child(g)
	for p in d.passives: v.add_child(UI.para("%s (passive): %s" % [Db.passives[p].name, Db.passives[p].desc], 17))
	var big := Game.skill_now(id, d.skills[-1])
	v.add_child(UI.para("%s (big skill): %s" % [Db.skills[big].name, Db.skills[big].desc], 17, UI.GOLD))
	var mates := Synergy.partners(id, Game.s.heroes.keys()).slice(0, 2)
	for f in mates: v.add_child(UI.para("With %s: %s" % [Db.unit_name(f.id).get_slice(" ", 0), f.links[0].text], 16, UI.GOOD))
	var b := UI.hbox(12)
	b.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_child(UI.button("Close", func(): Nav.close(o), "dark", 20, Vector2(150, 56)))
	if id == Game.HERO: b.add_child(UI.button("Fighter Page", func(): Nav.close(o); Nav.go("ui/fighter", {"id": id}), "red", 20, Vector2(190, 56)))
	elif Game.in_team(id): b.add_child(UI.button("Take Out", func(): Nav.close(o); take_out(id), "red", 20, Vector2(170, 56)))
	else: b.add_child(UI.button("Put In", func(): Nav.close(o); put_in(id), "red", 20, Vector2(170, 56)))
	v.add_child(b)
	Nav.open(o)

func place(id: String, row: int, lane: int) -> void:
	pick = id
	var err := Game.put(id, row, lane)
	if err != "": Nav.toast(err, true)
	else:
		Sound.sfx("buff")
		Game.save()
	fill.call_deferred() # after the drop has finished with the old nodes

func put_in(id: String) -> void:
	if Game.partners() >= Game.PARTNERS: Nav.toast("Five partners are the most. Take one out, or drag onto the one to replace.", true)
	else:
		Game._place(id)
		Sound.sfx("buff")
		Game.save()
	fill()

func take_out(id: String) -> void:
	var err := Game.remove(id)
	if err != "": Nav.toast(err, true)
	else:
		Sound.sfx("tap")
		Game.save()
	fill.call_deferred()

func _recommend() -> void:
	Game.recommend()
	pick = Game.s.team[0].id
	Sound.sfx("buff")
	fill()
	Nav.toast("Strongest five partners who work well with Toma")

func _box(title: String, wide := 700) -> VBoxContainer:
	var o := UI.overlay(wide)
	var v: VBoxContainer = o.get_meta("body")
	v.add_theme_constant_override("separation", 10)
	v.add_child(UI.center(UI.label(title, 28, UI.GOLD, true)))
	var inner := UI.vbox(8)
	var sc := UI.scroll(inner)
	sc.custom_minimum_size.y = 400
	v.add_child(sc)
	v.add_child(UI.button("Close", func(): Nav.close(o), "dark", 20, Vector2(150, 54)))
	Nav.open(o)
	return inner

func _enemy() -> void:
	var v := _box("Enemy formation, Lv %d" % int(args.run.lv), 560)
	if args.run.fights.is_empty():
		v.add_child(UI.para("Enemy teams change every fight and grow stronger.", 19))
		return
	v.add_child(UI.mini_field(args.run.fights[0].foes, 88, true, args.run.fights[0]))
	if not args.run.fights[0].get("twist", {}).is_empty(): v.add_child(UI.para("Special rule: " + args.run.fights[0].twist.text, 19, UI.BAD))

func _teamwork() -> void:
	var ids: Array = Game.s.team.map(func(t): return t.id)
	var v := _box("Teamwork: %s" % Synergy.word(ids))
	var combos := Synergy.team(ids)
	for c in combos.slice(0, 8): v.add_child(UI.para(c.text, 18, UI.GOOD))
	if combos.is_empty(): v.add_child(UI.para("These fighters do not help each other in any special way. Tap one to see who they work well with.", 18, UI.DIM))
	v.add_child(UI.label("Team bonds", 22, UI.GOLD))
	var team: Array = Game.s.team.map(func(t): return {"id": t.id, "row": int(t.col), "tone": Db.heroes[t.id].tone})
	var on := FormationManager.bonds(Db.synergies, team)
	for s in Db.synergies:
		if s.get("needs", []).any(func(n): return not Game.s.heroes.has(n)): continue
		var need: String = " + ".join(s.needs.map(func(n): return Db.unit_name(n).get_slice(" ", 0))) if s.has("needs") else ("All three columns" if s.has("rows") else ("An Omni fighter and %d other elements" % int(s.elements) if s.has("omni") else "Same element"))
		v.add_child(UI.para("%s %s (%s): %s" % ["★" if s in on else "", s.name, need, s.desc], 17, UI.TEXT if s in on else Color("7c7280")))

func _help() -> void:
	var v := _box("How Formation works")
	for x in ["Drag a portrait from the left onto a place. Drag a fighter onto another to swap them, or back to the left to take them out.",
			"Tap any fighter to read about them.",
			"Toma is you, so he is always in battle. Five partners fight beside him: up to three in Support, three in Assault and one Vanguard.",
			"The Vanguard stands in front. Normal attacks can only reach the front-most column that is still standing.",
			"A ★ beside a fighter means their role matches the column, which gives an extra bonus.",
			"The number beside a fighter is their turn in the first round. Faster fighters go first.",
			"Omni fighters count as every element for bonuses. They never meet a stronger element, and they hit any weak point.",
			"Recommended picks five strong partners who work well with Toma."]: v.add_child(UI.para("•  " + x, 19))

func on_back() -> void:
	if args.has("run") and args.run.mode in ["story", "elite"]: Nav.go("ui/map", {"id": args.run.id, "elite": args.run.mode == "elite"})
	elif args.has("run"): Nav.go({"tower": "ui/tower", "boss": "ui/events", "forge": "ui/events", "featured": "ui/events", "arena": "ui/arena", "maze": "ui/maze"}.get(args.run.mode, "ui/trials"))
	else: Nav.go("ui/town")
