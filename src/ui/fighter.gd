extends Control
var args := {}
var id := ""
var _body: HBoxContainer

func _ready() -> void:
	id = args.get("id", Game.s.team[0].id)
	UI.backdrop(self, "bg/forest", 0.55)
	var m := UI.safe(self, 18)
	var v := UI.vbox(12)
	m.add_child(v)
	v.add_child(UI.header("Fighters", on_back))
	_body = UI.hbox(16)
	_body.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(_body)
	_fill()

func _fill() -> void:
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()
	var lp := UI.panel("panel", 20)
	lp.custom_minimum_size.x = 156
	_body.add_child(lp)
	var lv := UI.vbox(8)
	lp.add_child(UI.scroll(lv))
	for h in Game.s.heroes: lv.add_child(UI.card(h, 108, "Lv %d" % int(Game.s.heroes[h].lv), func(): id = h; _fill(), h == id))
	var d: Dictionary = Db.heroes[id]
	var own: Dictionary = Game.s.heroes[id]
	var mid := Control.new()
	mid.size_flags_horizontal = SIZE_EXPAND_FILL
	mid.mouse_filter = MOUSE_FILTER_IGNORE
	_body.add_child(mid)
	var rays := UI.pic("fx/rays", Vector2.ZERO)
	rays.modulate = Color(Db.TONE_COLOR[d.tone], 0.4)
	mid.add_child(rays)
	UI.full(rays)
	var art := UI.pic("units/%s_full" % id, Vector2.ZERO)
	mid.add_child(art)
	UI.full(art)
	var nm := UI.vbox(0)
	nm.mouse_filter = MOUSE_FILTER_IGNORE
	mid.add_child(nm)
	nm.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	nm.grow_vertical = GROW_DIRECTION_BEGIN
	nm.add_child(UI.center(UI.label(d.name, 34, UI.GOLD, true, 10)))
	nm.add_child(UI.center(UI.label(d.title, 20, UI.TEXT, false, 7)))
	var rp := UI.panel("panel", 24)
	rp.custom_minimum_size.x = 520
	_body.add_child(rp)
	var r := UI.vbox(12)
	rp.add_child(UI.scroll(r))
	var top := UI.hbox(10)
	top.add_child(UI.pic("icons/tone_" + d.tone, Vector2(40, 40)))
	top.add_child(UI.label("%s  %s" % [UI.RARITY_NAME[int(d.rarity)], d.role], 24, UI.RARITY[int(d.rarity)], true))
	top.add_child(UI.gap())
	top.add_child(UI.label("Power %s" % UI.commas(Game.power(id)), 24, UI.GOLD, true))
	r.add_child(top)
	var need := Game.exp_need(int(own.lv))
	var maxed := int(own.lv) >= Game.MAX_LEVEL
	r.add_child(UI.label("Level %d   %s" % [int(own.lv), "Highest level" if maxed else "EXP %d of %d" % [int(own.exp), need]], 21))
	var b := Bar.new(Color("5ab0ff"), Vector2(440, 14))
	b.put(1.0 if maxed else float(own.exp) / need, true)
	r.add_child(b)
	var st := Game.stats(id)
	r.add_child(UI.para("%s fighter. In the %s row: %s." % [Db.CLASS_NAME[d["class"]], Db.CLASS_NAME[d["class"]], Db.formation.rows[FormationManager.CLASS_ROW[d["class"]]].match.desc], 18, UI.GOOD))
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 14)
	for k in UI.STAT_NAME:
		g.add_child(UI.label(UI.STAT_NAME[k], 16, UI.DIM))
		g.add_child(UI.label(UI.stat_text(k, st[k]), 18))
	r.add_child(g)
	var eh := UI.hbox(10)
	eh.add_child(UI.label("Equipment", 26, UI.GOLD, true))
	eh.add_child(UI.gap())
	eh.add_child(UI.button("Equip Best", func():
		var n := Game.best_gear(id)
		Nav.toast("%d changed" % n if n > 0 else "Already wearing the best you have")
		Sound.sfx("buff")
		_fill(), "dark", 18, Vector2(140, 52)))
	r.add_child(eh)
	for sl in ["weapon", "armour", "charm"]: r.add_child(_slot(sl))
	r.add_child(UI.label("Skills", 26, UI.GOLD, true))
	for sk in d.skills: r.add_child(_skill(sk, own))
	r.add_child(UI.label("Always active", 26, UI.GOLD, true))
	for p in d.passives: r.add_child(UI.para("%s: %s" % [Db.passives[p].name, Db.passives[p].desc], 18))
	var mates := Synergy.partners(id, Db.heroes.keys()).slice(0, 4)
	if not mates.is_empty(): r.add_child(UI.label("Works well with", 26, UI.GOLD, true))
	for f in mates:
		var row := UI.hbox(12)
		row.add_child(UI.card(f.id, 66))
		var why := UI.vbox(2)
		why.size_flags_horizontal = SIZE_EXPAND_FILL
		why.add_child(UI.label(Db.unit_name(f.id).get_slice(" ", 0) + ("" if Game.s.heroes.has(f.id) else "  (not with you yet)"), 19, UI.GOLD))
		for l in f.links.slice(0, 2): why.add_child(UI.para(l.text, 16))
		row.add_child(why)
		r.add_child(row)
	r.add_child(UI.label("Story", 26, UI.GOLD, true))
	r.add_child(UI.para(d.bio, 19))

func _skill(sk: String, own: Dictionary) -> Control:
	var s: Dictionary = Db.skills[sk]
	var h := UI.hbox(12)
	var ic := UI.pic("icons/sk_" + sk, Vector2(66, 66))
	ic.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(ic)
	var v := UI.vbox(0)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	var kind: String = {"basic": "Basic", "ult": "Ultimate, at full Resonance"}.get(s.get("kind", ""), "Once per battle" if s.has("limit") else "Every %d turns" % (int(s.get("cd", 0)) + 1))
	v.add_child(UI.label("%s  Lv %d" % [s.name, int(own.skills[sk])], 20, UI.GOLD))
	v.add_child(UI.label(kind, 16, UI.DIM))
	v.add_child(UI.para(s.desc, 17))
	h.add_child(v)
	var up := UI.button("Mastered" if int(own.skills[sk]) >= Game.MAX_SKILL else "Upgrade\n%d" % Game.skill_cost(id, sk), func():
		var err := Game.upgrade_skill(id, sk)
		if err != "": Nav.toast(err, true)
		else:
			Sound.sfx("level")
			Nav.toast("%s is now level %d: 8%% stronger" % [s.name, int(own.skills[sk])])
			_fill(), "gold" if Game.skill_cost(id, sk) <= int(Game.s.coins) else "dark", 17, Vector2(112, 62))
	up.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(up)
	return h

func _slot(sl: String) -> Control:
	var it := Game.item(int(Game.s.heroes[id].gear.get(sl, -1)))
	var h := UI.hbox(12)
	if it.is_empty(): h.add_child(UI.gap(false, 60))
	else: h.add_child(UI.item_icon(it, 60))
	var v := UI.vbox(0)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(UI.label(sl.capitalize() + ": empty" if it.is_empty() else Game.item_name(it), 19, UI.DIM if it.is_empty() else UI.item_color(it)))
	if not it.is_empty(): v.add_child(UI.para(UI.item_text(it), 16))
	h.add_child(v)
	h.add_child(UI.button("Change", _bag.bind(sl), "dark", 18, Vector2(112, 54)))
	return h

func _bag(sl: String) -> void:
	var o := UI.overlay(900)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(UI.center(UI.label("Choose %s" % sl, 28, UI.GOLD, true)))
	var list := UI.vbox(8)
	var sc := UI.scroll(list)
	sc.custom_minimum_size.y = 400
	v.add_child(sc)
	var redo := func(): Nav.close(o); _fill(); _bag(sl)
	var have: Array = Game.s.bag.filter(func(i): return Db.items.bases[i.base].slot == sl)
	have.sort_custom(func(a, b): return Game.item_power(a, id) > Game.item_power(b, id))
	if have.is_empty(): list.add_child(UI.center(UI.label("Nothing here yet. Battles and dungeons drop equipment.", 20, UI.DIM)))
	var now := Game.item(int(Game.s.heroes[id].gear.get(sl, -1)))
	var base := {} if now.is_empty() else Game.item_stats(now)
	for it in have:
		var h := UI.hbox(10)
		h.add_child(UI.item_icon(it, 58))
		var t := UI.vbox(0)
		t.size_flags_horizontal = SIZE_EXPAND_FILL
		var w := Game.wearer(int(it.uid))
		t.add_child(UI.label("%s   Lv %d%s" % [Game.item_name(it), int(it.lv), "" if w == "" else "   worn by " + Db.unit_name(w).get_slice(" ", 0)], 19, UI.item_color(it)))
		t.add_child(UI.para(UI.item_text(it), 16))
		if w != id:
			var n := Game.item_stats(it)
			var parts := []
			for k in UI.STAT_NAME:
				var df := int(n.get(k, 0)) - int(base.get(k, 0))
				if df != 0: parts.append("%s %+d" % [UI.STAT_NAME[k], df])
			t.add_child(UI.para("Change: " + ", ".join(parts), 15, UI.GOOD if Game.item_power(it, id) > (0.0 if now.is_empty() else Game.item_power(now, id)) else UI.BAD))
		h.add_child(t)
		h.add_child(UI.button("Take Off" if w == id else "Equip", func():
			if w == id: Game.unequip(id, sl)
			else: Game.equip(id, int(it.uid))
			redo.call(), "red" if w != id else "dark", 17, Vector2(104, 54)))
		h.add_child(UI.button("Enhance\n%d" % Game.enhance_cost(it), func():
			var err := Game.enhance(int(it.uid))
			if err != "": Nav.toast(err, true)
			else:
				Sound.sfx("level")
				redo.call(), "gold", 16, Vector2(108, 58)))
		h.add_child(UI.button("Sell\n%d" % Game.sell_value(it), func(): UI.confirm("Sell %s?" % Game.item_name(it), "You get %d coins." % Game.sell_value(it), "Sell", func(): Game.sell(int(it.uid)); Sound.sfx("coin"); redo.call()), "dark", 16, Vector2(90, 58)))
		list.add_child(h)
	v.add_child(UI.button("Close", func(): Nav.close(o), "dark"))
	Nav.open(o)

func on_back() -> void: Nav.go("ui/town")
