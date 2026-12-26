extends Control
## The Shrine of Ten: spend a Prayer to call a god of your choice. Nothing is random and nothing is sold.
var args := {}
var id := ""
var _body: HBoxContainer

func _ready() -> void:
	Sound.music("town")
	id = args.get("id", "asahiko")
	UI.backdrop(self, "bg/belltower", 0.5)
	var m := UI.safe(self, 18)
	var v := UI.vbox(12)
	m.add_child(v)
	v.add_child(UI.header("Shrine of Ten", on_back))
	_body = UI.hbox(16)
	_body.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(_body)
	_fill()

static func gods() -> Array:
	return Db.heroes.keys().filter(func(h): return int(Db.heroes[h].rarity) == 5)

func _fill() -> void:
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()
	var lp := UI.panel("panel", 18)
	_body.add_child(lp)
	var grid := GridContainer.new()
	grid.columns = 2
	for k in ["h_separation", "v_separation"]: grid.add_theme_constant_override(k, 8)
	for g in gods():
		var c := UI.card(g, 96, "With you" if Game.s.heroes.has(g) else "", func(): id = g; _fill(), g == id)
		if not Game.s.heroes.has(g): c.modulate = Color(0.72, 0.68, 0.78)
		grid.add_child(c)
	lp.custom_minimum_size.x = 256
	lp.add_child(UI.scroll(grid))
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
	r.add_child(UI.label("LR  %s" % d.role, 24, UI.RARITY[5], true))
	r.add_child(UI.para(d.bio, 18))
	r.add_child(UI.label("%s fighter" % Db.CLASS_NAME[d["class"]], 18, UI.GOOD))
	for k in d.skills:
		var h := UI.hbox(10)
		var ic := UI.pic("icons/sk_" + k, Vector2(54, 54))
		ic.size_flags_vertical = SIZE_SHRINK_BEGIN
		h.add_child(ic)
		var t := UI.vbox(0)
		t.size_flags_horizontal = SIZE_EXPAND_FILL
		t.add_child(UI.label(Db.skills[k].name, 19, UI.GOLD))
		t.add_child(UI.para(Db.skills[k].desc, 16))
		h.add_child(t)
		r.add_child(h)
	for p in d.passives: r.add_child(UI.para("%s: %s" % [Db.passives[p].name, Db.passives[p].desc], 16, UI.DIM))
	var n := Game.prayers()
	side.add_child(UI.label("Prayers: %d" % n, 22, UI.GOLD, true))
	if Game.s.heroes.has(id): side.add_child(UI.button("Open Fighter", func(): Nav.go("ui/fighter", {"id": id}), "dark", 23, Vector2(200, 62)))
	elif n > 0: side.add_child(UI.button("Call %s" % d.name, _call, "red", 25, Vector2(200, 66)))
	else: side.add_child(UI.para("Clear a new story stage or dungeon to earn another Prayer.", 18, UI.BAD))

func _call() -> void:
	UI.confirm("Call %s?" % Db.heroes[id].name, "This uses 1 Prayer. You have %d." % Game.prayers(), "Use Prayer", func():
		var err := Game.call_god(id)
		if err != "": Nav.toast(err, true); return
		Sound.sfx("ult")
		_fill()
		Nav.open(Dialogue.new([[id, Db.heroes[id].lines[0]]]))
		Nav.toast("%s joins your team" % Db.heroes[id].name if Game.in_team(id) else "%s joins you. Add them in Formation" % Db.heroes[id].name))

func on_back() -> void: Nav.go("ui/town")
