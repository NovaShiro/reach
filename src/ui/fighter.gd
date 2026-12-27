extends Place
## The armoury: the fighter on the stand, equipment to both sides, everything about them on the right.
var args := {}
var id := ""
var _list: ScrollContainer
var _at := 0

func _ready() -> void:
	id = args.get("id", Game.s.team[0].id)
	open("places/armoury")
	_fill()
	if args.has("scrolls"): _scrolls.call_deferred()

func _fill() -> void:
	if _list: _at = _list.scroll_vertical
	clear()
	var d: Dictionary = Db.heroes[id]
	var own: Dictionary = Game.s.heroes[id]
	corner(["coins", "dust"], on_back)
	_t("Fighters", 24, 12, 300, 40, UI.GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	# everyone you have
	var lv := UI.vbox(7)
	_list = UI.scroll(lv)
	_list.position = Vector2(18, 80)
	_list.size = Vector2(124, 628)
	page.add_child(_list)
	for h in Game.s.heroes: lv.add_child(UI.card(h, 104, "Lv %d" % int(Game.s.heroes[h].lv), func(): id = h; _fill(), h == id))
	var bar := _list
	(func(): if is_instance_valid(bar): bar.scroll_vertical = _at).call_deferred()
	# the stand
	var halo := _p("fx/rays", 265, -10, 600, 600)
	halo.modulate = Color(Db.TONE_COLOR[d.tone], 0.3)
	halo.pivot_offset = Vector2(300, 300)
	halo.create_tween().set_loops().tween_property(halo, "rotation", TAU, 60.0).from(0.0)
	var box := Control.new()
	box.position = Vector2(245, 40)
	box.size = Vector2(640, 626)
	box.mouse_filter = MOUSE_FILTER_IGNORE
	page.add_child(box)
	var art := UI.pic("units/%s_full" % Game.look(id), Vector2.ZERO)
	box.add_child(art)
	UI.full(art)
	if Storm.on(id): Storm.wrap(box, art, 0.9, Game.look(id))
	var names: Array = Db.gear.slots.keys()
	for i in 6:
		var s := _slot(names[i])
		s.position = Vector2(174 if i < 3 else 868, 236 + (i % 3) * 122)
		page.add_child(s)
	var rd := Kit.button("EXP Scrolls  %d" % Quests.scroll_sum(), Vector2(210, 18), Vector2(190, 46), _scrolls, "gold" if Quests.scroll_sum() > 0 and int(own.lv) < Game.cap(id) else "dark", 19)
	rd.set_meta("word", "EXP Scrolls")
	page.add_child(rd)
	_t(d.name, 265, 612, 600, 42, Color("fff0cc"), HORIZONTAL_ALIGNMENT_CENTER, true)
	_t(d.title, 265, 664, 600, 20, UI.RARITY[int(d.rarity)].lightened(0.25), HORIZONTAL_ALIGNMENT_CENTER)
	# the sheet
	var X := 988.0
	_sheet(X, 78, 596, 628, 0.92)
	_p("icons/tone_" + d.tone, X + 18, 92, 44, 44)
	_t("%s  %s" % [UI.RARITY_NAME[int(d.rarity)], d.role], X + 72, 94, 260, 27, UI.RARITY[int(d.rarity)], HORIZONTAL_ALIGNMENT_LEFT, true)
	_t("Power", X + 330, 100, 100, 17, UI.DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	_t(UI.commas(Game.power(id)), X + 440, 90, 138, 32, UI.GOLD, HORIZONTAL_ALIGNMENT_RIGHT, true)
	var need := Game.exp_need(int(own.lv))
	var maxed := int(own.lv) >= Game.cap(id)
	_t("Level %d" % int(own.lv), X + 20, 142, 120, 22)
	_t(("Highest level" if Game.cap(id) == Game.MAX_LEVEL or not Game.can_reborn(id) else "Reincarnate to grow further") if maxed else "EXP %d of %d" % [int(own.exp), need], X + 128, 146, 230, 16, UI.DIM)
	var st5 := UI.stars(Events.stars(id), 5, 23)
	st5.position = Vector2(X + 358, 144)
	page.add_child(st5)
	if Events.stars(id) < 5:
		var c := Events.star_cost(id)
		page.add_child(Kit.button("Raise", Vector2(X + 492, 140), Vector2(86, 38), _star, "gold" if int(Game.s.dust) >= int(c.dust) and int(Game.s.marks) >= int(c.marks) else "dark", 17))
	var b := Bar.new(Color("5ab0ff"), Vector2(560, 9))
	b.position = Vector2(X + 18, 184)
	b.put(1.0 if maxed else float(own.exp) / need, true)
	page.add_child(b)
	var stat := Game.stats(id)
	var n := 0
	for k in UI.STAT_NAME: # health takes two places, so the twelve places are full
		var w := 137.0 if k != "hp" else 278.0
		var at := Vector2(X + 18 + (n % 4) * 141, 202 + n / 4 * 52)
		var tile := Panel.new()
		tile.add_theme_stylebox_override("panel", UI.box("tile"))
		tile.mouse_filter = MOUSE_FILTER_IGNORE
		tile.position = at
		tile.size = Vector2(w, 48)
		page.add_child(tile)
		_t(UI.STAT_NAME[k].replace("Physical", "Phys.").replace("Spiritual", "Spirit").replace("Critical", "Crit"), at.x + 10, at.y + 1, w, 13, UI.DIM)
		_t(UI.commas(stat[k]) if k == "hp" else UI.stat_text(k, stat[k]), at.x + 10, at.y + 17, w - 16, 20, Color("fff4e4"))
		n += 2 if k == "hp" else 1
	var rows := UI.vbox(3)
	rows.position = Vector2(X + 18, 364)
	rows.size = Vector2(560, 0)
	rows.mouse_filter = MOUSE_FILTER_IGNORE
	page.add_child(rows)
	rows.add_child(_sets())
	for sk in d.skills: rows.add_child(_skill(sk, own))
	for p in d.passives: rows.add_child(Hold.passive(p))
	var low := UI.hbox(8)
	low.position = Vector2(X + 18, 584 if Game.can_reborn(id) else 634)
	low.size.x = 560
	var home: Dictionary = Db.formation.rows[FormationManager.CLASS_ROW[d["class"]]]
	low.add_child(Hold.new(Db.CLASS_NAME[d["class"]], "Role", "Best in the %s row: %s" % [home.name, home.match.desc]))
	var why := ""
	for f in Synergy.partners(id, Db.heroes.keys()).slice(0, 4):
		why += "%s%s: %s. " % [Db.unit_name(f.id).get_slice(" ", 0), "" if Game.s.heroes.has(f.id) else " (not with you yet)", f.links[0].text.replace(". ", ", ").trim_suffix(".")]
	low.add_child(Hold.new("Partners", "Works well with", why if why != "" else "Helps every team equally."))
	low.add_child(Hold.new("Story", "Who they are", d.bio))
	page.add_child(low)
	if Game.can_reborn(id): page.add_child(Kit.button(["Reincarnation", "Second life  ·  Reincarnation", "Storm-crowned"][Game.reborn(id)], Vector2(X + 18, 650), Vector2(560, 45), func(): Nav.go("ui/rebirth", {"id": id}), "gold" if Game.rebirth_needs(id) == "" else "dark", 20))

## Three kinds of scroll, read one or ten at a time.
func _scrolls() -> void:
	var o := UI.overlay(760)
	var v: VBoxContainer = o.get_meta("body")
	var fill := [Callable()]
	fill[0] = func():
		for c in v.get_children():
			v.remove_child(c)
			c.queue_free()
		var own: Dictionary = Game.s.heroes[id]
		var maxed := int(own.lv) >= Game.cap(id)
		v.add_child(UI.center(UI.label("EXP scrolls for %s" % Db.unit_name(id).get_slice(" ", 0), 30, UI.GOLD, true)))
		v.add_child(UI.center(UI.label("Level %d%s" % [int(own.lv), ", the highest for now" if maxed else "   EXP %d of %d" % [int(own.exp), Game.exp_need(int(own.lv))]], 21)))
		for i in 3:
			var s: Dictionary = Db.quests.scrolls[i]
			var n := int(Game.s.scrolls[i])
			var h := UI.hbox(14)
			h.add_child(UI.rect(Db.tex("places/exp_%d" % i), Vector2(72, 72)))
			var t := UI.vbox(0)
			t.size_flags_horizontal = SIZE_EXPAND_FILL
			t.add_child(UI.label(s.name, 23, UI.GOLD, true))
			t.add_child(UI.label("%s EXP   You have %d" % [UI.commas(int(s.exp)), n], 18, UI.DIM if n == 0 else UI.TEXT))
			h.add_child(t)
			for k in [1, 10]:
				var b := UI.button("Read %d" % k, func():
					if n == 0: Nav.toast("Quests give these scrolls.", true); return
					if maxed: Nav.toast("Already at the highest level for now.", true); return
					var was := int(own.lv)
					Quests.read_scrolls(i, id, k)
					Sound.sfx("level" if int(own.lv) > was else "buff")
					fill[0].call(), "gold" if n > 0 and not maxed else "dark", 20, Vector2(120, 58))
				h.add_child(b)
			v.add_child(h)
		v.add_child(UI.button("Close", func(): Nav.close(o); _fill(), "dark"))
	fill[0].call()
	Nav.open(o)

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
	h.add_child(Hold.skill(Game.skill_now(id, sk), lv))
	var up := UI.button("Mastered" if lv >= Game.MAX_SKILL else "Upgrade  %d" % Game.skill_cost(id, sk), func():
		var err := Game.upgrade_skill(id, sk)
		if err != "": Nav.toast(err, true)
		else:
			Sound.sfx("level")
			Nav.toast("%s is now level %d: 8%% stronger" % [Db.skills[Game.skill_now(id, sk)].name, int(own.skills[sk])])
			_fill(), "gold" if Game.skill_cost(id, sk) <= int(Game.s.coins) else "dark", 17, Vector2(142, 44))
	up.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(up)
	return h

## Set bonuses being worn, each one explaining itself when held, and the Equip Best button.
func _sets() -> Control:
	var h := UI.hbox(8)
	var worn := Game.sets_of(Game.s.heroes[id].gear)
	worn.sort_custom(func(a, b): return a[1] > b[1])
	var any := false
	for x in worn.slice(0, 2):
		var s: Dictionary = Db.gear.sets[x[0]]
		var about := ""
		for i in 3: about += "%d pieces%s: %s. " % [i * 2 + 2, " (active)" if x[1] >= i * 2 + 2 else "", s.tiers[i].desc]
		var n := Hold.new(s.short if s.has("short") else s.name, "%d of 6 worn" % x[1], about)
		n.custom_minimum_size.x = 176
		n.modulate = Color.WHITE if x[1] >= 2 else Color(0.75, 0.72, 0.8)
		h.add_child(n)
		any = true
	if not any: h.add_child(UI.label("Wear 2, 4 or 6 pieces of one set for bonuses", 16, UI.DIM))
	h.add_child(UI.gap())
	var eq := UI.button("Equip Best", func():
		var n := Game.best_gear(id)
		Nav.toast("%d changed" % n if n > 0 else "Already wearing the best you have")
		Sound.sfx("buff")
		_fill(), "red", 17, Vector2(142, 44))
	eq.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(eq)
	return h

## Tap to change. An empty place shows what belongs there.
func _slot(sl: String) -> Control:
	var it := Game.item(int(Game.s.heroes[id].gear.get(sl, -1)))
	var size_ := 88.0
	var b := Kit.press(Vector2(size_, size_ + 20), Vector2.ZERO, _bag.bind(sl))
	b.set_meta("word", Db.gear.slots[sl].name)
	if it.is_empty():
		b.add_child(Kit.img("slot0", Vector2.ZERO, Vector2(size_, size_)))
		var ghost := UI.rect(Db.tex("gear/wayfarer_%s" % sl), Vector2(size_, size_) * 0.84)
		ghost.position = Vector2(size_, size_) * 0.08
		ghost.modulate = Color(0.32, 0.28, 0.38, 0.75)
		b.add_child(ghost)
		b.add_child(Kit.text("+", Vector2(0, 0), Vector2(size_, size_), 34, Color("d8c8a0"), HORIZONTAL_ALIGNMENT_CENTER))
	else: b.add_child(UI.item_icon(it, size_))
	b.add_child(Kit.text(Db.gear.slots[sl].name, Vector2(-10, size_ - 3), Vector2(size_ + 20, 22), 15, Color("c0b4a8") if it.is_empty() else UI.item_color(it), HORIZONTAL_ALIGNMENT_CENTER))
	return b

func _bag(sl: String) -> void:
	var o := UI.overlay(900)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(UI.center(UI.label("Choose %s" % Db.gear.slots[sl].name, 28, UI.GOLD, true)))
	var list := UI.vbox(8)
	var sc := UI.scroll(list)
	sc.custom_minimum_size.y = 400
	v.add_child(sc)
	var redo := func(): Nav.close(o); _fill(); _bag(sl)
	var have: Array = Game.s.bag.filter(func(i): return Db.items.bases[i.base].slot == sl)
	have.sort_custom(func(a, b): return Game.item_power(a, id) > Game.item_power(b, id))
	if have.is_empty(): list.add_child(UI.center(UI.label("Nothing here yet. Story stages, the Daily Forge and Trials give equipment.", 20, UI.DIM)))
	var now := Game.item(int(Game.s.heroes[id].gear.get(sl, -1)))
	var base := {} if now.is_empty() else Game.item_stats(now)
	for it in have:
		var h := UI.hbox(10)
		h.add_child(UI.item_icon(it, 76))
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
			t.add_child(UI.para("Change: " + ", ".join(parts) if not parts.is_empty() else "Same numbers", 15, UI.GOOD if Game.item_power(it, id) > (0.0 if now.is_empty() else Game.item_power(now, id)) else UI.BAD))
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
