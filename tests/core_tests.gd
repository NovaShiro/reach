extends Node
## Headless combat, save and balance checks: tests/t.sh  (numbers match the 22-point validation list)
var fails := 0
var checks := 0

func ok(c: bool, m: String) -> void:
	checks += 1
	if not c: fails += 1; print("FAIL  ", m)

func _ready() -> void:
	Save.root = "user://test_saves"
	for i in 3: Save.erase(i)
	var part := OS.get_environment("PART")
	if part != "balance":
		_scripts(); _data(); _initiative(); _formation(); _targets(); _life(); _statuses(); _numbers(); _passives(); _combos(); _ai(); _endings(); _replay(); _fuzz(); _saves(); _progress()
	if part != "rules": _balance()
	for i in 3: Save.erase(i)
	Game.slot = -1
	print("%d checks, %d failed" % [checks, fails])
	get_tree().quit(1 if fails else 0)

# ---- helpers ----
func dummy(id: String, row := 0, slot := 0, o := {}) -> Dictionary:
	var d := {"id": id, "name": id, "tone": "gale", "class": o.get("class", "assault"), "row": row, "slot": slot, "lv": 1, "rank": o.get("rank", ""), "skills": o.get("skills", ["claw"]), "passives": o.get("passives", []), "ai": o.get("ai", []), "phases": [], "weak": o.get("weak", []),
		"stats": {"hp": 1000, "patk": 100, "satk": 100, "pdef": 100, "sdef": 100, "spd": 100, "crit": 0, "critdmg": 150, "acc": 40, "eva": 0, "res": 10}}
	d.stats.merge(o.get("stats", {}), true)
	return d

func mk(a: Array, b: Array, o := {}) -> CombatManager:
	var c := {"team": a, "foes": b, "seed": 7}
	c.merge(o, true)
	return CombatManager.new().setup(c, Db.combat)

func hit(b: CombatManager, u: int, id: String) -> Array:
	var from := b.events.size()
	AbilityManager.execute(b, b.units[u], id)
	return b.events.slice(from)

func has_ev(ev: Array, t: String) -> bool: return ev.any(func(e): return e.t == t)
func who(b: CombatManager, u: int, target: Dictionary) -> Array: return TargetingManager.resolve(b, b.units[u], target).map(func(x): return x.idx)

# ---- data ----
func _scripts(dir := "res://src") -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"): ok((load(dir + "/" + f) as GDScript).can_instantiate(), "compiles: " + f)
	for d in DirAccess.get_directories_at(dir): _scripts(dir + "/" + d)

func _data() -> void:
	var cond_ok := func(c: Dictionary, label: String) -> void:
		var b := mk([dummy("a")], [dummy("b")])
		ok(typeof(Conditions.ok(b, b.units[0], c, b.units[1])) == TYPE_BOOL, label)
	for set_ in [Db.heroes, Db.enemies]:
		for id in set_:
			var d: Dictionary = set_[id]
			ok(d["class"] in FormationManager.CLASS_ROW, id + " class")
			ok(Db.sheets.has(id + "_sheet"), id + " art")
			ok(d.skills.filter(func(k): return Db.skills[k].kind == "basic").size() == 1, id + " has one basic")
			for k in d.skills: ok(Db.skills.has(k), id + " skill " + k)
			for p in d.passives: ok(Db.passives.has(p), id + " passive " + p)
			for r in d.ai:
				ok(r.use in d.skills, id + " ai uses own skill")
				cond_ok.call(r.get("if", {}), id + " ai condition")
			for s in ["hp", "patk", "satk", "pdef", "sdef", "spd", "crit", "critdmg", "acc", "eva", "res"]: ok(d.stats.has(s), id + " stat " + s)
	var cats := {}
	for k in Db.skills:
		var a: Dictionary = Db.skills[k]
		cats[a.category] = 1
		for e in a.effects:
			if e.do == "status": ok(Db.statuses.has(e.id), k + " status")
	for c in ["single", "multi", "row", "piercing", "defence", "heal", "buff", "debuff", "control", "special", "revive"]: ok(cats.has(c), "ability category in use: " + c)
	for id in Db.statuses: ok(ResourceLoader.exists("res://assets/icons/st_%s.webp" % id), "icon for " + id)
	for st in Db.stages:
		var used := {}
		for f in st.foes:
			ok(Db.enemies.has(f[0]) and not used.has([f[1], f[2]]), st.id + " foes")
			used[[f[1], f[2]]] = 1

# 1, 2
func _initiative() -> void:
	var b := mk([dummy("slow", 0, 0, {"stats": {"spd": 80}}), dummy("fast", 2, 0, {"stats": {"spd": 130}})], [dummy("mid", 1, 0, {"stats": {"spd": 100}})])
	ok(InitiativeManager.order(b) == [1, 2, 0], "1 faster acts first")
	StatusEffectManager.apply(b, b.units[2], b.units[1], {"id": "slow", "turns": 2}, true)
	ok(InitiativeManager.order(b)[0] == 2, "2 slow delays")
	StatusEffectManager.apply(b, b.units[0], b.units[0], {"id": "haste", "turns": 2}, true)
	ok(InitiativeManager.order(b)[0] == 0, "2 haste advances")
	b = mk([dummy("a", 1)], [dummy("b", 1)])
	b.round_n = 1
	var one := InitiativeManager.order(b)
	ok(one == InitiativeManager.order(b), "1 ties are stable")
	b.round_n = 2
	ok(InitiativeManager.order(b) != one, "1 tied sides alternate by round")

# 3, 4
func _formation() -> void:
	var e := {"type": "phys", "coef": 1.0}
	var ex := func(r1: int, c1: String, r2: int, c2: String) -> float:
		var b := mk([dummy("a", r1, 0, {"class": c1})], [dummy("b", r2, 0, {"class": c2})])
		return DamageCalculator.expected(b, b.units[0], b.units[1], e)
	ok(ex.call(1, "support", 1, "support") > ex.call(2, "assault", 1, "support") * 1.1, "3 assault row hits harder")
	ok(ex.call(2, "assault", 0, "support") < ex.call(2, "assault", 1, "support") * 0.9, "3 vanguard row takes less")
	ok(mk([dummy("v", 0, 0, {"class": "vanguard"})], [dummy("b")]).units[0].max_hp > mk([dummy("v", 1, 0, {"class": "vanguard"})], [dummy("b")]).units[0].max_hp, "3 matching class and row adds health")
	var s := mk([dummy("s", 2, 0, {"class": "support"})], [dummy("b")])
	ok(CharacterStats.mod(s, s.units[0], "heal") > 0.1 and CharacterStats.value(s, s.units[0], "spd") > 105, "3 support row bonus")
	var b2 := mk([dummy("a")], [dummy("f", 0, 0), dummy("r", 2, 0)])
	var wide := DamageCalculator.expected(b2, b2.units[0], b2.units[2], e, 1.0, true)
	b2.units[1].hp = 0
	ok(wide < DamageCalculator.expected(b2, b2.units[0], b2.units[2], e, 1.0, true) * 0.9, "4 front row covers the rear until it falls")
	Game.new_game(1)
	for h in ["daigo", "shiori", "akane", "rin"]: Game.add_hero(h)
	for h in Game.s.heroes: Game.s.heroes[h].lv = 9
	var rate := func(rows: Dictionary) -> float:
		Game.s.team = []
		var sl := {0: 0, 1: 0, 2: 0}
		for h in rows:
			Game.s.team.append({"id": h, "col": rows[h], "lane": sl[rows[h]]})
			sl[rows[h]] += 1
		var hp := 0.0
		for i in 25:
			var r := BattleResultManager.build(Game.combat({"foes": Db.stage("1-7").foes, "lv": 15}, {}, 50 + i).run())
			hp += r.score
		return hp / 25
	var good: float = rate.call({"daigo": 0, "akane": 0, "toma": 1, "suzune": 2, "shiori": 2})
	var bad: float = rate.call({"suzune": 0, "shiori": 0, "toma": 1, "akane": 2, "daigo": 2})
	print("formation score, sensible %.0f vs reversed %.0f" % [good, bad])
	ok(good > bad + 5, "4 formation changes results")

# 5, 6
func _targets() -> void:
	var b := mk([dummy("a", 1, 1)], [dummy("v1", 0, 0, {"stats": {"hp": 3000}}), dummy("v2", 0, 1), dummy("m", 1, 2, {"stats": {"patk": 300}}), dummy("s", 2, 0, {"class": "support", "stats": {"spd": 150, "hp": 400}})])
	var T := func(p: String, sh := "one", pi := false) -> Dictionary: return {"side": "enemy", "pick": p, "shape": sh, "pierce": pi}
	ok(who(b, 0, T.call("nearest")) == [2], "6 nearest in front row")
	ok(who(b, 0, T.call("weakest")) == [2], "6 weakest reachable is not the rear")
	ok(who(b, 0, T.call("weakest", "one", true)) == [4], "6 piercing reaches the weakest anywhere")
	ok(who(b, 0, T.call("strongest", "one", true)) == [3], "6 strongest")
	ok(who(b, 0, T.call("fastest", "one", true)) == [4] and who(b, 0, T.call("support", "one", true)) == [4] and who(b, 0, T.call("rear", "one", true)) == [4], "6 fastest, support, rear")
	var r := who(b, 0, T.call("nearest", "row"))
	r.sort()
	ok(r == [1, 2], "5 row attack hits the whole front row only")
	ok(who(b, 0, T.call("support", "row", true)) == [4], "5 piercing row hits the support row")
	var l := who(b, 0, T.call("rear", "lane", true))
	l.sort()
	ok(l == [1, 4], "5 file attack hits front to back")
	ok(who(b, 0, T.call("nearest", "all")).size() == 4, "6 all")
	b.units[1].status.taunt = {"turns": 2, "stacks": 1, "power": 0.0}
	ok(who(b, 0, T.call("weakest")) == [1], "6 taunt")
	b.units[1].hp = 0; b.units[2].hp = 0
	ok(who(b, 0, T.call("nearest")) == [3], "4 empty front row moves the front back")
	b.units[3].hp = 0; b.units[4].hp = 0
	ok(who(b, 0, T.call("nearest")).is_empty() and not AbilityManager.usable(b, b.units[0], "claw"), "6 no living target")

# 7, 8, 16
func _life() -> void:
	var b := mk([dummy("killer", 1, 0, {"stats": {"patk": 9000, "spd": 200}})], [dummy("x"), dummy("y", 0, 1)]).run()
	var dead := {}
	var bad := false
	for e in b.events:
		if e.t == "death": dead[e.dst] = 1
		if e.t in ["turn", "skill"] and dead.has(e.src): bad = true
		if e.t == "dmg" and dead.has(e.dst): bad = true
	ok(not bad and b.outcome == "win", "7 the dead neither act nor get hit")
	b = mk([dummy("h", 2, 0, {"skills": ["mote", "suzune_4"]}), dummy("d", 0)], [dummy("x")])
	b.units[1].hp = 0
	b.heal(b.units[0], b.units[1], 500)
	ok(b.units[1].hp == 0, "8 healing does not revive")
	StatusEffectManager.apply(b, b.units[0], b.units[1], {"id": "regen", "turns": 3}, true)
	ok(b.units[1].status.is_empty(), "8 no effects on the fallen")
	ok(AbilityManager.usable(b, b.units[0], "suzune_4"), "8 revive available")
	hit(b, 0, "suzune_4")
	ok(b.units[1].hp > 300 and b.units[1].hp < 400, "8 revive works")
	b.units[1].hp = 0
	ok(not AbilityManager.usable(b, b.units[0], "suzune_4"), "8 revive once per battle")

# 9, 10, 11
func _statuses() -> void:
	var b := mk([dummy("a")], [dummy("b", 0, 0, {"skills": ["claw", "wail"], "ai": [{"use": "wail"}]})])
	var a: Combatant = b.units[0]
	var t: Combatant = b.units[1]
	StatusEffectManager.apply(b, a, t, {"id": "stun", "turns": 1}, true)
	var n := b.events.size()
	b._turn(t)
	ok(has_ev(b.events.slice(n), "skip") and not has_ev(b.events.slice(n), "skill"), "10 stun skips the turn")
	ok(not t.has("stun") and t.has("steadfast"), "9 stun expires into steadfast")
	StatusEffectManager.apply(b, a, t, {"id": "freeze", "turns": 1})
	ok(not t.has("freeze"), "10 steadfast blocks chain control")
	t.status.clear()
	StatusEffectManager.apply(b, a, t, {"id": "silence", "turns": 2}, true)
	ok(CombatAI.choose(b, t) == "claw", "10 silence allows only basics")
	t.status.clear()
	ok(CombatAI.choose(b, t) == "wail", "14 rule used when free")
	StatusEffectManager.apply(b, a, t, {"id": "root", "turns": 1}, true)
	t.cd.wail = 3
	ok(CombatAI.choose(b, t) == "", "15 nothing usable gives a wait")
	n = b.events.size()
	b._turn(t)
	ok(has_ev(b.events.slice(n), "wait"), "15 waits instead of getting stuck")
	t.status.clear()
	for i in 5:
		StatusEffectManager.apply(b, a, t, {"id": "burn", "turns": 2}, true)
		StatusEffectManager.apply(b, a, t, {"id": "bleed", "turns": 3}, true)
	ok(t.status.burn.stacks == 2 and t.status.burn.turns == 2 and t.status.bleed.stacks == 3, "11 refresh and capped stacks")
	var hp := t.hp
	StatusEffectManager.tick(b, t)
	ok(t.hp == hp - 40 - 48, "9 burn 20 x2 + bleed 16 x3")
	for i in 3: StatusEffectManager.expire(b, t)
	ok(t.status.is_empty(), "9 all expire")
	StatusEffectManager.give_shield(b, t, t, 100)
	hp = t.hp
	b.hurt(a, t, 60)
	ok(t.hp == hp and t.shield() == 40, "9 shield absorbs")
	b.hurt(a, t, 60)
	ok(t.hp == hp - 20 and not t.has("shield"), "9 shield breaks")
	a.status.clear()
	var before := CharacterStats.value(b, a, "patk")
	StatusEffectManager.apply(b, a, a, {"id": "atk_up", "turns": 2}, true)
	StatusEffectManager.apply(b, a, a, {"id": "atk_up", "turns": 2}, true)
	ok(is_equal_approx(CharacterStats.value(b, a, "patk") - before, 25.0), "11 same buff does not add up")
	a.hp = 500
	StatusEffectManager.apply(b, t, a, {"id": "poison", "turns": 3}, true)
	b.heal(a, a, 100)
	ok(a.hp == 575, "9 poison weakens healing")
	b = mk([dummy("a")], [dummy("k", 0, 0, {"rank": "boss"})])
	ok(StatusEffectManager.chance(b, b.units[0], b.units[1], "stun", 100) < 40, "10 bosses resist control")
	b.units[1].resolve = 1
	hit(b, 0, "claw")
	ok(b.units[1].broken and b.units[1].has("stun"), "10 break stuns even bosses")
	b._turn(b.units[1])
	ok(not b.units[1].broken and b.units[1].resolve == 12, "9 resolve recovers")
	b.units[1].status.charge = {"turns": 2, "stacks": 1, "power": 0.0}
	hit(b, 0, "daigo_u")
	ok(not b.units[1].has("charge"), "10 interrupt")

# 12 and formula sanity
func _numbers() -> void:
	var b := mk([dummy("a", 2, 0, {"class": "assault", "stats": {"crit": 100}})], [dummy("b", 1, 0)])
	var e := {"type": "phys", "coef": 1.0}
	var x := DamageCalculator.expected(b, b.units[0], b.units[1], e)
	ok(absf(x - 95.0) < 0.01, "12 plain hit 100 atk vs 100 def = 95, got %.2f" % x)
	var lo := INF
	var hi := 0.0
	for i in 200:
		var r := DamageCalculator.roll(b, b.units[0], b.units[1], e, 1.0, false, false)
		ok(r.crit, "12 100% crit")
		lo = minf(lo, r.amount); hi = maxf(hi, r.amount)
	ok(lo >= int(95 * 1.5 * 0.96) and hi <= 95 * 1.5 * 1.04 + 1, "12 crit multiplier and variance bounds")
	b.units[1].stats.sdef = 400
	ok(is_equal_approx(DamageCalculator.expected(b, b.units[0], b.units[1], e), x), "12 spirit defence does not affect physical")
	ok(DamageCalculator.expected(b, b.units[0], b.units[1], {"type": "spirit", "coef": 1.0}) < x * 0.5, "12 but does affect spiritual")
	for lv in [1, 20, 40]: # blows to defeat an equal should not drift with level
		var h: Dictionary = CombatManager.make_enemy(Db.enemies, "blade", lv, "", 1, 0)
		var c := mk([h], [h.duplicate(true)])
		var blows := c.units[1].max_hp / DamageCalculator.expected(c, c.units[0], c.units[1], e)
		ok(blows > 3.5 and blows < 9.0, "12 level %d sane, %.1f blows" % [lv, blows])
	ok(DamageCalculator.hit_chance(b, b.units[0], b.units[1]) == 1.0, "accuracy cap")
	b.units[1].stats.eva = 500
	ok(DamageCalculator.hit_chance(b, b.units[0], b.units[1]) == 0.6, "evasion cap")

# rows, combos and the states added in 0.5.0
func _combos() -> void:
	var b := mk([dummy("a", 0), dummy("b", 1), dummy("c", 2)], [dummy("x", 0), dummy("y", 1), dummy("z", 2)])
	var u: Combatant = b.units[0]
	var x: Combatant = b.units[3]
	var ids := func(e: Dictionary) -> Array: return AbilityManager.group(b, u, e, [x]).map(func(t): return t.idx)
	ok(ids.call({"to": "row1"}) == [1] and ids.call({"to": "others"}) == [1, 2] and ids.call({"to": "foe_row2"}) == [5] and ids.call({}) == [3], "groups pick the right fighters")
	ok(ids.call({"to": "allies", "tones": ["ember"]}).is_empty() and ids.call({"to": "allies", "tones": ["gale"]}).size() == 3, "tones narrow a group")
	ok(who(b, 0, {"side": "enemy", "pick": "row1", "shape": "row", "pierce": true}) == [4], "aims at the Assault row")
	b.units[4].hp = 0
	ok(who(b, 0, {"side": "enemy", "pick": "row1", "shape": "row", "pierce": true}).size() == 1, "an empty row falls back to a neighbour")
	var give := func(t: Combatant, id: String, n := 2) -> void: StatusEffectManager.apply(b, u, t, {"id": id, "turns": n}, true)
	give.call(x, "wither")
	x.hp = 500
	b.heal(b.units[5], x, 100)
	ok(x.hp == 500, "Withered cannot be healed")
	give.call(x, "hollow")
	b.energy(x, 30)
	ok(x.energy == 0, "Hollow gains no Resonance")
	give.call(x, "dodge")
	b.strike(u, x, {"type": "phys", "coef": 1.0}, 1.0, false, false, false)
	ok(x.hp == 500 and not x.has("dodge"), "Afterimage avoids one attack")
	give.call(x, "blaze")
	AbilityManager.effect(b, u, {}, "", {"do": "dispel", "count": 9}, [x])
	ok(x.has("blaze"), "Blazing Heart cannot be stripped")
	give.call(x, "clear")
	ok(not StatusEffectManager.apply(b, u, x, {"id": "chaos", "turns": 1, "chance": 100}), "Clear Mind stops Bewildered")
	give.call(x, "burn"); give.call(x, "burn")
	AbilityManager.effect(b, u, {}, "", {"do": "burst", "id": "burn", "coef": 1.0, "type": "phys"}, [x])
	ok(not x.has("burn") and x.hp < 330, "setting off Burn uses it up and counts both stacks")
	x.hp = 1000
	x.status.clear()
	give.call(x, "toll", 1)
	StatusEffectManager.expire(b, x)
	ok(x.hp == 1000 - int(CharacterStats.value(b, u, "patk") * 1.7), "Death Toll strikes when it runs out")
	var hurt_friend := false
	for i in 30:
		var c := mk([dummy("a")], [dummy("x", 0), dummy("y", 0, 1)], {"seed": i + 1})
		StatusEffectManager.apply(c, c.units[0], c.units[1], {"id": "chaos", "turns": 1}, true)
		c._turn(c.units[1])
		if c.units[2].hp < 1000: hurt_friend = true
	ok(hurt_friend, "Bewildered fighters hit friends too")
	b = mk([dummy("t", 1, 0, {"skills": ["claw", "toma_2"]}), dummy("h", 1, 1, {"passives": ["homurei_team"]})], [dummy("x", 0, 0, {"stats": {"hp": 9000, "res": -90}})])
	b.units[1].energy = 0
	for i in 4: hit(b, 0, "toma_2")
	ok(b.units[1].energy > 40, "Homurei answers an ally's Burn")
	ok(FormationManager.bonds(Db.synergies, [{"id": "a", "row": 0, "tone": "ember"}, {"id": "b", "row": 0, "tone": "ember"}, {"id": "c", "row": 0, "tone": "ember"}]).any(func(s): return s.id == "choir"), "three of one tone bond")
	ok(Synergy.score("homurei", "toma") > Synergy.score("homurei", "shiori") and Synergy.score("toma", "homurei") == Synergy.score("homurei", "toma"), "adviser knows the fire pair")
	for id in Db.heroes: ok(Synergy.partners(id, Db.heroes.keys()).size() >= 3, id + " has partners")

# 13
func _passives() -> void:
	var b := mk([dummy("a", 1, 0, {"passives": ["desperate"]})], [dummy("b")])
	var u: Combatant = b.units[0]
	ok(CharacterStats.mod(b, u, "deal") < 0.13, "13 inactive above half")
	u.hp = 300
	ok(CharacterStats.mod(b, u, "deal") > 0.36, "13 active below half")
	b = mk([dummy("s", 2, 0, {"passives": ["small_bell"]}), dummy("m")], [dummy("b")])
	ok(is_equal_approx(CharacterStats.mod(b, b.units[1], "healed"), 0.1), "13 team aura")
	b.units[0].hp = 0
	ok(is_zero_approx(CharacterStats.mod(b, b.units[1], "healed")), "13 aura ends with its owner")
	b = mk([dummy("g", 0, 0, {"passives": ["interpose"]}), dummy("r", 2)], [dummy("b", 0, 0, {"skills": ["claw", "ambush"]})])
	var n := 0
	for i in 200: if PassiveAbilityManager.intercept(b, b.units[1]).idx == 0: n += 1
	ok(n > 45 and n < 95, "13 interpose about 35%%, got %d/200" % n)
	b = mk([dummy("toma", 1), dummy("akane", 0)], [dummy("b")])
	var solo := mk([dummy("toma", 1), dummy("other", 0)], [dummy("b")])
	ok(CharacterStats.value(b, b.units[0], "patk") > CharacterStats.value(solo, solo.units[0], "patk") + 10, "13 bond needs both")
	b = mk([dummy("k", 1, 0, {"passives": ["resonant_edge"], "stats": {"patk": 9000}})], [dummy("x"), dummy("y", 0, 1)])
	b.units[0].energy = 0
	hit(b, 0, "claw")
	ok(b.units[0].energy == 55 and b.units[0].has("crit_up"), "13 on-kill reaction")

# 14
func _ai() -> void:
	var hero := func(id: String, row: int) -> Dictionary:
		var h: Dictionary = Db.heroes[id].duplicate(true)
		h.merge({"id": id, "lv": 1, "row": row, "slot": 0}, true)
		return h
	var b := mk([hero.call("suzune", 2), hero.call("daigo", 0)], [dummy("b"), dummy("c", 0, 1)])
	ok(CombatAI.choose(b, b.units[0]) == "suzune_1", "14 healer attacks when all healthy")
	b.units[1].hp /= 2
	ok(CombatAI.choose(b, b.units[0]) == "suzune_2", "14 healer heals the hurt")
	b.units[0].cd.suzune_2 = 1
	ok(CombatAI.choose(b, b.units[0]) == "suzune_1", "15 falls back while on cooldown")
	b.units[1].hp = 0
	ok(CombatAI.choose(b, b.units[0]) == "suzune_4", "14 healer revives")
	b.units[1].hp = 900
	ok(CombatAI.choose(b, b.units[1]) == "daigo_2", "14 guardian taunts first")
	b.units[1].energy = 100
	b.units[2].status.charge = {"turns": 2, "stacks": 1, "power": 0.0}
	ok(CombatAI.choose(b, b.units[1]) == "daigo_u", "14 guardian interrupts a charge")

# 16, 19, 20
func _endings() -> void:
	var wall := {"stats": {"hp": 90000, "patk": 1, "pdef": 9000}}
	var b := mk([dummy("a", 0, 0, wall)], [dummy("b", 0, 0, wall)]).run()
	ok(b.outcome == "draw" and b.round_n == CombatManager.MAX_ROUNDS + 1, "16 stalemate ends in a draw")
	b = mk([dummy("a", 0, 0, wall)], [dummy("b")], {"objective": {"type": "survive", "rounds": 6}}).run()
	ok(b.outcome == "win" and b.round_n <= 6, "16 survive objective")
	b = mk([dummy("a", 0, 0, {"stats": {"patk": 9000}})], [dummy("k", 0, 0, {"rank": "boss"}), dummy("m", 0, 2)], {"objective": {"type": "leader"}})
	hit(b, 0, "claw")
	ok(b.finished() and b.outcome == "win" and b.living(1).size() == 1, "16 leader objective")
	for sizes in [[1, 5], [5, 1], [2, 3], [3, 9]]:
		var t := []
		var f := []
		for i in sizes[0]: t.append(dummy("t%d" % i, i % 3, i / 3))
		for i in sizes[1]: f.append(dummy("f%d" % i, 2 - i % 3, i / 3))
		ok(mk(t, f).run().outcome in ["win", "lose", "draw"], "20 %d against %d" % sizes)
	ok(mk([dummy("only", 2, 2)], [dummy("rear", 2, 0)]).run().outcome != "", "19 only rear rows filled")

# 18
func _replay() -> void:
	_shrine()
	Game.new_game(1)
	for h in ["daigo", "shiori", "akane", "rin"]: Game.add_hero(h)
	var f := {"foes": Db.stage("1-5").foes, "lv": 5}
	var a := Game.combat(f, {}, 99).run()
	var b := Game.combat(f, {}, 99).run()
	ok(JSON.stringify(a.events) == JSON.stringify(b.events), "18 same seed, same battle, whatever the screen does")
	ok(JSON.stringify(a.events) != JSON.stringify(Game.combat(f, {}, 100).run().events), "18 other seed, other battle")
	# The recorded snapshots must agree with the final state, since the screen only sees those.
	var last := {}
	for e in a.events: if e.has("dst"): last[e.dst] = e.s.hp
	ok(a.units.all(func(u): return int(last.get(u.idx, u.hp)) == u.hp), "18 replay ends at the true health")

func _shrine() -> void:
	Game.new_game(1)
	ok(Game.prayers() == 1, "a new game has one prayer")
	ok(Game.call_god("hagane") == "" and Game.s.heroes.has("hagane") and Game.prayers() == 0, "a prayer calls the chosen god")
	ok(Game.call_god("hagane") != "" and Game.call_god("senrei") != "" and not Game.s.heroes.has("senrei"), "no prayer, no god; never twice")
	Game.s.erase("gods_gift") # as written by an older version
	Game.s.heroes.erase("hagane")
	var line_up := func() -> Array: return Game.s.team.map(func(t): return [t.id, int(t.col), int(t.lane)])
	var team: Array = line_up.call()
	Game.save()
	ok(Game.load_game(1) and Game.s.heroes.size() == 12, "an older save is given all ten gods, now %d fighters" % Game.s.heroes.size())
	ok(line_up.call() == team, "and its team is untouched")
	Game.new_game(1)
	Game.save()
	ok(Game.load_game(1) and Game.s.heroes.size() == 2, "a new game is not")
	Game.call_god("hagane")
	Game.s.cleared["1-1"] = 3
	ok(Game.prayers() == 1 and Game.call_god("senrei") == "", "clearing a stage earns one")
	for id in Db.heroes:
		var h: Dictionary = Db.heroes[id]
		ok(int(h.rarity) in UI.RARITY and Db.sheets.has(id + "_sheet") and FileAccess.file_exists("res://assets/units/%s_full.webp.import" % id), "%s has a rank and art" % id)
		for r in h.ai: ok(h.skills.has(r.use), "%s only plans moves it knows" % id)
		for k in h.skills: ok(FileAccess.file_exists("res://assets/icons/sk_%s.webp.import" % k), "%s has an icon" % k)

## Random teams, rows, levels and enemies, looking for illegal states and endless fights.
func _fuzz() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 11
	var t0 := Time.get_ticks_msec()
	var worst := 0
	for i in 250:
		var sides := []
		for side in 2:
			var l := []
			var cells := range(9)
			for n in r.randi_range(1, 5 if side == 0 else 6):
				var c: int = cells.pop_at(r.randi() % cells.size())
				var pool: Array = Db.heroes.keys() if r.randf() < 0.5 else Db.enemies.keys()
				var id: String = pool[r.randi() % pool.size()]
				var src: Dictionary = Db.heroes if Db.heroes.has(id) else Db.enemies
				l.append(CombatManager.make_enemy(src, id, r.randi_range(1, 40), ["", "", "elite", "boss"][r.randi() % 4], c / 3, c % 3, Db.tune))
			sides.append(l)
		var b := mk(sides[0], sides[1], {"seed": i + 1}).run()
		worst = maxi(worst, b.events.size())
		var dead := {}
		var legal := b.outcome != "" and b.events.size() < CombatManager.MAX_EVENTS
		for e in b.events:
			if e.t == "death": dead[e.dst] = 1
			if e.t == "revive": dead.erase(e.dst)
			if e.t == "skill" and (dead.has(e.src) or (e.targets.any(func(x): return dead.has(x)) and Db.skills[e.id].category != "revive")): legal = false
			if e.has("s") and (e.s.hp < 0 or e.s.hp > b.units[e.dst].max_hp or e.s.energy > 100): legal = false
		ok(legal, "16 random battle seed %d is legal and ends" % (i + 1))
	var ms := Time.get_ticks_msec() - t0
	print("250 random battles, %.1f ms each, longest %d events" % [ms / 250.0, worst])

# 21
func _saves() -> void:
	Game.new_game(0)
	var it := Game.add_item("katana", 2, 5)
	Game.equip("toma", int(it.uid))
	Game.s.coins = 777
	var st := Game.stats("toma")
	ok(Game.save(), "21 save")
	Game.s.coins = 888; Game.save()
	ok(Game.load_game(0) and int(Game.s.coins) == 888 and Game.stats("toma") == st, "21 stats and gear survive reload")
	var f := FileAccess.open(Save.path(0), FileAccess.WRITE); f.store_string("{garbage"); f.close()
	ok(Game.load_game(0) and int(Game.s.coins) == 777, "21 damaged save falls back to backup")
	var old := {"coins": 5, "heroes": {"suzune": {"lv": 3, "exp": 0, "skills": {"suzune_1": 2}}}, "settings": {"auto": false}}
	var up := Save.migrate(old, 1)
	ok(up.heroes.suzune.skills.suzune_1 == 2 and up.heroes.suzune.skills.suzune_4 == 1 and up.heroes.suzune.gear == {} and up.bag == [] and up.settings.auto, "21 old saves upgrade")

# 17
func _progress() -> void:
	Game.new_game(1)
	var win := {"grade": "S", "stars": 3}
	var run := Game.story_run("1-1")
	var c: int = Game.s.coins
	var want := Game.rewards(run, "S")
	var r := Game.finish(run, win)
	ok(int(Game.s.coins) == c + want.coins and r.first and r.items.size() == 1 and Game.unlocked("1-2"), "17 first clear pays once with an item")
	ok(Game.rewards(run, "S").coins < want.coins and Game.rewards(run, "C").coins < Game.rewards(run, "S").coins, "17 repeats and low grades pay less")
	r = Game.finish(Game.story_run("1-2"), win)
	ok(r.get("join", "") == "daigo" and Game.at(0, 0) + Game.at(0, 1) + Game.at(0, 2) == "daigo", "17 Daigo joins in the Vanguard")
	c = Game.s.coins
	r = Game.finish(Game.training_run(0, 5), win)
	ok(int(Game.s.coins) == c and r.items.is_empty(), "17 training pays nothing")
	ok(Game.rewards(Game.survival_run(), "S", 10).coins > Game.rewards(Game.survival_run(), "S", 5).coins * 2, "17 survival pays by wave")
	var it := Game.add_item("plate", 1, 4)
	Game.equip("toma", int(it.uid)); Game.equip("daigo", int(it.uid))
	ok(not Game.s.heroes.toma.gear.has("armour") and Game.wearer(int(it.uid)) == "daigo", "one wearer per item")
	var d: int = Game.stats("daigo").pdef
	Game.s.coins = 9999
	ok(Game.enhance(int(it.uid)) == "" and Game.stats("daigo").pdef > d, "enhancing helps")
	Game.sell(int(it.uid))
	ok(Game.s.heroes.daigo.gear.is_empty(), "sold gear is taken off")
	Game.best_gear("toma")
	Game.s.coins = 0; ok(Game.upgrade_skill("toma", "toma_1") != "", "no coins, no upgrade")
	while Game.s.team.size() > 1: Game.remove(Game.s.team[0].id)
	ok(Game.remove(Game.s.team[0].id) != "", "team never empty")

func series(f: Dictionary, n: int, par: int) -> Array:
	var w := 0; var rd := 0; var al := 0; var sc := 0
	for i in n:
		var r := BattleResultManager.build(Game.combat(f, {}, 100 + i).run(), par)
		w += int(r.outcome == "win"); rd += r.rounds; al += r.alive; sc += r.score
	return [w * 100 / n, float(rd) / n, float(al) / n, sc / n]

## Plays a multi-fight run with carried health. Returns the fights won.
func _climb(run: Dictionary, sd: int) -> int:
	var carry := {}
	for i in 60:
		var f := Game.fight(run, i)
		if f.is_empty(): return i
		var r := BattleResultManager.build(Game.combat(f, carry, 900 + sd * 61 + i).run())
		if r.outcome != "win": return i
		carry = {}
		for x in r.fighters: carry[x.id] = {"hp": minf(1.0, float(x.hp) + float(run.recover)), "energy": x.energy}
	return 60

func _balance() -> void:
	seed(4)
	Game.new_game(1)
	print("stage  win%  rounds  alive/team  score  team lv vs enemy   (each stage cleared once, no upgrades | best gear on)")
	for st in Db.stages:
		var run := Game.story_run(st.id)
		var geared := series(run.fights[0], 40, int(st.par))
		var keep := {}
		for h in Game.s.heroes: keep[h] = Game.s.heroes[h].gear; Game.s.heroes[h].gear = {}
		var bare := series(run.fights[0], 40, int(st.par))
		for h in keep: Game.s.heroes[h].gear = keep[h]
		print("%s   %3d   %4.1f   %.1f/%d   %3d   %d vs %d   | %3d" % [st.id, bare[0], bare[1], bare[2], Game.s.team.size(), bare[3], int(Game.s.heroes.toma.lv), int(st.lv), geared[0]])
		Game.finish(run, {"grade": "A", "stars": 3})
		for h in Game.s.heroes: Game.best_gear(h)
	# Dungeons at the team level where they open and a little later, survival at several levels; best gear on.
	Game.recommend()
	var set_lv := func(lv: int): for h in Game.s.heroes: Game.s.heroes[h].lv = lv
	var bump := int(OS.get_environment("BUMP")) # for trying other dungeon levels
	for d in Db.modes.dungeons:
		var t := "%s:" % d.id
		for lv in ([5, 7, 9, 12] if d.id == "crypt" else [8, 10, 12, 15]):
			set_lv.call(lv)
			var wins := 0
			for i in 20:
				var run := Game.dungeon_run(d.id).duplicate(true)
				for f in run.fights: f.lv = int(f.lv) + bump
				wins += int(_climb(run, i) >= run.fights.size())
			t += "  lv %d %d%%" % [lv, wins * 5]
		print(t)
	var t2 := "survival waves:"
	for lv in [6, 10, 14, 20]:
		set_lv.call(lv)
		var waves := 0
		for i in 6: waves += _climb(Game.survival_run(), i)
		t2 += "  lv %d %.1f" % [lv, waves / 6.0]
	print(t2)
	set_lv.call(10)
	# Which fives beat the last boss? No single line-up should be the only answer.
	var ids: Array = Game.s.heroes.keys()
	for out in ids:
		Game.s.team = []
		for h in ids: if h != out: Game._place(h)
		var a := series(Game.story_run("1-7").fights[0], 25, 8)
		var b := series(Game.story_run("1-8").fights[0], 25, 10)
		print("without %-7s 1-7 %3d%%  1-8 %3d%%" % [out, a[0], b[0]])
