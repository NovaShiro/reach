extends Control
## The storehouse: everything the player owns on one page. The four drawers sort it, the hanging scroll tells about the thing
## picked and uses it on the spot.
const DRAWERS := [["all", "Everything"], ["gear", "Equipment"], ["use", "Materials"], ["shards", "Shards"]]
const CELL := 104.0
const COLS := 7
const X := 1084.0
const W := 422.0
var args := {}
var page: Control
var tab := "all"
var place := "" # equipment: only this place
var spare := false # equipment: only what nobody wears
var pick := ""
var new_from := 0
var _at := 0
var _list: ScrollContainer
var _again := false

## Equipment that came in since the page was last open.
static func waiting() -> bool:
	if not Game.s.has("bag_seen"): Game.s.bag_seen = int(Game.s.next_uid)
	return Game.s.bag.any(func(i): return int(i.uid) >= int(Game.s.bag_seen))

func _ready() -> void:
	waiting()
	new_from = int(Game.s.bag_seen)
	Game.s.bag_seen = int(Game.s.next_uid)
	tab = args.get("tab", "all")
	pick = args.get("pick", "")
	page = Kit.scene(self, "places/store")
	Game.changed.connect(_soon)
	fill()

## One purchase or level can report several changes; the page is laid out once for all of them.
func _soon() -> void:
	if _again: return
	_again = true
	(func():
		_again = false
		if is_inside_tree(): fill()).call_deferred()

# ---- what there is ----
func _things() -> Array:
	var s := Game.s
	var out := []
	for i in [2, 1, 0]:
		var d: Dictionary = Db.quests.scrolls[i]
		out.append({"key": "scroll%d" % i, "n": int(s.scrolls[i]), "art": "places/exp_%d" % i, "r": i + 2, "name": d.name, "about": "Read it to a fighter: %s EXP each." % UI.commas(int(d.exp)), "do": [["Read to a Fighter", _read.bind(i)]]})
	out.append({"key": "dust", "n": int(s.dust), "art": "menu/item_dust2", "r": 3, "name": "Star Dust", "about": "Raises a fighter by a star, up to five. Every star adds %d%% to health, attack and defence." % int(round(float(Db.events.star_bonus) * 100)), "do": [["Raise a Fighter", _raise]]})
	out.append({"key": "fruit", "n": int(s.fruit), "art": "places/maze_fruit", "r": 3, "name": "Spirit Fruit", "about": "A companion that eats one grows a level at once.", "do": [["Feed a Companion", _feed]]})
	out.append({"key": "gold", "n": int(s.gold), "art": "icons/ui_gold", "r": 4, "name": "Gold", "about": "Calls LR and Omni fighters and buys everything in the Black Market. It comes from logging in, events, the Arena and the bosses of the story.", "do": [["Black Market", Nav.go.bind("ui/events", {"tab": "market"})], ["Recruit", Nav.go.bind("ui/recruit", {"from": "ui/bag"})]]})
	out.append({"key": "coins", "n": int(s.coins), "art": "menu/item_chest", "r": 2, "name": "Coins", "about": "Pay for skill upgrades, enhancing equipment and reincarnation. Every battle gives some.", "do": [["Upgrade Fighters", Nav.go.bind("ui/fighter")]]})
	out.append({"key": "marks", "n": int(s.marks), "art": "icons/ui_mark", "r": 3, "name": "Bellmarks", "about": "Won in the Trial Tower and in Survival. The Bellmark Stall trades them for coins, equipment and Star Dust.", "do": [["Go to the Shop", Nav.go.bind("ui/shop")]]})
	out.append({"key": "tokens", "n": int(s.tokens), "art": "icons/ui_token", "r": 3, "name": "Boss Tokens", "about": "Won from the Boss of the Day, and swapped there for shards, Star Dust, coins and a piece of Warlord's Ruin.", "do": [["Swap Them", Nav.go.bind("ui/events", {"tab": "boss"})]]})
	out.append({"key": "fest", "n": int(s.fest_coins), "art": "icons/ui_fest", "r": 3, "name": "Festival Coins", "about": "Spend them at the festival stall before the festival ends. What is left then turns into coins.", "do": [["To the Festival", Nav.go.bind("ui/events", {"tab": "fest"})]]})
	return out.filter(func(t): return t.n > 0)

func _shards() -> Array:
	var ids: Array = Game.s.shards.keys().filter(func(h): return Events.shards(h) > 0 and not Game.s.heroes.has(h))
	ids.sort_custom(func(a, b): return float(Events.shards(a)) / Events.need(a) > float(Events.shards(b)) / Events.need(b))
	return ids.map(func(h):
		var ready := Events.shards(h) >= Events.need(h)
		return {"key": "sh_" + h, "n": Events.shards(h), "art": "units/%s_face" % h, "r": int(Db.heroes[h].rarity), "hero": h, "ready": ready, "name": Db.unit_name(h),
			"about": "Shards of %s. %s" % [Db.unit_name(h), "You have enough: they can join you now." if ready else "With %d they join you." % Events.need(h)],
			"do": [["Recruit Now", _join.bind(h)] if ready else ["Recruit Page", Nav.go.bind("ui/recruit", {"id": h, "from": "ui/bag"})], ["About Them", Preview.goods.bind({"for": h, "shards": Events.shards(h)})]]})

func _gear() -> Array:
	var worn := {}
	for h in Game.s.heroes: for k in Game.s.heroes[h].gear: worn[int(Game.s.heroes[h].gear[k])] = h
	var l: Array = Game.s.bag.filter(func(i): return tab != "gear" or ((place == "" or Db.items.bases[i.base].slot == place) and not (spare and worn.has(int(i.uid)))))
	l = l.map(func(i): return {"key": "it%d" % int(i.uid), "it": i, "r": _rank(i), "who": worn.get(int(i.uid), ""), "new": int(i.uid) >= new_from})
	l.sort_custom(func(a, b):
		if a.new != b.new: return a.new
		if a.r != b.r: return a.r > b.r
		if int(a.it.lv) != int(b.it.lv): return int(a.it.lv) > int(b.it.lv)
		return int(a.it.uid) > int(b.it.uid))
	return l

static func _rank(it: Dictionary) -> int:
	var b: Dictionary = Db.items.bases[it.base]
	return int(Db.gear.sets[b.set].rarity) if b.has("set") else 0

# ---- the page ----
func _t(s: String, at: Vector2, w: float, px: int, col := Color.WHITE, align := HORIZONTAL_ALIGNMENT_CENTER, fancy := false) -> Label:
	var l := Kit.text(s, at, Vector2(w, px * 1.5), px, col, align, Color("14060c"), fancy, 6)
	page.add_child(l)
	return l

func fill() -> void:
	if is_instance_valid(_list): _at = _list.scroll_vertical
	for c in page.get_children():
		page.remove_child(c)
		c.queue_free()
	_t("Inventory", Vector2(302, 24), 400, 34, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	page.add_child(Kit.round_button("close", Vector2(1530, -6), on_back, 56))
	for i in 4:
		var id: String = DRAWERS[i][0]
		var on := tab == id
		var b := Kit.press(Vector2(212, 76), Vector2(70 + i * 217, 610), func(): tab = id; pick = ""; _top(); fill())
		b.set_meta("word", "drawer " + id)
		if on:
			var lit := ColorRect.new()
			lit.color = Color(1, 0.66, 0.3, 0.26)
			lit.position = Vector2(8, 8)
			lit.size = Vector2(196, 60)
			lit.mouse_filter = MOUSE_FILTER_IGNORE
			b.add_child(lit)
		b.add_child(Kit.text(DRAWERS[i][1], Vector2(0, 12), Vector2(212, 36), 24, Color("fff0c0") if on else Color("d0a890"), HORIZONTAL_ALIGNMENT_CENTER))
		var ring := Control.new() # the pull of the drawer
		ring.mouse_filter = MOUSE_FILTER_IGNORE
		ring.draw.connect(func(): ring.draw_arc(Vector2(106, 46), 13, 0.15, PI - 0.15, 20, Color("ffe0a0") if on else Color("b08038"), 4, true))
		b.add_child(ring)
		page.add_child(b)
	var all := []
	if tab in ["all", "use"]: all += _things()
	if tab in ["all", "shards"]: all += _shards()
	if tab in ["all", "gear"]: all += _gear()
	if not all.any(func(e): return e.key == pick): pick = all[0].key if not all.is_empty() else ""
	var y := 112.0
	if tab == "gear":
		_places()
		y = 176.0
	var rows := UI.vbox(0)
	for i in maxi(ceili(all.size() / float(COLS)), 4): rows.add_child(_shelf(all.slice(i * COLS, i * COLS + COLS)))
	_list = UI.scroll(rows)
	_list.position = Vector2(84, y)
	_list.size = Vector2(838, 584 - y)
	page.add_child(_list)
	var l := _list
	(func(): if is_instance_valid(l): l.scroll_vertical = _at).call_deferred()
	if all.is_empty(): _t({"gear": "Nothing here. Story stages, the Daily Forge and the shops give equipment.", "shards": "No shards yet. The Shop, the Boss of the Day and events give them."}.get(tab, "Nothing here yet."), Vector2(84, 330), 838, 21, UI.DIM)
	for e in all: if e.key == pick: _scroll(e)

func _top() -> void:
	_at = 0
	if is_instance_valid(_list): _list.scroll_vertical = 0

## Weapon, helm, robe... and a switch for what nobody wears.
func _places() -> void:
	var i := 0
	for k in [""] + Db.gear.slots.keys():
		var on: bool = place == k
		var b := Kit.press(Vector2(76, 58), Vector2(86 + i * 82, 112), func(): place = k; _top(); fill())
		b.set_meta("word", "place " + (k if k != "" else "all"))
		var p := Panel.new()
		p.add_theme_stylebox_override("panel", UI.box("gold" if on else "tile"))
		p.size = Vector2(76, 54)
		p.mouse_filter = MOUSE_FILTER_IGNORE
		b.add_child(p)
		if k == "": b.add_child(Kit.text("All", Vector2.ZERO, Vector2(76, 52), 21, Color("fff6d8"), HORIZONTAL_ALIGNMENT_CENTER))
		else:
			var g := UI.rect(Db.tex("gear/wayfarer_%s" % k), Vector2(46, 46))
			g.position = Vector2(15, 4)
			b.add_child(g)
		page.add_child(b)
		i += 1
	page.add_child(Kit.button("Not worn", Vector2(774, 113), Vector2(146, 52), func(): spare = not spare; _top(); fill(), "gold" if spare else "dark", 19))

func _shelf(l: Array) -> Control:
	var r := Control.new()
	r.custom_minimum_size = Vector2(824, 132)
	r.mouse_filter = MOUSE_FILTER_PASS
	r.draw.connect(func():
		r.draw_rect(Rect2(0, 111, 828, 13), Color("5c2c22"))
		r.draw_rect(Rect2(0, 111, 828, 3), Color("c08a4a"))
		r.draw_rect(Rect2(0, 124, 828, 7), Color(0, 0, 0, 0.4)))
	for i in l.size():
		var e: Dictionary = l[i]
		var b := Kit.press(Vector2(CELL, CELL), Vector2(4 + i * 118, 5), func(): pick = e.key; fill())
		b.mouse_filter = MOUSE_FILTER_PASS # so that the shelves can be dragged
		b.set_meta("word", "own " + e.key)
		b.add_child(_icon(e, CELL))
		if e.get("who", "") != "": # who wears it
			var f := UI.card(e.who, 40)
			f.position = Vector2(-3, -4)
			b.add_child(f)
		if e.get("new", false):
			var n := Kit.text("New", Vector2(48, -4), Vector2(58, 24), 16, Color("ffb070"), HORIZONTAL_ALIGNMENT_RIGHT)
			b.add_child(n)
		if e.get("ready", false): b.add_child(Dot.new(Vector2(96, 8)))
		if e.key == pick:
			var hl := Control.new()
			hl.mouse_filter = MOUSE_FILTER_IGNORE
			hl.draw.connect(func():
				hl.draw_rect(Rect2(-1, -1, CELL + 2, CELL + 2), Color(1, 0.82, 0.4, 0.35), false, 9)
				hl.draw_rect(Rect2(-1, -1, CELL + 2, CELL + 2), Color("fff0a8"), false, 3))
			b.add_child(hl)
		r.add_child(b)
	return r

func _icon(e: Dictionary, z: float) -> Control:
	if e.has("it"): return UI.item_icon(e.it, z)
	var c := Kit.slot(e.r, e.art, _short(e.n), z, e.has("hero"))
	if e.has("hero"): c.add_child(Kit.img("item_badge", Vector2(-4, z * 0.5), Vector2(z, z) * 0.52))
	return c

static func _short(n: int) -> String: return UI.commas(n) if n < 100000 else "%dK" % (n / 1000)

# ---- the hanging scroll ----
func _scroll(e: Dictionary) -> void:
	var ic := _icon(e, 132)
	ic.position = Vector2(X + W / 2 - 66, 94)
	page.add_child(ic)
	var rows := UI.vbox(7)
	var sc := UI.scroll(rows)
	page.add_child(sc)
	var col: Color = UI.RARITY[int(e.r)] if int(e.r) > 0 else Color("d8d0c4")
	if e.has("it"): _about_gear(e, rows, col)
	else:
		Kit.fitted(_t(e.name, Vector2(X, 230), W, 32, col, HORIZONTAL_ALIGNMENT_CENTER, true), W)
		_t("You have %s" % UI.commas(e.n) if not e.has("hero") else "%d of %d shards" % [e.n, Events.need(e.hero)], Vector2(X, 276), W, 20, UI.TEXT)
		if e.has("hero"):
			var b := Bar.new(Color("8ab0ff"), Vector2(W - 40, 11))
			b.position = Vector2(X + 20, 312)
			page.add_child(b)
			b.put(minf(1.0, float(e.n) / Events.need(e.hero)), true)
		var p := UI.para(e.about, 20)
		p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rows.add_child(p)
		for i in e.do.size():
			page.add_child(Kit.button(e.do[i][0], Vector2(X + 50, 602 - (e.do.size() - 1 - i) * 66), Vector2(W - 100, 58), e.do[i][1], "red" if i == 0 else "dark", 23))
	sc.position = Vector2(X, 330)
	sc.size = Vector2(W, (184 if e.has("it") else 270 - 66 * (e.do.size() - 1)) - 4)

func _about_gear(e: Dictionary, rows: VBoxContainer, col: Color) -> void:
	var it: Dictionary = e.it
	var b: Dictionary = Db.items.bases[it.base]
	var uid := int(it.uid)
	Kit.fitted(_t(Game.item_name(it), Vector2(X, 230), W, 30, col, HORIZONTAL_ALIGNMENT_CENTER, true), W)
	_t("%s %s, level %d" % [Db.items.rarity[int(it.r)].name, Db.gear.slots[b.slot].name.to_lower(), int(it.lv)], Vector2(X, 272), W, 18, UI.TEXT)
	_t("Worn by %s" % Db.unit_name(e.who) if e.who != "" else "Nobody wears it", Vector2(X, 298), W, 17, UI.GOOD if e.who != "" else UI.DIM)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 10)
	for part in UI.item_text(it).split(", "):
		var l := UI.label(part, 17, Color("fff0dc"))
		l.custom_minimum_size.x = W / 2 - 14
		g.add_child(l)
	rows.add_child(g)
	if b.has("set"):
		var st: Dictionary = Db.gear.sets[b.set]
		var n := 0
		if e.who != "": for x in Game.sets_of(Game.s.heroes[e.who].gear): if x[0] == b.set: n = x[1]
		rows.add_child(UI.label("%s set%s" % [st.name, ", %d worn" % n if n > 0 else ""], 18, UI.GOLD))
		for i in 3: rows.add_child(UI.para("%d pieces: %s" % [i * 2 + 2, st.tiers[i].desc], 16, UI.GOOD if n >= i * 2 + 2 else UI.TEXT))
	_t("You have %s coins" % UI.commas(int(Game.s.coins)), Vector2(X, 512), W, 16, UI.DIM)
	var half := W / 2 - 5
	var full := int(it.up) >= 10
	page.add_child(Kit.button("Equip" if e.who == "" else "Give to...", Vector2(X, 540), Vector2(half, 58), _equip.bind(uid), "red", 22))
	var up := Kit.button("Enhance  %s" % UI.commas(Game.enhance_cost(it)) if not full else "Fully enhanced", Vector2(X + half + 10, 540), Vector2(half, 58), func():
		var err := Game.enhance(uid)
		if err != "": Nav.toast(err, true)
		else: Sound.sfx("level"), "gold" if not full and int(Game.s.coins) >= Game.enhance_cost(it) else "dark", 19)
	up.set_meta("word", "Enhance")
	page.add_child(up)
	if e.who != "": page.add_child(Kit.button("Take Off", Vector2(X, 604), Vector2(half, 58), func(): Sound.sfx("back"); Game.unequip(e.who, b.slot), "dark", 20))
	var sell := Kit.button("Sell  %s" % UI.commas(Game.sell_value(it)), Vector2(X + (half + 10 if e.who != "" else 0.0), 604), Vector2(half if e.who != "" else W, 58), func():
		UI.confirm("Sell %s?" % Game.item_name(it), "You get %s coins.%s" % [UI.commas(Game.sell_value(it)), " %s is wearing it." % Db.unit_name(e.who) if e.who != "" else ""], "Sell", func():
			Game.sell(uid)
			Sound.sfx("coin")), "dark", 20)
	sell.set_meta("word", "Sell item")
	page.add_child(sell)

# ---- using things ----
## A window with everybody to choose from. what: id -> [small line, its colour]. It stays open when keep is set.
func _who(title: String, ids: Array, what: Callable, cb: Callable, keep := false, extra := Callable()) -> void:
	var o := UI.overlay(980)
	var v: VBoxContainer = o.get_meta("body")
	v.add_theme_constant_override("separation", 12)
	v.add_child(UI.center(UI.label(title, 28, UI.GOLD, true)))
	if extra.is_valid(): v.add_child(extra.call())
	var grid := GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 10)
	var sc := UI.scroll(grid)
	sc.custom_minimum_size.y = 400
	v.add_child(sc)
	var lay := [Callable()]
	lay[0] = func():
		for c in grid.get_children():
			grid.remove_child(c)
			c.queue_free()
		for id in ids:
			var c := UI.vbox(0)
			var press := func():
				cb.call(id)
				if keep: lay[0].call()
				else: Nav.close(o)
			var b: Button
			if Db.heroes.has(id): b = UI.card(id, 112, "", press)
			else:
				b = Kit.press(Vector2(112, 112), Vector2.ZERO, press)
				b.add_child(Kit.slot(int(Db.pets.list[id].rarity), Spirits.pet_art(id), "", 112, true))
			b.set_meta("word", "who " + id)
			b.mouse_filter = MOUSE_FILTER_PASS
			c.add_child(b)
			var w: Array = what.call(id)
			for l in [UI.label((Db.unit_name(id) if Db.heroes.has(id) else Spirits.pet_name(id)).get_slice(" ", 0), 17), UI.label(w[0], 15, w[1])]:
				l.custom_minimum_size.x = 112
				c.add_child(Kit.fitted(UI.center(l), 112))
			grid.add_child(c)
	lay[0].call()
	v.add_child(UI.button("Done" if keep else "Cancel", func(): Nav.close(o), "dark", 22, Vector2(170, 54)))
	Nav.open(o)

## The team first, then the strongest.
func _people() -> Array:
	var l: Array = Game.s.heroes.keys()
	var pw := {}
	for id in l: pw[id] = Game.power(id) + (100000000 if Game.in_team(id) else 0)
	l.sort_custom(func(a, b): return pw[a] > pw[b])
	return l

func _equip(uid: int) -> void:
	var it := Game.item(uid)
	var sl: String = Db.items.bases[it.base].slot
	var w := Game.wearer(uid)
	_who("Who wears %s?" % Game.item_name(it), _people().filter(func(h): return h != w), func(id):
		var now := Game.item(int(Game.s.heroes[id].gear.get(sl, -1)))
		if now.is_empty(): return ["Place is free", UI.GOOD]
		var d := Game.item_power(it, id) - Game.item_power(now, id)
		return ["Stronger" if d > 0.5 else "Weaker" if d < -0.5 else "The same", UI.GOOD if d > 0.5 else UI.BAD if d < -0.5 else UI.DIM],
		func(id):
			Game.equip(id, uid)
			Sound.sfx("level")
			Nav.toast("%s wears %s" % [Db.unit_name(id), Game.item_name(it)]))

func _raise() -> void:
	_who("Raise whom by a star?", _people(), func(id):
		var c := Events.star_cost(id)
		if c.is_empty(): return ["5 stars", UI.DIM]
		var ok := int(Game.s.dust) >= int(c.dust) and int(Game.s.marks) >= int(c.marks)
		return ["%d★, %d dust" % [Events.stars(id), int(c.dust)], UI.GOOD if ok else UI.BAD],
		func(id):
			var c := Events.star_cost(id)
			if c.is_empty():
				Nav.toast("Five stars is the highest.", true)
				return
			UI.confirm("Raise %s to %d stars?" % [Db.unit_name(id), Events.stars(id) + 1], "Costs %d Star Dust%s. You have %d Star Dust%s." % [int(c.dust), " and %d Bellmarks" % int(c.marks) if int(c.marks) else "", int(Game.s.dust), " and %d Bellmarks" % int(Game.s.marks) if int(c.marks) else ""], "Raise", func():
				var err := Events.star_up(id)
				if err != "": Nav.toast(err, true)
				else:
					Sound.sfx("level")
					Nav.toast("%s now has %d stars" % [Db.unit_name(id), Events.stars(id)])))

func _feed() -> void:
	if Game.s.pets.is_empty():
		Nav.toast("You have no companion yet. The Black Market sells them.", true)
		return
	_who("Who gets the fruit?", Game.s.pets.keys(), func(id): return ["Lv %d of %d" % [int(Game.s.pets[id].lv), int(Db.pets.max)], UI.DIM if int(Game.s.pets[id].lv) >= int(Db.pets.max) else UI.GOOD], func(id):
		var err := Spirits.feed(id)
		if err != "": Nav.toast(err, true)
		else: Sound.sfx("level"), true)

var _many := 1
func _read(i: int) -> void:
	_many = 1
	var row := func():
		var h := UI.hbox(12)
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		var bs := {}
		for n in [1, 10, 9999]:
			var b := Kit.press(Vector2(150, 48), Vector2.ZERO, func():
				_many = n
				for k in bs: bs[k].add_theme_stylebox_override("panel", UI.box("gold" if k == n else "dark")))
			b.set_meta("word", "read %d" % n)
			var p := Panel.new()
			p.add_theme_stylebox_override("panel", UI.box("gold" if n == 1 else "dark"))
			p.size = Vector2(150, 48)
			p.mouse_filter = MOUSE_FILTER_IGNORE
			b.add_child(p)
			b.add_child(Kit.text({1: "1 at a time", 10: "10 at a time", 9999: "All"}[n], Vector2.ZERO, Vector2(150, 46), 19, Color("fff6d8"), HORIZONTAL_ALIGNMENT_CENTER))
			bs[n] = p
			h.add_child(b)
		return h
	_who("Read the %s to whom?" % Db.quests.scrolls[i].name, _people(), func(id):
		var top: bool = int(Game.s.heroes[id].lv) >= Game.cap(id)
		return ["Lv %d%s" % [int(Game.s.heroes[id].lv), ", highest" if top else ""], UI.DIM if top else UI.GOOD],
		func(id):
			var was := int(Game.s.heroes[id].lv)
			var used := Quests.read_scrolls(i, id, _many)
			if used == 0: Nav.toast("No scrolls left." if int(Game.s.scrolls[i]) < 1 else "This level is the highest for now.", true)
			else:
				Sound.sfx("level")
				var now := int(Game.s.heroes[id].lv)
				Nav.toast("%d read, %d left%s" % [used, int(Game.s.scrolls[i]), "" if now == was else ". Level %d!" % now]), true, row)

func _join(id: String) -> void:
	var err := Events.recruit(id)
	if err != "": Nav.toast(err, true)
	else:
		Sound.sfx("level")
		Nav.toast("%s joins you!" % Db.unit_name(id))

func on_back() -> void: Nav.go("ui/town")
