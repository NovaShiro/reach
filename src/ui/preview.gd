class_name Preview extends Control
## The info page of anything the player can look at before owning or fighting it: a fighter, a companion, equipment,
## materials, or an enemy with the numbers it will really have. It lies over the page it was opened from.
## buy: {"price", "money", "cb", "was", "sold", "key"}; without it nothing is for sale here.
const SIZE := Vector2(1240, 664)
const X := 500.0
const W := 712.0
var page: Control
var units: Array = []
var at := 0
var it: Dictionary = {}
var buy: Dictionary = {}
var rows: VBoxContainer

static func foes(fight: Dictionary, i := 0) -> void:
	var p := Preview.new()
	p.units = Game.foes(fight)
	p.at = clampi(i, 0, p.units.size() - 1)
	Nav.open(p)

static func goods(what: Dictionary, deal := {}) -> void:
	var p := Preview.new()
	p.it = what
	p.buy = deal
	Nav.open(p)

## The picture of an offer or reward that opens its info page.
static func icon(what: Dictionary, size_: float, deal := {}, other: Control = null) -> Button:
	var b := Kit.press(Vector2(size_, size_), Vector2.ZERO, func(): goods(what, deal))
	b.add_child(other if other else Kit.goods(what, size_))
	b.add_child(Badge.new(size_))
	b.set_meta("word", "info " + str(what.get("name", what.get("god", what.get("for", what.keys()[0])))))
	return b

func _init() -> void: process_mode = PROCESS_MODE_ALWAYS

func _ready() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.01, 0.04, 0.78)
	dim.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: _close())
	add_child(dim)
	UI.full(dim)
	page = Control.new()
	page.size = SIZE
	page.mouse_filter = MOUSE_FILTER_STOP
	add_child(page)
	resized.connect(_place)
	_place()
	_fill()

func _place() -> void:
	var room := size - Vector2(Nav.pad.x + Nav.pad.z, Nav.pad.y + Nav.pad.w)
	if room.x <= 0: return
	var k := minf(1.25, minf((room.x - 24) / SIZE.x, (room.y - 24) / SIZE.y))
	page.scale = Vector2(k, k)
	page.position = Vector2(Nav.pad.x, Nav.pad.y) + (room - SIZE * k) / 2

func _close() -> void:
	Sound.sfx("back")
	Nav.close(self)

# ---- pieces ----
func _t(s: String, x: float, y: float, w: float, px := 18, col := Color.WHITE, align := HORIZONTAL_ALIGNMENT_LEFT, fancy := false) -> Label:
	var l := Kit.text(s, Vector2(x, y), Vector2(w, px * 1.5), px, col, align, Color("14060c"), fancy, 6)
	page.add_child(l)
	return l

func _fill() -> void:
	for c in page.get_children():
		page.remove_child(c)
		c.queue_free()
	var back := Panel.new()
	back.add_theme_stylebox_override("panel", UI.box("panel"))
	back.size = SIZE
	back.mouse_filter = MOUSE_FILTER_IGNORE
	page.add_child(back)
	rows = UI.vbox(8)
	if not units.is_empty(): _foe(units[at])
	elif it.has("god") or it.has("for"): _hero(it.get("god", it.get("for", "")))
	elif it.has("pet"): _pet(it.pet)
	elif it.has("set"): _gear()
	else: _thing()
	page.add_child(Kit.round_button("close", Vector2(1172, 14), _close, 54))

## Everything below a height on the right scrolls, down to the footer.
func _scroll(y: float) -> void:
	var sc := UI.scroll(rows)
	sc.position = Vector2(X, y)
	sc.size = Vector2(W, (566.0 if _deal() else 640.0) - y)
	page.add_child(sc)

func _head(s: String) -> void: rows.add_child(UI.label(s, 19, UI.GOLD, true))

func _rays(tone: Color) -> void:
	var clip := Control.new()
	clip.clip_contents = true
	clip.position = Vector2(14, 14)
	clip.size = Vector2(462, 636)
	clip.mouse_filter = MOUSE_FILTER_IGNORE
	page.add_child(clip)
	var r := UI.rect(Db.tex("fx/rays"), Vector2(700, 700))
	r.position = Vector2(-119, -90)
	r.modulate = Color(tone, 0.38)
	r.pivot_offset = Vector2(350, 350)
	clip.add_child(r)
	r.create_tween().set_loops().tween_property(r, "rotation", TAU, 70.0).from(0.0)

func _titles(name_: String, small: String, col: Color, y := 528.0) -> void:
	Kit.fitted(_t(name_, 24, y, 444, 36, col, HORIZONTAL_ALIGNMENT_CENTER, true), 440)
	Kit.fitted(_t(small, 24, y + 50, 444, 18, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER), 440)

func _art(path: String, r: Rect2, wash: Material = null) -> void:
	var a := UI.rect(Db.tex(path), r.size)
	a.position = r.position
	a.material = wash
	page.add_child(a)

## The eleven numbers. Returns where the next thing may begin.
func _stats(stat: Dictionary, y: float) -> float:
	var n := 0
	for k in UI.STAT_NAME:
		var w := 172.0 if k != "hp" else 352.0
		var p := Vector2(X + (n % 4) * 180, y + n / 4 * 52)
		var tile := Panel.new()
		tile.add_theme_stylebox_override("panel", UI.box("tile"))
		tile.mouse_filter = MOUSE_FILTER_IGNORE
		tile.position = p
		tile.size = Vector2(w, 48)
		page.add_child(tile)
		_t(UI.STAT_NAME[k], p.x + 10, p.y + 1, w, 13, UI.DIM)
		_t(UI.commas(int(stat[k])) if int(stat[k]) >= 1000 else UI.stat_text(k, int(stat[k])), p.x + 10, p.y + 17, w - 16, 20, Color("fff4e4"))
		n += 2 if k == "hp" else 1
	return y + 162

## A name with everything it does written out beneath.
func _line(ic: String, name_: String, kind: String, about: String) -> void:
	var h := UI.hbox(12)
	var p := UI.pic(ic, Vector2(48, 48))
	p.size_flags_vertical = SIZE_SHRINK_BEGIN
	h.add_child(p)
	var v := UI.vbox(0)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	var top := UI.hbox(12)
	top.add_child(UI.label(name_, 20, UI.GOLD))
	top.add_child(UI.label(kind, 15, UI.DIM))
	v.add_child(top)
	v.add_child(UI.para(about, 17))
	h.add_child(v)
	rows.add_child(h)

func _moves(d: Dictionary) -> void:
	for k in d.skills:
		var s: Dictionary = Db.skills[k]
		var ic := "icons/sk_" + str(k)
		if not ResourceLoader.exists("res://assets/%s.webp" % ic): ic = "icons/tone_" + str(d.tone)
		var kind: String = {"basic": "Basic attack", "ult": "Big skill, at 100 Resonance", "hidden": "Follows its warning"}.get(s.kind, "Skill, every %d turns" % int(s.cd) if s.has("cd") else "Skill")
		_line(ic, s.name, kind, s.desc)
	for k in d.passives: _line("icons/st_oath", Db.passives[k].name, "Always active", Db.passives[k].desc)

func _tones(word: String, l: Array, y: float, dx := 0.0) -> void:
	var h := UI.hbox(6)
	h.position = Vector2(X + dx, y)
	h.add_child(UI.label(word, 17, UI.DIM))
	for k in l:
		h.add_child(UI.pic("icons/tone_" + str(k), Vector2(30, 30)))
		h.add_child(UI.label(str(k).capitalize(), 17, Db.TONE_COLOR[k].lightened(0.25)))
	page.add_child(h)

# ---- enemies ----
func _foe(u: Dictionary) -> void:
	var id: String = u.id
	var hero := Db.heroes.has(id)
	_rays(Db.tint(u))
	if ResourceLoader.exists("res://assets/units/%s_full.webp" % Db.look(id)): _art("units/%s_full" % Db.look(id), Rect2(20, 16, 452, 470 if units.size() > 1 else 516), Db.wash(id))
	else: _alive(id)
	var kind := "%s   %s" % [UI.RARITY_NAME[int(u.rarity)], u.title] if hero else ""
	var mark: String = {"elite": "Elite", "boss": "Boss"}.get(str(u.get("rank", "")), "")
	_titles(Db.unit_name(id), kind if hero else (Db.kind_of(id) if mark == "" else mark + "   " + Db.kind_of(id)), UI.RARITY[int(u.rarity)] if hero else Color("ffb090"), 488.0 if units.size() > 1 else 540.0)
	if units.size() > 1: # the whole enemy team, to step through
		var n := units.size()
		var z := minf(62, 440.0 / n - 6)
		for i in n:
			var c := UI.card(units[i].id, z, "", func(): at = i; _fill(), i == at)
			c.position = Vector2(246 - (n * (z + 6) - 6) / 2 + i * (z + 6), 646 - z - 8)
			c.set_meta("word", "foe %d" % i)
			if i != at: c.modulate = Color(0.65, 0.6, 0.68)
			page.add_child(c)
	_t("Level %d" % int(u.lv), X, 20, 150, 28, UI.GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	var stands: String = ["Vanguard", "Assault", "Support"][int(u.row)]
	_t("%s%s fighter%s" % [mark + "   " if mark != "" else "", Db.CLASS_NAME[u["class"]], "" if Db.CLASS_NAME[u["class"]] == stands else ", in the %s row" % stands], X + 160, 28, 480, 18, Color("ff9a6a") if mark != "" else UI.TEXT)
	_tones("Element", [u.tone], 66)
	if u.has("weak") and not u.weak.is_empty(): _tones("Weak to", u.weak, 66, 230)
	var y := _stats(u.stats, 108)
	_moves(u)
	if int(u.get("actions", 1)) > 1: rows.add_child(UI.para("Acts %s each round." % ["", "", "twice", "three times"][int(u.actions)], 17, Color("ffb090")))
	for p in u.get("phases", []):
		var s := "At %d%% health: %s." % [int(round(float(p.below) * 100)), p.text]
		if p.has("summon"):
			var names := {}
			for x in p.summon: names[Db.unit_name(x[0])] = int(names.get(Db.unit_name(x[0]), 0)) + 1
			s += " Calls " + " and ".join(names.keys().map(func(k): return "%d %s%s" % [names[k], k, "" if names[k] == 1 else "s"])) + "."
		rows.add_child(UI.para(s, 17, Color("ffb090")))
	if u.has("bio"): rows.add_child(UI.para(u.bio, 17, UI.DIM))
	_scroll(y + 6)

## Creatures have no portrait, so they stand here breathing, as in battle.
func _alive(id: String) -> void:
	var s := UnitSprite.new(Db.look(id))
	s.material = Db.wash(id)
	s.play("idle")
	var r: Rect2 = s.region()[1]
	var tall := 420.0 if units.size() > 1 else 450.0
	var k := minf(tall / r.size.y, 420.0 / r.size.x)
	s.scale = Vector2(k, k)
	s.position = Vector2(246 - (r.position.x + r.size.x / 2) * k, tall + 50 - r.end.y * k)
	page.add_child(s)

# ---- fighters ----
func _hero(id: String) -> void:
	var d: Dictionary = Db.heroes[id]
	var mine: bool = Game.s.heroes.has(id)
	_rays(Db.tint(d))
	_art("units/%s_full" % Game.look(id), Rect2(14, 16, 464, 520))
	_titles(d.name, d.title, UI.RARITY[int(d.rarity)], 556)
	_t("%s  %s" % [UI.RARITY_NAME[int(d.rarity)], d.role], X, 20, 400, 28, UI.RARITY[int(d.rarity)], HORIZONTAL_ALIGNMENT_LEFT, true)
	var lv := int(Game.s.heroes[id].lv) if mine else Game.join_lv()
	_t("Level %d, with you" % lv if mine else "Joins at level %d" % lv, X + 400, 28, 256, 18, UI.GOOD, HORIZONTAL_ALIGNMENT_RIGHT)
	_tones("Element", [d.tone], 66)
	_t("%s fighter" % Db.CLASS_NAME[d["class"]], X + 230, 66, 300, 18)
	var stat: Dictionary = {}
	if mine: stat = Game.stats(id)
	else:
		stat = d.stats.duplicate()
		for k in ["hp", "patk", "satk", "pdef", "sdef"]: stat[k] = float(stat[k]) * (1.0 + 0.085 * (lv - 1))
	var y := _stats(stat, 108)
	if it.has("shards") and not mine:
		var have := Events.shards(id)
		var need := Events.need(id)
		_t("Shards: you have %d of %d" % [have, need], X, y + 2, 420, 18, UI.GOLD)
		_t("+%d here" % int(it.shards), X + 420, y + 2, 292, 18, UI.GOOD, HORIZONTAL_ALIGNMENT_RIGHT)
		var b := Bar.new(Color("8ab0ff"), Vector2(W, 11))
		b.position = Vector2(X, y + 32)
		page.add_child(b)
		b.put(minf(1.0, float(have) / need), true)
		y += 48
	_moves(d)
	rows.add_child(UI.para(d.bio, 17, UI.DIM))
	_scroll(y + 6)

# ---- companions ----
func _pet(id: String) -> void:
	var d := Spirits.pet(id)
	var col: Color = UI.RARITY[int(d.rarity)]
	_rays(Db.tint(d))
	_art(Spirits.pet_art(id), Rect2(46, 60, 400, 420))
	_titles(Spirits.pet_name(id), "%s companion" % UI.RARITY_NAME[int(d.rarity)], col)
	_t("Companion", X, 20, 400, 28, col, HORIZONTAL_ALIGNMENT_LEFT, true)
	_tones("Element", [d.tone], 66)
	var mine: bool = Game.s.pets.has(id)
	if mine: _t("Already with you", X + 400, 28, 256, 18, UI.GOOD, HORIZONTAL_ALIGNMENT_RIGHT)
	var top := int(Db.pets.max)
	for x in [["Gift as leader, level 1", 1], ["Gift as leader, level %d" % top, top]]:
		_head(x[0])
		rows.add_child(UI.para(",   ".join(Spirits.pet_lines(Spirits.pet_bonus(id, x[1], -1))), 20))
	_head("At level %d it takes one of two paths and gains more" % top)
	var h := UI.hbox(14)
	for w in 2:
		var e: Dictionary = d.evolve[w]
		var box := UI.panel("dark", 12)
		box.size_flags_horizontal = SIZE_EXPAND_FILL
		var v := UI.vbox(4)
		var p := UI.pic("pets/%s_%d" % [id, w + 1], Vector2(120, 120))
		p.size_flags_horizontal = SIZE_SHRINK_CENTER
		v.add_child(p)
		v.add_child(UI.center(UI.label(e.name, 19, col)))
		var l := UI.para(", ".join(Spirits.pet_lines({"team": e.get("team", {}), "foes": e.get("foes", {}), "energy": e.get("energy", 0.0), "rise": e.get("rise", 0.0)})), 16)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		box.add_child(v)
		h.add_child(box)
	rows.add_child(h)
	rows.add_child(UI.para("A companion that helps instead of leading gives a tenth of its gift.", 17, UI.DIM))
	_scroll(110)

# ---- equipment ----
func _gear() -> void:
	var s: Dictionary = Db.gear.sets[it.set]
	var sl: String = it.get("slot", "")
	var r := int(s.rarity)
	var col: Color = UI.RARITY[r]
	var lv := Events.team_best()
	_rays(col)
	var big := Kit.slot(r, "gear/%s_%s" % [it.set, sl if sl != "" else "weapon"], "", 330)
	big.position = Vector2(81, 90)
	page.add_child(big)
	_titles(Db.items.bases["%s_%s" % [it.set, sl]].name if sl != "" else str(s.name) + " piece", "%s %s, level %d" % [UI.RARITY_NAME[r], Db.gear.slots[sl].name.to_lower() if sl != "" else "equipment, one place by chance", lv], col, 480)
	_t("Equipment", X, 20, 400, 28, col, HORIZONTAL_ALIGNMENT_LEFT, true)
	for k in ([sl] if sl != "" else Db.gear.slots.keys()):
		var item := {"base": "%s_%s" % [it.set, k], "r": 3 + r, "lv": lv, "up": 0}
		_head("What it gives" if sl != "" else Db.gear.slots[k].name)
		if sl == "":
			rows.add_child(UI.para(UI.item_text(item), 17))
			continue
		var g := GridContainer.new()
		g.columns = 2
		g.add_theme_constant_override("h_separation", 40)
		for part in UI.item_text(item).split(", "):
			var l := UI.label(part, 20)
			l.custom_minimum_size.x = 320
			g.add_child(l)
		rows.add_child(g)
	var have := {}
	for b in Game.s.bag: if Db.items.bases[b.base].get("set", "") == it.set: have[Db.items.bases[b.base].slot] = true
	_head("%s set: you own %d of 6 pieces" % [s.name, have.size()])
	for i in 3: rows.add_child(UI.para("%d pieces worn:  %s" % [i * 2 + 2, s.tiers[i].desc], 18, UI.GOOD if have.size() >= i * 2 + 2 else UI.TEXT))
	rows.add_child(UI.para("Anyone in your team can wear it. Press an equipment place on the Fighters page.", 17, UI.DIM))
	_scroll(70)

# ---- materials ----
func _thing() -> void:
	var r := Kit.rarity_of(it)
	_rays(UI.RARITY[r])
	var big := Kit.goods(it, 300)
	big.position = Vector2(96, 110)
	page.add_child(big)
	var name_: String = it.get("name", "")
	var about := ""
	var own := ""
	if it.has("dust"):
		if name_ == "": name_ = "%d Star Dust" % int(it.dust)
		about = "Raises a fighter by a star, up to five. Every star adds %d%% to health, attack and defence. Use it with Raise on the Fighters page." % int(round(float(Db.events.star_bonus) * 100))
		own = "%s Star Dust" % UI.commas(int(Game.s.dust))
	elif it.has("coins"):
		if name_ == "": name_ = "%s coins" % UI.commas(int(it.coins))
		about = "Pays for skill upgrades, enhancing equipment and reincarnation."
		own = "%s coins" % UI.commas(int(Game.s.coins))
	elif it.has("fruit"):
		about = "A companion that eats one grows a level at once. Feed it on the Companions page."
		own = "%d spirit fruit" % int(Game.s.fruit)
	elif it.has("gold"):
		if name_ == "": name_ = "%d Gold" % int(it.gold)
		about = "Calls LR fighters and buys everything in the Black Market."
		own = "%s Gold" % UI.commas(int(Game.s.gold))
	elif it.has("shards"):
		var who := Events.seek()
		about = "They go to whoever you are seeking%s. Choose who that is on the Recruit page. With nobody left to seek they turn into Star Dust." % (": %s, %d of %d shards" % [Db.unit_name(who), Events.shards(who), Events.need(who)] if who != "" else "")
		if who != "": own = "%d shards of %s" % [Events.shards(who), Db.unit_name(who)]
	else: # a piece by chance
		if name_ == "": name_ = "Equipment"
		about = "One piece of equipment at level %d, your best fighter's level. It can be any place of any of these sets:" % Events.team_best()
	_titles(name_, "", UI.RARITY[r], 480)
	_t("Item", X, 20, 620, 28, UI.RARITY[r], HORIZONTAL_ALIGNMENT_LEFT, true)
	rows.add_child(UI.para(about, 20))
	if own != "":
		_head("You have")
		rows.add_child(UI.label(own, 21))
	elif it.has("gear") or it.has("relic"):
		for k in (Game.sets_from(2, it.from) if it.has("from") else Game.sets_from(3) if it.has("relic") else Game.sets_from(1) + Game.sets_from(2)):
			var s: Dictionary = Db.gear.sets[k]
			var tiers := []
			for i in 3: tiers.append("%d pieces: %s" % [i * 2 + 2, s.tiers[i].desc])
			_line("gear/%s_weapon" % k, s.name, UI.RARITY_NAME[int(s.rarity)], ".  ".join(tiers))
	_scroll(74)

# ---- buying ----
## The strip along the bottom: price and button, or why it cannot be had here. False when there is nothing to say.
func _deal() -> bool:
	var y := 584.0
	if buy.is_empty():
		if not it.has("god") and not it.has("for"): return false
		var id: String = it.get("god", it.get("for", ""))
		if Game.s.heroes.has(id): page.add_child(Kit.button("Open Fighter", Vector2(X + 412, y), Vector2(300, 60), func(): Nav.go("ui/fighter", {"id": id}), "dark", 22))
		else:
			page.add_child(Kit.note(str(it.get("note", "Only the Black Market brings them." if int(Db.heroes[id].rarity) > 5 else "Not for sale here.")), Vector2(X, y + 8), 390, 17, UI.TEXT))
			if int(Db.heroes[id].rarity) <= 5: page.add_child(Kit.button("See on Recruit page", Vector2(X + 412, y), Vector2(300, 60), func(): Nav.go("ui/recruit", {"id": id, "from": Nav.name_now}), "orange", 22))
		return true
	if buy.get("sold", false):
		_t("Sold out", X, y + 10, W, 26, UI.BAD, HORIZONTAL_ALIGNMENT_CENTER, true)
		return true
	var money: String = buy.money
	var price := int(buy.price)
	var own := int(Events.market().points) if money == "points" else int(Game.s[money])
	var word: String = "points" if money == "points" else ("festival coins" if money == "fest_coins" else str(UI.MONEY[money]))
	var rich := own >= price
	_t("%s %s" % [UI.commas(price), word], X, y - 4, 300, 27, UI.GOLD, HORIZONTAL_ALIGNMENT_LEFT, true)
	_t("You have %s%s" % [UI.commas(own), "" if rich else ", %s short" % UI.commas(price - own)], X, y + 36, 380, 17, UI.TEXT if rich else UI.BAD)
	if buy.has("was"):
		var w := _t("Was %s" % UI.commas(int(buy.was)), X + 250, y + 4, 140, 17, UI.DIM)
		page.add_child(Kit.strike(Vector2(w.position.x + 34, y + 18), w.get_theme_font("font").get_string_size(UI.commas(int(buy.was)), HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 8))
	var b := Kit.button("Buy" if money != "tokens" else "Swap", Vector2(X + 412, y), Vector2(300, 60), func():
		Nav.close(self)
		(buy.cb as Callable).call(), "red" if rich else "grey", 27)
	b.set_meta("word", "buy now")
	page.add_child(b)
	return true

## The little "i" on a picture that can be opened.
class Badge extends Control:
	var z := 20.0
	func _init(of: float) -> void:
		z = clampf(of * 0.27, 15, 26)
		mouse_filter = MOUSE_FILTER_IGNORE
		position = Vector2(of - z * 0.8, -z * 0.2)
		size = Vector2(z, z)
	func _draw() -> void:
		var c := Vector2(z, z) / 2
		draw_circle(c, z / 2, Color("ffe2a0"), true, -1, true)
		draw_circle(c, z / 2 - 1.8, Color("3a1420"), true, -1, true)
		draw_circle(c + Vector2(0, -z * 0.21), z * 0.075, Color("ffe2a0"), true, -1, true)
		draw_line(c + Vector2(0, -z * 0.05), c + Vector2(0, z * 0.27), Color("ffe2a0"), z * 0.13, true)
