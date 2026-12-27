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
	var art := UI.pic("units/%s_full" % Game.look(id), Vector2.ZERO)
	mid.add_child(art)
	UI.full(art)
	if Storm.on(id): Storm.wrap(mid, art, 0.9)
	var nm := UI.vbox(0)
	nm.mouse_filter = MOUSE_FILTER_IGNORE
	mid.add_child(nm)
	nm.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	nm.grow_vertical = GROW_DIRECTION_BEGIN
	nm.add_child(UI.center(UI.label(d.name, 34, UI.GOLD, true, 10)))
	nm.add_child(UI.center(UI.label(d.title, 20, UI.TEXT, false, 7)))
	var rp := UI.panel("panel", 24)
	rp.custom_minimum_size.x = 560
	_body.add_child(rp)
	var r := UI.vbox(5)
	rp.add_child(UI.scroll(r))
	var top := UI.hbox(10)
	top.add_child(UI.pic("icons/tone_" + d.tone, Vector2(40, 40)))
	top.add_child(UI.label("%s  %s" % [UI.RARITY_NAME[int(d.rarity)], d.role], 24, UI.RARITY[int(d.rarity)], true))
	top.add_child(UI.gap())
	top.add_child(UI.label("Power %s" % UI.commas(Game.power(id)), 24, UI.GOLD, true))
	r.add_child(top)
	var need := Game.exp_need(int(own.lv))
	var maxed := int(own.lv) >= Game.cap(id)
	var lr := UI.hbox(8)
	r.add_child(lr)
	lr.add_child(UI.label("Level %d   %s" % [int(own.lv), ("Highest level" if Game.cap(id) == Game.MAX_LEVEL or not Game.can_reborn(id) else "Reincarnate to grow further") if maxed else "EXP %d of %d" % [int(own.exp), need]], 19))
	lr.add_child(UI.gap())
	lr.add_child(UI.stars(Events.stars(id), 5, 22))
	if Events.stars(id) < 5: lr.add_child(UI.button("Raise", _star, "gold" if int(Game.s.dust) >= int(Events.star_cost(id).dust) and int(Game.s.marks) >= int(Events.star_cost(id).marks) else "dark", 16, Vector2(84, 40)))
	var b := Bar.new(Color("5ab0ff"), Vector2(500, 12))
	b.put(1.0 if maxed else float(own.exp) / need, true)
	r.add_child(b)
	if Game.can_reborn(id):
		var n := Game.reborn(id)
		var up := UI.button(["Reincarnation", "Second life  ·  Reincarnation", "Storm-crowned"][n], func(): Nav.go("ui/rebirth", {"id": id}), "gold" if Game.rebirth_needs(id) == "" else "dark", 19, Vector2(200, 48))
		r.add_child(up)
	var st := Game.stats(id)
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 9)
	for k in UI.STAT_NAME:
		g.add_child(UI.label(UI.STAT_NAME[k].replace("Physical", "Phys.").replace("Spiritual", "Spirit").replace("Critical", "Crit"), 15, UI.DIM))
		g.add_child(UI.label(UI.stat_text(k, st[k]), 17))
	r.add_child(g)
	var eh := UI.hbox(8)
	for sl in ["weapon", "armour", "charm"]: eh.add_child(_slot(sl))
	eh.add_child(UI.gap())
	var eq := UI.button("Equip Best", func():
		var n := Game.best_gear(id)
		Nav.toast("%d changed" % n if n > 0 else "Already wearing the best you have")
		Sound.sfx("buff")
		_fill(), "dark", 17, Vector2(124, 54))
	eq.size_flags_vertical = SIZE_SHRINK_CENTER
	eh.add_child(eq)
	r.add_child(eh)
	for sk in d.skills: r.add_child(_skill(sk, own))
	for p in d.passives: r.add_child(Hold.passive(p))
	var low := UI.hbox(8)
	var home: Dictionary = Db.formation.rows[FormationManager.CLASS_ROW[d["class"]]]
	low.add_child(Hold.new(Db.CLASS_NAME[d["class"]], "", "Best in the %s row: %s" % [home.name, home.match.desc]))
	var why := ""
	for f in Synergy.partners(id, Db.heroes.keys()).slice(0, 4):
		why += "%s%s: %s. " % [Db.unit_name(f.id).get_slice(" ", 0), "" if Game.s.heroes.has(f.id) else " (not with you yet)", f.links[0].text.replace(". ", ", ").trim_suffix(".")]
	low.add_child(Hold.new("Works well with", "", why if why != "" else "Helps every team equally."))
	low.add_child(Hold.new("Story", "", d.bio))
	r.add_child(low)
	r.add_child(UI.center(UI.label("Hold a name to read about it", 16, UI.DIM)))

func _star() -> void:
	var c := Events.star_cost(id)
	UI.confirm("Raise to %d stars?" % (Events.stars(id) + 1), "Costs %d Star Dust%s. Health, attack and defence grow by %d%%. You have %d Star Dust%s." % [int(c.dust), " and %d Bellmarks" % int(c.marks) if int(c.marks) else "", int(float(Db.events.star_bonus) * 100), int(Game.s.dust), " and %d Bellmarks" % int(Game.s.marks) if int(c.marks) else ""], "Raise", func():
		var err := Events.star_up(id)
		if err != "": Nav.toast(err, true)
		else:
			Sound.sfx("level")
			Nav.toast("%d star%s!" % [Events.stars(id), "" if Events.stars(id) == 1 else "s"])
			_fill())

func _skill(sk: String, own: Dictionary) -> Control:
	var lv := int(own.skills[sk])
	var h := UI.hbox(8)
	h.add_child(Hold.skill(sk, lv))
	var up := UI.button("Mastered" if lv >= Game.MAX_SKILL else "Upgrade  %d" % Game.skill_cost(id, sk), func():
		var err := Game.upgrade_skill(id, sk)
		if err != "": Nav.toast(err, true)
		else:
			Sound.sfx("level")
			Nav.toast("%s is now level %d: 8%% stronger" % [Db.skills[sk].name, int(own.skills[sk])])
			_fill(), "gold" if Game.skill_cost(id, sk) <= int(Game.s.coins) else "dark", 17, Vector2(142, 52))
	up.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(up)
	return h

## Tap to change. The colour of the name shows how good the item is.
func _slot(sl: String) -> Control:
	var it := Game.item(int(Game.s.heroes[id].gear.get(sl, -1)))
	var b := UI.button("", _bag.bind(sl), "dark", 16, Vector2(100, 80))
	var v := UI.vbox(0)
	v.mouse_filter = MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_child(v)
	UI.full(v)
	if not it.is_empty():
		var ic := UI.item_icon(it, 44)
		ic.size_flags_horizontal = SIZE_SHRINK_CENTER
		ic.mouse_filter = MOUSE_FILTER_IGNORE
		v.add_child(ic)
	v.add_child(UI.center(UI.label(sl.capitalize(), 15, UI.DIM if it.is_empty() else UI.item_color(it))))
	if it.is_empty(): v.add_child(UI.center(UI.label("empty", 14, UI.DIM)))
	return b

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
