extends Place
## The Arena: five teams stand on the steps above you, the highest at the top. Beating one takes their place.
var args := {}

func _ready() -> void:
	Sound.music("arena")
	open("places/arena")
	fill()

func fill() -> void:
	clear()
	var here := Contests.rank()
	var l := Contests.rivals()
	var open_ := Game.mode_unlocked(Db.arena.unlock)
	# Few teams are left near the top, so they keep to the upper steps.
	for i in l.size():
		var place: int = l[l.size() - 1 - i]
		var x := 300.0 + (i + 5 - l.size()) * 252
		var top := 546.0 - (i + 5 - l.size()) * 52
		var tm := Contests.team_at(place)
		var ids: Array = tm.team.map(func(m): return m[0])
		ids.erase(tm.leader)
		var a := _p("units/%s_full" % tm.leader, x - 145, top - 268, 290, 290)
		a.flip_h = true
		var who := Kit.press(Vector2(180, 236), Vector2(x - 90, top - 236), _look.bind(place))
		who.set_meta("word", "leader %d" % place)
		page.add_child(who)
		_t("%d" % place, x - 118, top + 18, 60, 36, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_LEFT, true)
		Kit.fitted(_t(tm.name, x - 118 + 24 * str(place).length(), top + 16, 236 - 24 * str(place).length(), 17, Color("fff0dc"), HORIZONTAL_ALIGNMENT_RIGHT), 232 - 24 * str(place).length())
		_t("%s  Lv %d" % [tm.style, Contests.team_lv(tm)], x - 58, top + 42, 176, 15, Color("d0c4d0"), HORIZONTAL_ALIGNMENT_RIGHT)
		if tm.kind != "": _t(tm.kind, x - 118, top - 34, 236, 17, Color("ff9a5a"), HORIZONTAL_ALIGNMENT_CENTER)
		for k in ids.size():
			var c := UI.card(ids[k], 54, "", _look.bind(place))
			c.position = Vector2(x - 116 + k * 59, top + 70)
			page.add_child(c)
		if open_: page.add_child(Kit.button("Challenge", Vector2(x - 78, top + 131), Vector2(156, 44), _fight.bind(place), "red" if i < l.size() - 1 else "orange", 20))
	if here > 1: _stand("toma", 84, 716, 330)
	else: _stand("toma", 1308, 344, 330)
	_sheet(16, 12, 520, 150, 0.84)
	_t("Your place", 38, 22, 200, 18, UI.DIM)
	_t(str(here) if here <= 200 else "Not ranked", 38, 44, 260, 50 if here <= 200 else 34, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_t("Best %d" % int(Game.s.arena.best) if int(Game.s.arena.best) < 201 else "Climb onto the ladder", 38, 122, 250, 17)
	_t("Matches left today: %d" % Contests.tries(), 250, 24, 270, 18, UI.GOOD if Contests.tries() > 0 else UI.BAD, HORIZONTAL_ALIGNMENT_RIGHT)
	if here > 1: _t("Rank %d pays %d Gold, once" % [Contests.next_prize(), int(Db.arena.step_gold)], 200, 122, 320, 17, UI.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	if Contests.tries() < 1: page.add_child(Kit.button("One more: %d Gold" % int(Db.arena.extra), Vector2(300, 56), Vector2(220, 50), func(): _say(Contests.arena_more(), "One more match"), "orange", 19))
	var w := Contests.wage()
	if int(w[0]) > 0:
		if Contests.can_wage(): page.add_child(Kit.button("Collect pay: %d Gold" % w[0], Vector2(560, 16), Vector2(270, 56), func():
			var got := Contests.take_wage()
			_say("", "+%d Gold, +%d Star Dust" % got), "red", 20))
		else: _t("Today's pay collected", 560, 24, 270, 18, UI.GOOD)
	elif here > 200: _t("The top 200 are paid Gold every day", 560, 24, 400, 18, Color("e8dcc8"))
	if here == 1: _t("Nobody stands above you.", 500, 330, 700, 44, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_CENTER, true)
	if not open_: _t("Matches open after stage %s" % Db.arena.unlock, 560, 60, 500, 21, UI.BAD)
	corner(["gold", "dust"], on_back)

func _say(err: String, good: String) -> void:
	Nav.toast(err if err != "" else good, err != "")
	if err == "": Sound.sfx("coin")
	fill()

func _fight(place: int) -> void:
	if Contests.tries() < 1: Nav.toast("No matches left today.", true)
	else: Nav.go("ui/team", {"run": Contests.arena_run(place)})

func _look(place: int) -> void:
	var tm := Contests.team_at(place)
	var o := UI.overlay(640)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(UI.center(UI.label("%d  %s" % [place, tm.name], 32, UI.GOLD, true)))
	v.add_child(UI.center(UI.label("%s%s   %s" % [tm.style, ", " + tm.kind if tm.kind != "" else "", "★".repeat(int(tm.stars))], 19, UI.DIM)))
	var h := UI.hbox(12)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	for m in tm.team:
		var c := UI.vbox(2)
		var i: int = h.get_child_count()
		var face := UI.card(m[0], 100, "", func(): Preview.foes(Contests.arena_run(place).fights[0], i))
		face.set_meta("word", "look %d" % i)
		face.add_child(Preview.Badge.new(100))
		c.add_child(face)
		c.add_child(UI.center(UI.label(Db.unit_name(m[0]).get_slice(" ", 0), 17, UI.GOLD if m[0] == tm.leader else UI.TEXT)))
		c.add_child(UI.center(UI.label("Lv %d" % int(m[1]), 16, UI.DIM)))
		h.add_child(c)
	v.add_child(h)
	v.add_child(UI.button("Close", func(): Nav.close(o), "dark"))
	Nav.open(o)

func on_back() -> void: Nav.go("ui/trials")
