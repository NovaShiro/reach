class_name BattleResultManager
## Sums up a finished battle: totals, rating and stars.

static func build(b: CombatManager, par := 8) -> Dictionary:
	var mine := b.units.filter(func(u): return u.side == 0)
	var up := mine.filter(func(u): return u.alive())
	var sum := func(k: String) -> int: return mine.reduce(func(n, u): return n + int(u.tally[k]), 0)
	var left: int = up.reduce(func(n, u): return n + u.hp, 0)
	var full: int = mine.reduce(func(n, u): return n + u.max_hp, 0)
	var r := {"outcome": b.outcome, "why": b.reason, "rounds": b.round_n, "team": mine.size(), "alive": up.size(), "dealt": sum.call("dealt"), "taken": sum.call("taken"), "healed": sum.call("healed"), "shielded": sum.call("shielded"),
		"kills": b.units.filter(func(u): return u.side == 1 and not u.alive()).size(), "score": 0, "grade": "", "stars": 0, "par": par, "seed": b.seed_used, "boss_hp": b.units.filter(func(u): return u.side == 1 and u.rank == "boss").reduce(func(n, u): return maxi(n, u.max_hp), 1), "fighters": []}
	for u in mine: r.fighters.append({"id": u.id, "alive": u.alive(), "tally": u.tally.duplicate(), "hp": u.pct(), "energy": u.energy})
	if b.blade: # the spirit blade's work counts for the team
		r.dealt += int(b.blade.tally.dealt)
		r.blade = {"id": b.blade.id, "dealt": int(b.blade.tally.dealt), "healed": int(b.blade.tally.healed)}
	if b.outcome != "win": return r
	if b.objective.type == "fate": # there was nothing to win
		r.merge({"fate": true, "score": 80, "grade": "A", "stars": 3}, true)
		return r
	# 40 for winning, 25 survivors, 20 speed, 15 health left.
	r.score = int(40.0 + 25.0 * up.size() / mine.size() + 20.0 * clampf(1.0 - float(b.round_n - par) / par, 0.0, 1.0) + 15.0 * left / maxf(1.0, full))
	r.grade = "S" if r.score >= 92 else ("A" if r.score >= 80 else ("B" if r.score >= 65 else "C"))
	r.stars = 1 + int(up.size() == mine.size()) + int(b.round_n <= par)
	return r
