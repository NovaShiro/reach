extends Place
## A map of the places where the team can test itself. Tapping one opens its board.
const SPOTS := {"tower": [Vector2(880, 250), Vector2(190, 400), Vector2(880, 442)], "arena": [Vector2(400, 560), Vector2(360, 180), Vector2(400, 462)], "crypt": [Vector2(1040, 530), Vector2(220, 170), Vector2(1072, 384)],
	"survival": [Vector2(230, 700), Vector2(300, 130), Vector2(230, 690)], "training": [Vector2(830, 680), Vector2(300, 130), Vector2(830, 690)], "grove": [Vector2(1120, 670), Vector2(200, 130), Vector2(1124, 690)]}
var args := {}
var at := ""
var _lv := 5

func _ready() -> void:
	Sound.music("deep")
	_lv = int(Game.s.heroes.toma.lv)
	at = args.get("at", "")
	open("places/trials")
	fill()

func fill() -> void:
	clear()
	var names := {"tower": "Trial Tower", "arena": "Arena", "survival": Db.modes.survival.name, "training": Db.modes.training.name}
	for d in Db.modes.dungeons: names[d.id] = d.name
	for id in SPOTS:
		var s: Array = SPOTS[id]
		var b := Kit.press(s[1], s[0] - s[1] / 2, func():
			Sound.sfx("tap")
			at = id
			fill())
		b.set_meta("word", names[id])
		page.add_child(b)
	for id in SPOTS:
		var c: Vector2 = SPOTS[id][2]
		var w := 214.0 if names[id].length() > 15 else 180.0
		var p := _sheet(c.x - w / 2, c.y - 18, w, 36, 0.94)
		if id == at: p.modulate = Color(1.7, 1.5, 1.1)
		_t(names[id], c.x - w / 2, c.y - 16, w, 20, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_CENTER)
	_t("Trials", 30, 14, 400, 44, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	corner(["marks"], on_back)
	if at == "":
		_t("Tap a place", 1220, 300, 360, 24, Color("d8d0e0"), HORIZONTAL_ALIGNMENT_CENTER)
		return
	_sheet(1226, 92, 358, 604)
	var sc := UI.scroll(UI.vbox(12))
	sc.position = Vector2(1246, 106)
	sc.size = Vector2(320, 576)
	page.add_child(sc)
	var v: VBoxContainer = sc.get_child(0)
	v.add_child(UI.label(names[at], 29, UI.GOLD, true))
	match at:
		"tower":
			v.add_child(UI.para("100 floors, with a Keeper on every tenth. Your team is healed between floors. Each floor pays Bellmarks the first time.", 18))
			v.add_child(UI.label("Cleared: %d of 100" % int(Game.s.tower), 23, UI.GOOD))
			_go(v, "Open Tower", Db.tower.unlock, func(): Nav.go("ui/tower"))
		"arena":
			v.add_child(UI.para("200 teams, each with its own plan. Beat one of the five above you to take its place. Higher places pay more Gold every day.", 18))
			v.add_child(UI.label("Your place: %s" % (str(Contests.rank()) if Contests.rank() < 201 else "not ranked"), 23, UI.GOOD))
			_go(v, "Open Arena", Db.arena.unlock, func(): Nav.go("ui/arena"))
		"survival":
			var s: Dictionary = Db.modes.survival
			v.add_child(UI.para(s.desc, 17))
			v.add_child(UI.label("Best: %d wins" % int(Game.s.best_wave), 23, UI.GOOD))
			_go(v, "Begin", s.unlock, func(): Nav.go("ui/team", {"run": Game.survival_run()}))
			v.add_child(UI.label("Bellmarks this week", 18, UI.GOLD))
			for k in s.marks: v.add_child(UI.label("%s %d wins: %d" % ["★" if Game.week_waves() >= int(k[0]) else "•", int(k[0]), int(k[1])], 17, UI.GOOD if Game.week_waves() >= int(k[0]) else UI.TEXT))
			v.add_child(UI.para("A new week starts on Monday. You keep everything when you stop or fall.", 16, UI.DIM))
		"training":
			var tr: Dictionary = Db.modes.training
			v.add_child(UI.para(tr.desc, 18))
			var row := UI.hbox(8)
			var l := UI.label("", 21, UI.GOLD)
			l.size_flags_horizontal = SIZE_EXPAND_FILL
			var up := func(n: int): _lv = clampi(_lv + n, 1, 60); l.text = "Enemy Lv %d" % _lv
			up.call(0)
			row.add_child(l)
			row.add_child(UI.button("-", func(): up.call(-1), "dark", 26, Vector2(64, 56)))
			row.add_child(UI.button("+", func(): up.call(1), "dark", 26, Vector2(64, 56)))
			v.add_child(row)
			for i in tr.sets.size(): v.add_child(UI.button(tr.sets[i].name, func(): Nav.go("ui/team", {"run": Game.training_run(i, _lv)}), "dark", 20, Vector2(200, 58)))
		_:
			var d: Dictionary = Db.modes.dungeons.filter(func(x): return x.id == at)[0]
			v.add_child(UI.label("Enemies from Lv %d" % int(d.lv), 20, UI.GOOD))
			if Game.s.dungeon.has(d.id): v.add_child(UI.stars(int(Game.s.dungeon[d.id]), 3, 28))
			v.add_child(UI.para(d.desc, 18))
			_go(v, "Enter", d.unlock, func(): Nav.go("ui/team", {"run": Game.dungeon_run(d.id)}))

func _go(v: VBoxContainer, text: String, need: String, cb: Callable) -> void:
	if Game.mode_unlocked(need): v.add_child(UI.button(text, cb, "red", 24, Vector2(200, 66)))
	else: v.add_child(UI.label("Opens after stage %s" % need, 19, UI.BAD))

func on_back() -> void: Nav.go("ui/town")
