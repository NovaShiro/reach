class_name Quests
## Suzune's ledger: the story's goals, errands, lessons, and small goals for each day and week. See data/quests.json.
const FRESH := {"quests": {}, "side": {}, "scrolls": [0, 0, 0], "tally": {}}

static func ensure() -> void: Game.s.merge(FRESH.duplicate(true))

static func all() -> Array: return Db.quests.list + Db.quests.daily + Db.quests.weekly

static func by_id(id: String) -> Dictionary:
	for q in all(): if q.id == id: return q
	return {}

# ---- progress ----
static func _stamp(span: String) -> int: return Events.today() if span == "day" else Events.week()

## Counts for today or this week. They start again by themselves.
static func tally(span: String) -> Dictionary:
	var t: Dictionary = Game.s.tally
	if int(t.get(span, {}).get("at", -1)) != _stamp(span): t[span] = {"at": _stamp(span)}
	return t[span]

static func count(k: String, n := 1, best := false) -> void:
	for span in ["day", "week"]:
		var t := tally(span)
		t[k] = maxi(int(t.get(k, 0)), n) if best else int(t.get(k, 0)) + n

## [how far, how far it must go]
static func progress(q: Dictionary) -> Array:
	var k: String = q.need.keys()[0]
	var v: Variant = q.need[k]
	var hs: Array = Game.s.heroes.values()
	match k:
		"clear": return [int(Game.s.cleared.has(v)), 1]
		"side": return [int(Game.s.side.has(v)), 1]
		"hero": return [1, 1] if Game.s.heroes.has(v) else [mini(Events.shards(v), Events.need(v) - 1), Events.need(v)]
		"levels": return [mini(hs.filter(func(h): return int(h.lv) >= int(v[0])).size(), int(v[1])), int(v[1])]
		"skill": return [mini(hs.reduce(func(m, h): return maxi(m, h.skills.values().reduce(func(a, b): return maxi(a, int(b)), 1)), 1), int(v)), int(v)]
		"team": return [mini(Game.s.team.size(), int(v)), int(v)]
		"worn": return [mini(hs.reduce(func(m, h): return maxi(m, h.gear.size()), 0), int(v)), int(v)]
		"up": return [mini(Game.s.bag.reduce(func(m, x): return maxi(m, int(x.up)), 0), int(v)), int(v)]
		"dungeons": return [mini(Game.s.dungeon.size(), int(v)), int(v)]
		"blade": return [mini(Game.s.blades.values().reduce(func(m, x): return maxi(m, int(x.lv)), 0), int(v)), int(v)]
		"star": return [mini(hs.reduce(func(m, h): return maxi(m, int(h.get("stars", 0))), 0), int(v)), int(v)]
		"tower": return [mini(int(Game.s.tower), int(v)), int(v)]
		"wave": return [mini(int(Game.s.best_wave), int(v)), int(v)]
		"stars":
			var st: Array = Db.chapter(int(v)).stages
			return [st.filter(func(x): return int(Game.s.cleared.get(x.id, 0)) >= 3).size(), st.size()]
		"count": return [mini(int(tally(v[0]).get(v[1], 0)), int(v[2])), int(v[2])]
	push_error("Unknown quest goal: " + k)
	return [0, 1]

static func done(q: Dictionary) -> bool:
	var p := progress(q)
	return p[0] >= p[1]

static func claimed(q: Dictionary) -> bool:
	var span: String = {"daily": "day", "weekly": "week"}.get(q.kind, "")
	return Game.s.quests.has(q.id) if span == "" else tally(span).has("got_" + q.id)

## Story goals come one after another; errands appear once the road there is open.
static func open(q: Dictionary) -> bool:
	match q.kind:
		"main":
			for m in Db.quests.list:
				if m.kind != "main": continue
				if m.id == q.id: return true
				if not claimed(m): return false
		"side": return Game.s.cleared.has(q.after)
		"mastery": return Game.unlocked(Db.chapter(int(q.ch)).stages[0].id)
	return true

static func ready(q: Dictionary) -> bool: return not claimed(q) and open(q) and done(q)
static func waiting(kind := "") -> bool: return all().any(func(q): return (kind == "" or q.kind == kind) and ready(q))

## The next thing to do: a reward first, then the story, then an errand.
static func current() -> Dictionary:
	for q in Db.quests.list: if q.kind in ["main", "side"] and ready(q): return q
	for k in ["main", "side"]:
		for q in Db.quests.list: if q.kind == k and open(q) and not claimed(q): return q
	return {}

static func goal(q: Dictionary) -> String:
	var k: String = q.need.keys()[0]
	var v: Variant = q.need[k]
	match k:
		"clear": return "Win %s, %s" % [v, Db.stage(v).name]
		"side": return "Win with %s in your team" % Db.unit_name(q.who).get_slice(" ", 0) if not Game.s.side.has(v) else "Won"
		"hero": return "%s's shards" % Db.unit_name(v).get_slice(" ", 0)
		"levels": return "Fighters at level %d" % int(v[0])
		"stars": return "Battles with three stars"
		"skill", "blade": return "Highest level"
		"team": return "Fighters in the team"
		"worn": return "Pieces worn by one fighter"
		"up": return "Highest enhancement"
		"dungeons": return "Dungeons cleared"
		"star": return "Stars"
		"tower": return "Highest floor"
		"wave": return "Best run"
		"count": return {"win": "Battles won", "forge": "Forge battles won", "boss": "Boss fights", "tower": "New floors", "wave": "Best run", "featured": "Battles won"}[v[1]]
	return ""

# ---- rewards ----
## Gives the reward and says what came: {exp, items, for}.
static func claim(q: Dictionary) -> Dictionary:
	if not ready(q): return {}
	var r: Dictionary = q.reward
	var out := {"items": [], "ups": 0}
	if q.kind in ["daily", "weekly"]: tally("day" if q.kind == "daily" else "week")["got_" + q.id] = 1
	else: Game.s.quests[q.id] = 1
	for k in ["coins", "gold", "dust"]: if r.has(k): Events.give(k, int(r[k]))
	if r.has("shards"): out.shards = Events.add_shards(int(r.shards[1]), r.shards[0])
	if r.has("scrolls"): for i in 3: Game.s.scrolls[i] = int(Game.s.scrolls[i]) + int(r.scrolls[i])
	if r.has("gear"): out.items.append(Game.item_name(Game.add_set_item(Game.sets_from(3).pick_random(), Events.team_best())))
	if r.has("exp"):
		for id in Game.s.heroes:
			var was := int(Game.s.heroes[id].lv)
			Game.gain_exp(id, int(r.exp) if Game.in_team(id) else int(int(r.exp) * 0.6))
			out.ups += int(int(Game.s.heroes[id].lv) > was)
	Events.done()
	return out

## Reads scrolls to one fighter. Never uses more than still help. Returns how many were used.
static func read_scrolls(i: int, id: String, n: int) -> int:
	var used := 0
	while used < n and int(Game.s.scrolls[i]) > 0 and int(Game.s.heroes[id].lv) < Game.cap(id):
		Game.s.scrolls[i] = int(Game.s.scrolls[i]) - 1
		Game.gain_exp(id, int(Db.quests.scrolls[i].exp))
		used += 1
	if used > 0: Events.done()
	return used

static func scroll_sum() -> int: return Game.s.scrolls.reduce(func(a, b): return a + int(b), 0)

# ---- errands ----
static func side_run(q: Dictionary) -> Dictionary:
	var f: Dictionary = q.fight
	return {"mode": "side", "id": q.id, "name": q.name, "bg": f.bg, "music": f.get("music", "battle"), "lv": int(f.lv), "recover": 0.0, "par": int(f.par), "fights": [{"foes": f.foes, "lv": int(f.lv), "health": float(f.get("health", 1.0)), "force": float(f.get("force", 1.0))}]}

## Why an errand cannot start yet, or "".
static func side_block(q: Dictionary) -> String:
	var who := Db.unit_name(q.who).get_slice(" ", 0)
	if not Game.s.heroes.has(q.who): return "%s has not joined you yet." % who
	return "" if Game.in_team(q.who) else "Put %s in your team first." % who

static func after(run: Dictionary, won: bool, waves: int, first: bool) -> void:
	if run.mode == "training": return
	if won or waves > 0: count("win")
	match run.mode:
		"side": if won: Game.s.side[run.id] = 1
		"forge", "featured": if won: count(run.mode)
		"boss": count("boss")
		"tower": if won and first: count("tower")
		"survival": count("wave", waves, true)

## Where to go for a goal.
static func go(q: Dictionary) -> void:
	if q.kind == "side":
		var why := side_block(q)
		if why == "": Nav.go("battle/battle", {"run": side_run(q)})
		else:
			Nav.toast(why, true)
			if Game.s.heroes.has(q.who): Nav.go("ui/team", {"run": side_run(q)})
			else: Nav.go("ui/recruit", {"id": q.who, "from": "ui/quests"})
		return
	if q.need.has("clear"):
		var id: String = q.need.clear
		Nav.go("ui/map", {"id": id if Game.unlocked(id) else Game.next_stage().id})
		return
	var a: Dictionary = q.get("go", {"page": "map"}).duplicate()
	var page: String = a.page
	a.erase("page")
	if page == "recruit": a.from = "ui/quests"
	Nav.go("ui/" + page, a)
