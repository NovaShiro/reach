extends Control
## The companions' clearing. The leader stands in the middle circle, four helpers around it;
## every companion found so far waits along the bottom, and the chosen one is described on the right.
const SPOT := [Vector2(500, 214), Vector2(170, 150), Vector2(830, 150), Vector2(230, 336), Vector2(770, 336)]
const SCALE := 0.88
var args := {}
var pick := ""
var page: Control
var strip: ScrollContainer
var arts: Array[Control] = []
var clock: Label
var slid := 0
var t := 0.0

func _ready() -> void:
	Sound.music("town")
	var bg := UI.pic("menu/pet_grove", Vector2.ZERO)
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)
	UI.full(bg)
	page = Control.new()
	page.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(page)
	pick = args.get("id", Game.s.pet_team[0] if not Game.s.pet_team.is_empty() else Db.pets.list.keys()[0])
	resized.connect(_place)
	Nav.resized.connect(_place)
	fill()

func _place() -> void:
	var w := size.x - Nav.pad.x - Nav.pad.z
	var k := minf(w / 1600.0, size.y / 720.0)
	page.scale = Vector2(k, k)
	page.position = Vector2(Nav.pad.x + (w - 1600 * k) / 2, (size.y - 720 * k) / 2)

func _process(dt: float) -> void:
	t += dt
	for i in arts.size():
		if is_instance_valid(arts[i]): arts[i].position.y = float(arts[i].get_meta("y")) + sin(t * 1.7 + i * 1.3) * 5.0
	if clock and is_instance_valid(clock):
		var id := Spirits.training()
		if id == "": return
		var left := Spirits.train_left(id)
		if left <= 0: fill()
		else: clock.text = "Training  " + Kit.clock(left)

func _lines(b: Dictionary) -> String: return "\n".join(Spirits.pet_lines(b))

func fill() -> void:
	if strip and is_instance_valid(strip): slid = strip.scroll_horizontal
	arts.clear()
	clock = null
	for c in page.get_children():
		page.remove_child(c)
		c.queue_free()
	page.add_child(Kit.text("Companions", Vector2(34, 16), Vector2(420, 60), 46, Color("d8ffee"), HORIZONTAL_ALIGNMENT_LEFT, Color("08201c"), true, 14))
	page.add_child(Kit.text("The leader gives its whole gift. Helpers each add a tenth of theirs.", Vector2(36, 72), Vector2(620, 28), 18, Color("b0d8cc"), HORIZONTAL_ALIGNMENT_LEFT, Color("08101c"), false))
	_circles()
	_about()
	_shelf()
	page.add_child(Kit.round_button("close", Vector2(1520, 16), on_back, 56))
	_place()

func _circles() -> void:
	var at := Vector2(86, 214)
	page.add_child(Kit.img("pet_array", at, Vector2(1000, 420) * SCALE))
	var names: Array[Label] = []
	for i in [1, 2, 0, 3, 4]: # back to front
		var c: Vector2 = at + SPOT[i] * SCALE
		if i >= Game.s.pet_team.size():
			page.add_child(Kit.text("Leader" if i == 0 else "Empty", c - Vector2(60, 16), Vector2(120, 30), 18, Color("d0fff0"), HORIZONTAL_ALIGNMENT_CENTER))
			continue
		var id: String = Game.s.pet_team[i]
		var s := 310.0 if i == 0 else 186.0
		var b := Kit.press(Vector2(s * 0.8, s * 0.95), c - Vector2(s * 0.4, s * 0.86), func(): pick = id; fill())
		b.set_meta("word", "circle " + Spirits.pet(id).name)
		page.add_child(b)
		var p := UI.rect(Db.tex(Spirits.pet_art(id)), Vector2(s, s))
		p.position = Vector2(-s * 0.1, -s * 0.04)
		p.set_meta("y", p.position.y)
		b.add_child(p)
		arts.append(p)
		var own: Dictionary = Game.s.pets[id]
		names.append(Kit.text("%s  Lv %d" % [Spirits.pet_name(id).get_slice(",", 0), int(own.lv)], c + Vector2(-110, [30, -178, -178, 18, 18][i]), Vector2(220, 26), 20 if i == 0 else 16, UI.RARITY[int(Spirits.pet(id).rarity)], HORIZONTAL_ALIGNMENT_CENTER))
	for l in names: page.add_child(l)

func _about() -> void:
	var d := Spirits.pet(pick)
	var mine: bool = Game.s.pets.has(pick)
	var back := UI.panel("panel", 24)
	back.position = Vector2(1040, 86)
	back.custom_minimum_size = Vector2(530, 492)
	back.size = back.custom_minimum_size
	page.add_child(back)
	var x := 1072.0
	var col: Color = UI.RARITY[int(d.rarity)]
	var pic := UI.rect(Db.tex(Spirits.pet_art(pick)), Vector2(170, 170))
	pic.position = Vector2(1384, 100)
	if not mine: pic.modulate = Color(0.12, 0.1, 0.18)
	page.add_child(pic)
	page.add_child(Kit.fitted(Kit.text(Spirits.pet_name(pick), Vector2(x, 106), Vector2(310, 40), 29, col), 310))
	page.add_child(Kit.text("%s companion" % UI.RARITY_NAME[int(d.rarity)], Vector2(x, 144), Vector2(300, 26), 18, UI.DIM))
	var lv := int(Game.s.pets[pick].lv) if mine else 1
	var evo := int(Game.s.pets[pick].evo) if mine else -1
	var top := int(Db.pets.max)
	if mine:
		page.add_child(Kit.text("Lv %d of %d" % [lv, top], Vector2(x, 174), Vector2(130, 26), 20, UI.GOLD))
		var bar := Bar.new(Db.TONE_COLOR[d.tone], Vector2(170, 12))
		bar.position = Vector2(x + 134, 182)
		page.add_child(bar)
		bar.put(lv / float(top), true)
	else: page.add_child(Kit.text("Not found yet", Vector2(x, 174), Vector2(280, 26), 20, Color("ffb090")))
	page.add_child(Kit.text("Gift as leader", Vector2(x, 210), Vector2(200, 24), 17, UI.DIM, HORIZONTAL_ALIGNMENT_LEFT, Color("14060c"), false))
	var gift := Spirits.pet_lines(Spirits.pet_bonus(pick, lv, evo))
	page.add_child(Kit.note("\n".join(gift) if gift.size() < 5 else ",  ".join(gift), Vector2(x, 236), 300 if gift.size() < 5 else 450, 20, Color("fff2d8")))
	if lv < top and gift.size() < 5:
		page.add_child(Kit.text("At level %d" % top, Vector2(x + 250, 272), Vector2(200, 24), 17, UI.DIM, HORIZONTAL_ALIGNMENT_LEFT, Color("14060c"), false))
		page.add_child(Kit.note(_lines(Spirits.pet_bonus(pick, top, evo)), Vector2(x + 250, 298), 230, 17, Color("c8f0d8")))
	# the two paths
	for w in 2:
		var e: Dictionary = d.evolve[w]
		var at := Vector2(x - 8 + w * 242, 366)
		var ready: bool = mine and lv >= top and evo < 0
		var b := Kit.press(Vector2(232, 116), at, _path.bind(w))
		b.set_meta("word", "path %d" % w)
		page.add_child(b)
		var box := UI.panel("dark", 8)
		box.mouse_filter = MOUSE_FILTER_IGNORE
		box.size = Vector2(232, 116)
		if evo == w: box.self_modulate = Color(1.5, 1.35, 0.8)
		b.add_child(box)
		var a := UI.rect(Db.tex("pets/%s_%d" % [pick, w + 1]), Vector2(98, 98))
		a.position = Vector2(4, 8)
		if not ready and evo != w: a.modulate = Color(0.5, 0.47, 0.58)
		b.add_child(a)
		b.add_child(Kit.fitted(Kit.text(e.name, Vector2(102, 10), Vector2(124, 24), 17, col), 122))
		b.add_child(Kit.note(_lines(_only(e)), Vector2(102, 36), 124, 14, Color("e8dcd0")))
		if evo == w: b.add_child(Kit.text("Chosen", Vector2(102, 88), Vector2(124, 22), 15, UI.GOOD))
		elif ready: b.add_child(Kit.text("Tap to evolve", Vector2(102, 88), Vector2(124, 22), 15, UI.GOLD))
	var y := 500.0
	if not mine:
		var g := int(Db.pets.price.get(str(int(d.rarity)), 0))
		page.add_child(Kit.button("Black Market", Vector2(x, y), Vector2(210, 52), func(): Nav.go("ui/market", {"back": "ui/companions"}), "orange", 20))
		page.add_child(Kit.text("Appears there for\n%s Gold" % UI.commas(g), Vector2(x + 224, y), Vector2(230, 52), 17, UI.TEXT, HORIZONTAL_ALIGNMENT_LEFT, Color("14060c"), false))
		return
	var place: int = Game.s.pet_team.find(pick)
	if place == 0: page.add_child(Kit.text("Your leader", Vector2(x, y), Vector2(148, 52), 20, UI.GOOD, HORIZONTAL_ALIGNMENT_CENTER))
	else: page.add_child(Kit.button("Lead", Vector2(x, y), Vector2(148, 52), func(): Spirits.pet_lead(pick); Sound.sfx("buff"); fill(), "red", 20))
	page.add_child(Kit.button("Rest" if place >= 0 else "Help", Vector2(x + 158, y), Vector2(148, 52), func():
		var err := Spirits.pet_support(pick)
		if err != "": Nav.toast(err, true)
		else: Sound.sfx("tap")
		fill(), "orange", 20))
	var who := Spirits.training()
	if who == pick and Spirits.train_left(pick) <= 0:
		page.add_child(Kit.button("Collect +%d" % int(Db.pets.levels), Vector2(x + 316, y), Vector2(152, 52), func():
			var n := Spirits.train_done(pick)
			Sound.sfx("level")
			Nav.toast("%s grew %d level%s" % [Spirits.pet_name(pick).get_slice(",", 0), n, "" if n == 1 else "s"])
			fill(), "green", 20))
	elif who == pick:
		clock = Kit.text("Training  " + Kit.clock(Spirits.train_left(pick)), Vector2(x + 312, y), Vector2(166, 52), 17, UI.GOOD, HORIZONTAL_ALIGNMENT_CENTER)
		page.add_child(clock)
	elif lv < top:
		page.add_child(Kit.button("Train", Vector2(x + 316, y), Vector2(152, 52), func():
			var err := Spirits.train(pick)
			if err != "": Nav.toast(err, true)
			else:
				Sound.sfx("buff")
				Nav.toast("Back in %d hours with %d more levels" % [int(Db.pets.hours), int(Db.pets.levels)])
			fill(), "grey" if who != "" else "green", 20))
	if int(Game.s.fruit) > 0 and lv < top:
		page.add_child(Kit.button("Feed  (%d)" % int(Game.s.fruit), Vector2(x + 316, 214), Vector2(152, 44), func():
			Spirits.feed(pick)
			Sound.sfx("level")
			fill(), "orange", 17))

func _only(e: Dictionary) -> Dictionary: return {"team": e.get("team", {}), "foes": e.get("foes", {}), "energy": e.get("energy", 0.0), "rise": e.get("rise", 0.0)}

func _path(w: int) -> void:
	var e: Dictionary = Spirits.pet(pick).evolve[w]
	if not Game.s.pets.has(pick): return Nav.toast("Find this companion first", true)
	if int(Game.s.pets[pick].evo) >= 0: return Nav.toast("Its path has been chosen", true)
	if int(Game.s.pets[pick].lv) < int(Db.pets.max): return Nav.toast("Evolves at level %d" % int(Db.pets.max), true)
	UI.confirm("Become %s?" % e.name, "It keeps the gift it has and adds: %s. The other path closes for good." % ", ".join(Spirits.pet_lines(_only(e))), "Evolve", func():
		Spirits.evolve(pick, w)
		Sound.sfx("level")
		fill())

func _shelf() -> void:
	strip = ScrollContainer.new()
	strip.position = Vector2(20, 600)
	strip.size = Vector2(1560, 114)
	strip.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	strip.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	page.add_child(strip)
	var h := UI.hbox(8)
	strip.add_child(h)
	var ids: Array = Db.pets.list.keys()
	ids.sort_custom(func(a, b):
		var pa: bool = Game.s.pets.has(a)
		if pa != Game.s.pets.has(b): return pa
		return int(Spirits.pet(a).rarity) > int(Spirits.pet(b).rarity) if Spirits.pet(a).rarity != Spirits.pet(b).rarity else a < b)
	for id in ids:
		var mine: bool = Game.s.pets.has(id)
		var b := Kit.press(Vector2(100, 108), Vector2.ZERO, func(): pick = id; fill())
		b.set_meta("word", Spirits.pet(id).name)
		b.mouse_filter = MOUSE_FILTER_PASS
		var s := Kit.slot(int(Spirits.pet(id).rarity), Spirits.pet_art(id), "Lv %d" % int(Game.s.pets[id].lv) if mine else "", 96, true)
		s.position = Vector2(2, 10 if id != pick else 0)
		if not mine:
			s.get_child(0).modulate = Color(0.55, 0.5, 0.6)
			s.get_child(1).modulate = Color(0.1, 0.08, 0.16)
		b.add_child(s)
		h.add_child(b)
	strip.set_deferred("scroll_horizontal", slid)

func on_back() -> void: Nav.go(args.get("back", "ui/town"))
