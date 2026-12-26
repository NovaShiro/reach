extends Control
## Everything that changes with the day: login Gold, funds, daily and weekly fights, and the two visiting markets.
const Shop := preload("res://src/ui/shop.gd")
static var tab := "login"
var args := {}
var _list: VBoxContainer
var _side: VBoxContainer
var _put := 100

func _ready() -> void:
	Sound.music("town")
	if args.has("tab"): tab = args.tab
	UI.backdrop(self, "bg/courtyard", 0.55)
	var m := UI.safe(self, 18)
	var v := UI.vbox(12)
	m.add_child(v)
	v.add_child(UI.header("Events", on_back, ["gold", "dust", "tokens"]))
	var h := UI.hbox(16)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(h)
	var lp := UI.panel("panel", 18)
	lp.custom_minimum_size.x = 340
	h.add_child(lp)
	_list = UI.vbox(5)
	lp.add_child(UI.scroll(_list))
	var rp := UI.panel("panel", 26)
	rp.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(rp)
	_side = UI.vbox(11)
	rp.add_child(UI.scroll(_side))
	fill()

func fill() -> void:
	for n in [_list, _side]:
		for c in n.get_children():
			n.remove_child(c)
			c.queue_free()
	var t := Events.tree()
	var fr := Events.frog_ready() > 0
	for x in [["login", "Daily Login", "Claim now" if Events.can_claim() else "Claimed today", Events.can_claim()],
			["fund", "Growth Funds", "%d running" % Game.s.funds.values().filter(func(n): return int(n) > 0).size(), false],
			["boss", "Boss of the Day", "%d tries left" % Events.boss_tries(), Events.boss_tries() > 0],
			["forge", "Daily Forge", "Ready" if int(Game.s.forge_day) < Events.today() else "Done today", int(Game.s.forge_day) < Events.today()],
			["featured", "Featured Week", "%d of 10" % Events.featured_done(), Events.featured_done() < 10],
			["tree", "Money Tree", "%d of %d watered" % [int(t.n), int(Db.events.tree.full)], int(t.n) > int(t.taken)],
			["market", "Black Market", _days("Leaves in" if Events.market_open() else "Back in", Events.market_left()), Events.market_open()],
			["frog", "Frog Bank", "Collect now" if fr else _days("Closes in" if Events.frog_open() else "Opens in", Events.frog_left()), fr or Events.frog_open()]]:
		var b := UI.button("", func(): tab = x[0]; fill(), "gold" if tab == x[0] else "dark", 20, Vector2(280, 62))
		var l := UI.vbox(-5)
		l.mouse_filter = MOUSE_FILTER_IGNORE
		l.alignment = BoxContainer.ALIGNMENT_CENTER
		var on: bool = tab == x[0]
		l.add_child(UI.center(UI.label(x[1], 18, Color("4a2208") if on else UI.GOLD, true, 0 if on else 4)))
		l.add_child(UI.center(UI.label(x[2], 14, Color("4a2208") if on else (UI.GOOD if x[3] else UI.DIM), false, 0 if on else 4)))
		b.add_child(l)
		UI.full(l)
		_list.add_child(b)
	call("_" + tab)
	for c in _side.get_children(): if c is Button: c.size_flags_horizontal = SIZE_SHRINK_BEGIN

func _days(what: String, n: int) -> String: return "%s %d day%s" % [what, n, "" if n == 1 else "s"]

func _title(name_: String, text: String) -> void:
	_side.add_child(UI.label(name_, 32, UI.GOLD, true))
	_side.add_child(UI.para(text, 19))

func _row(icon: String, name_: String, text: String, right: Control) -> void:
	var h := UI.hbox(14)
	h.add_child(UI.pic(icon, Vector2(52, 52)))
	var v := UI.vbox(0)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(UI.label(name_, 21, UI.GOLD))
	if text != "": v.add_child(UI.para(text, 16, UI.DIM))
	h.add_child(v)
	if right: h.add_child(right)
	_side.add_child(h)

func _say(err: String, good: String, snd := "coin") -> void:
	if err != "": Nav.toast(err, true)
	else:
		Sound.sfx(snd)
		Nav.toast(good)
	fill()

func _login() -> void:
	_title("Daily Login", "Come back seven days for the big one. A missed day only pauses your place.")
	var h := UI.hbox(10)
	var at := int(Game.s.login_n) % 7
	for i in 7:
		var past := i < at or (at == 0 and not Events.can_claim())
		var p := UI.panel("slot", 8)
		p.custom_minimum_size = Vector2(98, 138)
		var v := UI.vbox(2)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(UI.center(UI.label("Day %d" % (i + 1), 17, UI.TEXT)))
		var ic := UI.pic("icons/ui_gold", Vector2(60, 60) if i == 6 else Vector2(48, 48))
		ic.size_flags_horizontal = SIZE_SHRINK_CENTER
		v.add_child(ic)
		v.add_child(UI.center(UI.label("★" if past else str(int(Db.events.login[i])), 21, UI.GOOD if past else UI.GOLD)))
		p.add_child(v)
		if past: p.modulate = Color(0.6, 0.6, 0.65)
		elif i == at and Events.can_claim(): p.self_modulate = Color(2, 1.6, 0.7)
		h.add_child(p)
	_side.add_child(h)
	if Events.can_claim(): _side.add_child(UI.button("Claim", func():
		var r := Events.claim()
		_say("", "+%d Gold" % r.gold), "red", 25, Vector2(220, 66)))
	else: _side.add_child(UI.label("Next Gold in %s" % Events.until_tomorrow(), 20, UI.DIM))
	for f in Db.events.funds: if int(Game.s.funds.get(f.id, 0)) > 0: _side.add_child(UI.label("%s adds %d Gold each login, %d left" % [f.name, int(f.pay), int(Game.s.funds[f.id])], 18, UI.GOOD))

func _fund() -> void:
	_title("Growth Funds", "Pay Gold once and get double back, a part each day you log in. Missed days wait for you. Each fund can be bought once, and all three can run together.")
	for f in Db.events.funds:
		var r: Control
		if Game.s.funds.has(f.id): r = UI.label("%d payments left" % int(Game.s.funds[f.id]) if int(Game.s.funds[f.id]) > 0 else "Complete", 19, UI.GOOD)
		else: r = Shop.price_button(int(f.cost), "gold", func(): UI.confirm("Start the %s?" % f.name, "Pay %s Gold now. You get %d back at each of your next %d daily logins." % [UI.commas(int(f.cost)), int(f.pay), int(f.times)], "Pay", func(): _say(Events.buy_fund(f), "%s started" % f.name)))
		_row("icons/ui_gold", f.name, "%d a day for %d logins: %s back" % [int(f.pay), int(f.times), UI.commas(int(f.pay) * int(f.times))], r)

func _boss() -> void:
	var id := Events.boss_id()
	var c: Dictionary = Db.events.boss
	_title("Boss of the Day", "One mighty fighter, %d rounds. The more damage you do, the more tokens you win. The first try each day also pays %d Gold." % [int(c.rounds), int(c.gold)])
	var h := UI.hbox(16)
	h.add_child(UI.card(id, 120, "Lv %d" % int(Events.boss_run().lv)))
	var v := UI.vbox(3)
	v.add_child(UI.label(Db.unit_name(id), 25, UI.GOLD, true))
	v.add_child(UI.label("Best today: %s damage" % UI.commas(int(Game.s.boss.best)), 19))
	v.add_child(UI.label("Tokens by share of its health: " + ", ".join(c.tiers.map(func(t): return "%d%%: %d" % [int(float(t[0]) * 100), int(t[1])])), 16, UI.DIM))
	h.add_child(v)
	_side.add_child(h)
	if Events.boss_tries() > 0: _side.add_child(UI.button("Prepare   %d left" % Events.boss_tries(), func(): Nav.go("ui/team", {"run": Events.boss_run()}), "red", 24, Vector2(260, 64)))
	elif int(Game.s.boss.extra) < int(c.extra_max): _row("icons/ui_gold", "One more try", "New tries in %s" % Events.until_tomorrow(), Shop.price_button(int(c.extra), "gold", func(): _say(Events.more_tries(), "One more try")))
	else: _side.add_child(UI.label("New tries in %s" % Events.until_tomorrow(), 20, UI.DIM))
	_side.add_child(UI.label("Swap tokens", 23, UI.GOLD, true))
	for it in c.swap: _row("icons/ui_" + ("shard" if it.has("shards") else ("dust" if it.has("dust") else "bag")), it.name, "", Shop.price_button(int(it.tokens), "tokens", func(): _say(Events.swap(it), "You got %s" % it.name)))
	_seeking()

func _seeking() -> void:
	var id := Events.seek()
	if id == "": return
	_side.add_child(UI.label("You are seeking %s, %d of %d shards" % [Db.unit_name(id), Events.shards(id), Events.need(id)], 18, UI.GOOD))
	_side.add_child(UI.button("Change on the Recruit page", func(): Nav.go("ui/recruit", {"id": id}), "dark", 18, Vector2(290, 52)))

func _forge() -> void:
	_title("Daily Forge", "One win a day, easy or hard. The hard fight pays about twice as much. If you lose you can try again.")
	if int(Game.s.forge_day) >= Events.today():
		_side.add_child(UI.label("Done for today. New fight in %s" % Events.until_tomorrow(), 21, UI.GOOD))
		return
	for k in ["easy", "hard"]:
		var run := Events.forge_run(k)
		var c: Dictionary = Db.events.forge[k]
		var h := UI.hbox(18)
		h.add_child(UI.mini_field(run.fights[0].foes, 54))
		var v := UI.vbox(6)
		v.add_child(UI.label("%s   Lv %d" % [k.capitalize(), int(run.lv)], 25, UI.GOLD, true))
		var pay := UI.hbox(16)
		pay.add_child(UI.money("dust", int(c.dust)))
		pay.add_child(UI.money("coins", int(c.coins)))
		v.add_child(pay)
		v.add_child(UI.button("Prepare", func(): Nav.go("ui/team", {"run": run}), "red", 22, Vector2(200, 60)))
		h.add_child(v)
		_side.add_child(h)

func _featured() -> void:
	var id := Events.featured_id()
	var c: Dictionary = Db.events.featured
	var n := Events.featured_done()
	_title("%s's Week" % Db.unit_name(id).get_slice(" ", 0), "Ten fights until Monday. Your team deals 20% more damage while the featured fighter is in it.")
	var h := UI.hbox(16)
	h.add_child(UI.card(id, 120, UI.RARITY_NAME[int(Db.heroes[id].rarity)]))
	var v := UI.vbox(4)
	v.add_child(UI.label(Db.unit_name(id), 25, UI.GOLD, true))
	v.add_child(UI.label("In your team: bonus active" if Game.in_team(id) else ("Not in your team" if Game.s.heroes.has(id) else "%d of %d shards" % [Events.shards(id), Events.need(id)]), 19, UI.GOOD if Game.in_team(id) else UI.TEXT))
	v.add_child(UI.label("Each fight: %d of their shards and %d Star Dust" % [int(c.shards), int(c.dust)], 18))
	v.add_child(UI.label("Tenth fight: %d Gold" % int(c.gold), 18, UI.GOLD))
	h.add_child(v)
	_side.add_child(h)
	if n >= 10:
		_side.add_child(UI.label("All ten won. A new fighter on Monday.", 21, UI.GOOD))
		return
	var run := Events.featured_run(n + 1)
	_side.add_child(UI.label("Fight %d of 10   Lv %d" % [n + 1, int(run.lv)], 22, UI.GOLD))
	_side.add_child(UI.mini_field(run.fights[0].foes, 54))
	_side.add_child(UI.button("Prepare", func(): Nav.go("ui/team", {"run": run}), "red", 23, Vector2(240, 62)))

func _tree() -> void:
	var t := Events.tree()
	var c: Dictionary = Db.events.tree
	_title("Money Tree", "Logging in, a Boss of the Day try and the Daily Forge each water the tree once a day. Every watering grows %d Gold. A new tree starts on Monday, so pick this one before then." % int(c.gold))
	var b := Bar.new(Color("7ad070"), Vector2(560, 22))
	b.put(float(t.n) / int(c.full), true)
	_side.add_child(b)
	_side.add_child(UI.label("Watered %d of %d times" % [int(t.n), int(c.full)], 21))
	var n := (int(t.n) - int(t.taken)) * int(c.gold)
	_side.add_child(UI.money("gold", n, 30))
	if n > 0: _side.add_child(UI.button("Pick the Gold", func(): _say("", "+%d Gold" % Events.pick_tree()), "red", 24, Vector2(240, 64)))
	else: _side.add_child(UI.label("Nothing ripe right now", 19, UI.DIM))

func _market() -> void:
	_title("Black Market", "The market stays for 5 days, about twice a month. Offers change every 12 hours, and everything is 20% off.")
	if not Events.market_open():
		_side.add_child(UI.label(_days("The market returns in", Events.market_left()), 23, UI.BAD))
		return
	var m := Events.market()
	for o in Events.offers():
		var sold: bool = Events.offer_key(o) in m.sold
		var ic := "icons/" + ("it_sword" if o.has("gear") else "ui_" + ("party" if o.has("god") else ("dust" if o.has("dust") else ("shard" if o.has("shards") else "bag"))))
		_row(ic, o.name, "LR fighter, a rare guest" if o.has("god") else "", UI.label("Sold", 20, UI.DIM) if sold else Shop.price_button(int(o.price), "gold", func(): UI.confirm("Buy %s?" % o.name, "This costs %s Gold. You have %s." % [UI.commas(int(o.price)), UI.commas(int(Game.s.gold))], "Pay", func(): _say(Events.buy_offer(o), "You got %s" % o.name))))
	_row("icons/ui_event", "New offers now", "Free ones come every 12 hours", Shop.price_button(int(Db.events.market.refresh), "gold", func(): _say(Events.refresh_market(), "New offers", "buff")))
	_side.add_child(UI.label("Market points: %d" % int(m.points), 23, UI.GOLD, true))
	_side.add_child(UI.para("One point for each Gold you spend here. Points last until the market leaves.", 16, UI.DIM))
	for it in Db.events.market.points:
		_row("icons/" + ("it_sword" if it.has("relic") else ("ui_dust" if it.has("dust") else "ui_shard")), it.name, "", UI.button("%d points" % int(it.points), func(): _say(Events.spend_points(it), "You got %s" % it.name), "gold" if int(m.points) >= int(it.points) else "dark", 18, Vector2(140, 54)))

func _frog() -> void:
	var f: Dictionary = Game.s.frog
	var c: Dictionary = Db.events.frog
	_title("Frog Bank", "For 5 days a month the frog minds your Gold. Put in up to %s once a day. When the bank closes you get everything back with 10%% extra, or 30%% extra if you fed the frog on all 5 days." % UI.commas(int(c.most)))
	var ready := Events.frog_ready()
	if int(f.get("sum", 0)) > 0: _side.add_child(UI.label("Inside: %s Gold, %d of 5 days" % [UI.commas(int(f.sum)), int(f.days)], 22, UI.GOLD))
	if ready > 0: _side.add_child(UI.button("Collect %s Gold" % UI.commas(ready), func(): _say("", "+%s Gold" % UI.commas(Events.frog_take())), "red", 24, Vector2(280, 64)))
	elif not Events.frog_open(): _side.add_child(UI.label(_days("The frog wakes in", Events.frog_left()), 22, UI.BAD))
	elif int(f.get("last", 0)) == Events.today(): _side.add_child(UI.label("Fed for today. Next in %s" % Events.until_tomorrow(), 20, UI.GOOD))
	else:
		var h := UI.hbox(8)
		for n in [100, 250, 500, 1000]: h.add_child(UI.button(UI.commas(n), func(): _put = n; fill(), "gold" if n == _put else "dark", 20, Vector2(110, 56)))
		_side.add_child(h)
		_side.add_child(UI.button("Put in %s Gold" % UI.commas(_put), func():
			if int(Game.s.gold) < _put: _say("Not enough Gold.", "")
			else: UI.confirm("Put in %s Gold?" % UI.commas(_put), "It stays locked until the bank closes in %d days." % Events.frog_left(), "Yes", func(): _say(Events.frog_put(_put), "The frog is pleased")), "red", 23, Vector2(280, 62)))

func on_back() -> void: Nav.go("ui/town")
