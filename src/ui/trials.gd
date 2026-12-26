extends Control
## Dungeons, survival and training. All use the same combat engine as the story.
var args := {}
var _lv := 5

func _ready() -> void:
	Sound.music("town")
	UI.backdrop(self, "bg/belltower", 0.5)
	_lv = int(Game.s.heroes.toma.lv)
	var m := UI.safe(self, 18)
	var v := UI.vbox(14)
	m.add_child(v)
	v.add_child(UI.header("Trials", on_back))
	var h := UI.hbox(14)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(h)
	var a := _col(h, "Dungeons")
	for d in Db.modes.dungeons:
		a.add_child(UI.label("%s   Lv %d" % [d.name, int(d.lv)], 22, UI.GOLD))
		if Game.s.dungeon.has(d.id): a.add_child(UI.stars(int(Game.s.dungeon[d.id]), 3, 20))
		a.add_child(UI.para(d.desc, 17))
		_go(a, "Enter", d.unlock, func(): return Game.dungeon_run(d.id))
	var s: Dictionary = Db.modes.survival
	var b := _col(h, s.name)
	b.add_child(UI.para(s.desc, 18))
	b.add_child(UI.label("Best wave: %d" % int(Game.s.best_wave), 24, UI.GOLD, true))
	b.add_child(UI.para("Rewards grow with every wave. One extra item for every 5 waves. You keep them when you stop or fall.", 17, UI.DIM))
	_go(b, "Begin", s.unlock, func(): return Game.survival_run())
	var t: Dictionary = Db.modes.training
	var c := _col(h, t.name)
	c.add_child(UI.para(t.desc, 18))
	var row := UI.hbox(8)
	var l := UI.label("", 20, UI.GOLD)
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	var up := func(n: int): _lv = clampi(_lv + n, 1, 45); l.text = "Enemy Lv %d" % _lv
	up.call(0)
	row.add_child(l)
	row.add_child(UI.button("-", func(): up.call(-1), "dark", 26, Vector2(64, 56)))
	row.add_child(UI.button("+", func(): up.call(1), "dark", 26, Vector2(64, 56)))
	c.add_child(row)
	for i in t.sets.size(): c.add_child(UI.button(t.sets[i].name, func(): Nav.go("ui/team", {"run": Game.training_run(i, _lv)}), "dark", 20, Vector2(200, 58)))

func _col(h: HBoxContainer, title: String) -> VBoxContainer:
	var p := UI.panel("panel", 24)
	p.size_flags_horizontal = SIZE_EXPAND_FILL
	p.size_flags_stretch_ratio = 1.0
	p.custom_minimum_size.x = 300
	h.add_child(p)
	var v := UI.vbox(10)
	p.add_child(UI.scroll(v))
	v.add_child(UI.label(title, 27, UI.GOLD, true))
	return v

func _go(v: VBoxContainer, text: String, need: String, make: Callable) -> void:
	if Game.mode_unlocked(need): v.add_child(UI.button(text, func(): Nav.go("ui/team", {"run": make.call()}), "red", 23, Vector2(200, 62)))
	else: v.add_child(UI.label("Opens after stage %s" % need, 19, UI.BAD))

func on_back() -> void: Nav.go("ui/town")
