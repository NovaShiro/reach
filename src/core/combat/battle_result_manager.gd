class_name BattleResultManager
## Sums up a finished battle: totals, rating and stars.

## What the three stars of a battle are for. Each is earned by itself, but a battle that is not won gives none.
static func aims(objective: Dictionary, quick: int, fights := 1) -> Array:
	if objective.get("type", "") == "fate": return ["Hold out for %d rounds" % int(objective.rounds), "Nobody falls before then", "Wound it to %d%% health" % int(objective.wound)]
	var win: String = {"leader": "Defeat the leader", "survive": "Hold out for %d rounds" % int(objective.get("rounds", 0))}.get(objective.get("type", ""), "Defeat all enemies")
	return [win if fights == 1 else "Win all %d fights" % fights, "Nobody falls", "Win within %d rounds" % quick if fights == 1 else "Each fight within %d rounds" % quick]

static func build(b: CombatManager, par := 8, quick := 5) -> Dictionary:
	var mine := b.units.filter(func(u): return u.side == 0)
	var up := mine.filter(func(u): return u.alive())
	var sum := func(k: String) -> int: return mine.reduce(func(n, u): return n + int(u.tally[k]), 0)
	var left: int = up.reduce(func(n, u): return n + u.hp, 0)
	var full: int = mine.reduce(func(n, u): return n + u.max_hp, 0)
	var r := {"outcome": b.outcome, "why": b.reason, "rounds": b.round_n, "team": mine.size(), "alive": up.size(), "dealt": sum.call("dealt"), "taken": sum.call("taken"), "healed": sum.call("healed"), "shielded": sum.call("shielded"),
		"kills": b.units.filter(func(u): return u.side == 1 and not u.alive()).size(), "score": 0, "grade": "", "stars": 0, "aims": [], "got": [false, false, false], "par": par, "seed": b.seed_used, "boss_hp": b.units.filter(func(u): return u.side == 1 and u.rank == "boss").reduce(func(n, u): return maxi(n, u.max_hp), 1), "fighters": []}
	for u in mine: r.fighters.append({"id": u.id, "alive": u.alive(), "tally": u.tally.duplicate(), "hp": u.pct(), "energy": u.energy})
	if b.blade: # the spirit blade's work counts for the team
		r.dealt += int(b.blade.tally.dealt)
		r.blade = {"id": b.blade.id, "dealt": int(b.blade.tally.dealt), "healed": int(b.blade.tally.healed)}
	r.aims = aims(b.objective, quick)
	if b.outcome != "win": return r
	if b.objective.type == "fate": # judged by how they stood when they had held out
		r.alive = b.stood.ids.size()
		for f in r.fighters: f.alive = f.id in b.stood.ids
		r.got = [true, int(r.alive) == mine.size(), float(b.stood.boss) * 100.0 <= float(b.objective.wound)]
		r.stars = r.got.count(true)
		r.merge({"fate": true, "score": [65, 80, 92][r.stars - 1], "grade": ["B", "A", "S"][r.stars - 1]}, true)
		return r
	# 40 for winning, 25 survivors, 20 speed, 15 health left.
	r.score = int(40.0 + 25.0 * up.size() / mine.size() + 20.0 * clampf(1.0 - float(b.round_n - par) / par, 0.0, 1.0) + 15.0 * left / maxf(1.0, full))
	r.grade = "S" if r.score >= 92 else ("A" if r.score >= 80 else ("B" if r.score >= 65 else "C"))
	r.got = [true, up.size() == mine.size(), b.round_n <= quick]
	r.stars = r.got.count(true)
	return r
