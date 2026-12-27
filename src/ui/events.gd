extends Place
## Everything that changes with the day. Each event is its own painted place with its own arrangement;
## the round medallions down the left side lead from one to the next.
const ALL := ["login", "fund", "tree", "forge", "boss", "featured", "maze", "fest", "market"]
const NAME := {"login": "Daily Login", "fund": "Growth Funds", "tree": "Money Tree", "forge": "Daily Forge", "boss": "Boss of the Day", "featured": "Featured Week", "maze": "Hush Maze", "fest": "Festival", "market": "Black Market"}
const FRUIT := [Vector2(-196, -300), Vector2(-120, -366), Vector2(-40, -322), Vector2(42, -386), Vector2(120, -330), Vector2(196, -366), Vector2(-160, -430), Vector2(-66, -452), Vector2(30, -470), Vector2(116, -440), Vector2(-246, -372), Vector2(250, -300), Vector2(-90, -250), Vector2(86, -262), Vector2(0, -412)]
static var tab := "login"
var args := {}
var clock: Label

func _ready() -> void:
	Sound.music("town")
	if args.has("tab"): tab = args.tab
	if tab in ["market", "maze"]: tab = "login"
	open("events/login")
	fill()

func _process(dt: float) -> void:
	super(dt)
	if clock and is_instance_valid(clock): clock.text = str(clock.get_meta("say")) % Events.until_tomorrow()

func fill() -> void:
	clear()
	clock = null
	var fest := Contests.festival()
	if fest.is_empty() and tab == "fest": fest = Contests.next_festival()[0]
	scene.texture = Db.tex("places/fest_" + fest.id if tab == "fest" else "events/" + tab)
	call("_" + tab)
	_rail()
	corner({"login": ["gold"], "fund": ["gold"], "tree": ["gold"], "forge": ["dust"], "boss": ["gold", "tokens"], "featured": ["gold", "dust"], "fest": ["fest_coins"]}[tab], on_back)

func _rail() -> void:
	var tr := Events.tree()
	var ready := {"login": Events.can_claim(), "forge": int(Game.s.forge_day) < Events.today(), "boss": Events.boss_tries() > 0, "featured": Events.featured_done() < 10, "tree": int(tr.n) > int(tr.taken), "market": Events.market_open(), "maze": int(Contests.maze().moves) > 0 and Game.mode_unlocked(Db.maze.unlock),
		"fest": not Contests.festival().is_empty() and Db.festivals.quests.any(func(q): return not Contests.quest_paid(q))}
	for i in ALL.size():
		var id: String = ALL[i]
		var on: bool = id == tab
		var s := 66.0 if on else 54.0
		var b := Kit.press(Vector2(104, 78), Vector2(4, 8 + i * 78), _open.bind(id))
		b.set_meta("word", NAME[id])
		var m := Kit.img("close", Vector2((104 - s) / 2, 31 - s / 2), Vector2(s, s))
		m.texture = Db.tex("events/go_" + id)
		if not on: m.modulate = Color(0.74, 0.7, 0.78)
		b.add_child(m)
		b.add_child(Kit.text(NAME[id], Vector2(-10, 57), Vector2(124, 20), 13, UI.GOLD if on else Color("cfc4bc"), HORIZONTAL_ALIGNMENT_CENTER, Color("14060c"), false, 6))
		if ready.get(id, false): b.add_child(Kit.text("!", Vector2(72, 0), Vector2(24, 30), 27, Color("ff6a4a"), HORIZONTAL_ALIGNMENT_CENTER))
		page.add_child(b)

func _open(id: String) -> void:
	if id in ["market", "maze"]:
		Nav.go("ui/" + id)
		return
	Sound.sfx("tap")
	tab = id
	fill()

func _say(err: String, good: String, snd := "coin") -> void:
	if err != "": Nav.toast(err, true)
	else:
		Sound.sfx(snd)
		Nav.toast(good)
	fill()

# ---- small pieces ----
func _tick(say: String, x: float, y: float, w: float, px := 19, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	clock = _t(say % Events.until_tomorrow(), x, y, w, px, UI.GOOD, align)
	clock.set_meta("say", say)

# ---- Daily Login: a month of plaques on a shrine board, and Suzune who stamps them ----
func _login() -> void:
	var n := int(Game.s.login_n)
	var can := Events.can_claim()
	var from := (n if can or n == 0 else n - 1) / 28 * 28
	_t("Daily Login", 541, 44, 400, 34, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_CENTER, true)
	for i in 28:
		var k := from + i
		var past := k < n
		var now := k == n and can
		var big := i % 7 == 6
		var at := Vector2(350 + (i % 7) * 113, 142 + (i / 7) * 128)
		var b := Kit.press(Vector2(106, 118), at, _claim) if now else Control.new()
		b.position = at
		b.size = Vector2(106, 118)
		if not now: b.mouse_filter = MOUSE_FILTER_IGNORE
		page.add_child(b)
		_p("events/plaque_%d" % (1 if now else 3 if big else 0), 0, 0, 106, 110, b)
		b.add_child(Kit.text("Day %d" % (k + 1), Vector2(0, 21), Vector2(106, 20), 14, Color("ffecc8"), HORIZONTAL_ALIGNMENT_CENTER, Color("14060c"), false, 5))
		var g := 54.0 if big else 44.0
		_p("icons/ui_gold", 53 - g / 2, 60 - g / 2, g, g, b)
		b.add_child(Kit.text(str(int(Db.events.login[i % 7])), Vector2(0, 82), Vector2(106, 22), 19, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
		if past:
			for x in b.get_children(): x.modulate = Color(0.7, 0.66, 0.66)
			_p("events/stamp", 8, 14, 90, 90, b)
		elif now: b.set_meta("word", "Claim")
	_stand("suzune", 1380, 634, 490)
	_p("menu/bubble", 1170, 40, 300, 150)
	var say := "Another day on the board!\nTap today's plaque." if can else "Stamped! Come back tomorrow."
	var f := 0
	for x in Db.events.funds: if int(Game.s.funds.get(x.id, 0)) > 0: f += int(x.pay)
	if f > 0 and can: say = "Your funds add %d Gold today as well." % f
	page.add_child(Kit.note(say, Vector2(1206, 66), 232, 18))
	if can: page.add_child(Kit.button("Claim %d Gold" % (int(Db.events.login[n % 7]) + f), Vector2(1240, 628), Vector2(280, 68), _claim, "red", 25))
	else: _tick("Next Gold in %s", 1200, 640, 380, 21, HORIZONTAL_ALIGNMENT_CENTER)
	_t("A missed day only pauses your place", 480, 668, 520, 17, Color("d8c8b0"), HORIZONTAL_ALIGNMENT_CENTER)

func _claim() -> void:
	if not Events.can_claim(): return
	var r := Events.claim()
	_say("", "+%d Gold" % r.gold)

# ---- Growth Funds: three banners hung over the terraces ----
func _fund() -> void:
	_t("Growth Funds", 150, 14, 500, 42, Color("d0f4d8"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_t("Plant Gold once and harvest double, a part each day you log in.", 152, 68, 760, 18, Color("c0d8dc"))
	for i in 3:
		var f: Dictionary = Db.events.funds[i]
		var own: bool = Game.s.funds.has(f.id)
		var left := int(Game.s.funds.get(f.id, 0))
		var h := Control.new()
		h.mouse_filter = MOUSE_FILTER_IGNORE
		h.size = Vector2(420, 590)
		h.position = Vector2(160 + i * 470, 112 + (0 if i != 1 else 14))
		page.add_child(h)
		_sway(h, 0.006)
		_p("events/banner_%d" % i, 0, 0, 420, 590, h)
		h.add_child(Kit.text(f.name, Vector2(40, 332), Vector2(340, 40), 30, Color("fff0c8"), HORIZONTAL_ALIGNMENT_CENTER))
		var m := UI.money("gold", int(f.pay) * int(f.times), 34)
		h.add_child(m)
		m.position = Vector2(210 - m.get_combined_minimum_size().x / 2, 366)
		h.add_child(Kit.text("back: %d on each of %d logins" % [int(f.pay), int(f.times)], Vector2(40, 416), Vector2(340, 26), 17, Color("f0e8dc"), HORIZONTAL_ALIGNMENT_CENTER, Color("14060c"), false))
		if own:
			for k in int(f.times): # one seed for every payment, lit once it has been paid
				var s := _p("events/fruit", 74 + (k % 10) * 27, 446 + (k / 10) * 28, 25, 30, h)
				if k >= int(f.times) - left: s.modulate = Color(0.25, 0.22, 0.3)
			h.add_child(Kit.text("%d harvests left" % left if left > 0 else "Fully grown", Vector2(40, 504), Vector2(340, 28), 18, UI.GOOD, HORIZONTAL_ALIGNMENT_CENTER))
		else:
			var b := Kit.button("", Vector2(105, 450), Vector2(210, 62), func(): UI.confirm("Start the %s?" % f.name, "Pay %s Gold now. You get %d back at each of your next %d daily logins." % [UI.commas(int(f.cost)), int(f.pay), int(f.times)], "Pay", func(): _say(Events.buy_fund(f), "%s started" % f.name)), "orange" if int(Game.s.gold) >= int(f.cost) else "grey")
			b.set_meta("word", f.name)
			var c := UI.money("gold", int(f.cost), 26)
			c.position = Vector2(105 - c.get_combined_minimum_size().x / 2, 9)
			(c.get_child(1) as Label).add_theme_color_override("font_color", Color.WHITE)
			b.add_child(c)
			h.add_child(b)

# ---- Money Tree: it grows on the hill, and every watering hangs a gold fruit ----
func _tree() -> void:
	var tr := Events.tree()
	var c: Dictionary = Db.events.tree
	var n := int(tr.n)
	var full := int(c.full)
	var age := 0 if n == 0 else clampi(1 + n * 4 / (full + 1), 1, 4)
	_t("Money Tree", 150, 14, 500, 42, Color("d0f4d8"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_n("Every watering grows %d Gold. A new seed is planted on Monday." % int(c.gold), 152, 72, 300, 18, Color("c0d8dc"))
	var tree := _p("events/tree_%d" % age, 372, -18, 820, 620)
	tree.pivot_offset = Vector2(410, 600)
	tree.set_meta("sway", 0.006)
	drift.append(tree)
	var s: float = [0.0, 0.42, 0.62, 0.82, 1.0][age]
	var ripe := n - int(tr.taken)
	for i in mini(ripe, FRUIT.size()):
		var top: float = 600 - [0.0, 220.0, 330.0, 430.0, 500.0][age] * 0.78 - 20
		var at := Vector2(410 + FRUIT[i].x * s, top + (FRUIT[i].y + 366) * s * 0.8)
		var f := _p("events/fruit", at.x - 27, at.y - 20, 54, 65, tree)
		_sway(f, 0.12)
	# three ways to water
	var jobs := [["Daily Login", int(Game.s.login_day) >= Events.today(), "login"], ["Boss of the Day", bool(Events.boss_tries() >= 0 and Game.s.boss.paid), "boss"], ["Daily Forge", int(Game.s.forge_day) >= Events.today(), "forge"]]
	_t("Water it today", 1180, 226, 330, 26, Color("d0f4ff"), HORIZONTAL_ALIGNMENT_LEFT, true)
	for i in 3:
		var j: Array = jobs[i]
		var b := Kit.press(Vector2(350, 92), Vector2(1170 + i * 26, 268 + i * 98), _open.bind(j[2]))
		b.set_meta("word", "water " + j[2])
		page.add_child(b)
		var can := _p("events/can", 0, 0, 108, 90, b)
		if j[1]: can.modulate = Color(0.4, 0.42, 0.5)
		b.add_child(Kit.text(j[0], Vector2(120, 14), Vector2(220, 30), 22, Color("fff0d0")))
		b.add_child(Kit.text("Watered" if j[1] else "Go and do it", Vector2(120, 44), Vector2(220, 26), 17, UI.GOOD if j[1] else Color("9cdcf0"), HORIZONTAL_ALIGNMENT_LEFT, Color("14060c"), false))
	_t("Watered %d of %d times this week" % [n, full], 512, 618, 540, 20, Color("e0f4e8"), HORIZONTAL_ALIGNMENT_CENTER)
	var bar := Bar.new(Color("6ac8f0"), Vector2(480, 18))
	bar.position = Vector2(542, 652)
	page.add_child(bar)
	bar.put(float(n) / full, true)
	if ripe > 0: page.add_child(Kit.button("Pick %d Gold" % (ripe * int(c.gold)), Vector2(1230, 604), Vector2(280, 70), func(): _say("", "+%d Gold" % Events.pick_tree()), "red", 26))
	else: _t("Nothing ripe right now", 1180, 624, 380, 20, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER)

# ---- Daily Forge: a small fire and a great one ----
func _forge() -> void:
	_t("Daily Forge", 150, 14, 500, 42, Color("ffd0a0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_t("Win once a day at one of the two fires. If you lose you can try again.", 152, 68, 760, 18, Color("e8c8b0"))
	var done := int(Game.s.forge_day) >= Events.today()
	for i in 2:
		var k: String = ["easy", "hard"][i]
		var x: float = [440.0, 1150.0][i]
		var run := Events.forge_run(k)
		var c: Dictionary = Db.events.forge[k]
		_t(["The Small Fire", "The Great Fire"][i], x - 170, [146, 112][i], 340, 27, Color("ffe0b0"), HORIZONTAL_ALIGNMENT_CENTER, true)
		_t("Lv %d" % int(run.lv), x - 170, [180, 148][i], 340, 19, Color("ffb080"), HORIZONTAL_ALIGNMENT_CENTER)
		if done: continue
		var f := UI.mini_field(run.fights[0].foes, 48, true, run.fights[0])
		page.add_child(f)
		f.position = Vector2(x + [-298, 236][i], 270)
		var y := 560.0
		var goods := [{"dust": int(c.dust)}, {"coins": int(c.coins)}]
		for g in goods.size():
			var s := Preview.icon(goods[g], 72)
			s.position = Vector2(x - 122 + g * 82, y)
			page.add_child(s)
		var piece := Preview.icon({"name": "Forged piece", "gear": 1, "from": "Daily Forge"}, 72, {}, Kit.slot(2, "gear/%s_weapon" % ["redsash", "ironoath"][i], "", 72))
		piece.position = Vector2(x + 42, y)
		page.add_child(piece)
		page.add_child(Kit.button("Prepare", Vector2(x - 105, 640), Vector2(210, 62), func(): Nav.go("ui/team", {"run": run}), "orange" if i == 0 else "red", 23))
	if done:
		_t("Your piece is finished", 420, 590, 760, 32, Color("ffe0a0"), HORIZONTAL_ALIGNMENT_CENTER, true)
		_tick("The fires are lit again in %s", 420, 640, 760, 21, HORIZONTAL_ALIGNMENT_CENTER)

# ---- Boss of the Day: the boss on the dais, a damage meter with five chests, and the token shelf ----
func _boss() -> void:
	var id := Events.boss_id()
	var c: Dictionary = Db.events.boss
	var tries := Events.boss_tries()
	var d: Dictionary = Db.heroes[id]
	var rays := UI.rect(Db.tex("fx/rays"), Vector2(760, 760))
	rays.position = Vector2(90, -40)
	rays.modulate = Color(Db.TONE_COLOR[d.tone], 0.35)
	page.add_child(rays)
	var a := _p("units/%s_full" % id, 140, 30, 660, 600)
	a.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var look := Kit.press(Vector2(460, 500), Vector2(240, 110), Preview.foes.bind(Events.boss_run().fights[0]))
	look.set_meta("word", "look boss")
	page.add_child(look)
	page.add_child(Kit.button("Boss Info", Vector2(134, 104), Vector2(150, 46), Preview.foes.bind(Events.boss_run().fights[0]), "dark", 20))
	_t(Db.unit_name(id), 130, 6, 640, 46, UI.RARITY[int(d.rarity)], HORIZONTAL_ALIGNMENT_LEFT, true)
	_t("%s   Lv %d" % [d.title, int(Events.boss_run().lv)], 134, 66, 600, 20, Color("ffc8b0"))
	_t("Boss of the Day", 860, 84, 640, 34, Color("ffd0b0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_n("%d rounds to do as much damage as you can. The first try each day also pays %d Gold." % [int(c.rounds), int(c.gold)], 862, 130, 640, 18)
	# the meter; chests stand evenly so they never crowd
	var share := float(Game.s.boss.get("share", 0.0))
	var fillv := 0.0
	var was := 0.0
	for i in c.tiers.size():
		var need := float(c.tiers[i][0])
		if share >= need: fillv = (i + 1) / 5.0
		elif share > was: fillv = (i + (share - was) / (need - was)) / 5.0
		was = need
	var bar := Bar.new(Color("ff6a3a"), Vector2(620, 22))
	bar.position = Vector2(866, 300)
	page.add_child(bar)
	bar.put(fillv, true)
	for i in c.tiers.size():
		var got: bool = share >= float(c.tiers[i][0])
		var x: float = 866 + 124 * (i + 1) - 74
		_p("events/chest_%d" % int(got), x, 208, 100, 93)
		var m := UI.money("tokens", int(c.tiers[i][1]), 19)
		m.position = Vector2(x + 50 - m.get_combined_minimum_size().x / 2, 176)
		page.add_child(m)
		_t("%d%%" % int(round(float(c.tiers[i][0]) * 100)), x, 326, 100, 18, UI.GOOD if got else Color("e8c8b8"), HORIZONTAL_ALIGNMENT_CENTER)
	_t("Best today: %s damage, %d%% of its health" % [UI.commas(int(Game.s.boss.best)), int(share * 100)], 866, 356, 640, 19, Color("fff0e0"))
	# the shelf
	_t("Swap tokens", 862, 400, 300, 26, Color("ffd0b0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	for i in c.swap.size():
		var it: Dictionary = c.swap[i]
		var b := Kit.press(Vector2(150, 176), Vector2(862 + i * 162, 440), func(): _say(Events.swap(it), "You got %s" % it.name))
		b.set_meta("word", "swap %d" % i)
		page.add_child(b)
		var box := UI.panel("dark", 8)
		box.mouse_filter = MOUSE_FILTER_IGNORE
		box.size = Vector2(150, 176)
		b.add_child(box)
		var g := Preview.icon(it, 82, {"price": it.tokens, "money": "tokens", "cb": func(): _say(Events.swap(it), "You got %s" % it.name)})
		g.position = Vector2(34, 10)
		b.add_child(g)
		var nm := Kit.note(it.name.replace("the fighter you seek", Db.unit_name(Events.seek()).get_slice(" ", 0) if Events.seek() != "" else "a fighter"), Vector2(10, 94), 130, 14, Color("f0e4d8"))
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_child(nm)
		var pay := UI.money("tokens", int(it.tokens), 19)
		pay.position = Vector2(75 - pay.get_combined_minimum_size().x / 2, 138)
		b.add_child(pay)
		if int(Game.s.tokens) < int(it.tokens): b.modulate = Color(0.66, 0.62, 0.68)
	var id2 := Events.seek()
	if id2 != "":
		_t("Seeking %s, %d of %d shards" % [Db.unit_name(id2), Events.shards(id2), Events.need(id2)], 864, 638, 420, 18, UI.GOOD)
		page.add_child(Kit.button("Change", Vector2(1376, 630), Vector2(134, 48), func(): Nav.go("ui/recruit", {"id": id2}), "grey", 18))
	if tries > 0: page.add_child(Kit.button("Prepare   %d left" % tries, Vector2(330, 628), Vector2(280, 72), func(): Nav.go("ui/team", {"run": Events.boss_run()}), "red", 26))
	elif int(Game.s.boss.extra) < int(c.extra_max):
		page.add_child(Kit.button("One more try for %d Gold" % int(c.extra), Vector2(300, 628), Vector2(340, 72), func(): _say(Events.more_tries(), "One more try"), "orange", 22))
	else: _tick("New tries in %s", 280, 650, 380, 22, HORIZONTAL_ALIGNMENT_CENTER)

# ---- Featured Week: the star on stage, ten lanterns to light ----
func _featured() -> void:
	var id := Events.featured_id()
	var c: Dictionary = Db.events.featured
	var n := Events.featured_done()
	var here := Game.in_team(id)
	_stand(id, 640, 650, 520)
	var look := Kit.press(Vector2(300, 420), Vector2(490, 140), Preview.goods.bind({"god": id}))
	look.set_meta("word", "look star")
	page.add_child(look)
	_t("%s's Week" % Db.unit_name(id).get_slice(" ", 0), 360, 76, 560, 42, Color("ffe0a0"), HORIZONTAL_ALIGNMENT_CENTER, true)
	for i in 10: # a garland of lanterns, one for each fight
		var x := 170 + i * 104.0
		var l := _p("events/lantern_%d" % int(i < n), x - 34, 566 + absf(i - 4.5) * -7, 68, 102)
		_sway(l, 0.05)
		if i == n: l.modulate = Color(1.6, 1.35, 1.0)
		var num := Kit.text(str(i + 1), Vector2(0, 32), Vector2(68, 30), 22, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		l.add_child(num)
	# the playbill hung on the right curtain
	var bill := UI.panel("panel", 24)
	bill.position = Vector2(1176, 92)
	bill.size = Vector2(384, 590)
	bill.mouse_filter = MOUSE_FILTER_IGNORE
	page.add_child(bill)
	_t("Tonight" if n < 10 else "The last curtain", 1190, 108, 356, 28, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER, true)
	_t(("Bonus active: +%d%% damage" if here else "In your team: +%d%% damage") % int(float(c.bonus) * 100), 1190, 146, 356, 18, UI.GOOD if here else UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	if not Game.s.heroes.has(id): _t("%d of %d shards to recruit" % [Events.shards(id), Events.need(id)], 1190, 172, 356, 17, Color("e8c8e8"), HORIZONTAL_ALIGNMENT_CENTER)
	if n >= 10:
		_n("All ten lanterns are lit. A new fighter takes the stage on Monday.", 1214, 300, 310, 21)
		return
	var run := Events.featured_run(n + 1)
	_t("Fight %d of 10   Lv %d" % [n + 1, int(run.lv)], 1190, 206, 356, 22, Color("fff0d8"), HORIZONTAL_ALIGNMENT_CENTER)
	var f := UI.mini_field(run.fights[0].foes, 58, true, run.fights[0])
	page.add_child(f)
	f.position = Vector2(1263, 246)
	_t("Each win", 1210, 478, 110, 17, UI.DIM)
	_t("Tenth win", 1430, 478, 110, 17, UI.DIM)
	var goods := [{"for": id, "shards": int(c.shards)}, {"dust": int(c.dust)}]
	for i in 2:
		var s := Preview.icon(goods[i], 78)
		s.position = Vector2(1208 + i * 88, 506)
		page.add_child(s)
	_p("icons/ui_gold", 1434, 500, 62, 62)
	_t(str(int(c.gold)), 1420, 556, 92, 23, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	page.add_child(Kit.button("Prepare", Vector2(1254, 602), Vector2(228, 64), func(): Nav.go("ui/team", {"run": run}), "red", 25))

func on_back() -> void: Nav.go("ui/town")

# ---- Festival: wishes hang on wooden boards along the lane, the stall trades for festival coins ----
func _fest() -> void:
	var f := Contests.festival()
	if f.is_empty():
		var nx := Contests.next_festival()
		_sheet(560, 180, 660, 250)
		_t(nx[0].name, 560, 200, 660, 42, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_CENTER, true)
		_t("opens in %d day%s" % [nx[1], "" if int(nx[1]) == 1 else "s"], 560, 268, 660, 27, UI.GOOD, HORIZONTAL_ALIGNMENT_CENTER)
		_n(nx[0].text, 620, 326, 540, 20)
		return
	_t(f.name, 150, 20, 700, 42, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_n("%s  %s" % [f.text, "Last day!" if Contests.fest_left() == 1 else "%d days left." % Contests.fest_left()], 152, 84, 660, 17)
	var qs: Array = Db.festivals.quests
	for i in qs.size():
		var q: Dictionary = qs[i]
		var paid := Contests.quest_paid(q)
		var full := Contests.quest_n(q) >= int(q.need)
		var b := Control.new()
		b.size = Vector2(330, 190)
		b.position = Vector2(132 + (i % 2) * 344, 132 + (i / 2) * 208)
		b.mouse_filter = MOUSE_FILTER_IGNORE
		page.add_child(b)
		_sway(b, 0.012)
		_p("places/ema_%d" % int(full and not paid), 0, 0, 330, 190, b)
		b.add_child(Kit.note(q.text, Vector2(28, 74), 276, 18))
		var g := _p("icons/ui_fest", 22, 132, 42, 42, b)
		b.add_child(Kit.text("+%d" % int(q.pay), Vector2(66, 138), Vector2(80, 30), 21, UI.GOLD))
		if paid:
			b.add_child(Kit.text("Done today", Vector2(150, 138), Vector2(154, 30), 19, UI.GOOD, HORIZONTAL_ALIGNMENT_RIGHT))
			g.modulate = Color(0.6, 0.6, 0.6)
		elif full: b.add_child(Kit.button("Collect", Vector2(178, 132), Vector2(130, 44), func():
			if Contests.take_quest(q): _say("", "+%d festival coins" % int(q.pay)), "red", 19))
		else: b.add_child(Kit.text("%d / %d" % [Contests.quest_n(q), int(q.need)], Vector2(150, 138), Vector2(154, 30), 21, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT))
	_t("New wishes every day", 470, 548, 344, 17, Color("e8dcc8"), HORIZONTAL_ALIGNMENT_CENTER)
	_sheet(850, 92, 716, 590, 0.86)
	_t("Festival Stall", 850, 102, 716, 30, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_CENTER, true)
	var shop: Array = Db.festivals.shop
	for i in shop.size():
		var it: Dictionary = shop[i]
		var at := Vector2(872 + (i % 3) * 226, 156 + (i / 3) * 246)
		var left := int(it.max) - Contests.bought(it)
		var c := Preview.icon(it, 92, {"price": it.price, "money": "fest_coins", "sold": left < 1, "cb": func(): _say(Contests.fest_buy(it), it.name)})
		c.position = at + Vector2(61, 4)
		page.add_child(c)
		var l := _t(it.name, at.x - 4, at.y + 98, 222, 17, Color("fff0d8"), HORIZONTAL_ALIGNMENT_CENTER)
		Kit.fitted(l, 218)
		_t("%d left" % left if left > 0 else "Sold out", at.x, at.y + 124, 214, 15, UI.DIM if left > 0 else UI.BAD, HORIZONTAL_ALIGNMENT_CENTER)
		if left < 1: continue
		var b := Kit.button("", at + Vector2(37, 152), Vector2(140, 52), func(): _say(Contests.fest_buy(it), it.name), "orange" if int(Game.s.fest_coins) >= int(it.price) else "grey", 20)
		b.set_meta("word", "fest%d" % i)
		_p("icons/ui_fest", 24, 7, 36, 36, b)
		b.add_child(Kit.text(str(int(it.price)), Vector2(64, 9), Vector2(60, 32), 22, Color.WHITE))
		page.add_child(b)
	_t("Coins left over become %d ordinary coins each when the festival ends" % int(Db.festivals.convert), 850, 648, 716, 15, Color("d8c8b0"), HORIZONTAL_ALIGNMENT_CENTER)
