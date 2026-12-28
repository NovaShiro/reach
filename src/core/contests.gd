class_name Contests
## The Arena ladder, the Moon Maze and the seasonal festivals. Other teams are written into the game; nothing is online.
const FRESH := {"arena": {"rank": 201, "best": 201, "day": 0, "used": 0, "extra": 0, "wage": 0}, "maze": {}, "fest": {}, "fest_coins": 0}

static func ensure() -> void:
	Game.s.merge(FRESH.duplicate(true))
	festival()

# ---- Arena: 200 written teams. You take the place of whoever you beat and everyone between moves down one. ----
static func ladder() -> Dictionary:
	var a: Dictionary = Game.s.arena
	if int(a.day) != Events.today(): a.merge({"day": Events.today(), "used": 0, "extra": 0}, true)
	return a

static func rank() -> int: return int(ladder().rank)
static func tries() -> int: return int(Db.arena.tries) + int(ladder().extra) - int(ladder().used)

## The team standing at a place. Empty for the player's own place.
static func team_at(place: int) -> Dictionary:
	if place == rank() or place < 1 or place > 201: return {}
	return Db.arena.teams[place - 1 if place < rank() else place - 2]

static func rivals() -> Array: return range(maxi(1, rank() - 5), rank())

static func boost(t: Dictionary) -> float: return 1.0 + float(Db.arena.star) * int(t.stars)

static func arena_foes(t: Dictionary) -> Array:
	var out := []
	var used := {}
	for x in t.team:
		var row := int(FormationManager.CLASS_ROW[Db.heroes[x[0]]["class"]])
		var spot := []
		for r in [row, 1, 2, 0]:
			for sl in [1, 0, 2]: if spot.is_empty() and not used.has([r, sl]): spot = [r, sl]
		used[spot] = true
		out.append([x[0], spot[0], spot[1], "", int(x[1])])
	return out

static func team_lv(t: Dictionary) -> int:
	var n := 0
	for x in t.team: n += int(x[1])
	return n / t.team.size()

static func arena_run(place: int) -> Dictionary:
	var t := team_at(place)
	var lv := team_lv(t)
	return {"mode": "arena", "id": str(place), "day": Events.today(), "name": "Rank %d  %s" % [place, t.name], "bg": "courtyard", "music": "boss" if t.kind != "" else "battle", "lv": lv, "recover": 0.0, "par": 10,
		"fights": [{"foes": arena_foes(t), "lv": lv, "boost": boost(t)}]}

static func arena_more() -> String:
	if int(ladder().extra) >= int(Db.arena.extra_max): return "No more extra matches today."
	if not Events.pay("gold", int(Db.arena.extra)): return "Not enough Gold."
	Game.s.arena.extra = int(Game.s.arena.extra) + 1
	Events.done()
	return ""

## Daily pay for your place: [Gold, Star Dust].
static func wage() -> Array:
	for w in Db.arena.daily: if rank() <= int(w[0]): return [int(w[1]), int(w[2])]
	return [0, 0]

static func can_wage() -> bool: return int(wage()[0]) > 0 and int(Game.s.arena.wage) < Events.today()

static func take_wage() -> Array:
	if not can_wage(): return [0, 0]
	var w := wage()
	Events.give("gold", w[0])
	Events.give("dust", w[1])
	Game.s.arena.wage = Events.today()
	Events.done()
	return w

## The next place that pays Gold the first time it is reached.
static func next_prize() -> int:
	var step := int(Db.arena.step)
	var b := int(Game.s.arena.best)
	return 1 if b <= step else (b - 1) / step * step

static func _prize(from: int, to: int) -> int:
	var step := int(Db.arena.step)
	var n := 0
	for p in range(to, from): if p % step == 0 or p == 1: n += int(Db.arena.step_gold)
	return n

# ---- Moon Maze: one garden from Monday, another from Thursday ----
static func maze_id() -> int: return Events.week() * 2 + int((Events.today() + 3) % 7 > 2)
static func maze_left() -> int:
	var d := (Events.today() + 3) % 7
	return 3 - d if d < 3 else 7 - d

static func maze() -> Dictionary:
	if int(Game.s.maze.get("id", -1)) != maze_id():
		Game.s.maze = {"id": maze_id(), "at": start(), "moves": int(Db.maze.moves), "seen": [start()], "done": [start()], "extra": 0, "out": false}
	return Game.s.maze

static func start() -> int: return int(Db.maze.w) * 3
static func goal() -> int: return int(Db.maze.w) * 2 - 1

## What lies on every square, the same all through one opening. "" is bare stone.
static func board() -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = hash([maze_id(), int(Game.s.day0), 77])
	var out := []
	out.resize(int(Db.maze.w) * int(Db.maze.h))
	out.fill("")
	var free := range(out.size()).filter(func(i): return i != start() and i != goal())
	for k in Db.maze.count: for i in int(Db.maze.count[k]): out[free.pop_at(r.randi() % free.size())] = k
	out[goal()] = "gate"
	return out

static func near(i: int) -> bool:
	var w := int(Db.maze.w)
	var a := int(maze().at)
	return absi(i % w - a % w) + absi(i / w - a / w) == 1

## One step. Returns what happened: {error}, {fight: run} or {kind, text}.
static func step(i: int) -> Dictionary:
	var m := maze()
	if not near(i): return {"error": "Step to a square beside you."}
	if int(m.moves) < 1: return {"error": "No steps left. The garden changes in %d days." % maze_left()}
	m.moves = int(m.moves) - 1
	if not _in(m.seen, i): m.seen.append(i)
	var kind: String = board()[i]
	if kind == "fight" and not _in(m.done, i):
		Events.done()
		return {"fight": maze_run(i)}
	m.at = i
	var out := {"kind": kind, "text": ""}
	if _in(m.done, i): out.kind = ""
	else:
		m.done.append(i)
		match kind:
			"chest":
				var c: Dictionary = Db.maze.chest
				if i % 3 == 0:
					Events.give("coins", int(c.coins))
					out.text = "+%s coins" % UI.commas(int(c.coins))
				elif i % 7 == 1: out.text = Game.item_name(Game.add_set_item(Game.sets_from(3, "Featured Week").pick_random(), Events.team_best()))
				else:
					Events.give("dust", int(c.dust))
					out.text = "+%d Star Dust" % int(c.dust)
			"fruit":
				Events.give("fruit", 1)
				out.text = "+1 spirit fruit, for your pets"
			"trap":
				m.moves = maxi(0, int(m.moves) - int(Db.maze.trap))
				out.text = "A trap! You lose %d steps" % int(Db.maze.trap)
			"spring":
				m.moves = int(m.moves) + int(Db.maze.spring)
				out.text = "A cool spring: +%d steps" % int(Db.maze.spring)
			"gate":
				m.out = true
				Events.give("gold", int(Db.maze.gold))
				out.text = "Way out found! +%d Gold and %s" % [int(Db.maze.gold), Game.item_name(Game.add_set_item("reaper", Events.team_best()))]
	Events.done()
	return out

## Saved lists come back holding floats.
static func _in(l: Array, i: int) -> bool: return l.any(func(x): return int(x) == i)

static func maze_more() -> String:
	if int(maze().extra) > 1: return "No more extra steps in this garden."
	if not Events.pay("gold", int(Db.maze.extra)): return "Not enough Gold."
	Game.s.maze.extra = int(Game.s.maze.extra) + 1
	Game.s.maze.moves = int(Game.s.maze.moves) + 5
	Events.done()
	return ""

static func maze_run(i: int) -> Dictionary:
	var lv := clampi(Events._lv() - 1 + i % 3, 1, Game.MAX_LEVEL)
	var f := Game.fight({"mode": "survival", "seed": maze_id() * 53 + i, "lv": lv}, 3 + i % 4)
	return {"mode": "maze", "id": str(i), "maze": maze_id(), "name": "Moon Maze", "bg": "forest", "music": "battle", "lv": lv, "recover": 0.0, "par": 8, "fights": [{"foes": f.foes, "lv": lv}]}

# ---- Festivals: by the calendar ----
static func _date() -> Dictionary: return Time.get_date_dict_from_unix_time(Events.now())
static func _mark(d: Array) -> int: return int(d[0]) * 100 + int(d[1])

## The festival being held now, or {}. Leftover coins of a past one are changed into ordinary coins.
static func festival() -> Dictionary:
	var d := _date()
	var md := int(d.month) * 100 + int(d.day)
	var on := {}
	for f in Db.festivals.list:
		var a := _mark(f.from)
		var b := _mark(f.to)
		if (md >= a and md <= b) if a <= b else (md >= a or md <= b): on = f
	var key := "" if on.is_empty() else "%s%d" % [on.id, int(d.year) - (1 if int(on.from[0]) > int(d.month) else 0)]
	if str(Game.s.fest.get("key", "")) != key:
		if int(Game.s.fest_coins) > 0: Events.give("coins", int(Game.s.fest_coins) * int(Db.festivals.convert))
		Game.s.fest_coins = 0
		Game.s.fest = {"key": key, "day": 0, "n": {}, "paid": [], "bought": {}}
	return on

static func fest_left() -> int:
	var f := festival()
	if f.is_empty(): return 0
	return _days_to(f.to) + 1

static func _days_to(md: Array) -> int:
	var d := _date()
	var y := int(d.year) + (1 if _mark(md) < int(d.month) * 100 + int(d.day) else 0)
	return int(Time.get_unix_time_from_datetime_dict({"year": y, "month": int(md[0]), "day": int(md[1])})) / 86400 - Events.today()

static func next_festival() -> Array:
	var best := []
	for f in Db.festivals.list:
		var n := _days_to(f.from)
		if n > 0 and (best.is_empty() or n < int(best[1])): best = [f, n]
	return best

static func _fest_day() -> Dictionary:
	var f: Dictionary = Game.s.fest
	if int(f.day) != Events.today(): f.merge({"day": Events.today(), "n": {}, "paid": []}, true)
	return f

static func quest_n(q: Dictionary) -> int: return mini(int(q.need), int(_fest_day().n.get(q.id, 0)))
static func quest_paid(q: Dictionary) -> bool: return q.id in _fest_day().paid

static func take_quest(q: Dictionary) -> bool:
	if festival().is_empty() or quest_paid(q) or quest_n(q) < int(q.need): return false
	Game.s.fest.paid.append(q.id)
	Events.give("fest_coins", int(q.pay))
	Events.done()
	return true

static func bought(it: Dictionary) -> int: return int(Game.s.fest.get("bought", {}).get(it.name, 0))

static func fest_buy(it: Dictionary) -> String:
	if festival().is_empty(): return "The festival is over."
	if bought(it) >= int(it.max): return "Sold out."
	if not Events.pay("fest_coins", int(it.price)): return "Not enough festival coins."
	Game.s.fest.bought[it.name] = bought(it) + 1
	Events.receive(it)
	return ""

# ---- fights ----
## False when a fight may not begin.
static func begin(run: Dictionary) -> bool:
	if run.mode == "arena":
		if int(run.day) != Events.today() or tries() < 1 or int(run.id) >= rank(): return false
		Game.s.arena.used = int(Game.s.arena.used) + 1
		Game.save()
	if run.mode == "maze": return int(run.maze) == maze_id()
	return true

static func after(run: Dictionary, won: bool, r: Dictionary) -> void:
	if won and run.mode == "arena" and int(run.id) < rank():
		var a := ladder()
		r.climb = [int(a.rank), int(run.id)]
		var gold := _prize(int(a.best), int(run.id)) if int(run.id) < int(a.best) else 0
		Events.give("gold", gold)
		Events.give("dust", int(Db.arena.win_dust))
		r.gold = int(r.gold) + gold
		r.dust = int(r.dust) + int(Db.arena.win_dust)
		a.rank = int(run.id)
		a.best = mini(int(a.best), int(run.id))
	if won and run.mode == "maze" and int(run.maze) == maze_id() and not _in(maze().done, int(run.id)):
		Game.s.maze.done.append(int(run.id))
		Game.s.maze.at = int(run.id)
		var c: Dictionary = Db.maze.fight
		Events.give("dust", int(c.dust))
		r.dust = int(r.dust) + int(c.dust)
		r["for"] = Events.add_shards(int(c.shards))
		r.shards = int(r.shards) + int(c.shards)
	if festival().is_empty() or run.mode == "training" or not (won or run.mode == "boss"): return
	var n: Dictionary = _fest_day().n
	var keys := ["win"] if won else []
	if won and run.mode in ["dungeon", "elite", "tower"]: keys.append("hard")
	if won and run.mode == "arena": keys.append("arena")
	if run.mode == "boss" or run.mode == "forge": keys.append("event")
	for k in keys: n[k] = int(n.get(k, 0)) + 1
