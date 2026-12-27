extends Place
## The story road, painted from the town gate up to the bell. Every stop is a stage; the board on the right prepares it.
const SPOT := [Vector2(150, 600), Vector2(330, 520), Vector2(520, 590), Vector2(720, 520), Vector2(900, 610), Vector2(1080, 500), Vector2(900, 360), Vector2(640, 250)]
var args := {}
var sel := ""
var elite := false

func _ready() -> void:
	Sound.music("town")
	var nx := Game.next_stage()
	sel = args.get("id", nx.get("id", Db.stages[-1].id))
	elite = args.get("elite", false)
	open("places/map")
	_show()

func _pick(id: String) -> void:
	if not Game.unlocked(id):
		Nav.toast("Clear the stage before this one first.", true)
		return
	Sound.sfx("tap")
	sel = id
	_show()

func _show() -> void:
	clear()
	var ch: Dictionary = Db.chapters[0]
	_t("Chapter %d" % int(ch.id), 30, 12, 400, 22, Color("d8ccd8"))
	_t(ch.name, 30, 38, 560, 40, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	var got: Dictionary = Game.s.elite if elite else Game.s.cleared
	for i in ch.stages.size():
		var s: Dictionary = ch.stages[i]
		var c: Vector2 = SPOT[i]
		var on: bool = s.id == sel
		var can := Game.unlocked(s.id)
		var z := 104.0 if on else 84.0
		var b := Kit.press(Vector2(z, z), c - Vector2(z / 2, z * 0.78), _pick.bind(s.id))
		b.set_meta("word", s.id)
		page.add_child(b)
		var m := _p("events/go_boss", 0, 0, z, z, b)
		m.texture = Db.tex("places/stop_%d" % int(elite))
		var f := _p("units/%s_face" % s.foes[0][0], z * 0.14, z * 0.12, z * 0.72, z * 0.72, b)
		if not can:
			f.modulate = Color(0.12, 0.1, 0.16)
			m.modulate = Color(0.6, 0.56, 0.64)
		elif not Game.s.cleared.has(s.id):
			b.pivot_offset = b.size / 2
			var tw := b.create_tween().set_loops()
			tw.tween_property(b, "scale", Vector2(1.09, 1.09), 0.6).set_trans(Tween.TRANS_SINE)
			tw.tween_property(b, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)
		if on: m.modulate = Color(1.5, 1.35, 1.0)
		var n := int(got.get(s.id, 0))
		if n > 0: b.add_child(Kit.text("★".repeat(n) + "☆".repeat(3 - n), Vector2(-20, -26), Vector2(z + 40, 26), 19, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER, Color("14060c"), false))
		var nm := Kit.text("%s  %s" % [s.id, s.name], Vector2(z / 2 - 110 - maxf(0.0, c.x + 128 - 1210), z - 6), Vector2(220, 24), 17, Color("ffecc8") if can else Color("a498a8"), HORIZONTAL_ALIGNMENT_CENTER, Color("14060c"), false, 8)
		b.add_child(nm)
	if Game.mode_unlocked(Db.modes.elite.unlock): page.add_child(Kit.button("Show Story" if elite else "Show Elite", Vector2(30, 104), Vector2(180, 54), func(): elite = not elite; _show(), "red" if elite else "orange", 21))
	corner([], on_back)
	_info()

func _info() -> void:
	var st := Db.stage(sel)
	var run := Game.story_run(sel, elite)
	var x := 1240.0
	var w := 324.0
	_sheet(1218, 84, 368, 616)
	Kit.fitted(_t(st.name, x, 94, w, 29, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_LEFT, true), w)
	var lv := 0
	for q in Game.s.team: lv += int(Game.s.heroes[q.id].lv)
	lv = int(round(float(lv) / Game.s.team.size()))
	_t("%sEnemy Lv %d   Your team Lv %d" % ["Elite   " if elite else "", int(run.lv), lv], x, 138, w, 17, UI.GOOD if lv >= int(run.lv) * 0.65 else (UI.GOLD if lv >= int(run.lv) * 0.5 else UI.BAD))
	var field := UI.mini_field(st.foes, 66)
	field.position = Vector2(x + (w - 234) / 2, 172)
	page.add_child(field)
	var weak := UI.hbox(5)
	weak.add_child(UI.label("Weak to", 18, UI.DIM))
	var ws := {}
	for f in st.foes: for k in Db.enemies[f[0]].weak: ws[k] = 1
	for k in ws: weak.add_child(UI.pic("icons/tone_" + k, Vector2(30, 30)))
	weak.position = Vector2(x, 412)
	page.add_child(weak)
	if st.has("objective"): _t("Goal: defeat the leader", x + 150, 416, w - 150, 16, UI.TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
	var r := Game.rewards(run, "S")
	_n("%s: %d coins, %d EXP%s" % ["First win" if r.first else "Rewards", r.coins, r.exp, ", an item" if r.drop >= 1.0 else ""], x, 454, w, 17)
	if st.has("join") and not Game.s.heroes.has(st.join): _t("%s will join you" % Db.unit_name(st.join), x, 498, w, 19, UI.GOOD)
	if elite and not Game.s.cleared.has(sel):
		_n("Win the story battle first.", x, 580, w, 20, UI.BAD)
		return
	page.add_child(Kit.button("Formation", Vector2(x, 540), Vector2(w, 56), func(): Nav.go("ui/team", {"run": run}), "orange", 22))
	page.add_child(Kit.button("Fight", Vector2(x, 606), Vector2(w, 78), func(): Nav.go("battle/battle", {"run": run}), "red", 32))

func on_back() -> void: Nav.go("ui/town")
