extends Node
## Measures teamwork by playing it: for every pair, how much more a team does with both than the two add on their own.
## godot --headless res://tests/pairs.tscn
const SEEDS := 14
func power(ids: Array, whole := false) -> float:
	var sum := 0.0
	for sd in SEEDS:
		# Every team has the same plain tank and healer, so only the pair makes the difference. A missing partner is a plain swordsman.
		var team := []
		var rows := {0: 0, 1: 0, 2: 0}
		for id in (ids if whole else ["cairn", "suzune_plain"] + ids + ["blade", "blade"].slice(0, 2 - ids.size())):
			var h: Dictionary
			if id == "suzune_plain":
				h = Db.heroes.suzune.duplicate(true)
				h.passives = []
				h.skills = ["suzune_1", "suzune_2"]
				h.ai = [{"use": "suzune_2", "if": {"ally_hp_below": 0.75}}]
				h.id = id
			else:
				h = (Db.heroes[id] if Db.heroes.has(id) else Db.enemies[id]).duplicate(true)
				h.id = id
			if id in ["cairn", "blade"]: h.stats.hp *= 1.3
			var r: int = FormationManager.CLASS_ROW[h["class"]]
			h.merge({"lv": 10, "row": r, "slot": rows[r]}, true)
			rows[r] += 1
			team.append(h)
		var foes := []
		for f in [["cairn", 0, 0], ["blade", 0, 1], ["blade", 1, 1], ["chanter", 2, 0]]:
			var d := CombatManager.make_enemy(Db.enemies, f[0], 1, "", f[1], f[2])
			d.stats.hp = 60000.0
			for k in ["patk", "satk"]: d.stats[k] *= 2.6 if whole else 1.9 # hard enough that every team falls in the end
			foes.append(d)
		var b := CombatManager.new().setup({"team": team, "foes": foes, "seed": 100 + sd, "objective": {"type": "survive", "rounds": 25}}, Db.combat).run()
		for u in b.units: if u.side == 1: sum += u.tally.taken
	return log(sum / SEEDS)

## Whole teams of five with the same roles (1 vanguard, 2 assault, 2 support): does the adviser's favourite beat its least favourite?
## Each is fought against its own members' solo strength, so simply picking strong fighters earns nothing.
func teams(ids: Array, one: Dictionary) -> void:
	var by := {}
	for id in ids:
		var c: String = Db.heroes[id]["class"]
		by[c] = by.get(c, []) + [id]
	var all := []
	for v in by.vanguard:
		for a in by.assault.size():
			for a2 in range(a + 1, by.assault.size()):
				for c in by.support.size():
					for c2 in range(c + 1, by.support.size()):
						var t: Array = [v, by.assault[a], by.assault[a2], by.support[c], by.support[c2]]
						all.append([Synergy.total(t), t, t.reduce(func(n, x): return n + one[x], 0.0)])
	all.sort_custom(func(x, y): return x[0] > y[0])
	var res := []
	for part in [all.slice(0, 40), all.slice(-40)]:
		res.append([mean(part.map(func(x): return x[0])), mean(part.map(func(x): return x[2])), mean(part.map(func(x): return power(x[1], true)))])
	print("teams tested 40 + 40 of %d" % all.size())
	print("best matched : match score %.0f, members' solo strength %.2f, team result %.2f" % res[0])
	print("worst matched: match score %.0f, members' solo strength %.2f, team result %.2f" % res[1])
	print("RESULT  well matched teams do %+.0f%% in battle; their members alone are worth %+.0f%%" % [(exp(res[0][2] - res[1][2]) - 1) * 100, (exp((res[0][1] - res[1][1]) / 5.0) - 1) * 100])
	print("best: ", all[0][1], "  worst: ", all[-1][1])

func _ready() -> void:
	var ids: Array = Db.heroes.keys()
	var base := power([])
	var one := {}
	for a in ids: one[a] = power([a])
	if OS.get_environment("TEAMS") != "":
		teams(ids, one)
		get_tree().quit()
		return
	var rows := []
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			var gain: float = (exp(power([ids[i], ids[j]]) - one[ids[i]] - one[ids[j]] + base) - 1.0) * 100.0
			rows.append([gain, Synergy.score(ids[i], ids[j]), ids[i] + "+" + ids[j]])
	rows.sort_custom(func(x, y): return x[0] > y[0])
	print("alone: ", ids.map(func(a): return "%s %+d%%" % [a, int((exp(one[a] - base) - 1.0) * 100)]))
	for r in rows.slice(0, 14) + rows.slice(-10): print("%+6.1f%%  link %2d  %s" % r)
	# Roles matter on their own (an attacker likes any healer), so each pair is compared with others of the same two roles.
	var kinds := {}
	for r in rows:
		var ab: Array = r[2].split("+")
		var k: Array = [Db.heroes[ab[0]]["class"], Db.heroes[ab[1]]["class"]]
		k.sort()
		if not kinds.has(k): kinds[k] = []
		kinds[k].append(r)
	var hi := []
	var lo := []
	for k in kinds:
		var l: Array = kinds[k]
		var avg: float = l.reduce(func(n, r): return n + r[0], 0.0) / l.size()
		l.sort_custom(func(x, y): return x[1] > y[1])
		var third := maxi(2, l.size() / 3)
		var top := l.slice(0, third).map(func(r): return r[0] - avg)
		var low := l.slice(-third).map(func(r): return r[0] - avg)
		hi.append_array(top)
		lo.append_array(low)
		print("%-24s average %+5.0f%%   best linked %+5.0f   least linked %+5.0f" % ["/".join(k), avg, mean(top), mean(low)])
	print("RESULT  best linked third %+.1f points, least linked third %+.1f points" % [mean(hi), mean(lo)])
	if OS.get_environment("DUMP") != "":
		for r in rows: print("ROW %.1f %d %s" % r)
	get_tree().quit()

func mean(l: Array) -> float: return l.reduce(func(n, x): return n + x, 0.0) / maxi(1, l.size())
