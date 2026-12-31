extends Control
## The Black Market, run by Kagero. A painted window: hanging row of rare guests, nine goods, a notice board and a points shelf.
const SIZE := Vector2(1040, 704)
const LINES := ["One queue, please.\nSpirits to the left.", "Everything is a fifth\noff. Do not ask why.", "The lantern stays lit\nfor five days only.", "No pushing. No haunting.\nNo refunds.", "A god came by earlier.\nIt waited its turn."]
var args := {}
var tab := "buy"
var stage: Control
var body: Control
var timer: Label
var left: Label
var speech: Label
var keeper: Control
var line := 0
var part := 0
var t := 0.0
var glows: Array = []

func _ready() -> void:
	Sound.music("market")
	UI.backdrop(self, "bg/courtyard", 0.35)
	var night := ColorRect.new()
	night.color = Color(0.1, 0.03, 0.2, 0.55)
	night.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(night)
	UI.full(night)
	stage = Control.new()
	add_child(stage)
	_embers()
	keeper = Control.new()
	stage.add_child(keeper)
	var art := UI.rect(Db.tex("units/kagero_full"), Vector2(520, 607))
	art.flip_h = true
	var fade := ShaderMaterial.new() # his tail runs off the picture, so it melts into the dark
	fade.shader = Shader.new()
	fade.shader.code = "shader_type canvas_item; void fragment(){ COLOR.a *= smoothstep(0.02, 0.24, min(UV.x, 1.0 - UV.x) + step(0.3, UV.x) * step(UV.x, 0.7)); }"
	art.material = fade
	keeper.add_child(art)
	stage.add_child(Kit.img("market_window", Vector2.ZERO, SIZE))
	stage.add_child(Kit.round_button("help", Vector2(912, 62), _help, 48))
	stage.add_child(Kit.round_button("close", Vector2(962, 62), on_back, 48))
	body = Control.new()
	stage.add_child(body)
	# the shopkeeper talks when touched
	var talk := Kit.press(Vector2(200, 400), Vector2(1050, 250), _talk)
	stage.add_child(talk)
	var bubble := Kit.img("bubble", Vector2(1010, 86), Vector2(236, 130))
	stage.add_child(bubble)
	speech = Kit.text(LINES[0], Vector2(14, 10), Vector2(208, 88), 18, Color("5a1c3c"), HORIZONTAL_ALIGNMENT_CENTER, Color.WHITE, true, 0)
	bubble.add_child(speech)
	resized.connect(_place)
	Nav.resized.connect(_place)
	_place()
	part = Events.now() / 43200
	fill()
	stage.modulate.a = 0
	var tw := create_tween().set_parallel()
	tw.tween_property(stage, "modulate:a", 1.0, 0.2)

func _place() -> void:
	var room := size - Vector2(Nav.pad.x + Nav.pad.z, Nav.pad.y + Nav.pad.w)
	var whole := Vector2(1250, 712)
	var k := minf(room.x / whole.x, room.y / whole.y)
	stage.scale = Vector2.ONE * k
	stage.position = Vector2(Nav.pad.x, Nav.pad.y) + (room - whole * k) / 2 + Vector2(0, 4 * k)
	keeper.position = Vector2(880, 118)

func _process(d: float) -> void:
	t += d
	keeper.position.y = 118 + sin(t * 1.5) * 4
	for i in glows.size(): if is_instance_valid(glows[i]): glows[i].modulate = Color(1, 1, 1, 0.75 + 0.25 * sin(t * 5 + i))
	if timer and is_instance_valid(timer): timer.text = Kit.clock(Events.market_refresh_in())
	if left and is_instance_valid(left): left.text = _duration()
	if Events.now() / 43200 != part: # fresh goods at the half day
		part = Events.now() / 43200
		fill()

func _duration() -> String:
	var day := 86400 - Events.now() % 86400
	return "%d day%s left" % [Events.market_left(), "" if Events.market_left() == 1 else "s"] if Events.market_left() > 1 else "Closes in " + Kit.clock(day)

func _embers() -> void:
	var p := CPUParticles2D.new()
	p.amount = 26
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(820, 20)
	p.position = Vector2(700, 740)
	p.direction = Vector2(0.2, -1)
	p.spread = 18
	p.gravity = Vector2(0, -6)
	p.initial_velocity_min = 50
	p.initial_velocity_max = 110
	p.scale_amount_min = 0.05 / Fx.SHARP
	p.scale_amount_max = 0.16 / Fx.SHARP
	p.texture = Db.tex("fx/glow")
	p.color = Color("c890ff")
	stage.add_child(p)

func _talk() -> void:
	line = (line + 1) % LINES.size()
	_say(LINES[line])

func _say(s: String) -> void:
	speech.text = s
	var b: Control = speech.get_parent()
	b.pivot_offset = Vector2(110, 120)
	b.scale = Vector2.ONE * 0.8
	b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func fill() -> void:
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	glows.clear()
	timer = null
	for i in 2:
		var id: String = ["buy", "points"][i]
		var on := tab == id
		var b := Kit.press(Vector2(130, 38), Vector2(124 + i * 134, 80), func(): tab = id; fill())
		b.add_child(Kit.img("tab_on" if on else "tab_off", Vector2.ZERO, Vector2(130, 38)))
		b.add_child(Kit.text(["Buy Items", "Point Shelf"][i], Vector2(0, 4), Vector2(130, 32), 18, Color("fff6d0") if on else Color("c8a8b8"), HORIZONTAL_ALIGNMENT_CENTER))
		body.add_child(b)
	if not Events.market_open(): _shut()
	else:
		_hot()
		if tab == "buy": _goods()
		else: _shelf()
		_ledge()
	_board()

func _hot() -> void:
	body.add_child(Kit.img("rod", Vector2(150, 112), Vector2(556, 24)))
	var stock := Events.offers()
	var ids := Events.hot()
	for i in 5:
		var x := 164.0 + i * 108
		var cloth := Kit.press(Vector2(96, 146), Vector2(x, 116), func(): if i < ids.size(): _guest(ids[i]))
		cloth.add_child(Kit.img("cloth", Vector2.ZERO, Vector2(96, 146)))
		body.add_child(cloth)
		if i >= ids.size():
			cloth.add_child(Kit.text("Already\nyours", Vector2(0, 30), Vector2(96, 60), 16, Kit.BROWN, HORIZONTAL_ALIGNMENT_CENTER, Color.WHITE, true, 0))
			continue
		var here := stock.any(func(o): return o.get("god", "") == ids[i])
		if here:
			var f := Kit.img("flame", Vector2(-10, -2), Vector2(116, 116))
			cloth.add_child(f)
			glows.append(f)
		var s := Kit.slot(int(Db.heroes[ids[i]].rarity), "units/%s_face" % ids[i], "", 74, true)
		s.position = Vector2(11, 19)
		cloth.add_child(s)
		var tag := Kit.button(("Yours" if Game.s.heroes.has(ids[i]) else "Here now!") if here else "May visit", Vector2(5, 95), Vector2(86, 31), func(): _guest(ids[i]), "orange" if here else "red", 14)
		cloth.add_child(tag)
	var h := Kit.img("hot", Vector2(48, 128), Vector2(112, 121))
	body.add_child(h)
	glows.append(h)

func _goods() -> void:
	var m := Events.market()
	var stock := Events.offers()
	for i in stock.size():
		var o: Dictionary = stock[i]
		var sold: bool = Events.offer_key(o) in m.sold
		_card(o, i, UI.commas(int(o.was)) if int(o.was) > int(o.price) else "", UI.commas(int(o.price)), "menu", sold, _buy.bind(o))

func _shelf() -> void:
	var list: Array = Db.events.market.points
	for i in list.size():
		var it: Dictionary = list[i]
		_card(it, i, "", "%d" % int(it.points), "points", false, _swap.bind(it))
	var note := Kit.text("Every Gold you spend here gives one point. Points and shelf\nstay until the market leaves town.", Vector2(60, 420), Vector2(640, 60), 18, Color("f0d8b0"), HORIZONTAL_ALIGNMENT_CENTER)
	body.add_child(note)

func _card(it: Dictionary, i: int, was: String, price: String, money: String, sold: bool, cb: Callable) -> void:
	var sz := Vector2(212, 110)
	var b := Kit.press(sz, Vector2(56 + i % 3 * 217, 279 + i / 3 * 114), func():
		if sold: _say("Sold! You bought\nthe last one.")
		else: cb.call())
	b.name = "card%d" % i
	var back := Kit.plate("card", sz, 34)
	b.add_child(back)
	Kit.lit(b, back)
	if it.has("god"):
		var f := Kit.img("flame", Vector2(-7, -7), Vector2(124, 124))
		b.add_child(f)
		glows.append(f)
	var deal := {"price": int(it.points if money == "points" else it.price), "money": "points" if money == "points" else "gold", "sold": sold, "cb": cb}
	if it.has("was") and int(it.was) > int(it.price): deal.was = it.was
	var s := Preview.icon(it, 82, deal)
	s.name = "icon"
	s.position = Vector2(13, 14)
	b.add_child(s)
	var r := Kit.rarity_of(it)
	var name_: String = it.name
	if it.has("for"): name_ = Db.unit_name(it["for"]).get_slice(" ", 0) + " shards"
	elif it.has("shards"): name_ = "Seeker's shards"
	elif it.has("god"): name_ = Db.unit_name(it.god)
	b.add_child(Kit.fitted(Kit.text(name_, Vector2(101, 12), Vector2(100, 24), 18, Kit.INK[r], HORIZONTAL_ALIGNMENT_LEFT, Color("fff4d4"), true, 5), 98))
	if was != "":
		b.add_child(Kit.text("Was", Vector2(101, 40), Vector2(40, 22), 14, Kit.BROWN, HORIZONTAL_ALIGNMENT_LEFT, Color.WHITE, false, 0))
		var w := Kit.text(was, Vector2(130, 40), Vector2(46, 22), 15, Kit.BROWN, HORIZONTAL_ALIGNMENT_RIGHT, Color.WHITE, false, 0)
		b.add_child(w)
		var len_ := w.get_theme_font("font").get_string_size(was, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		b.add_child(Kit.strike(Vector2(178 - len_ - 4, 54), len_ + 6))
	b.add_child(Kit.text("Now" if was != "" else "For", Vector2(101, 67 if was != "" or price.length() < 6 else 40), Vector2(44, 24), 15, Kit.RED, HORIZONTAL_ALIGNMENT_LEFT, Color("fff4d4"), true, 4))
	b.add_child(Kit.fitted(Kit.text(price, Vector2(130, 66) if price.length() < 6 else Vector2(101, 66), Vector2(44 if price.length() < 6 else 72, 26), 22, Kit.RED, HORIZONTAL_ALIGNMENT_RIGHT, Color("fff4d4"), true, 5), 43 if price.length() < 6 else 69))
	if money == "points": b.add_child(Kit.text("pts", Vector2(180, 68), Vector2(26, 24), 14, Kit.BROWN, HORIZONTAL_ALIGNMENT_LEFT, Color.WHITE, false, 0))
	else:
		var g := UI.pic("icons/ui_gold", Vector2(30, 30))
		g.position = Vector2(175, 64)
		b.add_child(g)
	if sold:
		var shade := ColorRect.new()
		shade.color = Color(0.16, 0.08, 0.1, 0.45)
		shade.position = Vector2(5, 5)
		shade.size = sz - Vector2(11, 14)
		shade.mouse_filter = MOUSE_FILTER_IGNORE
		b.add_child(shade)
		b.add_child(Kit.img("sold", Vector2(22, 14), Vector2(168, 79)))
	body.add_child(b)

func _well(at: Vector2, w: float) -> void:
	body.add_child(Kit.plate("well", Vector2(w, 32), 16, at))

func _ledge() -> void:
	body.add_child(Kit.text("New goods in", Vector2(76, 635), Vector2(110, 32), 17, Color("ffd890")))
	_well(Vector2(186, 635), 112)
	timer = Kit.text(Kit.clock(Events.market_refresh_in()), Vector2(186, 635), Vector2(112, 31), 18, Color("a8f0ff"), HORIZONTAL_ALIGNMENT_CENTER, Color("2a0e12"), false, 0)
	body.add_child(timer)
	var b := Kit.button("Refresh  %d" % int(Db.events.market.refresh), Vector2(308, 630), Vector2(148, 43), _refresh, "orange", 18)
	var g := UI.pic("icons/ui_gold", Vector2(30, 30))
	g.position = Vector2(109, 5)
	(b.get_child(1) as Label).size.x = 122
	b.add_child(g)
	body.add_child(b)
	body.add_child(Kit.text("Market points", Vector2(474, 635), Vector2(120, 32), 17, Color("ffd890")))
	_well(Vector2(594, 635), 100)
	body.add_child(Kit.text(UI.commas(int(Events.market().points)), Vector2(594, 635), Vector2(100, 31), 18, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, Color("2a0e12"), false, 0))
	body.add_child(Kit.text("Your Gold", Vector2(716, 635), Vector2(90, 32), 17, Color("ffd890")))
	_well(Vector2(806, 635), 154)
	body.add_child(Kit.text(UI.commas(int(Game.s.gold)), Vector2(816, 635), Vector2(100, 31), 20, Color("ffe27a"), HORIZONTAL_ALIGNMENT_RIGHT, Color("2a0e12"), false, 0))
	var c := UI.pic("icons/ui_gold", Vector2(34, 34))
	c.position = Vector2(921, 634)
	body.add_child(c)

func _board() -> void:
	var open := Events.market_open()
	for x in [["Duration", 116], ["Details", 206], ["Purchase record", 404]]: body.add_child(Kit.text(x[0], Vector2(740, x[1]), Vector2(200, 28), 18, Color("ffe8b0")))
	left = Kit.text(_duration() if open else "Away", Vector2(740, 148), Vector2(236, 28), 21, Kit.RED, HORIZONTAL_ALIGNMENT_LEFT, Color("fff4d4"), true, 4)
	if not open: left.text = "Back in %d day%s" % [Events.market_left(), "" if Events.market_left() == 1 else "s"]
	body.add_child(left)
	if not open: left = null
	body.add_child(Kit.text("Comes to town twice a month", Vector2(740, 174), Vector2(236, 24), 14, Kit.BROWN, HORIZONTAL_ALIGNMENT_LEFT, Color.WHITE, false, 0))
	var y := 242.0
	for s in ["Prices are 20% off, all but the Omni.", "New goods every 12 hours, or at once for Gold.", "LR and Omni fighters visit rarely. Look for the flames.", "Gold spent on goods gives market points."]:
		var l := Kit.note("• " + s, Vector2(740, y), 236)
		body.add_child(l)
		y += l.size.y + 3
	var log_: Array = Game.s.market.get("log", [])
	if log_.is_empty(): body.add_child(Kit.text("Nothing bought yet.", Vector2(740, 440), Vector2(236, 24), 15, Kit.BROWN, HORIZONTAL_ALIGNMENT_LEFT, Color.WHITE, false, 0))
	for i in mini(7, log_.size()): body.add_child(Kit.fitted(Kit.text("You bought " + log_[i], Vector2(740, 437 + i * 25), Vector2(236, 24), 15, Kit.DARK, HORIZONTAL_ALIGNMENT_LEFT, Color.WHITE, false, 0), 236))

func _shut() -> void:
	body.add_child(Kit.text("The lanterns are out", Vector2(48, 150), Vector2(664, 60), 34, Color("e0b8ff"), HORIZONTAL_ALIGNMENT_CENTER))
	body.add_child(Kit.text("Kagero returns in %d day%s with new goods." % [Events.market_left(), "" if Events.market_left() == 1 else "s"], Vector2(48, 410), Vector2(664, 60), 24, Color("f0d8b0"), HORIZONTAL_ALIGNMENT_CENTER))
	_say("We are closed.\nPlease queue anyway.")

## An LR or Omni fighter from the curtain: for sale when they are here, otherwise only to read about.
func _guest(id: String) -> void:
	for o in Events.offers():
		if o.get("god", "") == id: return Preview.goods(o, {"price": o.price, "money": "gold", "sold": Events.offer_key(o) in Events.market().sold, "cb": _buy.bind(o)}.merged({"was": o.was} if int(o.was) > int(o.price) else {}))
	Preview.goods({"god": id, "note": "May visit the market after a refresh. Omni are sold nowhere else." if int(Db.heroes[id].rarity) > 5 else "May visit the market after a refresh. The Recruit page always has them for %s Gold." % UI.commas(Events.god_price(id))})

func _buy(o: Dictionary) -> void:
	UI.confirm("Buy %s?" % o.name, "This costs %s Gold%s. You have %s." % [UI.commas(int(o.price)), " instead of %s" % UI.commas(int(o.was)) if int(o.was) > int(o.price) else "", UI.commas(int(Game.s.gold))], "Pay", func(): _done(Events.buy_offer(o), o.name, "A fine choice.\nNext in line!"))

func _swap(it: Dictionary) -> void:
	UI.confirm("Take %s?" % it.name, "This costs %d market points. You have %d." % [int(it.points), int(Events.market().points)], "Take", func(): _done(Events.spend_points(it), it.name, "For a loyal customer."))

func _refresh() -> void: _done(Events.refresh_market(), "", "Fresh from the\nnight parade!")

func _done(err: String, what: String, words: String) -> void:
	if err != "":
		Nav.toast(err, true)
		_say("Come back with\na fuller purse.")
	else:
		Sound.sfx("coin" if what != "" else "buff")
		if what != "": Nav.toast("You got %s" % what)
		_say(words)
	fill()

func _help() -> void:
	var o := UI.overlay(640)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(UI.center(UI.label("How the Black Market works", 28, UI.GOLD, true)))
	for s in ["The market stays 5 days and comes about twice a month.", "Tap a picture to read all about it. Tap the rest of the card to buy it.", "Each card can be bought once until the goods change.", "Shards belong to the fighter on the card, and count on the Recruit page.", "The curtain shows LR fighters. A burning one is for sale right now; the others may appear later.", "Market points are lost when the market leaves, so spend them on the Point Shelf."]: v.add_child(UI.para("•  " + s, 19))
	v.add_child(UI.button("Close", func(): Nav.close(o), "dark", 20, Vector2(150, 54)))
	Nav.open(o)

func on_back() -> void: Nav.go("ui/events")
