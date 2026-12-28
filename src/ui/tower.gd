extends Place
## The Trial Tower, cut open: five storeys at a time, with whoever waits on each. Cleared floors can be replayed for coins and EXP.
var args := {}
var at := 1
var low := 1 # lowest storey on screen

func _ready() -> void:
	Sound.music("deep")
	at = mini(int(Game.s.tower) + 1, 100)
	low = clampi(at - 1, 1, 96)
	open("places/tower")
	fill()

func _move(n: int) -> void:
	low = clampi(low + n, 1, 96)
	fill()

func fill() -> void:
	clear()
	var done := int(Game.s.tower)
	for k in 5:
		var i := low + 4 - k
		var f: Dictionary = Db.tower.floors[i - 1]
		var y := -4.0 + k * 140
		if i == at:
			var g := ColorRect.new()
			g.color = Color(1, 0.72, 0.3, 0.26)
			g.position = Vector2(130, y + 20)
			g.size = Vector2(720, 90)
			g.mouse_filter = MOUSE_FILTER_IGNORE
			page.add_child(g)
		var foes: Array = f.foes
		for j in foes.size():
			var id: String = foes[j][0]
			var big := 104.0
			var p := _p("units/%s_face" % Db.look(id), 372 + j * 88, y + 112 - big, big, big)
			p.material = Db.wash(id)
			p.flip_h = true
			if i > done + 1: p.modulate = Color(0.1, 0.07, 0.13)
		_t(str(i), 196, y + 22, 100, 46, Color("ffe2a0") if i <= done + 1 else Color("a898a0"), HORIZONTAL_ALIGNMENT_LEFT, true)
		_t("Keeper" if f.boss else ("Cleared" if i <= done else ("Next" if i == done + 1 else "Sealed")), 196, y + 82, 160, 18, Color("ff8a5a") if f.boss else (UI.GOOD if i <= done + 1 else UI.DIM))
		if i <= done: _t("★", 290, y + 28, 40, 30, UI.GOLD)
		var b := Kit.press(Vector2(720, 126), Vector2(130, y + 10), func():
			Sound.sfx("tap")
			at = i
			fill())
		b.set_meta("word", "floor%d" % i)
		page.add_child(b)
	for x in [["▲", 5, 120], ["▼", -5, 540]]:
		if (int(x[1]) > 0 and low < 96) or (int(x[1]) < 0 and low > 1): page.add_child(Kit.button(x[0], Vector2(18, x[2]), Vector2(64, 78), _move.bind(int(x[1])), "red", 30))
	var fl: Dictionary = Db.tower.floors[at - 1]
	var run := Game.tower_run(at)
	_sheet(980, 92, 604, 604, 0.86)
	_t("Floor %d" % at, 1006, 102, 330, 44, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_t("Enemies Lv %d" % int(run.lv), 1290, 116, 270, 21, UI.TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
	Kit.fitted(_t(fl.name + (", Keeper of this floor" if fl.boss else ""), 1006, 164, 556, 22, Color("ff9a6a") if fl.boss else Color("e8dcd0")), 550)
	var field := UI.mini_field(run.fights[0].foes, 84, true, run.fights[0])
	field.position = Vector2(1138, 206)
	page.add_child(field)
	var y := 508.0
	if fl.twist != "": _n("Special rule: " + Db.tower.twists[fl.twist].text, 1006, y - 4, 556, 18, UI.BAD)
	_t("First clear: %d Bellmarks%s" % [Game.tower_marks(at), ", already earned" if at <= done else ""], 1006, 556, 340, 18, UI.DIM if at <= done else UI.GOOD)
	_t("Your team power: %s" % UI.commas(Game.team_power()), 1006, 590, 340, 18, Color("d8ccd8"))
	if at % 5 == 0: _t("Also a Thornweave piece", 1006, 624, 340, 18, UI.DIM if at <= done else UI.GOOD)
	if at <= done + 1: page.add_child(Kit.button("Prepare", Vector2(1352, 594), Vector2(210, 74), func(): Nav.go("ui/team", {"run": run}), "red", 28))
	else: _t("Clear floor %d first" % (at - 1), 1330, 616, 232, 20, UI.BAD, HORIZONTAL_ALIGNMENT_RIGHT)
	corner(["marks"], on_back)

func on_back() -> void: Nav.go("ui/trials")
