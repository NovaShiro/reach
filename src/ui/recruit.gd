extends Control
## Every fighter who does not join through the story. R to UR come from shards of the one you seek, LR only for Gold. Nothing is random.
static var rank := 1
var args := {}
var id := ""
var _body: HBoxContainer

func _ready() -> void:
	Sound.music("town")
	if args.has("id"): rank = int(Db.heroes[args.id].rarity)
	elif Events.seek() != "": rank = int(Db.heroes[Events.seek()].rarity)
	id = args.get("id", Events.seek() if Events.seek() != "" else list()[0])
	UI.backdrop(self, "bg/belltower", 0.5)
	var m := UI.safe(self, 18)
	var v := UI.vbox(12)
	m.add_child(v)
	v.add_child(UI.header("Recruit", on_back, ["gold"]))
	_body = UI.hbox(16)
	_body.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(_body)
	_fill()

func list() -> Array: return Game.for_sale().filter(func(h): return int(Db.heroes[h].rarity) == rank)

func _fill() -> void:
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()
	var lp := UI.panel("panel", 18)
	_body.add_child(lp)
	var grid := GridContainer.new()
	grid.columns = 2
	for k in ["h_separation", "v_separation"]: grid.add_theme_constant_override(k, 8)
	for g in list():
		var c := UI.card(g, 96, "With you" if Game.s.heroes.has(g) else tag(g), func(): id = g; _fill(), g == id)
		if not Game.s.heroes.has(g): c.modulate = Color(0.72, 0.68, 0.78)
		grid.add_child(c)
	lp.custom_minimum_size.x = 256
	var lv := UI.vbox(8)
	above(lv)
	var gs := UI.scroll(grid)
	gs.size_flags_vertical = SIZE_EXPAND_FILL
	lv.add_child(gs)
	lp.add_child(lv)
	var d: Dictionary = Db.heroes[id]
	var mid := Control.new()
	mid.size_flags_horizontal = SIZE_EXPAND_FILL
	mid.mouse_filter = MOUSE_FILTER_IGNORE
	_body.add_child(mid)
	var rays := UI.pic("fx/rays", Vector2.ZERO)
	rays.modulate = Color(Db.TONE_COLOR[d.tone], 0.5)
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
	nm.add_child(UI.center(UI.label(d.name, 38, UI.GOLD, true, 10)))
	nm.add_child(UI.center(UI.label(d.title, 21, UI.TEXT, false, 7)))
	var rp := UI.panel("panel", 22)
	rp.custom_minimum_size.x = 460
	_body.add_child(rp)
	var side := UI.vbox(10)
	rp.add_child(side)
	var r := UI.vbox(9)
	var sc := UI.scroll(r)
	sc.size_flags_vertical = SIZE_EXPAND_FILL
	side.add_child(sc)
	r.add_child(UI.label("%s  %s" % [UI.RARITY_NAME[int(d.rarity)], d.role], 24, UI.RARITY[int(d.rarity)], true))
	r.add_child(UI.para(d.bio, 18))
	r.add_child(UI.label("%s fighter" % Db.CLASS_NAME[d["class"]], 18, UI.GOOD))
	for k in d.skills: r.add_child(Hold.skill(k))
	for p in d.passives: r.add_child(Hold.passive(p))
	r.add_child(UI.center(UI.label("Hold a name to read about it", 16, UI.DIM)))
	footer(side)

func tag(g: String) -> String:
	return UI.commas(int(Db.events.god_price)) if rank == 5 else "%d/%d" % [Events.shards(g), Events.need(g)]

func above(v: VBoxContainer) -> void:
	var tabs := UI.hbox(3)
	for r in [1, 2, 3, 4, 5]:
		tabs.add_child(UI.button(UI.RARITY_NAME[r], func(): rank = r; id = list()[0]; _fill(), "gold" if r == rank else "dark", 14, Vector2(42, 48)))
	v.add_child(tabs)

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
		Sound.sfx("ult")
		_fill()
		Nav.open(Dialogue.new([[id, Db.heroes[id].lines[0]]]))
		Nav.toast("%s joins you" % Db.heroes[id].name))

func on_back() -> void: Nav.go(args.get("from", "ui/town"))
