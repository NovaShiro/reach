class_name Outcome extends Place
## The end of a battle: dawn over the banners after a win, rain over the broken gate after a loss. Everything stays readable at a glance:
## the fighter who did most stands on the left, the team's numbers are on the right.
var fight: Control
var r: Dictionary
var pay: Dictionary
var won := false

func _init(battle: Control, result: Dictionary, reward: Dictionary) -> void:
	fight = battle
	r = result
	pay = reward
	won = r.outcome == "win" or not pay.is_empty()
	set_meta("no_back", true)
	UI.full(self)

func _ready() -> void:
	open("places/dawn" if won and not r.get("fate", false) else "places/rain")
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)
	var run: Dictionary = fight.run
	_hero()
	var title: String = {"win": "Victory", "lose": "Defeat", "draw": "Draw"}[r.outcome]
	if r.get("fate", false): title = "You Held Out"
	if run.mode == "survival": title = "%d won in a row" % (fight.index + (1 if r.outcome == "win" else 0))
	if run.mode == "boss": title = "%s damage" % UI.commas(int(r.dealt))
	var head := _t(title, 690, 14, 600, 72 if title.length() < 9 else 52, Color("ffe6a4") if won else Color("b8c4dc"), HORIZONTAL_ALIGNMENT_LEFT, true)
	head.pivot_offset = Vector2(60, 50)
	head.scale = Vector2(1.5, 1.5)
	head.create_tween().tween_property(head, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if r.outcome == "win" and run.mode != "boss":
		for i in 3: _star(Vector2(1080 + i * 84, 66), r.got[i], 0.35 + i * 0.16)
		_seal(str(r.grade))
	var note := "%s in %d round%s." % [r.why, r.rounds, "" if int(r.rounds) == 1 else "s"]
	var starred: bool = run.mode in ["story", "elite", "dungeon"]
	if r.outcome == "win" and starred: _aims()
	else: _t(note + ("  No stars: the battle was not won." if starred else ""), 694, 114, 870, 18, Color("e8dccc"))
	var y := _table()
	var low := UI.vbox(4)
	low.position = Vector2(690, y + (8 if won else 24))
	low.size = Vector2(880, 630 - y)
	low.alignment = BoxContainer.ALIGNMENT_CENTER if won else BoxContainer.ALIGNMENT_BEGIN
	low.mouse_filter = MOUSE_FILTER_IGNORE
	page.add_child(low)
	if not pay.is_empty(): _rewards(low, run)
	elif run.mode == "trial" and won: low.add_child(UI.center(UI.label("Practice only: nothing won, nothing changed", 20, UI.DIM, false, 6)))
	elif r.outcome != "win":
		low.add_child(UI.center(UI.para(fight._advice(r), 20)))
		_beast(low, r.get("blade_got", {}))
	var go := func(): Nav.go("battle/battle", {"run": run})
	var x := 690.0
	for b in [["Full Log", fight._full_log, "dark", 190], ["Fighters", func(): Nav.go("ui/fighter"), "dark", 190], ["Formation", func(): Nav.go("ui/team", {"run": fight.coming()} if not run.mode in ["survival", "boss", "trial"] else {}), "dark", 190], ["Continue", fight._leave, "red", 262] if won else ["Try Again", go, "red", 262]]:
		page.add_child(Kit.button(b[0], Vector2(x, 646), Vector2(b[3], 60), b[1], b[2], 23))
		x += b[3] + 16

## Whoever dealt the most, or on a loss whoever held out.
func _hero() -> void:
	var best: Dictionary = r.fighters[0]
	for f in r.fighters: if int(f.tally.dealt) > int(best.tally.dealt): best = f
	var a := _p("units/%s_full" % Game.look(best.id, int(fight.run.fights[0].trial[1]) if fight.run.mode == "trial" and best.id == fight.run.id else -1), 0, 66, 650, 640)
	a.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if not won: a.modulate = Color(0.55, 0.6, 0.72)
	a.position.x = -60
	a.create_tween().tween_property(a, "position:x", 10.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_t("Did the most" if won else "Fought hardest", 30, 600, 300, 18, Color("ffcf7a") if won else Color("9cb0d0"))
	_t(Db.unit_name(best.id), 30, 626, 600, 40, Color("fff2d8"), HORIZONTAL_ALIGNMENT_LEFT, true)

## What each star was for, and whether it was won.
func _aims() -> void:
	var h := UI.hbox(26)
	h.position = Vector2(694, 112)
	h.mouse_filter = MOUSE_FILTER_IGNORE
	for i in 3:
		var t: String = r.aims[i]
		if not r.got[i] and i == 1 and int(r.alive) < int(r.team): t += " (%d fell)" % (int(r.team) - int(r.alive))
		if not r.got[i] and i == 2 and not r.has("fate") and fight.run.fights.size() == 1: t += " (took %d)" % int(r.rounds)
		h.add_child(UI.label(("★ " if r.got[i] else "☆ ") + t, 18, Color("ffd45c") if r.got[i] else Color("a89cac"), false, 6))
	page.add_child(h)

func _star(at: Vector2, full: bool, wait: float) -> void:
	var c := Control.new()
	c.position = at
	c.mouse_filter = MOUSE_FILTER_IGNORE
	page.add_child(c)
	c.draw.connect(func():
		var p := PackedVector2Array()
		for i in 10: p.append(Vector2.UP.rotated(i * TAU / 10) * (35.0 if i % 2 == 0 else 15.5))
		c.draw_colored_polygon(p, Color("ffd45c") if full else Color(0.08, 0.05, 0.1, 0.7))
		p.append(p[0])
		c.draw_polyline(p, Color("5c3408"), 5.0, true)
		c.draw_polyline(p, Color("fff0b8") if full else Color("7c6c80"), 2.0, true))
	if not full: return
	c.scale = Vector2.ZERO
	var t := c.create_tween()
	t.tween_interval(wait)
	t.tween_callback(func(): Sound.sfx("tick", 0.0))
	t.tween_property(c, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _seal(grade: String) -> void:
	var c := Control.new()
	c.position = Vector2(1480, 68)
	c.mouse_filter = MOUSE_FILTER_IGNORE
	page.add_child(c)
	c.draw.connect(func():
		c.draw_circle(Vector2.ZERO, 50, Color("8c1c24"), true, -1, true)
		c.draw_arc(Vector2.ZERO, 50, 0, TAU, 64, Color("e8bc6c"), 3.0, true)
		c.draw_arc(Vector2.ZERO, 42, 0, TAU, 64, Color(1, 0.8, 0.5, 0.45), 1.5, true))
	c.add_child(Kit.text(grade, Vector2(-50, -46), Vector2(100, 72), 52, Color("fff0c8"), HORIZONTAL_ALIGNMENT_CENTER, Color("3c0a10")))
	c.add_child(Kit.text("Rank", Vector2(-50, 16), Vector2(100, 24), 15, Color("ffd8a0"), HORIZONTAL_ALIGNMENT_CENTER, Color("3c0a10"), false, 4))
	c.scale = Vector2(2.6, 2.6)
	c.modulate.a = 0.0
	var t := c.create_tween()
	t.tween_interval(0.9)
	t.tween_property(c, "scale", Vector2.ONE, 0.16).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(c, "modulate:a", 1.0, 0.1)

func _table() -> float:
	var blade: Dictionary = r.get("blade", {})
	var got: Dictionary = pay.get("blade", r.get("blade_got", {}))
	var n: int = r.fighters.size()
	var tall := 54.0
	var h := 40 + n * tall + (52 if not blade.is_empty() or not got.is_empty() else 6)
	_sheet(690, 148, 880, h, 0.86)
	for c in [["Damage dealt", 912, 200], ["Taken", 1150, 90], ["Healed", 1250, 90], ["Defeated", 1346, 90], ["EXP", 1446, 110]]: _t(c[0], c[1], 154, c[2], 15, Color("b8a894"))
	var best: int = r.fighters.reduce(func(m, f): return maxi(m, int(f.tally.dealt)), 1)
	var y := 184.0
	for f in r.fighters:
		var c := UI.card(f.id, 48)
		c.position = Vector2(706, y)
		if not f.alive: c.modulate = Color(0.5, 0.45, 0.5)
		page.add_child(c)
		_t(Db.heroes[f.id].name.get_slice(" ", 0) + ("" if f.alive else " (fell)"), 766, y + 9, 140, 19, UI.GOLD if f.alive else UI.BAD)
		var top := int(f.tally.dealt) == best
		var b := Bar.new(Color("e0a030") if top else Color("a8403c"), Vector2(212, 9))
		b.position = Vector2(912, y + 34)
		b.put(0.0, true)
		page.add_child(b)
		b.put(float(f.tally.dealt) / best)
		_t(UI.commas(f.tally.dealt), 912, y + 3, 200, 20, Color("ffd86a") if top else Color("f4ece0"))
		_t(UI.commas(f.tally.taken), 1150, y + 9, 90, 18, Color("e8dcd0"))
		_t(UI.commas(int(f.tally.healed) + int(f.tally.shielded)), 1250, y + 9, 90, 18, Color("e8dcd0"))
		_t(str(f.tally.kills), 1346, y + 9, 90, 18, Color("e8dcd0"))
		var lv: Array = pay.get("levels", {}).get(f.id, [1, 1])
		if not pay.is_empty() and pay.exp != 0: _t("Lv %d, up!" % lv[1] if lv[1] > lv[0] else "+%d" % pay.exp, 1446, y + 9, 110, 18, UI.GOOD if lv[1] > lv[0] else UI.DIM)
		y += tall
	if h > 47 + n * tall:
		var id: String = blade.id if blade.has("id") else got.id
		_p("blades/%s_card" % id, 706, y - 1, 92, 46)
		_t(Spirits.blade(id).name, 806, y + 8, 200, 19, SpiritPic.GLOW[id].lightened(0.35), HORIZONTAL_ALIGNMENT_LEFT, true)
		if int(blade.get("dealt", 0)) > 0: _t("%s damage" % UI.commas(int(blade.dealt)), 1000, y + 8, 200, 18)
		if int(got.get("step", 0)) > 0: _t("%d%%  (+%d%%)%s" % [got.pct, got.step, "   Lv %d, up!" % got.to if got.to > got.from else ""], 1250, y + 8, 310, 18, UI.GOOD, HORIZONTAL_ALIGNMENT_RIGHT)
	return 148 + h

func _rewards(v: VBoxContainer, run: Dictionary) -> void:
	var w := UI.hbox(16)
	w.alignment = BoxContainer.ALIGNMENT_CENTER
	if run.mode == "training": w.add_child(UI.label("Training only: no rewards", 20, UI.DIM, false, 6))
	else: w.add_child(UI.money("coins", int(pay.coins), 25))
	for it in pay.items:
		w.add_child(UI.item_icon(it, 58))
		w.add_child(UI.label(Game.item_name(it), 20, UI.item_color(it), false, 6))
	for k in ["gold", "marks", "dust", "tokens", "shards"]: if int(pay.get(k, 0)) > 0: w.add_child(UI.money(k, int(pay[k]), 25))
	if run.mode == "story":
		var ch := Db.chapter(int(Db.stage(run.id).chapter))
		w.add_child(UI.label("Chapter %d: %d of %d" % [int(ch.id), ch.stages.filter(func(x): return Game.s.cleared.has(x.id)).size(), ch.stages.size()], 18, UI.TEXT, false, 6))
	if pay.has("climb"): w.add_child(UI.label("Up from rank %d to %d" % pay.climb, 24, UI.GOOD, false, 6))
	if pay.get("record", false): w.add_child(UI.label("New best!", 22, UI.GOOD, false, 6))
	v.add_child(w)
	if pay.has("join"): v.add_child(UI.center(UI.label("%s joined your team!" % Db.unit_name(pay.join), 24, UI.GOOD, true, 7)))
	_beast(v, pay.get("blade", {}))
	if pay.levels.values().any(func(x): return x[1] > x[0]): Sound.sfx("level", 0)

func _beast(v: VBoxContainer, got: Dictionary) -> void:
	var id := str(got.get("new", ""))
	if id != "": v.add_child(UI.center(UI.label("A new spirit blade answers you: %s, %s" % [Spirits.blade(id).name, Spirits.blade(id).title], 22, UI.GOOD, true, 7)))
