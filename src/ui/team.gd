extends Control
## Formation: drag partners from the left into the slots, or tap one to read about them.
## Three Support and three Assault places and one Vanguard: Toma and up to five partners.
const PER_PAGE := 8
const ORDER := [2, 1, 0] # columns from left to right: the Vanguard stands nearest the enemy
var args := {} # optional: run = the battle being prepared for
var pick := ""
var page := 0
var _grid: GridContainer
var _pages: Label
var _mid: VBoxContainer
var _right: VBoxContainer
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
		size_flags_horizontal = SIZE_EXPAND_FILL
		size_flags_vertical = SIZE_EXPAND_FILL
		custom_minimum_size = Vector2(130, 112)
		mouse_exited.connect(func(): over = false; queue_redraw())
	func _draw() -> void:
		var fits: bool = page_.pick != "" and int(FormationManager.CLASS_ROW[Db.heroes[page_.pick]["class"]]) == row
		var c := Vector2(size.x / 2, size.y - 26)
		var col: Color = [Color("6a2f38"), Color("6a4a26"), Color("2f4a68")][row]
		for k in 3:
			var pts := PackedVector2Array()
			for i in 40: pts.append(c + Vector2(cos(i * TAU / 40) * (58 - k * 12), sin(i * TAU / 40) * (20 - k * 4)))
			draw_colored_polygon(pts, Color(col.lightened(k * 0.09 + (0.25 if over else 0.0)), 0.95))
			if k == 0:
				pts.append(pts[0])
				draw_polyline(pts, Color("ffe08a") if fits or over else Color("b08a4c"), 3.0 if fits or over else 2.0, true)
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
	UI.backdrop(self, "bg/courtyard", 0.5)
	pick = Game.s.team[0].id
	var m := UI.safe(self, 10)
	var frame := UI.panel("panel", 16)
	m.add_child(frame)
	var v := UI.vbox(8)
	frame.add_child(v)
	var top := UI.hbox(10)
	v.add_child(top)
	if args.has("run"):
		top.add_child(UI.button("Enemy", _enemy, "dark", 19, Vector2(120, 52)))
		top.add_child(UI.button("Fight", func(): Nav.go("battle/battle", {"run": args.run}), "red", 25, Vector2(170, 56)))
	else:
		var side := Control.new() # keeps the title in the middle
		side.custom_minimum_size.x = 262
		top.add_child(side)
	top.add_child(UI.gap())
	var t := UI.center(UI.label("Formation", 34, UI.GOLD, true, 8))
	top.add_child(t)
	top.add_child(UI.gap())
	top.add_child(UI.button("Teamwork", _teamwork, "dark", 18, Vector2(130, 52)))
	top.add_child(UI.button("?", _help, "dark", 24, Vector2(56, 52)))
	top.add_child(UI.button("X", on_back, "red", 22, Vector2(56, 52)))
	var h := UI.hbox(12)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(h)
	# left: everyone you have
	var lp := UI.panel("dark", 12)
	lp.custom_minimum_size.x = 264
	lp.set_drag_forwarding(Callable(), func(_p, d): return d is Dictionary and d.has("hero") and Game.in_team(d.hero), func(_p, d): take_out(d.hero))
	h.add_child(lp)
	var lv := UI.vbox(4)
	lv.mouse_filter = MOUSE_FILTER_IGNORE
	lp.add_child(lv)
	lv.add_child(UI.center(UI.label("Drag partners into Formation", 16, UI.GOLD)))
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.size_flags_horizontal = SIZE_SHRINK_CENTER
	_grid.size_flags_vertical = SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 3)
	lv.add_child(_grid)
	var pg := UI.hbox(8)
	pg.alignment = BoxContainer.ALIGNMENT_CENTER
	pg.add_child(UI.button("<", func(): _turn(-1), "dark", 22, Vector2(62, 44)))
	_pages = UI.center(UI.label("", 18))
	_pages.custom_minimum_size.x = 64
	pg.add_child(_pages)
	pg.add_child(UI.button(">", func(): _turn(1), "dark", 22, Vector2(62, 44)))
	lv.add_child(pg)
	# middle: the field
	_mid = UI.vbox(2)
	_mid.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(_mid)
	# right: the fighter you picked
	var rp := UI.panel("dark", 12)
	rp.custom_minimum_size.x = 316
	h.add_child(rp)
	_right = UI.vbox(4)
	rp.add_child(_right)
	fill()

## Your fighters, the ones in battle first, then the strongest.
func roster() -> Array:
	var ids: Array = Game.s.heroes.keys()
	var pw := {}
	for id in ids: pw[id] = Game.power(id) + (1000000 if Game.in_team(id) else 0)
	ids.sort_custom(func(a, b): return pw[a] > pw[b])
	return ids

func _turn(n: int) -> void:
	page = posmod(page + n, _count())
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
	page = mini(page, _count() - 1)
	for id in roster().slice(page * PER_PAGE, (page + 1) * PER_PAGE):
		var c := Card.new(id, self)
		cards[id] = c
		_grid.add_child(c)
	_pages.text = "%d / %d" % [page + 1, _count()]
	_field()
	_show()

func _field() -> void:
	_clear(_mid)
	slots.clear()
	_mid.add_theme_constant_override("separation", 6)
	var pw := UI.hbox(12)
	pw.alignment = BoxContainer.ALIGNMENT_CENTER
	pw.add_child(_blade_slot())
	pw.add_child(UI.label("Total Battle Power", 20, UI.TEXT, true))
	pw.add_child(UI.label(UI.commas(Game.team_power()), 32, UI.GOLD, true, 8))
	pw.add_child(UI.button("Recommended", _recommend, "gold", 17, Vector2(150, 46)))
	_mid.add_child(pw)
	var order := turn_order()
	var cols := UI.hbox(8)
	cols.size_flags_vertical = SIZE_EXPAND_FILL
	_mid.add_child(cols)
	for row in ORDER:
		var field := PanelContainer.new()
		var look := StyleBoxFlat.new()
		look.bg_color = [Color(0.42, 0.14, 0.18, 0.42), Color(0.42, 0.28, 0.12, 0.42), Color(0.14, 0.27, 0.44, 0.42)][row]
		look.border_color = look.bg_color.lightened(0.35)
		look.set_border_width_all(2)
		look.set_corner_radius_all(10)
		look.set_content_margin_all(5)
		field.add_theme_stylebox_override("panel", look)
		field.size_flags_horizontal = SIZE_EXPAND_FILL
		cols.add_child(field)
		var col := UI.vbox(0)
		field.add_child(col)
		var r: Dictionary = Db.formation.rows[row]
		col.add_child(UI.center(UI.label(r.name, 21, [Color("ff9a8a"), Color("ffc87a"), Color("8ac8ff")][row], true)))
		if row == 0: col.add_child(UI.gap(true))
		for lane in ([1] if row == 0 else [0, 1, 2]):
			var s := Slot.new(row, lane, self)
			slots[Vector2i(row, lane)] = s
			if row == 0:
				s.size_flags_vertical = SIZE_FILL
				s.custom_minimum_size.y = 140
			col.add_child(s)
			_stand(s, order)
		if row == 0: col.add_child(UI.gap(true))
		var bonus := UI.para(["-12% damage taken", "+12% damage", "+15% healing, +6 Resonance"][row], 15, UI.GOOD)
		bonus.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bonus.custom_minimum_size.y = 40
		col.add_child(bonus)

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

func _stand(s: Slot, order: Dictionary) -> void:
	var id := Game.at(s.row, s.lane)
	if id == "": return
	var u := UnitSprite.new(Game.look(id))
	u.play("idle")
	var bolts := [Storm.half(true, 0.8), Storm.half(false, 0.8)] if Storm.on(id) else []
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
	var fit := func():
		u.scale = Vector2.ONE * 0.27 * u.fit() * clampf(s.size.y / 128.0, 0.85, 1.15)
		u.position = Vector2(s.size.x / 2, s.size.y - 24)
		for r in bolts: Storm.fit(r, u.position, 1.78 * float(u.sheet.ppm) * u.scale.y)
		n.position = Vector2(s.size.x / 2 - 66, s.size.y - 52)
		star.position = Vector2(s.size.x / 2 + 46, s.size.y - 50)
		nm.position = Vector2(s.size.x / 2 - 60, s.size.y - 20)
		nm.size.x = 120
	s.resized.connect(fit)
	fit.call()

func _show() -> void:
	_clear(_right)
	_right.add_child(UI.center(UI.label("Toma  +  Partners %d/%d" % [Game.partners(), Game.PARTNERS], 20, UI.GOLD, true)))
	var d: Dictionary = Db.heroes[pick]
	var box := Control.new()
	box.size_flags_vertical = SIZE_EXPAND_FILL
	box.clip_contents = true
	box.mouse_filter = MOUSE_FILTER_IGNORE
	_right.add_child(box)
	var rays := UI.pic("fx/rays", Vector2.ZERO)
	rays.modulate = Color(Db.TONE_COLOR[d.tone], 0.5)
	box.add_child(rays)
	UI.full(rays)
	var art := UI.pic("units/%s_full" % Game.look(pick), Vector2.ZERO)
	box.add_child(art)
	UI.full(art)
	if Storm.on(pick): Storm.wrap(box, art, 0.9)
	_right.add_child(UI.center(UI.label(d.name, 25, UI.GOLD, true, 8)))
	_right.add_child(UI.center(UI.label("%s   %s   Lv %d" % [UI.RARITY_NAME[int(d.rarity)], Db.CLASS_NAME[d["class"]], int(Game.s.heroes[pick].lv)], 17, UI.RARITY[int(d.rarity)])))
	var on := Game.in_team(pick)
	var b := UI.button("Always in battle" if pick == Game.HERO and on else "Take Out" if on else "Put In", func(): if on: take_out(pick) else: put_in(pick), "dark" if on else "gold", 20, Vector2(200, 52))
	b.disabled = pick == Game.HERO and on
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
	var big: String = d.skills[-1]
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
	v.add_child(UI.mini_field(args.run.fights[0].foes, 88))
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
		var need: String = " + ".join(s.needs.map(func(n): return Db.unit_name(n).get_slice(" ", 0))) if s.has("needs") else ("All three columns" if s.has("rows") else "Same element")
		v.add_child(UI.para("%s %s (%s): %s" % ["★" if s in on else "", s.name, need, s.desc], 17, UI.TEXT if s in on else Color("7c7280")))

func _help() -> void:
	var v := _box("How Formation works")
	for x in ["Drag a portrait from the left onto a place. Drag a fighter onto another to swap them, or back to the left to take them out.",
			"Tap any fighter to read about them.",
			"Toma is you, so he is always in battle. Five partners fight beside him: up to three in Support, three in Assault and one Vanguard.",
			"The Vanguard stands in front. Normal attacks can only reach the front-most column that is still standing.",
			"A ★ beside a fighter means their role matches the column, which gives an extra bonus.",
			"The number beside a fighter is their turn in the first round. Faster fighters go first.",
			"Recommended picks five strong partners who work well with Toma."]: v.add_child(UI.para("•  " + x, 19))

func on_back() -> void:
	if args.has("run") and args.run.mode in ["story", "elite"]: Nav.go("ui/map", {"id": args.run.id, "elite": args.run.mode == "elite"})
	elif args.has("run"): Nav.go({"tower": "ui/tower", "boss": "ui/events", "forge": "ui/events", "featured": "ui/events", "arena": "ui/arena", "maze": "ui/maze"}.get(args.run.mode, "ui/trials"))
	else: Nav.go("ui/town")
