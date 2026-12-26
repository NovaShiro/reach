extends Control
## The Trial Tower: 100 floors, climbed one at a time. Cleared floors can be replayed for coins and EXP.
var args := {}
var at := 1
var _side: VBoxContainer
var _list: VBoxContainer

func _ready() -> void:
	Sound.music("town")
	UI.backdrop(self, "bg/belltower", 0.5)
	at = mini(int(Game.s.tower) + 1, 100)
	var m := UI.safe(self, 18)
	var v := UI.vbox(12)
	m.add_child(v)
	v.add_child(UI.header("Trial Tower", on_back))
	var h := UI.hbox(16)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(h)
	var lp := UI.panel("panel", 20)
	lp.custom_minimum_size.x = 440
	h.add_child(lp)
	_list = UI.vbox(6)
	var sc := UI.scroll(_list)
	lp.add_child(sc)
	var rp := UI.panel("panel", 24)
	rp.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(rp)
	_side = UI.vbox(10)
	rp.add_child(UI.scroll(_side))
	_fill()
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(sc) and at > 3: sc.scroll_vertical = int(_list.get_child(at - 1).position.y - 120)

func _fill() -> void:
	for n in [_list, _side]:
		for c in n.get_children():
			n.remove_child(c)
			c.queue_free()
	var done := int(Game.s.tower)
	for i in range(1, 101):
		var f: Dictionary = Db.tower.floors[i - 1]
		var b := UI.button("   %d   %s%s" % [i, f.name, "   ★" if i <= done else ""], func(): at = i; _fill(), "gold" if i == at else ("red" if f.boss else "dark"), 18, Vector2(380, 52))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if i > done + 1: b.modulate = Color(0.6, 0.56, 0.66)
		_list.add_child(b)
	var fl: Dictionary = Db.tower.floors[at - 1]
	var run := Game.tower_run(at)
	_side.add_child(UI.label("Floor %d" % at, 34, UI.GOLD, true))
	_side.add_child(UI.label("%s   Lv %d%s" % [fl.name, int(run.lv), "   Keeper" if fl.boss else ""], 21, UI.BAD if fl.boss else UI.TEXT))
	if fl.twist != "": _side.add_child(UI.para("Special rule: " + Db.tower.twists[fl.twist].text, 20, UI.BAD))
	_side.add_child(UI.mini_field(fl.foes, 78))
	_side.add_child(UI.label("First clear: %d Bellmarks%s" % [Game.tower_marks(at), "  (already earned)" if at <= done else ""], 20, UI.DIM if at <= done else UI.GOOD))
	_side.add_child(UI.label("Your team power: %s" % UI.commas(Game.team_power()), 18, UI.DIM))
	if at <= done + 1: _side.add_child(UI.button("Prepare", func(): Nav.go("ui/team", {"run": run}), "red", 25, Vector2(240, 66)))
	else: _side.add_child(UI.label("Clear floor %d first" % (at - 1), 20, UI.BAD))

func on_back() -> void: Nav.go("ui/trials")
