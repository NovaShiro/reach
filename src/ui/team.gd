extends Control
## Formation: three rows of three. The Vanguard row is on the right, facing the enemy.
var args := {} # optional: run = the battle being prepared for, back = screen to return to
var pick := ""
var _board: Control
var _list: GridContainer
var _side: VBoxContainer

func _ready() -> void:
	UI.backdrop(self, "bg/courtyard", 0.55)
	var m := UI.safe(self, 14)
	var v := UI.vbox(10)
	m.add_child(v)
	var head := UI.header("Formation", on_back, false)
	head.add_child(UI.button("Recommended", _recommend, "dark", 20, Vector2(180, 58)))
	if args.has("run"): head.add_child(UI.button("Fight", func(): Nav.go("battle/battle", {"run": args.run}), "red", 26, Vector2(170, 62)))
	v.add_child(head)
	var h := UI.hbox(14)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(h)
	var bp := UI.panel("panel", 18)
	bp.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(bp)
	var bv := UI.vbox(4)
	bp.add_child(bv)
	_board = Control.new()
	_board.size_flags_vertical = SIZE_EXPAND_FILL
	_board.custom_minimum_size = Vector2(600, 380)
	bv.add_child(_board)
	_board.gui_input.connect(_tap)
	_board.draw.connect(_draw_board)
	_board.resized.connect(_fill_board)
	_list = GridContainer.new()
	_list.columns = 99
	_list.add_theme_constant_override("h_separation", 8)
	var ls := ScrollContainer.new() # one row that slides sideways, however many fighters there are
	ls.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ls.custom_minimum_size.y = 104
	ls.add_child(_list)
	bv.add_child(ls)
	var rp := UI.panel("panel", 22)
	rp.custom_minimum_size.x = 430
	h.add_child(rp)
	_side = UI.vbox(8)
	rp.add_child(UI.scroll(_side))
	_fill()

func tile(row: int, slot: int) -> Vector2:
	var s := _board.size
	return Vector2(s.x * 0.5 + (1 - row) * s.x * 0.3 + (slot - 1) * 40, s.y * 0.53 + (slot - 1) * s.y * 0.2)

func _quad(row: int, slot: int) -> PackedVector2Array:
	var c := tile(row, slot)
	var w := _board.size.x * 0.14
	var h := _board.size.y * 0.092
	return PackedVector2Array([c + Vector2(-w - 12, -h), c + Vector2(w - 12, -h), c + Vector2(w + 12, h), c + Vector2(-w + 12, h)])

func _draw_board() -> void:
	var fits := -1 if pick == "" else int(FormationManager.CLASS_ROW[Db.heroes[pick]["class"]])
	for row in 3:
		for slot in 3:
			var q := _quad(row, slot)
			var here := Game.at(row, slot)
			var on := here != "" and here == pick
			var col: Color = [Color("4c2a34"), Color("4a3826"), Color("2c3a4c")][row]
			_board.draw_colored_polygon(q, Color("8a5a24") if on else (col.lightened(0.18) if row == fits else col))
			q.append(q[0])
			_board.draw_polyline(q, Color("ffe08a") if on or row == fits else Color("a07a3c"), 3.0, true)

func _clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

## Only the board depends on its own size. Rebuilding the list here too would resize the board again, forever.
func _fill_board() -> void:
	_clear(_board)
	for slot in 3:
		for row in 3:
			var id := Game.at(row, slot)
			if id == "": continue
			var u := UnitSprite.new(id)
			u.scale = Vector2(0.27, 0.27) * u.fit() * _board.size.y / 400.0
			u.position = tile(row, slot) + Vector2(0, 12)
			u.play("idle")
			_board.add_child(u)
			if int(FormationManager.CLASS_ROW[Db.heroes[id]["class"]]) == row:
				var ok := UI.label("★", 22, Color("ffd24a"), false, 6)
				ok.position = tile(row, slot) + Vector2(46, -8)
				_board.add_child(ok)
	for row in 3:
		var r: Dictionary = Db.formation.rows[row]
		var l := UI.label("%s\n%s" % [r.name, ["-12% damage taken", "+12% damage", "+15% healing"][row]], 17, UI.GOLD, false, 6)
		UI.center(l)
		l.position = Vector2(tile(row, 2).x - 90, _board.size.y - 48)
		l.size.x = 180
		_board.add_child(l)
	_board.queue_redraw()

func _fill() -> void:
	_fill_board()
	_clear(_list)
	for id in Game.s.heroes:
		var c := UI.card(id, 92, "Lv %d" % int(Game.s.heroes[id].lv), _choose.bind(id), id == pick)
		if not Game.in_team(id): c.modulate = Color(0.55, 0.52, 0.6)
		_list.add_child(c)
	_details()

func _details() -> void:
	_clear(_side)
	if pick != "":
		var d: Dictionary = Db.heroes[pick]
		var t := Game.stats(pick)
		_side.add_child(UI.label(d.name, 25, UI.GOLD, true))
		_side.add_child(UI.label("%s fighter, %s" % [Db.CLASS_NAME[d["class"]], d.role], 19))
		var home: Dictionary = Db.formation.rows[FormationManager.CLASS_ROW[d["class"]]]
		_side.add_child(UI.para("In the %s row: %s" % [home.name, home.match.desc], 18, UI.GOOD))
		_side.add_child(UI.label("Health %d   Speed %d" % [t.hp, t.spd], 18))
		for p in d.passives: _side.add_child(UI.para("%s: %s" % [Db.passives[p].name, Db.passives[p].desc], 17, UI.DIM))
		_side.add_child(UI.label("Works well with", 19, UI.GOLD))
		for f in Synergy.partners(pick, Game.s.heroes.keys()).slice(0, 4): _side.add_child(UI.para("%s: %s" % [Db.unit_name(f.id).get_slice(" ", 0), f.links[0].text], 17, UI.GOOD))
		if Synergy.partners(pick, Game.s.heroes.keys()).is_empty(): _side.add_child(UI.para("Helps every team equally.", 17, UI.DIM))
		if Game.in_team(pick): _side.add_child(UI.button("Remove from Team", _remove, "dark", 20, Vector2(200, 56)))
		_side.add_child(UI.para("Now tap a tile.", 18, UI.GOLD))
		return
	_side.add_child(UI.label("Team power %s   %d of 5" % [UI.commas(Game.team_power()), Game.s.team.size()], 22, UI.GOLD, true))
	if args.has("run") and not args.run.fights.is_empty():
		_side.add_child(UI.label("Enemy formation, Lv %d" % int(args.run.lv), 19, UI.BAD))
		_side.add_child(UI.mini_field(args.run.fights[0].foes, 58))
		if not args.run.fights[0].get("twist", {}).is_empty(): _side.add_child(UI.para("Special rule: " + args.run.fights[0].twist.text, 18, UI.BAD))
	# Speed order against the enemy, worked out by the real engine.
	_side.add_child(UI.label("Round 1 order", 19, UI.GOLD))
	var foes: Array = Game.foes(args.run.fights[0]) if args.has("run") and not args.run.fights.is_empty() else []
	var b := CombatManager.new().setup({"team": Game.battle_team(), "foes": foes, "seed": 1}, Db.combat)
	b.round_n = 1
	var flow := HFlowContainer.new()
	for i in InitiativeManager.order(b):
		var c := UI.card(b.units[i].id, 54, str(int(CharacterStats.value(b, b.units[i], "spd"))))
		c.self_modulate = Color(0.5, 0.85, 1.4) if b.units[i].side == 0 else Color(1.5, 0.5, 0.45)
		flow.add_child(c)
	_side.add_child(flow)
	var ids: Array = Game.s.team.map(func(t): return t.id)
	var combos := Synergy.team(ids)
	_side.add_child(UI.label("Teamwork  %s" % Synergy.word(ids), 19, UI.GOLD))
	for c in combos.slice(0, 6): _side.add_child(UI.para(c.text, 17, UI.GOOD))
	if combos.is_empty(): _side.add_child(UI.para("These fighters do not help each other much. Tap one to see who they work well with.", 17, UI.DIM))
	_side.add_child(UI.label("Team bonds", 19, UI.GOLD))
	var team: Array = Game.s.team.map(func(t): return {"id": t.id, "row": int(t.col), "tone": Db.heroes[t.id].tone})
	var on := FormationManager.bonds(Db.synergies, team)
	for s in Db.synergies:
		if s.get("needs", []).any(func(n): return not Game.s.heroes.has(n)): continue
		var active: bool = s in on
		var need: String = " + ".join(s.needs.map(func(n): return Db.unit_name(n).get_slice(" ", 0))) if s.has("needs") else ("All three rows" if s.has("rows") else "Same tone")
		_side.add_child(UI.para("%s %s (%s)\n%s" % ["●" if active else "", s.name, need, s.desc], 17, UI.TEXT if active else Color("7c7280")))
	_side.add_child(UI.para("Tap a fighter, then a tile. A ★ means the fighter's role matches the row. Normal attacks can only reach the front-most row that is still standing.", 17, UI.DIM))

func _choose(id: String) -> void:
	pick = "" if pick == id else id
	_fill()

func _tap(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	for slot in 3:
		for row in 3:
			if not Geometry2D.is_point_in_polygon(e.position, _quad(row, slot)): continue
			if pick == "":
				pick = Game.at(row, slot)
				if pick != "": Sound.sfx("tap")
			else:
				var err := Game.put(pick, row, slot)
				if err != "": Nav.toast(err, true)
				else:
					Sound.sfx("buff")
					Game.save()
				pick = ""
			_fill()
			return

func _remove() -> void:
	var err := Game.remove(pick)
	if err != "": Nav.toast(err, true)
	pick = ""
	Game.save()
	_fill()

func _recommend() -> void:
	Game.recommend()
	pick = ""
	Sound.sfx("buff")
	_fill()
	Nav.toast("Strongest five that work well together")

func on_back() -> void:
	if args.has("run") and args.run.mode in ["story", "elite"]: Nav.go("ui/map", {"id": args.run.id, "elite": args.run.mode == "elite"})
	elif args.has("run"): Nav.go("ui/tower" if args.run.mode == "tower" else "ui/trials")
	else: Nav.go("ui/town")
