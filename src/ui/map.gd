extends Control
var args := {}
var sel := ""
var elite := false
var _mode: Button
var _info: VBoxContainer
var _nodes := {}

func _ready() -> void:
	Sound.music("town")
	var nx := Game.next_stage()
	sel = args.get("id", nx.get("id", Db.stages[-1].id))
	elite = args.get("elite", false)
	UI.backdrop(self, "bg/" + Db.stage(sel).bg, 0.5)
	var m := UI.safe(self, 18)
	var v := UI.vbox(14)
	m.add_child(v)
	var ch: Dictionary = Db.chapters[0]
	v.add_child(UI.header("Chapter %d: %s" % [int(ch.id), ch.name], on_back))
	_mode = UI.button("", func(): elite = not elite; _marks(); _show(), "dark", 20, Vector2(190, 58))
	v.get_child(0).add_child(_mode)
	v.get_child(0).move_child(_mode, 2)
	_mode.visible = Game.mode_unlocked(Db.modes.elite.unlock)
	var h := UI.hbox(18)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(h)
	var mp := UI.panel("panel", 24)
	mp.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(mp)
	var path := Control.new()
	mp.add_child(path)
	var pts := []
	for i in ch.stages.size(): pts.append(Vector2((i % 4 if i < 4 else 3 - i % 4) / 3.0, 0.24 if i < 4 else 0.74) + Vector2(0, 0.06 * (1 if i % 2 else -1)))
	var spot := func(i: int) -> Vector2: return Vector2(70, 56) + pts[i] * (path.size - Vector2(140, 150))
	path.draw.connect(func():
		for i in pts.size() - 1:
			var on: bool = Game.unlocked(ch.stages[i + 1].id)
			var a: Vector2 = spot.call(i)
			var b: Vector2 = spot.call(i + 1)
			path.draw_line(a, b, Color("120a10"), 12)
			path.draw_line(a, b, Color("e0a83c") if on else Color("4a3e48"), 5))
	for i in ch.stages.size():
		var st: Dictionary = ch.stages[i]
		var open := Game.unlocked(st.id)
		var c := UI.card(st.foes[0][0], 104, "", func(): _pick(st.id), false, st.foes[0][0])
		if not open:
			c.modulate = Color(0.35, 0.32, 0.4)
		path.add_child(c)
		var l := UI.label(st.id, 22, UI.GOLD if open else UI.DIM, true, 7)
		l.position = Vector2(0, 100)
		l.size.x = 104
		UI.center(l)
		c.add_child(l)
		var s := UI.stars(0, 3, 22)
		s.position = Vector2(0, -28)
		s.size.x = 104
		UI.center(s)
		s.name = "Stars"
		c.add_child(s)
		if open and not Game.s.cleared.has(st.id):
			var tw := c.create_tween().set_loops()
			tw.tween_property(c, "modulate", Color(1.35, 1.25, 1.1), 0.6)
			tw.tween_property(c, "modulate", Color.WHITE, 0.6)
		_nodes[st.id] = c
	var place := func():
		for i in ch.stages.size(): _nodes[ch.stages[i].id].position = spot.call(i) - Vector2(52, 52)
		path.queue_redraw()
	path.resized.connect(place)
	var ip := UI.panel("panel", 26)
	ip.custom_minimum_size.x = 400
	h.add_child(ip)
	_info = UI.vbox(10)
	ip.add_child(_info)
	_marks()
	_show()

func _marks() -> void:
	_mode.text = "Show Story" if elite else "Show Elite"
	_mode.modulate = Color(1.5, 1.1, 0.6) if elite else Color.WHITE
	var got: Dictionary = Game.s.elite if elite else Game.s.cleared
	for id in _nodes:
		var l: Label = _nodes[id].get_node("Stars")
		var n := int(got.get(id, 0))
		l.visible = n > 0
		l.text = "★".repeat(n) + "☆".repeat(3 - n)

func _pick(id: String) -> void:
	if not Game.unlocked(id):
		Nav.toast("Clear the stage before this one first.", true)
		return
	sel = id
	_show()

func _show() -> void:
	for c in _info.get_children(): c.queue_free()
	var st := Db.stage(sel)
	_info.add_child(UI.para("%s  %s" % [st.id, st.name], 27, UI.GOLD))
	var run := Game.story_run(sel, elite)
	var open: bool = not elite or Game.s.cleared.has(sel)
	var lv := 0
	for x in Game.s.team: lv += int(Game.s.heroes[x.id].lv)
	lv = int(round(float(lv) / Game.s.team.size()))
	_info.add_child(UI.label("%sEnemy Lv %d   Your team Lv %d" % ["Elite   " if elite else "", int(run.lv), lv], 18, UI.GOOD if lv >= int(run.lv) * 0.65 else (UI.GOLD if lv >= int(run.lv) * 0.5 else UI.BAD)))
	_info.add_child(UI.mini_field(st.foes, 54))
	var weak := UI.hbox(5)
	weak.add_child(UI.label("Weak to", 18, UI.DIM))
	var ws := {}
	for f in st.foes: for w in Db.enemies[f[0]].weak: ws[w] = 1
	for w in ws: weak.add_child(UI.pic("icons/tone_" + w, Vector2(30, 30)))
	_info.add_child(weak)
	if st.has("objective"): _info.add_child(UI.label("Goal: defeat the leader", 18))
	var r := Game.rewards(run, "S")
	_info.add_child(UI.label("%s: %d coins, %d EXP%s" % ["First win" if r.first else "Rewards", r.coins, r.exp, ", an item" if r.drop >= 1.0 else ""], 18))
	if st.has("join") and not Game.s.heroes.has(st.join): _info.add_child(UI.label("%s will join you" % Db.unit_name(st.join), 19, UI.GOOD))
	_info.add_child(UI.gap())
	if not open:
		_info.add_child(UI.para("Win the story battle first.", 20, UI.BAD))
		return
	_info.add_child(UI.button("Formation", func(): Nav.go("ui/team", {"run": run}), "dark", 21, Vector2(200, 56)))
	_info.add_child(UI.button("Fight", func(): Nav.go("battle/battle", {"run": run}), "red", 30, Vector2(200, 72)))

func on_back() -> void: Nav.go("ui/town")
