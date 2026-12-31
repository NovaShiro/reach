extends Control
## Every fighter who does not join through the story. R to UR come from shards of the one you seek, LR only for Gold. Omni are never here. Nothing is random.
static var rank := 1
var args := {}
var id := ""
var page: Control
var row: ScrollContainer
var slid := 0

func _ready() -> void:
	Sound.music("town")
	if args.has("id") and int(Db.heroes[args.id].rarity) > 5 and not Game.s.heroes.has(args.id): args = {"from": args.get("from", "ui/town")} # Omni are not recruited here
	if args.has("id"): rank = mini(int(Db.heroes[args.id].rarity), 5)
	elif Events.seek() != "": rank = int(Db.heroes[Events.seek()].rarity)
	id = args.get("id", Events.seek() if Events.seek() != "" else list()[0])
	page = Kit.scene(self, "places/recruit")
	_fill()

func list() -> Array: return Game.for_sale().filter(func(h): return int(Db.heroes[h].rarity) == rank)

## The chosen fighter stands on the dais before the moon window. Rarities hang as ribbons on the left,
## everyone of that rarity waits in a row below.
func _fill() -> void:
	if row and is_instance_valid(row): slid = row.scroll_horizontal
	for c in page.get_children():
		page.remove_child(c)
		c.queue_free()
	var d: Dictionary = Db.heroes[id]
	var rays := UI.rect(Db.tex("fx/rays"), Vector2(700, 700))
	rays.position = Vector2(270, -70)
	rays.modulate = Color(Db.tint(d), 0.4)
	page.add_child(rays)
	var art := UI.rect(Db.tex("units/%s_full" % id), Vector2(600, 600))
	art.position = Vector2(320, 14)
	page.add_child(art)
	page.add_child(Kit.text("Recruit", Vector2(24, 8), Vector2(300, 56), 42, Color("e8d4ff"), HORIZONTAL_ALIGNMENT_LEFT, Color("14060c"), true, 12))
	for r in [1, 2, 3, 4, 5]:
		var on: bool = r == rank
		var b := Kit.press(Vector2(96, 100), Vector2(30 if on else 14, 70 + (r - 1) * 101), func(): rank = r; id = list()[0]; slid = 0; _fill())
		b.set_meta("word", UI.RARITY_NAME[r])
		var rb := UI.rect(Db.tex("places/ribbon_%d" % r), Vector2(96, 100), TextureRect.STRETCH_SCALE)
		if not on: rb.modulate = Color(0.62, 0.58, 0.68)
		b.add_child(rb)
		b.add_child(Kit.text(UI.RARITY_NAME[r], Vector2(0, 14), Vector2(96, 40), 27, Color("fff4d8"), HORIZONTAL_ALIGNMENT_CENTER))
		page.add_child(b)
	page.add_child(Kit.text(d.name, Vector2(330, 488), Vector2(580, 54), 41, UI.RARITY[int(d.rarity)], HORIZONTAL_ALIGNMENT_CENTER, Color("14060c"), true, 12))
	page.add_child(Kit.text(d.title, Vector2(330, 540), Vector2(580, 28), 20, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER, Color("14060c"), false))
	# who they are
	var rp := UI.panel("panel", 22)
	rp.position = Vector2(1080, 80)
	rp.custom_minimum_size = Vector2(496, 500)
	rp.size = rp.custom_minimum_size
	page.add_child(rp)
	var side := UI.vbox(10)
	rp.add_child(side)
	var v := UI.vbox(9)
	var sc := UI.scroll(v)
	sc.size_flags_vertical = SIZE_EXPAND_FILL
	side.add_child(sc)
	v.add_child(UI.label("%s  %s" % [UI.RARITY_NAME[int(d.rarity)], d.role], 24, UI.RARITY[int(d.rarity)], true))
	v.add_child(UI.para(d.bio, 18))
	v.add_child(UI.label("%s fighter" % Db.CLASS_NAME[d["class"]], 18, UI.GOOD))
	for k in d.skills: v.add_child(Hold.skill(k))
	for p in d.passives: v.add_child(Hold.passive(p))
	v.add_child(UI.center(UI.label("Hold a name to read about it", 16, UI.DIM)))
	footer(side)
	# everyone of this rarity
	row = ScrollContainer.new()
	row.position = Vector2(20, 588)
	row.size = Vector2(1560, 128)
	row.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	row.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	page.add_child(row)
	var h := UI.hbox(8)
	row.add_child(h)
	for g in list():
		var mine: bool = Game.s.heroes.has(g)
		var c := UI.card(g, 118, "With you" if mine else tag(g), func(): id = g; _fill(), g == id)
		c.mouse_filter = MOUSE_FILTER_PASS
		if not mine and g != id: c.modulate = Color(0.72, 0.68, 0.78)
		h.add_child(c)
	row.set_deferred("scroll_horizontal", slid)
	page.add_child(Kit.round_button("close", Vector2(1530, 12), on_back, 56))
	var purse := UI.wallet(["gold"])
	page.add_child(purse)
	purse.position = Vector2(1518 - purse.get_combined_minimum_size().x, 14)

func tag(g: String) -> String:
	return UI.commas(int(Db.events.god_price)) if rank == 5 else "%d/%d" % [Events.shards(g), Events.need(g)]

func footer(side: VBoxContainer) -> void:
	var who: String = Db.heroes[id].name.get_slice(" ", 0)
	if Game.s.heroes.has(id):
		side.add_child(UI.button("Open Fighter", func(): Nav.go("ui/fighter", {"id": id}), "dark", 23, Vector2(200, 62)))
		return
	if rank == 5:
		var cost := int(Db.events.god_price)
		side.add_child(UI.money("gold", cost, 26))
		if int(Game.s.gold) >= cost: side.add_child(UI.button("Call %s" % who, _join, "red", 24, Vector2(200, 64)))
		else: side.add_child(UI.para("You need %s more Gold. It comes from logging in each day, funds and events." % UI.commas(cost - int(Game.s.gold)), 18, UI.BAD))
		return
	var have := Events.shards(id)
	var need := Events.need(id)
	var row := UI.hbox(10)
	row.add_child(UI.pic("icons/ui_shard", Vector2(38, 38)))
	row.add_child(UI.label("%d of %d shards" % [have, need], 22, UI.GOLD))
	side.add_child(row)
	var b := Bar.new(Color("8ab0ff"), Vector2(400, 12))
	b.put(minf(1.0, float(have) / need), true)
	side.add_child(b)
	if have >= need: side.add_child(UI.button("Recruit %s" % who, _join, "red", 24, Vector2(200, 64)))
	elif Events.seek() == id: side.add_child(UI.para("You are seeking %s. Shards you win go here: story stages, Boss of the Day tokens and the Black Market." % who, 18, UI.GOOD))
	else: side.add_child(UI.button("Seek %s" % who, func(): Game.s.seek = id; Events.done(); Sound.sfx("buff"); _fill(), "gold", 22, Vector2(200, 60)))

func _join() -> void:
	var god := rank == 5
	UI.confirm("%s %s?" % ["Call" if god else "Recruit", Db.heroes[id].name], "This costs %s Gold. You have %s." % [UI.commas(int(Db.events.god_price)), UI.commas(int(Game.s.gold))] if god else "This uses %d shards." % Events.need(id), "Yes", func():
		var err := Events.recruit(id)
		if err != "": Nav.toast(err, true); return
		Sound.sfx("summon")
		_fill()
		Nav.open(Dialogue.new([[id, Db.heroes[id].lines[0]]]))
		Nav.toast("%s joins you" % Db.heroes[id].name))

func on_back() -> void: Nav.go(args.get("from", "ui/town"))
