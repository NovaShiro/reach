extends Place
## The story road: four painted roads of ten stages in every chapter. Every stop is a stage; the board on the right prepares it.
var args := {}
var sel := ""
var elite := false
var ch := 1
var road := 0

func _ready() -> void:
	Sound.music("town")
	var nx := Game.next_stage()
	sel = args.get("id", nx.get("id", Db.stages[-1].id))
	elite = args.get("elite", false)
	ch = int(Db.stage(sel).chapter)
	if args.has("ch"):
		ch = args.ch
		if int(Db.stage(sel).chapter) != ch:
			var l: Array = Db.chapter(ch).stages.filter(func(x): return Game.unlocked(x.id))
			sel = l[-1].id
	road = Db.stage(sel).at / 10
	open(Db.chapter(ch).roads[road].map)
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
	var chap := Db.chapter(ch)
	_t("Chapter %d   %s" % [ch, chap.name], 30, 12, 560, 22, Color("d8ccd8"))
	_t(chap.roads[road].name, 30, 38, 560, 40, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_roads(chap)
	var got: Dictionary = Game.s.elite if elite else Game.s.cleared
	for i in 10:
		var s: Dictionary = chap.stages[road * 10 + i]
		var c := Vector2(chap.roads[road].spots[i][0], chap.roads[road].spots[i][1])
		var on: bool = s.id == sel
		var can := Game.unlocked(s.id)
		var z := 104.0 if on else 84.0
		var b := Kit.press(Vector2(z, z), c - Vector2(z / 2, z * 0.78), _pick.bind(s.id))
		b.set_meta("word", s.id)
		page.add_child(b)
		var m := _p("events/go_boss", 0, 0, z, z, b)
		m.texture = Db.tex("places/stop_%d" % int(elite))
		var f := _p("units/%s_face" % Db.look(s.foes[0][0]), z * 0.14, z * 0.12, z * 0.72, z * 0.72, b)
		f.material = Db.wash(s.foes[0][0])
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
	if Game.mode_unlocked(Db.modes.elite.unlock): page.add_child(Kit.button("Show Story" if elite else "Show Elite", Vector2(30, 152), Vector2(180, 46), func(): elite = not elite; _show(), "red" if elite else "orange", 21))
	page.add_child(Kit.button("All Lands", Vector2(30, 100), Vector2(180, 46), func(): Nav.go("ui/world"), "dark", 20))
	corner([], on_back)
	var tr := Tracker.new(420)
	tr.position = Vector2(1090, 10)
	page.add_child(tr)
	_info()

## The four roads of the chapter.
func _roads(chap: Dictionary) -> void:
	for i in chap.roads.size():
		var l: Array = chap.stages.slice(i * 10, i * 10 + 10)
		var can: bool = Game.unlocked(l[0].id)
		var b := Kit.button("", Vector2(610 + i * 112, 14), Vector2(104, 62), func():
			if i == road: return
			if not can: Nav.toast("Win stage %s first." % chap.stages[i * 10 - 1].id, true)
			else: Nav.go("ui/map", {"id": l.filter(func(x): return Game.unlocked(x.id))[-1].id, "elite": elite}), "red" if i == road else ("orange" if can else "grey"), 20)
		b.set_meta("word", "road %d" % (i + 1))
		b.add_child(Kit.text(["I", "II", "III", "IV"][i], Vector2(0, 4), Vector2(104, 34), 25, Color("fff0c8"), HORIZONTAL_ALIGNMENT_CENTER))
		b.add_child(Kit.text("%d-%d" % [i * 10 + 1, i * 10 + 10], Vector2(0, 34), Vector2(104, 22), 15, Color("f0dcc0"), HORIZONTAL_ALIGNMENT_CENTER, Color("14060c"), false, 5))
		page.add_child(b)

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
	_t("%sEnemy Lv %d   Your team Lv %d" % ["Elite   " if elite else "", int(run.lv), lv], x, 138, w, 17, UI.GOOD if lv >= int(run.lv) * 0.8 else (UI.GOLD if lv >= int(run.lv) * 0.65 else UI.BAD))
	var field := UI.mini_field(run.fights[0].foes, 53, true, run.fights[0])
	field.position = Vector2(x + (w - 195) / 2, 166)
	page.add_child(field)
	var weak := UI.hbox(3)
	weak.add_child(UI.label("Weak to", 18, UI.DIM))
	var ws := {}
	for f in st.foes: for k in Db.enemies[f[0]].weak: ws[k] = 1
	for k in ws: weak.add_child(UI.pic("icons/tone_" + k, Vector2(26, 26)))
	weak.position = Vector2(x, 356)
	page.add_child(weak)
	var aims := BattleResultManager.aims(st.get("objective", {}), int(run.quick)) # what each star is for
	for i in 3: Kit.fitted(_t("★  " + aims[i], x, 388 + i * 23, w, 18, UI.GOLD), w)
	var r := Game.rewards(run, "S")
	Kit.fitted(_t("%s: %s coins, %s EXP%s" % ["First win" if r.first else "Rewards", UI.commas(r.coins), UI.commas(r.exp), ", item" if r.drop >= 1.0 else ""], x, 464, w, 17), w)
	var more := ""
	if st.has("join") and not Game.s.heroes.has(st.join): more = "%s will join you" % Db.unit_name(st.join)
	elif st.has("guest") and not elite: more = "%s fights beside you" % Db.unit_name(st.guest.id)
	elif r.first and not elite and st.has("shard") and not Game.s.heroes.has(st.shard): more = "%d shards of %s" % [int(Db.events.story_shards.first), Db.unit_name(st.shard)]
	if r.first and not elite and st.has("gold"): more = "%d Gold for this boss" % int(st.gold)
	if more != "" and lv >= int(run.lv) * 0.65: Kit.fitted(_t(more, x, 503, w, 19, UI.GOOD), w)
	if elite and not Game.s.cleared.has(sel):
		_n("Win the story battle first.", x, 580, w, 20, UI.BAD)
		return
	if lv < int(run.lv) * 0.65: # too weak: show what helps instead of only warning
		page.add_child(Kit.button("Too strong? Get stronger here", Vector2(x, 496), Vector2(w, 38), _help, "dark", 17))
	page.add_child(Kit.button("Formation", Vector2(x, 540), Vector2(w, 56), func(): Nav.go("ui/team", {"run": run}), "orange", 22))
	page.add_child(Kit.button("Fight", Vector2(x, 606), Vector2(w, 78), func(): Nav.go("battle/battle", {"run": run}), "red", 32))

## Scrolls first, then whatever quests still have to give.
func _help() -> void:
	if Quests.scroll_sum() > 0:
		Nav.toast("You have EXP scrolls. Read them to your team.")
		Nav.go("ui/fighter", {"scrolls": true})
	else: Nav.go("ui/quests", {"part": "main"} if Quests.waiting("main") else {"part": "training"})

func on_back() -> void: Nav.go("ui/town")
