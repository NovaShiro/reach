class_name Events
## Gold, daily login, funds and timed events. All of it is earned by playing; nothing here can be bought with money.
## The phone's clock decides the day. A date earlier than the last one seen is ignored, so turning the clock back gains nothing.
const FRESH := {"gold": 0, "dust": 0, "tokens": 0, "shards": {}, "seek": "", "clock": 0.0, "day0": 0, "login_day": 0, "login_n": 0, "funds": {},
	"boss": {}, "forge_day": 0, "featured": {}, "tree": {}, "market": {}, "story_day": 0, "story_n": 0}
static var shift := 0 # seconds; tests only

static func data() -> Dictionary: return Db.events

## Adds whatever an older save does not have yet.
static func ensure() -> void:
	Game.s.merge(FRESH.duplicate(true))
	Game.s.merge(Spirits.FRESH.duplicate(true))
	# The Frog Bank is gone: whatever was inside comes back with the full 30% on top.
	if int(Game.s.get("frog", {}).get("sum", 0)) > 0: give("gold", int(int(Game.s.frog.sum) * 1.3))
	Game.s.erase("frog")
	if int(Game.s.day0) == 0: Game.s.day0 = today()
	Contests.ensure()
	Quests.ensure()

static func now() -> int:
	var t := Time.get_unix_time_from_system() + int(Time.get_time_zone_from_system().bias) * 60 + shift
	Game.s.clock = maxf(float(Game.s.clock), t)
	return int(Game.s.clock)

static func today() -> int: return now() / 86400
static func week() -> int: return (today() + 3) / 7 # from Monday
static func until_tomorrow() -> String:
	var left := 86400 - now() % 86400
	return "%d h %d min" % [left / 3600, left % 3600 / 60]

static func give(k: String, n: int) -> void: Game.s[k] = int(Game.s[k]) + n

static func pay(k: String, n: int) -> bool:
	if int(Game.s[k]) < n: return false
	give(k, -n)
	return true

static func done() -> void:
	Game.save()
	Game.changed.emit()

# ---- login and funds ----
static func can_claim() -> bool: return int(Game.s.login_day) < today()

static func claim() -> Dictionary:
	if not can_claim(): return {}
	var out := {"day": int(Game.s.login_n) % 7 + 1, "gold": int(data().login[int(Game.s.login_n) % 7]), "funds": []}
	Game.s.login_n = int(Game.s.login_n) + 1
	Game.s.login_day = today()
	for f in data().funds:
		var left := int(Game.s.funds.get(f.id, 0))
		if left < 1: continue
		Game.s.funds[f.id] = left - 1
		out.gold += int(f.pay)
		out.funds.append([f.name, int(f.pay), left - 1])
	give("gold", out.gold)
	water()
	done()
	return out

static func buy_fund(f: Dictionary) -> String:
	if Game.s.funds.has(f.id): return "Each fund can be bought once."
	if not pay("gold", int(f.cost)): return "Not enough Gold."
	Game.s.funds[f.id] = int(f.times)
	done()
	return ""

# ---- shards and gods ----
static func need(id: String) -> int: return int(data().shards.get(str(int(Db.heroes[id].rarity)), 0))
static func shards(id: String) -> int: return int(Game.s.shards.get(id, 0))

## Shards always go to the fighter the player is seeking.
static func seek() -> String:
	var id: String = Game.s.seek
	if id == "" or Game.s.heroes.has(id):
		id = ""
		for h in Game.for_sale(): if int(Db.heroes[h].rarity) < 5 and not Game.s.heroes.has(h): id = h; break
		Game.s.seek = id
	return id

## Returns the fighter who received them. With everybody found, shards turn into Star Dust.
static func add_shards(n: int, id := "") -> String:
	if id == "" or Game.s.heroes.has(id): id = seek()
	if id == "":
		give("dust", n)
		return ""
	Game.s.shards[id] = shards(id) + n
	return id

static func recruit(id: String) -> String:
	if Game.s.heroes.has(id): return "Already with you."
	if int(Db.heroes[id].rarity) > 5: return "Only the Black Market brings them."
	if int(Db.heroes[id].rarity) == 5: return _buy_god(id, god_price(id))
	if shards(id) < need(id): return "Not enough shards yet."
	Game.s.shards[id] = shards(id) - need(id)
	var spare := shards(id)
	Game.s.shards.erase(id)
	Game.add_hero(id)
	if spare > 0: add_shards(spare)
	done()
	return ""

static func _buy_god(id: String, cost: int) -> String:
	if not pay("gold", cost): return "Not enough Gold."
	Game.add_hero(id)
	done()
	return ""

# ---- stars ----
static func stars(id: String) -> int: return int(Game.s.heroes[id].get("stars", 0))
static func star_cost(id: String) -> Dictionary: return data().stars[stars(id)] if stars(id) < 5 else {}

static func star_up(id: String) -> String:
	var c := star_cost(id)
	if c.is_empty(): return "Five stars is the highest."
	if int(Game.s.dust) < int(c.dust): return "Needs %d Star Dust. Daily events give it." % int(c.dust)
	if int(Game.s.marks) < int(c.marks): return "Needs %d Bellmarks, from the Trial Tower or Survival." % int(c.marks)
	give("dust", -int(c.dust))
	give("marks", -int(c.marks))
	Game.s.heroes[id].stars = stars(id) + 1
	done()
	return ""

# ---- fights ----
static func _lv() -> int:
	var n := 0
	for t in Game.s.team: n += int(Game.s.heroes[t.id].lv)
	return n / Game.s.team.size()

static func boss_id() -> String:
	var l := Db.heroes.keys().filter(func(h): return int(Db.heroes[h].rarity) >= 4)
	return l[today() * 7 % l.size()]

static func _boss() -> Dictionary:
	if int(Game.s.boss.get("day", 0)) != today(): Game.s.boss = {"day": today(), "used": 0, "extra": 0, "best": 0, "paid": false}
	return Game.s.boss

static func boss_tries() -> int: return int(data().boss.tries) + int(_boss().extra) - int(_boss().used)

static func more_tries() -> String:
	if int(_boss().extra) >= int(data().boss.extra_max): return "No more extra tries today."
	if not pay("gold", int(data().boss.extra)): return "Not enough Gold."
	Game.s.boss.extra = int(Game.s.boss.extra) + 1
	done()
	return ""

static func boss_run() -> Dictionary:
	var id := boss_id()
	var lv := mini(_lv() + 2, Game.MAX_LEVEL)
	var row := int(FormationManager.CLASS_ROW[Db.heroes[id]["class"]])
	return {"mode": "boss", "id": str(today()), "name": "Boss of the Day  %s" % Db.unit_name(id).get_slice(" ", 0), "bg": "belltower", "music": "boss", "lv": lv, "recover": 0.0, "par": 8,
		"fights": [{"foes": [[id, row, 1, "boss"]], "lv": lv, "health": float(data().boss.health), "objective": {"type": "survive", "rounds": int(data().boss.rounds)}, "twist": {"text": "Deal as much damage as you can in %d rounds." % int(data().boss.rounds)}}]}

## Called when a fight begins, so leaving early still uses the try.
static func begin(run: Dictionary) -> bool:
	if run.mode != "boss": return Contests.begin(run)
	if run.id != str(today()) or boss_tries() < 1: return false
	Game.s.boss.used = int(Game.s.boss.used) + 1
	Game.save()
	return true

static func forge_run(kind: String) -> Dictionary:
	var c: Dictionary = data().forge[kind]
	var lv := clampi(_lv() + int(c.plus), 1, Game.MAX_LEVEL)
	var f := Game.fight({"mode": "survival", "seed": today() * 31 + int(c.wave), "lv": lv}, int(c.wave))
	return {"mode": "forge", "id": kind, "day": today(), "name": "Daily Forge, %s" % kind, "bg": "courtyard", "music": "battle", "lv": lv, "recover": 0.0, "par": 8, "fights": [{"foes": f.foes, "lv": lv}]}

static func featured_id() -> String:
	var l := Game.for_sale().filter(func(h): return int(Db.heroes[h].rarity) < 5)
	return l[week() * 17 % l.size()]

static func featured_done() -> int: return int(Game.s.featured.get("n", 0)) if int(Game.s.featured.get("week", 0)) == week() else 0

static func featured_run(n: int) -> Dictionary:
	var id := featured_id()
	var lv := clampi(_lv() - 3 + n / 2, 1, Game.MAX_LEVEL)
	var f := Game.fight({"mode": "survival", "seed": week() * 97 + n, "lv": lv}, n + 2)
	var tw := {"text": "%s's week: your team deals 20%% more damage while %s is in it." % [Db.unit_name(id), Db.unit_name(id).get_slice(" ", 0)]}
	if Game.in_team(id): tw.team = {"deal": float(data().featured.bonus)}
	return {"mode": "featured", "id": str(n), "week": week(), "name": "Featured Week  %d of 10" % n, "bg": "forest", "music": "battle", "lv": lv, "recover": 0.0, "par": 8, "fights": [{"foes": f.foes, "lv": lv, "twist": tw}]}

## Event rewards of a finished fight, added to what Game.finish reports.
static func after(run: Dictionary, res: Dictionary, r: Dictionary) -> void:
	r.merge({"gold": 0, "dust": 0, "tokens": 0, "shards": 0, "for": ""})
	match run.mode:
		"story", "elite":
			if int(Game.s.story_day) != today():
				Game.s.story_day = today()
				Game.s.story_n = 0
			var c: Dictionary = data().story_shards
			if r.first:
				r.shards = int(c.first)
				r["for"] = Db.stage(run.id).get("shard", "") # with that fighter found, they go to whoever is sought
			elif int(Game.s.story_n) < int(c.a_day):
				r.shards = int(c.again)
				Game.s.story_n = int(Game.s.story_n) + 1
		"boss":
			var share := float(res.dealt) / maxf(1.0, float(res.boss_hp))
			for t in data().boss.tiers: if share >= float(t[0]): r.tokens = int(t[1])
			if not _boss().paid:
				r.gold = int(data().boss.gold)
				Game.s.boss.paid = true
				water()
			Game.s.boss.best = maxi(int(Game.s.boss.best), int(res.dealt))
			Game.s.boss.share = maxf(float(Game.s.boss.get("share", 0.0)), share)
		"forge":
			if int(Game.s.forge_day) < int(run.day):
				Game.s.forge_day = run.day
				var c: Dictionary = data().forge[run.id]
				r.dust = int(c.dust)
				r.coins += int(c.coins)
				Game.s.coins = int(Game.s.coins) + int(c.coins)
				r.items.append(Game.add_set_item(Game.sets_from(2, "Daily Forge").pick_random(), int(run.lv)))
				water()
		"featured":
			if int(run.week) == week() and int(run.id) == featured_done() + 1:
				Game.s.featured = {"week": week(), "n": int(run.id)}
				r.shards = int(data().featured.shards)
				r["for"] = featured_id()
				r.dust = int(data().featured.dust)
				if int(run.id) in [5, 10]: r.items.append(Game.add_set_item(Game.sets_from(3, "Featured Week").pick_random(), int(run.lv)))
				if int(run.id) == 10: r.gold = int(data().featured.gold)
	for k in ["gold", "dust", "tokens"]: give(k, int(r[k]))
	if r.shards > 0: r["for"] = add_shards(r.shards, r["for"])

static func swap(it: Dictionary) -> String:
	if not pay("tokens", int(it.tokens)): return "Not enough boss tokens."
	receive(it)
	return ""

## Hands over whatever an offer holds. Returns the item's name when it held equipment.
static func team_best() -> int:
	return Game.top_lv()

static func receive(it: Dictionary) -> String:
	var got := ""
	if it.has("coins"): give("coins", int(it.coins))
	if it.has("dust"): give("dust", int(it.dust))
	if it.has("fruit"): give("fruit", int(it.fruit))
	if it.has("gold"): give("gold", int(it.gold))
	if it.has("shards"): add_shards(int(it.shards), it.get("for", ""))
	if it.has("gear") or it.has("relic"):
		var lv := 1
		for h in Game.s.heroes.values(): lv = maxi(lv, int(h.lv))
		got = Game.item_name(Game.add_set_item(Game.sets_from(3 if it.has("relic") else (2 if randf() < 0.5 else 1)).pick_random(), lv))
	if it.has("set"): got = Game.item_name(Game.add_set_item(it.set, team_best(), it.get("slot", "")))
	if it.has("pet"): Spirits.add_pet(it.pet)
	done()
	return got

# ---- money tree ----
static func water() -> void:
	if int(Game.s.tree.get("week", 0)) != week(): Game.s.tree = {"week": week(), "n": 0, "taken": 0}
	Game.s.tree.n = mini(int(Game.s.tree.n) + 1, int(data().tree.full))

static func tree() -> Dictionary: return Game.s.tree if int(Game.s.tree.get("week", 0)) == week() else {"n": 0, "taken": 0}

static func pick_tree() -> int:
	var t := tree()
	var n := (int(t.n) - int(t.taken)) * int(data().tree.gold)
	if n < 1: return 0
	t.taken = t.n
	give("gold", n)
	done()
	return n

# ---- timed markets: a 30-day circle that starts on the save's first day ----
static func _turn() -> int: return today() - int(Game.s.day0)
static func market_open() -> bool: return _turn() % 15 < 5
static func market_left() -> int: return 5 - _turn() % 15 if market_open() else 15 - _turn() % 15

static func market() -> Dictionary:
	var id := _turn() / 15
	var part := now() / 43200
	if int(Game.s.market.get("id", -1)) != id: Game.s.market = {"id": id, "part": part, "extra": 0, "sold": [], "points": 0}
	if int(Game.s.market.part) != part: Game.s.market.merge({"part": part, "extra": 0, "sold": []}, true)
	return Game.s.market

## Gold for a fighter of the two highest rarities.
static func god_price(id: String) -> int: return int(data().god_price[str(int(Db.heroes[id].rarity))])

static func offers() -> Array:
	var m := market()
	var r := RandomNumberGenerator.new()
	r.seed = hash([int(m.part), int(m.extra), int(Game.s.day0)])
	var off := 1.0 - float(data().market.off)
	var out := []
	var god: Array = Db.heroes.keys().filter(func(h): return int(Db.heroes[h].rarity) >= 5 and (not Game.s.heroes.has(h) or ("g%s" % h) in m.sold)) # someone just bought keeps their place, marked as sold
	if r.randf() < float(data().market.god_chance) and not god.is_empty():
		var id: String = god[r.randi() % god.size()]
		out.append({"name": Db.unit_name(id), "god": id, "was": god_price(id), "price": int(god_price(id) * (off if int(Db.heroes[id].rarity) == 5 else 1.0))})
	# LR gear and companions are sold here and nowhere else.
	var c: Dictionary = data().market
	if r.randf() < float(c.gear_chance):
		var set_: String = Game.sets_from(5)[r.randi() % Game.sets_from(5).size()]
		var sl: String = Db.gear.slots.keys()[r.randi() % 6]
		out.append({"name": Db.items.bases["%s_%s" % [set_, sl]].name, "set": set_, "slot": sl, "was": int(c.gear_price / off), "price": int(c.gear_price)})
	for k in ["5", "4", "3", "2"]:
		var roll := r.randf()
		var some: Array = Db.pets.list.keys().filter(func(p): return int(Db.pets.list[p].rarity) == int(k) and (not Game.s.pets.has(p) or ("p%s" % p) in m.sold))
		if roll >= float(c.pet_chance[k]) or some.is_empty() or out.size() > 3: continue
		var p: String = some[r.randi() % some.size()]
		out.append({"name": Db.pets.list[p].name, "pet": p, "was": int(float(Db.pets.price[k]) / off), "price": int(Db.pets.price[k])})
	for x in [["20 Star Dust", "dust", 20, 120], ["60 Star Dust", "dust", 60, 340], ["6,000 coins", "coins", 6000, 100], ["20,000 coins", "coins", 20000, 320], ["Smith's crate", "gear", 1, 100]]:
		out.append({"name": x[0], x[1]: x[2], "was": x[3], "price": int(x[3] * off)})
	var who := Game.for_sale().filter(func(h): return int(Db.heroes[h].rarity) < 5 and (not Game.s.heroes.has(h) or ("s%s" % h) in m.sold))
	while out.size() < 9 and not who.is_empty():
		var id: String = who.pop_at(r.randi() % who.size())
		var full: int = [0, 60, 80, 110, 150][int(Db.heroes[id].rarity)]
		out.append({"name": "10 shards of %s" % Db.unit_name(id), "shards": 10, "for": id, "was": full, "price": int(full * off)})
	return out

## The hanging row: a guest who is here now, then gods who may turn up at a later refresh of this visit.
static func hot() -> Array:
	var here := offers().filter(func(o): return o.has("god")).map(func(o): return o.god)
	var rest: Array = Db.heroes.keys().filter(func(h): return int(Db.heroes[h].rarity) >= 5 and not Game.s.heroes.has(h) and not h in here)
	var r := RandomNumberGenerator.new()
	r.seed = hash([int(market().id), int(Game.s.day0)])
	while here.size() < 5 and not rest.is_empty(): here.append(rest.pop_at(r.randi() % rest.size()))
	return here

static func market_refresh_in() -> int: return 43200 - now() % 43200

static func _note(text: String) -> void:
	var l: Array = Game.s.market.get("log", [])
	l.push_front(text)
	Game.s.market.log = l.slice(0, 12)

static func offer_key(o: Dictionary) -> String: return "g" + o.god if o.has("god") else "p" + o.pet if o.has("pet") else ("s" + o["for"] if o.has("for") else str(o.name))

static func buy_offer(o: Dictionary) -> String:
	if not market_open(): return "The Black Market has left town."
	if offer_key(o) in market().sold: return "Already sold."
	if o.has("god"):
		var err := _buy_god(o.god, int(o.price))
		if err != "": return err
	else:
		if not pay("gold", int(o.price)): return "Not enough Gold."
		receive(o)
	Game.s.market.sold.append(offer_key(o))
	_note(o.name)
	Game.s.market.points = int(Game.s.market.points) + int(o.price)
	done()
	return ""

static func refresh_market() -> String:
	if not pay("gold", int(data().market.refresh)): return "Not enough Gold."
	market().extra = int(market().extra) + 1
	Game.s.market.sold = []
	done()
	return ""

static func spend_points(it: Dictionary) -> String:
	if int(market().points) < int(it.points): return "Not enough market points."
	Game.s.market.points = int(Game.s.market.points) - int(it.points)
	_note(it.name)
	receive(it)
	return ""

# ---- town reminder ----
static func waiting() -> bool: return can_claim() or boss_tries() > 0 or int(Game.s.forge_day) < today() or int(tree().n) > int(tree().taken)
