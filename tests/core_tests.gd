extends Node
## Headless combat, save and balance checks: tests/t.sh  (numbers match the 22-point validation list)
var fails := 0
var checks := 0

func ok(c: bool, m: String) -> void:
	checks += 1
	if not c: fails += 1; print("FAIL  ", m)

func _ready() -> void:
	Save.root = "user://test_saves"
	var fx: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures.json")) # abilities only the tests use
	Db.skills.merge(fx.skills)
	Db.passives.merge(fx.passives)
	for i in 3: Save.erase(i)
	var part := OS.get_environment("PART")
	if part == "word": # how teams of five spread on the teamwork scale
		seed(3)
		var v := []
		for i in 1500:
			var t: Array = Db.heroes.keys()
			t.shuffle()
			v.append(Synergy.total(t.slice(0, 5)) / 10.0)
		v.sort()
		print("50%% %.1f  75%% %.1f  90%% %.1f  98%% %.1f  top %.1f" % [v[750], v[1125], v[1350], v[1470], v[-1]])
		get_tree().quit()
		return
	if part == "top":
		_tower_top()
		get_tree().quit()
		return
	if part == "quick": # how many rounds the fights of a chapter take: STATES=folder CH=n
		_rounds()
		get_tree().quit()
		return
	if part == "tower":
		_tower_climb()
		get_tree().quit()
		return
	if part.begins_with("info"): _info(int(part.trim_prefix("info"))) # the slow one, in two halves side by side: info0 and info1
	elif part != "balance":
		_scripts(); _data(); _initiative(); _formation(); _targets(); _life(); _statuses(); _numbers(); _passives(); _many(); _combos(); _ai(); _endings(); _replay(); _new_story(); _fuzz(); _saves(); _strength(); _marks(); _events(); _vanguard(); _reborn(); _spirits(); _quests(); _progress()
	if part in ["", "balance"]: _balance()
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
			ok(Db.sheets.has(Db.look(id) + "_sheet"), id + " art")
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
			var r := BattleResultManager.build(Game.combat({"foes": Db.stage("1-7").foes, "lv": 11}, {}, 50 + i).run())
			hp += r.score
		return hp / 25
	var good: float = rate.call({"daigo": 0, "akane": 1, "toma": 1, "suzune": 2, "shiori": 2})
	var bad: float = rate.call({"suzune": 0, "shiori": 1, "toma": 1, "akane": 2, "daigo": 2})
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
	b = mk([dummy("h", 2, 0, {"skills": ["mote", "t_suzune_4"]}), dummy("d", 0)], [dummy("x")])
	b.units[1].hp = 0
	b.heal(b.units[0], b.units[1], 500)
	ok(b.units[1].hp == 0, "8 healing does not revive")
	StatusEffectManager.apply(b, b.units[0], b.units[1], {"id": "regen", "turns": 3}, true)
	ok(b.units[1].status.is_empty(), "8 no effects on the fallen")
	ok(AbilityManager.usable(b, b.units[0], "t_suzune_4"), "8 revive available")
	hit(b, 0, "t_suzune_4")
	ok(b.units[1].hp > 300 and b.units[1].hp < 400, "8 revive works")
	b.units[1].hp = 0
	ok(not AbilityManager.usable(b, b.units[0], "t_suzune_4"), "8 revive once per battle")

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
	hit(b, 0, "t_daigo_u")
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
	b = mk([dummy("a", 0)], [dummy("x", 0), dummy("y", 1), dummy("z", 2)])
	for i in [1, 2]: StatusEffectManager.apply(b, b.units[0], b.units[i], {"id": "sewn", "turns": 2}, true)
	b.strike(b.units[0], b.units[1], {"type": "phys", "coef": 1.0}, 1.0, false, false, false)
	var lost: int = 1000 - b.units[1].hp
	ok(lost > 3 and b.units[2].hp == 1000 - int(lost * 0.3) and b.units[3].hp == 1000, "pain runs down the thread to whoever is Sewn Together")
	b.units[2].status.clear()
	b.strike(b.units[0], b.units[1], {"type": "phys", "coef": 1.0}, 1.0, false, false, false)
	ok(b.units[2].hp == 1000 - int(lost * 0.3), "a cut thread carries nothing")
	# a beam: one attack in six pieces
	var whole := 0
	var parts := 0
	for i in 40:
		for beam in [false, true]:
			var c := mk([dummy("a")], [dummy("x", 0, 0, {"stats": {"hp": 90000}}), dummy("y", 0, 1, {"stats": {"hp": 90000}})], {"seed": i + 1})
			var ray := {"do": "damage", "type": "spirit", "coef": 1.8 / (6 if beam else 1)}
			if beam: ray.merge({"hits": 6, "beam": true})
			AbilityManager.effect(c, c.units[0], {}, "", ray, [c.units[1], c.units[2]])
			var lost_: int = 90000 - c.units[1].hp
			if beam: parts += lost_
			else: whole += lost_
			if beam and i == 0:
				ok(c.events.filter(func(q): return q.t in ["dmg", "miss"]).map(func(q): return q.dst).slice(0, 4) == [1, 2, 1, 2], "a beam strikes everyone, then everyone again")
				ok(c.units[1].energy == 8 or c.units[1].energy == int(8 * maxf(0.2, 1.0 + CharacterStats.mod(c, c.units[1], "energy_gain"))), "being in a beam counts as being struck once")
	ok(absf(parts / float(whole) - 1.0) < 0.12, "a beam does the same damage in all: %d and %d" % [parts, whole])
	var kept := mk([dummy("a", 0, 0, {"stats": {"satk": 9000}})], [dummy("x")])
	StatusEffectManager.apply(kept, kept.units[0], kept.units[1], {"id": "dodge", "turns": 2}, true)
	AbilityManager.effect(kept, kept.units[0], {}, "", {"do": "damage", "type": "spirit", "coef": 0.001, "hits": 6, "beam": true}, [kept.units[1]])
	ok(kept.units[1].hp < 1000 and not kept.units[1].has("dodge"), "an image slips past one hit of a beam, not all of it")
	kept = mk([dummy("a", 0, 0, {"stats": {"satk": 9000, "acc": 200}})], [dummy("x"), dummy("y", 1)])
	kept.db = kept.db.duplicate()
	kept.db.passives = kept.db.passives.duplicate()
	kept.db.passives._last = {"name": "", "when": "endure", "pct": 30}
	kept.units[1].passives.append("_last")
	AbilityManager.effect(kept, kept.units[0], {}, "", {"do": "damage", "type": "spirit", "coef": 9.0, "hits": 6, "beam": true}, [kept.units[1]])
	ok(kept.units[1].alive() and kept.units[1].hp == 300, "whoever survives a killing blow is not finished off by the same beam: %d" % kept.units[1].hp)
	var hurt_friend := false
	for i in 30:
		var c := mk([dummy("a")], [dummy("x", 0), dummy("y", 0, 1)], {"seed": i + 1})
		StatusEffectManager.apply(c, c.units[0], c.units[1], {"id": "chaos", "turns": 1}, true)
		c._turn(c.units[1])
		if c.units[2].hp < 1000: hurt_friend = true
	ok(hurt_friend, "Bewildered fighters hit friends too")
	b = mk([dummy("t", 1, 0, {"skills": ["claw", "t_toma_2"]}), dummy("h", 1, 1, {"passives": ["t_homurei_team"]})], [dummy("x", 0, 0, {"stats": {"hp": 9000, "res": -90}})])
	b.units[1].energy = 0
	for i in 4: hit(b, 0, "t_toma_2")
	ok(b.units[1].energy > 40, "Homurei answers an ally's Burn")
	var mix := func(l: Array) -> Array: return FormationManager.bonds(Db.synergies, l.map(func(t): return {"id": t, "row": 0, "tone": t})).map(func(x): return x.id)
	ok(mix.call(["ember", "ember", "omni"]).has("choir"), "Omni counts as the third of one element")
	ok(not mix.call(["ember", "omni"]).has("accord") and mix.call(["ember", "tide", "omni"]).has("accord") and not mix.call(["ember", "tide", "gale", "stone"]).has("accord"), "the Accord needs an Omni fighter and two elements")
	ok(mix.call(["ember", "tide", "gale", "stone", "omni"]).has("accord2") and not mix.call(["ember", "tide", "gale", "omni"]).has("accord2"), "the Great Accord needs four")
	var om := mk([dummy("a")], [dummy("x"), dummy("y", 1, 0, {"weak": ["dusk"]})])
	om.units[0].tone = "omni"
	ok(DamageCalculator.tone(om.units[0], om.units[1]) == 1.0 and DamageCalculator.tone(om.units[0], om.units[2]) == 1.3 and DamageCalculator.tone(om.units[1], om.units[0]) == 1.0, "Omni finds every weak point and has no stronger element")
	ok(Db.fits("omni", ["gale"]) and Db.fits("gale", ["gale"]) and not Db.fits("tide", ["gale"]), "Omni gets every element's bonuses")
	Game.new_game(2)
	for h in ["gouen", "reiha", "bankoku", "amakaze", "hoshimi", "ryusen", "hagane"]: Game.add_hero(h)
	print("power: reiha %d hagane %d | gouen %d ryusen %d" % [Game.power("reiha"), Game.power("hagane"), Game.power("gouen"), Game.power("ryusen")])
	ok(Game.power("reiha") > Game.power("hagane") * 1.1 and Game.power("gouen") > Game.power("ryusen") * 1.1 and Game.power("bankoku") > Game.power("ryusen") * 1.1 and Game.power("amakaze") > Game.power("ryusen") * 1.1 and Game.power("hoshimi") > Game.power("ryusen") * 1.1, "Omni fighters are stronger than the other LRs")
	ok(FormationManager.bonds(Db.synergies, [{"id": "a", "row": 0, "tone": "ember"}, {"id": "b", "row": 0, "tone": "ember"}, {"id": "c", "row": 0, "tone": "ember"}]).any(func(s): return s.id == "choir"), "three of one tone bond")
	ok(Synergy.score("homurei", "toma") > Synergy.score("homurei", "shiori") and Synergy.score("toma", "homurei") == Synergy.score("homurei", "toma"), "adviser knows the fire pair")
	for id in Db.heroes: if int(Db.heroes[id].rarity) > 1: ok(Synergy.partners(id, Db.heroes.keys()).size() >= 3, id + " has partners")

# 13
func _passives() -> void:
	var b := mk([dummy("a", 1, 0, {"passives": ["t_desperate"]})], [dummy("b")])
	var u: Combatant = b.units[0]
	ok(CharacterStats.mod(b, u, "deal") < 0.13, "13 inactive above half")
	u.hp = 300
	ok(CharacterStats.mod(b, u, "deal") > 0.36, "13 active below half")
	b = mk([dummy("s", 2, 0, {"passives": ["t_small_bell"]}), dummy("m")], [dummy("b")])
	ok(is_equal_approx(CharacterStats.mod(b, b.units[1], "healed"), 0.1), "13 team aura")
	b.units[0].hp = 0
	ok(is_zero_approx(CharacterStats.mod(b, b.units[1], "healed")), "13 aura ends with its owner")
	b = mk([dummy("g", 0, 0, {"passives": ["t_interpose"]}), dummy("r", 2)], [dummy("b", 0, 0, {"skills": ["claw", "ambush"]})])
	var n := 0
	for i in 200: if PassiveAbilityManager.intercept(b, b.units[1]).idx == 0: n += 1
	ok(n > 45 and n < 95, "13 interpose about 35%%, got %d/200" % n)
	b = mk([dummy("toma", 1), dummy("akane", 0)], [dummy("b")])
	var solo := mk([dummy("toma", 1), dummy("other", 0)], [dummy("b")])
	ok(CharacterStats.value(b, b.units[0], "patk") > CharacterStats.value(solo, solo.units[0], "patk") + 10, "13 bond needs both")
	b = mk([dummy("k", 1, 0, {"passives": ["t_resonant_edge"], "stats": {"patk": 9000}})], [dummy("x"), dummy("y", 0, 1)])
	b.units[0].energy = 0
	hit(b, 0, "claw")
	ok(b.units[0].energy == 55 and b.units[0].has("crit_up"), "13 on-kill reaction")

# 14
func _ai() -> void:
	var b := mk([dummy("h", 2, 0, {"class": "support", "skills": ["t_suzune_1", "t_suzune_2", "t_suzune_4"], "ai": [{"use": "t_suzune_4"}, {"use": "t_suzune_2", "if": {"ally_hp_below": 0.75}}]}), dummy("g", 0)], [dummy("b"), dummy("c", 0, 1)])
	ok(CombatAI.choose(b, b.units[0]) == "t_suzune_1", "14 healer attacks when all healthy")
	b.units[1].hp /= 2
	ok(CombatAI.choose(b, b.units[0]) == "t_suzune_2", "14 healer heals the hurt")
	b.units[0].cd.t_suzune_2 = 1
	ok(CombatAI.choose(b, b.units[0]) == "t_suzune_1", "15 falls back while on cooldown")
	b.units[1].hp = 0
	ok(CombatAI.choose(b, b.units[0]) == "t_suzune_4", "14 healer revives")
	for id in Db.heroes: # every fighter really uses the big skill when full, and gets there with basic attacks
		var h: Dictionary = Db.heroes[id].duplicate(true)
		h.merge({"id": id, "lv": 1, "row": 1, "slot": 0}, true)
		h.stats.acc = 99
		var c := mk([h], [dummy("b", 0, 0, {"stats": {"hp": 9000, "patk": 1}})])
		var u: Combatant = c.units[0]
		u.hp = u.max_hp / 2
		u.energy = 0
		var turns := 0
		while CombatAI.choose(c, u) != id + "_u" and turns < 9:
			hit(c, 0, CombatAI.choose(c, u))
			turns += 1
		ok(turns >= 2 and turns <= 3, "%s fills up in 3 basic attacks, took %d" % [id, turns])

# one passive, many rules, several on the same trigger
func _many() -> void:
	var b := mk([dummy("m", 0, 0, {"passives": ["t_many"]}), dummy("pal", 1)], [dummy("x", 0, 0, {"stats": {"res": -90}})])
	var m: Combatant = b.units[0]
	var x: Combatant = b.units[2]
	ok(is_equal_approx(CharacterStats.mod(b, m, "patk"), 0.1) and is_equal_approx(CharacterStats.mod(b, b.units[1], "spd"), 0.1), "own and team parts both count")
	b.energy(x, 40)
	ok(x.energy == 20, "an aura on enemies works beside them")
	m.energy = 0
	b.strike(x, m, {"type": "phys", "coef": 0.5}, 1.0, false, false, true)
	ok(x.has("burn") and x.has("slow"), "two parts answer the same hit")
	ok(m.energy == 18, "one part may do several things, energy %d" % m.energy)
	ok(not x.has("stun"), "each part rolls its own chance")
	ok(not StatusEffectManager.apply(b, x, m, {"id": "poison", "turns": 2}) and not StatusEffectManager.apply(b, x, m, {"id": "stun", "turns": 2}), "several immunities")
	b.hurt(x, m, 99999)
	ok(m.alive() and m.hp == int(m.max_hp * 0.3), "returns from defeat")
	b.hurt(x, m, 99999)
	ok(not m.alive(), "but only once")
	for id in Db.heroes: # what the text promises exists as working rules
		var p: Dictionary = Db.passives[Db.heroes[id].passives[0]]
		ok(Db.heroes[id].passives.size() == 1 and Db.heroes[id].skills.size() == 2, id + " has one passive and one big skill")
		ok(p.desc.length() > 5 and Db.skills[id + "_u"].desc.length() > 10, id + " is described")
		for r in PassiveAbilityManager.parts(p): ok(r.when in ["always", "on_damaged", "on_hit", "on_inflict", "immune", "rise"], id + " trigger " + r.when)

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
	Game.s.erase("gods_gift") # as written by an older version
	var line_up := func() -> Array: return Game.s.team.map(func(t): return [t.id, int(t.col), int(t.lane)])
	var team: Array = line_up.call()
	Game.save()
	ok(Game.load_game(1) and Game.s.heroes.size() == 12, "an older save is given all ten gods, now %d fighters" % Game.s.heroes.size())
	ok(line_up.call() == team, "and its team is untouched")
	Game.new_game(1)
	Game.save()
	ok(Game.load_game(1) and Game.s.heroes.size() == 2, "a new game is not")
	for id in Db.heroes:
		var h: Dictionary = Db.heroes[id]
		ok(int(h.rarity) in UI.RARITY and Db.sheets.has(id + "_sheet") and FileAccess.file_exists("res://assets/units/%s_full.webp.import" % id), "%s has a rank and art" % id)
		ok(guards(id), id + " can guard")
		for r in h.ai: ok(h.skills.has(r.use), "%s only plans moves it knows" % id)
		for k in h.skills + h.get("awake", {}).values(): ok(Db.skills.has(k) and FileAccess.file_exists("res://assets/icons/sk_%s.webp.import" % k), "%s has an icon" % k)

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
	var old := {"coins": 5, "heroes": {"suzune": {"lv": 3, "exp": 0, "skills": {"suzune_1": 2, "suzune_2": 3, "suzune_u": 2}}}, "settings": {"auto": false}}
	var up := Save.migrate(old, 1)
	ok(up.heroes.suzune.skills == {"suzune_1": 2, "suzune_u": 2} and up.heroes.suzune.gear == {} and up.bag == [] and up.settings.auto, "21 old saves upgrade")
	ok(up.coins == 5 + 100 + 240 and up.marks == 0 and up.tower == 0, "21 coins spent on removed skills come back, %d" % up.coins)

func _wear(id: String, set_: String, n: int) -> void:
	Game.s.heroes[id].gear = {}
	for sl in Db.gear.slots.keys().slice(0, n): Game.equip(id, int(Game.add_set_item(set_, 10, sl).uid))

# Equipment sets, spirit blades and companions
func _spirits() -> void:
	var old := Save.migrate({"heroes": {"toma": {"gear": {"armour": 4, "weapon": 2}, "skills": {}}}}, 3)
	ok(old.heroes.toma.gear == {"robe": 4, "weapon": 2}, "old armour moves to the Robe place")
	Game.new_game(1)
	ok(Db.gear.sets.size() == 14 and Db.gear.slots.size() == 6, "14 sets of 6")
	var pool := {}
	for i in 400: pool[Db.items.bases[Game._drop(5, 0.2).base].get("set", "none")] = 1
	ok(pool.size() == 4 and not pool.has("none") and pool.keys().all(func(k): return int(Db.gear.sets[k].rarity) < 3), "stages drop R and SR sets, %s" % [pool.keys()])
	Game.s.bag = []
	for x in Db.gear.sets:
		for n in [1, 2, 4, 6]:
			_wear("toma", x, n)
			ok(Game.set_passives("toma").size() == n / 2, "%s with %d pieces" % [x, n])
		ok(not Game.combat({"foes": [["hushling", 0, 1]], "lv": 3}, {}, 5).run().events.is_empty(), x + " fights")
	_wear("toma", "sun", 6)
	Game.s.heroes.toma.gear.erase("weapon")
	var a := Game.own_stat("toma", "patk")
	ok(absf(Game.stats("toma").patk - (a * 1.13 + Game.item_stats(Game.item(int(Game.s.heroes.toma.gear.gauntlets))).patk)) < 2, "an LR piece adds 13% of the wearer's own attack")
	Game.s.bag = []
	Game.s.heroes.toma.gear = {}
	for sl in Db.gear.slots: Game.add_set_item("titan", 10, sl)
	ok(Game.best_gear("toma") == 6 and Game.set_passives("toma").size() == 3, "best gear wears a full set")
	# what the bonuses do in a fight
	var b := mk([dummy("a")], [dummy("x")])
	var t: Combatant = b.units[0]
	t.passives = ["set_titan_6"]
	b.hurt(b.units[1], t, 999999)
	ok(t.alive() and absf(t.pct() - 0.3) < 0.02, "World Titan survives one killing blow")
	b.hurt(b.units[1], t, 999999)
	ok(not t.alive(), "but not a second")
	b = mk([dummy("a"), dummy("c", 1)], [dummy("x")])
	b.units[0].passives = ["set_night_6"]
	for i in 3: PassiveAbilityManager.trigger(b, b.units[0], "on_hit", [b.units[1 + 1]])
	ok(b.events.filter(func(e): return e.t == "passive").size() == 1 and b.units[2].has("silence"), "Endless Night silences once")
	b.units[0].passives = ["set_tide_6", "set_sun_6"]
	b.units[1].hp = 1
	PassiveAbilityManager.trigger(b, b.units[0], "on_big", [b.units[2]])
	ok(b.units[1].hp > 1 and b.units[2].has("burn"), "big skill bonuses")
	b.units[0].passives = ["set_ironoath_6", "set_windrunner_6"]
	b.units[0].energy = 0
	PassiveAbilityManager.trigger(b, b.units[0], "battle_start", [b.units[0]])
	ok(b.units[0].has("shield") and b.units[0].energy == 30, "start of battle bonuses")
	# spirit blades
	ok(Db.blades.list.size() == 9 and Spirits.own().keys() == ["enrakuma"], "the first blade comes with a new game")
	Game.s.blades.enrakuma = {"lv": 1, "pct": 0}
	var r := Spirits.arena_battle(19)
	ok(r.pct == 95 and r.to == 9 and r.new == "", "nineteen arena battles: 95 percent")
	r = Spirits.arena_battle()
	ok(r.to == 10 and r.new == "mizuhane" and Game.s.blades.size() == 2 and Game.s.blade == "enrakuma", "the twentieth wakes the next beast")
	ok(Spirits.arena_battle().step == 0 and int(Game.s.blades.mizuhane.pct) == 0, "only the blade in use learns")
	ok(Db.blades.list.map(func(x): return Spirits.blade_step(x.id)) == [5, 5, 5, 5, 3, 3, 3, 3, 1], "5, 3 and 1 percent")
	for l in range(1, 11): ok(Spirits.lv_at(ceili((l - 1) * 100.0 / 9)) == l, "a beast of level %d keeps its level" % l)
	ok(not Spirits.hold("owari") and Spirits.hold("mizuhane"), "locked blades cannot be used")
	for x in Db.blades.list:
		Game.s.blades[x.id] = {"lv": 10, "pct": 100}
		Game.s.blade = x.id
		ok(Spirits.blade_effects(x.id, 10) == x.effects and Spirits.blade_text(x.id, 1) != Spirits.blade_text(x.id, 10) and not "{" in Spirits.blade_text(x.id, 10), x.name + " text")
		b = Game.combat({"foes": [["hushling", 0, 1], ["hushling", 0, 0]], "lv": 60}, {}, 9)
		b.units[0].hp = 0
		b.run()
		var at := []
		var rn := 0
		for e in b.events:
			if e.t == "round": rn = e.n
			if e.t == "blade": at.append(rn)
			ok(not e.has("src") or int(e.src) >= 0, "no blade on the field") if e.has("src") and int(e.src) < 0 else null
		ok(not at.is_empty() and at.all(func(n): return n % 4 == 1), "%s strikes in rounds %s" % [x.name, at])
		if x.id == "amatsurugi": ok(b.events.any(func(e): return e.t == "revive" and e.dst == 0), "Amatsurugi returns the fallen")
	var run := Game.story_run("1-1")
	Game.s.blades = {"enrakuma": {"lv": 1, "pct": 0}}
	Game.s.blade = "enrakuma"
	ok(Game.finish(run, {"grade": "S", "stars": 3}).blade.is_empty() and Game.finish(Contests.arena_run(200), {"grade": "S", "stars": 3}).blade.step == 5, "only the arena teaches the blade")
	# companions
	ok(Spirits.pets_in_battle().is_empty() and Db.pets.list.size() == 24, "24 companions, none at the start")
	for p in Db.pets.list: for v in [-1, 0, 1]: ok(not str(Spirits.pet_bonus(p, 20, v)).is_empty(), p)
	ok(Spirits.add_pet("solvarax") and not Spirits.add_pet("solvarax") and Game.s.pet_team == ["solvarax"], "a companion joins once")
	ok(is_equal_approx(Spirits.pet_bonus("solvarax", 20, -1).team.patk, 0.13) and Spirits.pet_bonus("solvarax", 20, 0).team.has("deal") and Spirits.pet_bonus("solvarax", 1, -1).team.patk < 0.07, "bonus grows to the full number at level 20")
	ok(Spirits.train("solvarax") == "" and Spirits.train_done("solvarax") == 0, "training takes time")
	Events.shift += 8 * 3600
	ok(Spirits.train_done("solvarax") == 2 and int(Game.s.pets.solvarax.lv) == 3, "eight hours give two levels")
	ok(Spirits.evolve("solvarax", 0) != "" and Spirits.feed("solvarax") != "", "too early to evolve, no fruit")
	Game.s.pets.solvarax.lv = 20
	ok(Spirits.evolve("solvarax", 1) == "" and Spirits.evolve("solvarax", 0) != "" and Spirits.pet_name("solvarax") == "Dawnfire Dragon", "one evolution, for good")
	Spirits.add_pet("umbraxis")
	Game.s.pets.umbraxis.lv = 20
	ok(is_equal_approx(Spirits.pets_in_battle().team.patk, 0.13 + 0.012), "supporters add a tenth")
	var hp0: int = Game.combat({"foes": [["hushling", 0, 1]], "lv": 3}, {}, 5).units[0].max_hp
	Game.s.pet_team = []
	ok(hp0 > Game.combat({"foes": [["hushling", 0, 1]], "lv": 3}, {}, 5).units[0].max_hp, "companion health bonus counts in battle")
	Game.s.heroes.toma.gear = {}
	Spirits.add_pet("seraphel")
	Game.s.pets.seraphel = {"lv": 20, "evo": 0, "until": 0}
	b = Game.combat({"foes": [["hushling", 0, 1]], "lv": 3}, {}, 5)
	b.hurt(b.units[-1], b.units[0], 999999)
	ok(b.units[0].alive() and b.team_rise == 0.0, "Seraphel returns the first fallen fighter")
	# the market is the only place for them
	Game.s.day0 = Events.today()
	Game.s.pets = {}
	Game.s.pet_team = []
	while not Events.market_open(): Events.shift += 86400
	Game.s.gold = 9999999
	var pets := 0
	var gear := 0
	for i in 300:
		var l := Events.offers()
		ok(l.size() == 9, "nine offers") if l.size() != 9 else null
		for o in l:
			if o.has("pet"):
				pets += 1
				ok(int(o.price) == int(Db.pets.price[str(int(Db.pets.list[o.pet].rarity))]) and not Game.s.pets.has(o.pet), "companion price")
				if pets % 10 == 1: ok(Events.buy_offer(o) == "" and Game.s.pets.has(o.pet) and Events.buy_offer(o) != "", "companion bought once")
			if o.has("set"):
				gear += 1
				ok(int(o.price) == 2000 and int(Db.gear.sets[o.set].rarity) == 5, "LR piece for 2000")
				if gear == 1:
					var n: int = Game.s.bag.size()
					ok(Events.buy_offer(o) == "" and Game.s.bag.size() == n + 1 and Db.items.bases[Game.s.bag[-1].base].set == o.set, "LR piece bought")
		Events.refresh_market()
	print("market: %d companions and %d LR pieces in 300 stocks" % [pets, gear])
	Events.shift = 0

# Effects with their own strength, and the rules that came with the planned kits
func _strength() -> void:
	var b := mk([dummy("a")], [dummy("x")])
	var u: Combatant = b.units[0]
	var t: Combatant = b.units[1]
	var full := CharacterStats.value(b, t, "pdef")
	StatusEffectManager.apply(b, u, t, {"id": "def_down", "turns": 2, "pct": 0.2}, true)
	ok(is_equal_approx(CharacterStats.value(b, t, "pdef"), full * 0.8), "20%% Defence Down takes 20%%")
	StatusEffectManager.apply(b, u, t, {"id": "def_down", "turns": 2}, true)
	ok(is_equal_approx(CharacterStats.value(b, t, "pdef"), full * 0.65), "the stronger one wins")
	StatusEffectManager.apply(b, u, t, {"id": "def_down", "turns": 2, "pct": 0.2}, true)
	ok(is_equal_approx(CharacterStats.value(b, t, "pdef"), full * 0.65), "a weaker one does not replace it")
	var e0 := CharacterStats.value(b, t, "eva")
	StatusEffectManager.apply(b, u, t, {"id": "eva_down", "turns": 2, "pct": 15.0}, true)
	ok(is_equal_approx(CharacterStats.value(b, t, "eva"), e0 - 15), "Exposed takes 15 evasion")
	var h0 := CharacterStats.mod(b, t, "healed")
	StatusEffectManager.apply(b, u, t, {"id": "heal_down", "turns": 2}, true)
	ok(is_equal_approx(CharacterStats.mod(b, t, "healed"), h0 - 0.3), "Withering weakens healing by 30%%")
	t.status = {"burn": {"turns": 3, "stacks": 1, "power": 100.0}, "bleed": {"turns": 3, "stacks": 1, "power": 100.0}}
	t.bonds.append({"burn_taken": 0.25})
	var hp := t.hp
	StatusEffectManager.tick(b, t)
	ok(hp - t.hp == 225, "only Burn hurts more, %d" % (hp - t.hp))

# Trial Tower, Survival, Bellmark shop
func _marks() -> void:
	Game.new_game(1)
	var win := {"grade": "S", "stars": 3}
	ok(Db.tower.floors.size() == 100, "100 floors")
	var total := 0
	for n in range(1, 101):
		total += Game.tower_marks(n)
		var cells := {}
		var f: Dictionary = Game.tower_run(n).fights[0]
		for x in f.foes: cells[[x[1], x[2]]] = 1
		ok(cells.size() == f.foes.size() and f.foes.size() <= 5 and Game.foes(f).size() == f.foes.size(), "floor %d is well formed" % n)
		if n > 1: ok(Game.tower_run(n).lv >= Game.tower_run(n - 1).lv - 3, "floor %d does not drop in level" % n)
	ok(total == 1400, "the whole tower pays 1400, %d" % total)
	var r := Game.finish(Game.tower_run(1), win)
	ok(r.marks == 10 and int(Game.s.marks) == 10 and int(Game.s.tower) == 1, "first clear pays")
	r = Game.finish(Game.tower_run(1), win)
	ok(r.marks == 0 and int(Game.s.marks) == 10, "a repeat does not")
	Game.finish(Game.survival_run(), win, 6)
	ok(int(Game.s.marks) == 60, "6 wins pay 20 + 30")
	Game.finish(Game.survival_run(), win, 10)
	ok(int(Game.s.marks) == 100, "later the same week only the new goals pay")
	Game.s.week = Game.this_week() - 1
	Game.finish(Game.survival_run(), win, 3)
	ok(int(Game.s.marks) == 120, "a new week pays again")
	var c: int = Game.s.coins
	var items: Array = Db.events.shop.marks
	ok(not Game.buy_item(items[0]).has("error") and int(Game.s.coins) == c + 2000 and int(Game.s.marks) == 100, "coins for marks")
	ok(Game.buy_item(items[1]).item != "" and int(Game.s.marks) == 60, "crate holds an item")
	Game.s.gold = 0
	ok(Game.buy_item(Db.events.shop.gold[0], "gold").has("error"), "no gold, no sale")
	ok(not items.any(func(i): return i.has("god") or i.has("shards")), "Bellmarks never buy fighters")
	ok(Game.for_sale().size() + 12 == Db.heroes.size() and Db.heroes.size() == 71, "everyone else is for sale, %d" % Game.for_sale().size())
	for i in 40:
		var w: Dictionary = Game.fight(Game.survival_run(), i)
		ok(w.foes.size() >= 2 and w.foes.size() <= 5, "survival fight %d" % i)
	var twists := {"foe_energy": 50, "team_energy": 0, "foe_shield": 0.15, "foe_haste": 2, "foe_row0": {"taken": -0.2}, "team": {"regen": -0.03}}
	var b := mk([dummy("a")], [dummy("x"), dummy("y", 1)], {"twist": twists})
	ok(b.units[0].energy == 0 and b.units[1].energy == 50 and b.units[1].shield() == 150 and b.units[1].has("haste"), "tower rules apply")
	ok(is_equal_approx(CharacterStats.mod(b, b.units[1], "taken") - CharacterStats.mod(mk([dummy("a")], [dummy("x")]), mk([dummy("a")], [dummy("x")]).units[1], "taken"), -0.2), "row rule")
	b._turn(b.units[0])
	ok(b.units[0].hp == 970, "draining floor, %d" % b.units[0].hp)

func _vanguard() -> void:
	Game.new_game(1)
	for h in ["daigo", "akane", "shiori", "rin"]: Game.add_hero(h)
	Game.s.team = [{"id": "daigo", "col": 0, "lane": 0}, {"id": "akane", "col": 0, "lane": 2}, {"id": "toma", "col": 1, "lane": 1}, {"id": "shiori", "col": 2, "lane": 1}, {"id": "suzune", "col": 2, "lane": 0}]
	Game.save()
	Game.load_game(1)
	ok(Game.at(0, 1) == "daigo" and Game.s.team.size() == 5 and Game.s.team.filter(func(t): return int(t.col) == 0).size() == 1, "older teams keep one Vanguard")
	ok(Game.put("akane", 0, 2) == "" and Game.at(0, 1) == "akane" and Game.s.team.size() == 5, "a second one swaps with the first")
	for h in Db.heroes: Game.add_hero(h)
	Game.recommend()
	ok(Game.s.team.size() == 6 and Game.in_team("toma") and Game.s.team.filter(func(t): return int(t.col) == 0).size() == 1, "recommended has Toma, five partners and one Vanguard: %s" % str(Game.s.team))
	ok(Game.remove("toma") != "" and Game.in_team("toma"), "Toma cannot be taken out")
	var out: String = Db.heroes.keys().filter(func(h): return not Game.in_team(h))[0]
	var his: Dictionary = Game.s.team.filter(func(t): return t.id == "toma")[0]
	ok(Game.put(out, int(his.col), int(his.lane)) != "" and Game.in_team("toma"), "nobody takes his place")
	var empty: Array = []
	for c in [1, 2]: for l in 3: if Game.at(c, l) == "": empty = [c, l]
	ok(empty.size() == 2 and Game.put(out, empty[0], empty[1]) != "" and Game.s.team.size() == 6, "a sixth partner is refused")
	ok(Game.put("toma", empty[0], empty[1]) == "" and Game.at(empty[0], empty[1]) == "toma", "but he can be moved")
	# a team of five from an older save, without him
	Game.s.team = []
	for h in ["daigo", "akane", "rin", "shiori", "suzune"]: Game._place(h)
	Game.save()
	Game.load_game(1)
	ok(Game.s.team.size() == 6 and Game.in_team("toma") and Game.in_team("daigo") and Game.in_team("suzune"), "an older team of five gets Toma as its sixth")
	var seen := {}
	for t in Game.s.team: seen[Vector2i(int(t.col), int(t.lane))] = true
	ok(seen.size() == 6, "everyone has a place of their own")

func _reborn() -> void:
	Game.new_game(1)
	for h in ["hagane", "kagari", "pim"]: Game.add_hero(h)
	var before := JSON.stringify(Game.s)
	var own: Dictionary = Game.stats("toma")
	for x in ["toma", "hagane"]:
		if not Game.s.heroes.has(x): continue
		var pack := Game.battle_team([x, 2])
		var me: Dictionary = pack.filter(func(c): return c.id == x)[0]
		ok(me.look == x + "_3" and me.storm and (x != "toma" or (me.skills == ["toma_1x", "toma_ux"] and me.stats.hp > own.hp)), "%s can be tried in the last form" % x)
	ok(JSON.stringify(Game.s) == before and Game.trial_run("toma", 2).fights[0].trial == ["toma", 2], "trying a form changes nothing")
	ok(Game.can_reborn("toma") and Game.can_reborn("hagane") and Game.can_reborn("kagari") and not Game.can_reborn("pim") and not Game.can_reborn("daigo"), "Toma, LR and UR can be reincarnated")
	Game.s.coins = 1000000
	ok(Game.rebirth("toma") != "" and int(Game.s.coins) == 1000000, "not before level 60")
	for i in 400: Game.gain_exp("toma", 5000)
	ok(int(Game.s.heroes.toma.lv) == 60, "the first life ends at 60")
	Game.s.coins = 49999
	ok(Game.rebirth("toma") != "", "not without the coins")
	Game.s.coins = 1000000
	var hp: int = Game.stats("toma").hp
	ok(Game.look("toma") == "toma" and Game.rebirth("toma") == "" and int(Game.s.coins) == 950000 and Game.look("toma") == "toma_2", "second life, new look")
	ok(int(Game.s.heroes.toma.lv) == 1 and int(Game.s.heroes.toma.exp) == 0 and Events.team_best() == 60, "a new life starts at level 1, the finds do not fall back")
	Game.s.heroes.toma.lv = 60
	ok(absf(float(Game.stats("toma").hp) / hp - 1.15) < 0.01, "15% stronger at the same level")
	ok(Game.rebirth("toma") != "", "not again before level 100")
	for i in 4000: Game.gain_exp("toma", 5000)
	ok(int(Game.s.heroes.toma.lv) == 100, "the second life goes to 100")
	ok(not Game.battle_team().any(func(c): return c.storm), "no lightning yet")
	ok(Game.rebirth("toma") == "" and Game.look("toma") == "toma_3" and int(Game.s.coins) == 750000 and Game.rebirth("toma") != "", "last form")
	ok(int(Game.s.heroes.toma.lv) == 1, "and level 1 again")
	ok(Game.battle_team().all(func(c): return c.storm), "and lightning around the whole team")
	var last: Dictionary = Game.battle_team().filter(func(c): return c.id == "toma")[0]
	ok(last.skills == ["toma_1x", "toma_ux"] and last.ai.all(func(r): return r.use in last.skills) and last.skill_lv.has("toma_ux") and Db.heroes.toma.skills == ["toma_1", "toma_u"], "the last form fights with both greater skills")
	ok(Game.skill_now("toma", "toma_u", 1) == "toma_u" and Game.skill_now("kagari", "kagari_u") == "kagari_u", "nobody else does")
	for x in [[5000, [2, 2]], [40, [2, 3]]]: # the weakest stays the weakest until it falls, then the next blow looks further
		var b := mk([dummy("t", 0, 0, {"skills": ["toma_1x"], "stats": {"patk": 100, "acc": 200}})], [dummy("front", 0, 0, {"stats": {"hp": 9000}}), dummy("back", 2, 2, {"stats": {"hp": x[0]}}), dummy("near", 1, 1, {"stats": {"hp": 5030}})])
		AbilityManager.execute(b, b.units[0], "toma_1x")
		var struck := b.events.filter(func(e): return e.t == "dmg" and not e.has("dot")).map(func(e): return int(e.dst))
		ok(struck == x[1], "each strike finds the lowest health anew, in any row: %s" % str(struck))
		ok(b.units[int(x[1][1])].has("burn") and not b.units[1].has("burn"), "and the one struck last burns")
	Game.save()
	Game.load_game(1)
	ok(Game.reborn("toma") == 2 and Game.cap("toma") == 100, "kept in the save")
	Game.add_hero("daigo")
	for i in 400: Game.gain_exp("daigo", 5000)
	ok(int(Game.s.heroes.daigo.lv) == 60, "the others stop at 60")
	Game.new_game(1)
	Game.add_hero("hagane")
	Game.s.heroes.hagane.merge({"lv": 100, "reborn": 2}, true)
	if not Game.in_team("hagane"): Game._place("hagane")
	ok(Game.battle_team().filter(func(c): return c.storm).size() == 1, "another fighter's lightning is their own")
	for id in Db.heroes: if Game.can_reborn(id):
		for k in [2, 3]:
			var n := "%s_%d" % [id, k]
			ok(Db.sheets.has(n + "_sheet") and Db.looks.has(n) and FileAccess.file_exists("res://assets/units/%s_full.webp.import" % n) and FileAccess.file_exists("res://assets/units/%s_face.webp.import" % n), n + " is painted")
			ok(guards(n), n + " can guard")

# Gold, login, funds, shards, stars and every event
func _events() -> void:
	Events.shift = 0
	Game.new_game(1)
	var day := func(n := 1): Events.shift += 86400 * n
	ok(int(Game.s.gold) == Game.START_GOLD and Events.can_claim(), "a new game starts with gold and can claim its first day")
	Game.s.gold = 0
	ok(Events.claim().gold == 100 and Events.claim().is_empty() and int(Game.s.gold) == 100, "one claim a day")
	day.call(-3)
	ok(not Events.can_claim() and int(Game.s.gold) == 100, "turning the clock back gives nothing")
	day.call(3)
	for i in 5: day.call(); Events.claim()
	day.call(9) # a long break only pauses
	var seventh := Events.claim()
	ok(seventh.day == 7 and seventh.gold == 300 and int(Game.s.gold) == 900, "day 7 pays 300 even after a break, %d" % int(Game.s.gold))
	var f: Dictionary = Db.events.funds[0]
	ok(Events.buy_fund(f) == "" and int(Game.s.gold) == 400 and Events.buy_fund(f) != "", "a fund is bought once")
	ok(not Events.can_claim(), "the first payment waits for tomorrow")
	var from_fund := 0
	for i in 25:
		day.call(2)
		for x in Events.claim().funds: from_fund += int(x[1])
	ok(from_fund == 1000, "500 comes back as 1000, %d" % from_fund)
	# shards
	ok(Game.for_sale().all(func(h): return int(Db.heroes[h].rarity) >= 5 or Events.need(h) > 0), "everyone has a price")
	Game.s.seek = "pim"
	ok(Events.recruit("pim") != "" and Events.add_shards(12) == "pim" and Events.recruit("pim") == "" and Game.s.heroes.has("pim"), "shards recruit the fighter you seek")
	ok(Events.seek() != "pim" and Events.shards(Events.seek()) == 2, "spare shards move on")
	Game.s.gold = 11999
	ok(Events.recruit("asahiko") != "" and not Game.s.heroes.has("asahiko"), "an LR costs 12000")
	Game.s.gold = 12000
	ok(Events.recruit("asahiko") == "" and Game.s.heroes.has("asahiko") and int(Game.s.gold) == 0, "gold calls a god")
	Game.s.gold = 100000
	ok(Events.recruit("gouen") != "" and not Game.s.heroes.has("gouen") and int(Game.s.gold) == 100000, "Omni cannot be recruited, only bought at the Black Market")
	Game.s.gold = 0
	for i in 300: ok(int(Db.heroes[Events.add_shards(1)].rarity) < 5, "shards never go to a god") if i % 100 == 0 else Events.add_shards(1)
	# stars
	var hp: int = Game.stats("toma").hp
	ok(Events.star_up("toma") != "", "stars need dust")
	Game.s.dust = 999
	Game.s.marks = 210
	for i in 5: ok(Events.star_up("toma") == "", "star %d" % (i + 1))
	ok(Events.star_up("toma") != "" and int(Game.s.marks) == 0 and int(Game.s.dust) == 999 - 460, "five is the most")
	ok(absf(float(Game.stats("toma").hp) / hp - 1.3) < 0.01, "five stars add 30%")
	# boss of the day
	for h in ["daigo", "shiori", "akane"]: Game.add_hero(h)
	Game.recommend()
	for i in 20:
		var id := Events.boss_id()
		ok(int(Db.heroes[id].rarity) >= 4, "boss %s" % id)
		day.call()
	ok(Events.boss_tries() == 3, "three tries")
	var run := Events.boss_run()
	ok(Events.begin(run) and Events.boss_tries() == 2, "starting uses a try")
	var core := Game.combat(run.fights[0], {}, 5).run()
	var res := BattleResultManager.build(core)
	ok(core.round_n <= 8 and res.boss_hp > 0, "the boss fight ends within 8 rounds")
	var g0: int = Game.s.gold
	var pay := Game.finish(run, res)
	ok(pay.gold == 20 and int(Game.s.gold) == g0 + 20 and int(Game.s.boss.best) == int(res.dealt), "first try pays gold")
	ok(Game.finish(run, res).gold == 0, "the second does not")
	Events.begin(run); Events.begin(run)
	ok(not Events.begin(run) and Events.more_tries() != "", "no fourth try without gold")
	Game.s.gold = 100
	ok(Events.more_tries() == "" and Events.begin(run) and int(Game.s.gold) == 50, "an extra try costs 50")
	res.dealt = res.boss_hp
	ok(Game.finish(run, res).tokens == 12, "full damage pays most")
	Game.s.tokens = 10
	ok(Events.swap(Db.events.boss.swap[1]) == "" and int(Game.s.tokens) == 0 and Events.swap(Db.events.boss.swap[1]) != "", "tokens swap")
	day.call()
	ok(not Events.begin(run) and Events.boss_tries() == 3, "yesterday's fight is over, today's has three tries")
	# forge, featured week, tree
	var win := {"grade": "S", "stars": 3, "dealt": 1, "boss_hp": 1}
	var d0: int = Game.s.dust
	ok(Game.finish(Events.forge_run("hard"), win).dust == 15 and Game.finish(Events.forge_run("easy"), win).dust == 0 and int(Game.s.dust) == d0 + 15, "one forge win a day")
	while Events.week() == (Events.today() + 4) / 7: day.call() # to a Monday-safe spot
	day.call()
	var who := Events.featured_id()
	var before := Events.shards(who)
	var owned: bool = Game.s.heroes.has(who)
	for n in range(1, 11):
		var fr := Events.featured_run(n)
		ok(not Game.combat(fr.fights[0], {}, n).run().outcome == "", "featured fight %d runs" % n)
		pay = Game.finish(fr, win)
	ok(Events.featured_done() == 10 and pay.gold == 200 and (owned or Events.shards(who) == before + 30), "ten featured wins")
	ok(Game.finish(Events.featured_run(10), win).gold == 0, "only once a week")
	Game.s.tree = {}
	for i in 20: Events.water()
	ok(Events.pick_tree() == 300 and Events.pick_tree() == 0, "a full tree pays 300 once")
	# markets
	var seen := {"m": 0}
	Game.new_game(1)
	Game.s.day0 = Events.today()
	for i in 60:
		seen.m += int(Events.market_open())
		day.call()
	ok(seen.m == 20, "market 5 days in 15, %s" % seen)
	Game.s.gold = 100000
	var gods := 0
	for i in 200:
		var o := Events.offers()
		ok(o.size() == 9 and Events.hot().size() == 5, "nine offers") if i % 50 == 0 else null
		for x in o: if x.has("god"): gods += 1; ok(int(x.price) == (20000 if int(Db.heroes[x.god].rarity) == 6 else 9600), "a guest costs what it should")
		Events.refresh_market()
	ok(gods > 2 and gods < 40, "gods visit rarely, %d of 200" % gods)
	var o1: Dictionary = Events.offers().filter(func(x): return x.has("for"))[0]
	var sh := Events.shards(o1["for"])
	ok(Events.buy_offer(o1) == "" and Events.buy_offer(o1) != "" and Events.shards(o1["for"]) == sh + 10 and int(Events.market().points) == int(o1.price), "an offer sells once and pays points")
	Events.shift += 43200
	ok(Events.market().sold.is_empty() and int(Events.market().points) == int(o1.price), "new offers after 12 hours, points stay")
	Game.s.gold = 10
	Game.s.frog = {"sum": 1000, "days": 2}
	Events.ensure()
	ok(int(Game.s.gold) == 1310 and not Game.s.has("frog"), "the closed Frog Bank pays everything back")
	# saves
	Game.s.gold = 77
	Game.save()
	ok(Game.load_game(1) and int(Game.s.gold) == 77 and int(Game.s.day0) > 0, "gold is saved")
	for k in Events.FRESH: Game.s.erase(k)
	Game.save()
	ok(Game.load_game(1) and int(Game.s.gold) == 0 and Events.can_claim(), "an older save starts its events today")
	Events.shift = 0

# 17
## Everything that can be looked at before owning or fighting it has something to say.
func _info(half: int) -> void:
	var page := 0
	if half == 0: for id in Db.enemies:
		for k in Db.enemies[id].skills: ok(Db.skills[k].get("desc", "") != "", "%s: %s is explained" % [id, k])
		for k in Db.enemies[id].passives: ok(Db.passives[k].get("desc", "") != "", "%s: %s is explained" % [id, k])
	Events.shift = 0
	Game.new_game(1)
	var goods: Array = Db.events.market.points + Db.events.boss.swap + Db.festivals.shop + Db.events.shop.marks + Db.events.shop.gold + [{"god": Events.hot()[0]}, {"name": "Forged piece", "gear": 1, "from": "Daily Forge"}]
	for p in Db.pets.list: goods.append({"pet": p, "name": p})
	for s in Db.gear.sets: for sl in Db.gear.slots: goods.append({"set": s, "slot": sl, "name": s})
	for h in Db.heroes: goods.append({"for": h, "shards": 10, "name": h})
	for g in goods + Events.offers():
		page += 1
		if page % 2 != half: continue
		var p := Preview.new()
		p.it = g
		p.size = Vector2(1600, 720)
		add_child(p)
		ok(p.rows.get_child_count() > 0, "info page of %s" % str(g))
		p.free()
	var known := {}
	for st in Db.stages:
		var f: Dictionary = Game.story_run(st.id, false).fights[0]
		for i in f.foes.size():
			if known.has(str(f.foes[i][0]) + str(f.foes[i].size())): continue # every enemy once as itself and once with a rank
			known[str(f.foes[i][0]) + str(f.foes[i].size())] = 1
			page += 1
			if page % 2 != half: continue
			var p := Preview.new()
			p.units = Game.foes(f)
			p.at = i
			add_child(p)
			ok(p.units[i].id == f.foes[i][0] and p.rows.get_child_count() > 1, "%s: enemy %d has an info page" % [st.id, i])
			p.free()

func _quests() -> void:
	Events.shift = 0
	Game.new_game(1)
	var kinds := ["clear", "side", "hero", "levels", "skill", "team", "worn", "up", "dungeons", "blade", "star", "tower", "wave", "stars", "count"]
	var seen := {}
	for q in Quests.all():
		ok(not seen.has(q.id) and q.need.keys()[0] in kinds and q.reward.size() > 0, "quest %s is sound" % q.id)
		seen[q.id] = true
		var p := Quests.progress(q)
		ok(p[1] > 0 and p[0] <= p[1] and Quests.goal(q) != "", "quest %s can be counted" % q.id)
		if q.has("who"): ok(Db.heroes.has(q.who), q.id + " knows who asks")
		if q.has("go"): ok(ResourceLoader.exists("res://src/ui/%s.gd" % q.go.page), q.id + " leads somewhere")
		if q.need.has("clear"): ok(not Db.stage(q.need.clear).is_empty(), q.id + " names a stage")
		if q.has("fight"):
			for f in q.fight.foes: ok(Db.enemies.has(f[0]) or Db.heroes.has(f[0]), q.id + " has real enemies")
			for l in q.fight.pre + q.fight.post: ok(_speaks(l[0]), "%s: %s has a portrait" % [q.id, l[0]])
	for st in Db.stages:
		for l in st.get("pre", []) + st.get("post", []): ok(_speaks(l[0]), "%s: %s has a portrait" % [st.id, l[0]])
		if st.has("choice"):
			ok(st.choice.options.size() == 2 and st == Db.stages[-1], "the last question comes last")
			for o in st.choice.options: for l in o.scene: ok(_speaks(l[0]), "%s: %s has a portrait" % [o.id, l[0]])
		var spots := {}
		for f in st.foes: spots["%s,%s" % [f[1], f[2]]] = 1
		ok(spots.size() == st.foes.size(), st.id + " gives every enemy a place")
		ok(FileAccess.file_exists("res://assets/bg/%s.webp.import" % st.bg), st.id + " has a battlefield")
	var q: Dictionary = Quests.by_id("m1_1")
	ok(Quests.current().id == "m1_1" and Quests.claim(q).is_empty(), "nothing before it is done")
	for x in Db.chapter(1).stages: Game.s.cleared[x.id] = 3
	ok(Quests.ready(q) and not Quests.open(Quests.by_id("m1_2")), "one story goal at a time")
	var c := int(Game.s.coins)
	ok(not Quests.claim(q).is_empty() and int(Game.s.coins) == c + int(q.reward.coins) and int(Game.s.scrolls[0]) == int(q.reward.scrolls[0]), "a goal pays")
	ok(Quests.claim(q).is_empty() and int(Game.s.coins) == c + int(q.reward.coins), "only once")
	ok(Quests.claim(Quests.by_id("x_1")).items.size() == 1, "mastery gives equipment")
	var e: Dictionary = Quests.by_id("s1_3")
	var done_: Dictionary = Game.s.cleared
	Game.s.cleared = {}
	ok(not Quests.open(e) and Quests.side_block(e) != "", "an errand waits for its road and its fighter")
	Game.s.cleared = done_
	Quests.after({"mode": "training"}, true, 0, false)
	ok(int(Quests.tally("day").get("win", 0)) == 0, "practice does not count")
	for i in 3: Quests.after({"mode": "story"}, true, 0, false)
	var d: Dictionary = Quests.by_id("d_1")
	ok(Quests.ready(d) and not Quests.claim(d).is_empty() and not Quests.ready(d), "today's goal pays once")
	Events.shift += 86400
	ok(not Quests.claimed(d) and Quests.progress(d)[0] == 0 and int(Quests.tally("week").get("win", 0)) in [0, 3], "and starts again tomorrow")
	Events.shift = 0
	Game.s.scrolls = [0, 0, 5]
	Game.s.heroes.suzune.lv = Game.cap("suzune")
	ok(Quests.read_scrolls(2, "suzune", 5) == 0 and int(Game.s.scrolls[2]) == 5, "no scroll is wasted at the highest level")
	ok(Quests.read_scrolls(2, "toma", 10) == 5 and int(Game.s.heroes.toma.lv) > 5, "five scrolls read")
	var asked := Game.story_run("1-3")
	asked.fights[0].guest = {"id": "ryusen", "lv": 20}
	var g := Game.combat(asked.fights[0], {}, 3)
	ok(g.units.any(func(u): return u.id == "ryusen" and u.side == 0), "the guest stands with the team")
	ok(not Game.s.heroes.has("ryusen"), "but does not stay")
	var old: Dictionary = Game.s.duplicate(true)
	for k in Quests.FRESH: old.erase(k)
	Save.write(1, old)
	ok(Game.load_game(1) and Game.s.scrolls.size() == 3 and Quests.waiting(), "older saves get the ledger")

## Voices have no face, creatures are too large for a portrait, everyone else needs one.
func _speaks(who: String) -> bool:
	if who in ["", "voice"]: return true
	if not (Db.heroes.has(who) or Db.enemies.has(who)): return false
	return FileAccess.file_exists("res://assets/units/%s_full.webp.import" % Db.look(who)) or not Db.sheets[Db.look(who) + "_sheet"].has("tip")

func _new_story() -> void:
	ok(Db.stages.size() == 400 and Db.chapters.size() == 10, "ten chapters of forty stages")
	for i in 400: ok(Db.stages[i].at == i % 40 and Db.stages[i].id == "%d-%d" % [i / 40 + 1, i % 40 + 1] and Db.stages[i].has("gold") == (i % 10 == 9), "stage %d in its place" % (i + 1))
	for ch in Db.chapters:
		ok(ch.roads.size() == 4, ch.name + " has four roads")
		for x in ch.roads: ok(x.spots.size() == 10 and FileAccess.file_exists("res://assets/%s.webp.import" % x.map), x.name + " is painted")
	# after a win the road leads on; a stage that is still shut never gets chosen
	var had: Dictionary = Game.s.cleared
	Game.s.cleared = {"1-1": 3}
	ok(Game.stage_after("1-1") == "1-2" and Game.stage_after("1-2") == "1-2", "a won stage hands over to the next one")
	ok(Game.stage_after("1-1", true) == "1-1", "elite waits for the story")
	for st in Db.stages: Game.s.cleared[st.id] = 3
	ok(Game.stage_after("1-40") == "2-1" and Game.stage_after("1-10", true) == "1-11" and Game.stage_after(Db.stages[-1].id) == Db.stages[-1].id, "the road goes on across chapters and ends at the last stage")
	Game.s.cleared = had
	# levels that were known before come back four times as fast, and only those
	Game.new_game(1)
	Game.s.heroes.toma.merge({"lv": 1, "exp": 0, "reborn": 1}, true)
	Game.gain_exp("toma", 24)
	ok(int(Game.s.heroes.toma.lv) == 2 and int(Game.s.heroes.toma.exp) == 0, "a new life learns faster")
	Game.s.heroes.toma.merge({"lv": 60, "exp": 0}, true)
	Game.gain_exp("toma", 24)
	ok(int(Game.s.heroes.toma.exp) == 24, "but not beyond what was known")
	# nobody can kill the Devourer in the tenth battle: holding out is the win, falling before that is a defeat
	for lv in [1, 100]:
		Game.new_game(1)
		for h in ["gouen", "reiha", "bankoku", "amakaze", "hoshimi"]: if lv == 100: Game.add_hero(h)
		for h in Game.s.heroes: Game.s.heroes[h].lv = lv
		var run := Game.story_run("1-10")
		for sd in 6:
			var b := Game.combat(run.fights[0], {}, 40 + sd).run()
			var r := BattleResultManager.build(b, 9, 3)
			ok(b.living(0).is_empty() and b.living(1).size() == 1, "level %d: the Devourer kills everyone" % lv)
			if lv == 1: ok(r.outcome == "lose" and r.stars == 0 and r.got == [false, false, false] and not r.has("fate"), "too weak to hold out: a defeat without a star")
			else: ok(r.outcome == "win" and r.rounds == 5 and r.got[0] and r.stars == r.got.count(true), "held out: a win")
	# every star has its own reason, and a lost battle has none
	for st in Db.stages:
		ok(int(st.quick) >= 2 and int(st.quick) <= 9, "%s has a round limit" % st.id)
		var run := Game.story_run(st.id)
		var aims := BattleResultManager.aims(st.get("objective", {}), int(run.quick))
		ok(aims.size() == 3 and aims.all(func(t): return t != ""), "%s says what its stars are for" % st.id)
	for sd in 30:
		var run := Game.story_run(["1-1", "1-20", "3-40"][sd % 3])
		var b := Game.combat(run.fights[0], {}, sd).run()
		var r := BattleResultManager.build(b, int(run.par), int(run.quick))
		var none: bool = b.outcome != "win"
		ok(r.stars == (0 if none else 1 + int(r.alive == r.team) + int(r.rounds <= int(run.quick))), "stars fit the battle")
	var gold := int(Game.s.gold)
	ok(int(Game.finish(Game.story_run("1-10"), {"grade": "A", "stars": 3}).gold) == 300 and int(Game.s.gold) == gold + 300, "a map boss gives 300 Gold")
	Game.finish(Game.story_run("1-10"), {"grade": "A", "stars": 3})
	ok(int(Game.s.gold) == gold + 300, "once")
	# a save from the old story
	Game.new_game(1)
	Game.add_hero("gouen")
	Game.s.erase("story"); Game.s.erase("open")
	for i in 5: Game.s.cleared["1-%d" % (i + 1)] = 3
	Game.s.quests = {"m1_1": 1, "t_1": 1}
	Game.s.blades = {"enrakuma": {"lv": 10, "exp": 0}, "mizuhane": {"lv": 4, "exp": 40}}
	Game.s.gold = 777
	Save.write(1, Game.s)
	ok(Game.load_game(1) and Game.s.cleared.is_empty() and Game.next_stage().id == "1-1" and Game.s.quests.keys() == ["t_1"], "an old save begins the new story")
	ok(Game.s.heroes.has("gouen") and int(Game.s.gold) == 777 and int(Game.s.blades.mizuhane.lv) == 4 and Spirits.blade_pct("mizuhane") == 34 and Spirits.blade_pct("enrakuma") == 100, "and keeps everything it owned")
	ok(Game.mode_unlocked(Db.arena.unlock) and Game.mode_unlocked(Db.tower.unlock) and Game.mode_unlocked(Db.maze.unlock) and Game.mode_unlocked(Db.modes.elite.unlock) and not Game.mode_unlocked("1-14"), "and every feature that was open")
	Game.s.cleared["1-1"] = 2
	Game.save()
	ok(Game.load_game(1) and Game.s.cleared.size() == 1, "and only once")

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
	ok(Game.rewards(Game.survival_run(), "S", 10).coins > Game.rewards(Game.survival_run(), "S", 5).coins * 1.9, "17 survival pays by wave")
	var it := Game.add_item("plate", 1, 4)
	Game.equip("toma", int(it.uid)); Game.equip("daigo", int(it.uid))
	ok(not Game.s.heroes.toma.gear.has("robe") and Game.wearer(int(it.uid)) == "daigo", "one wearer per item")
	var d: int = Game.stats("daigo").pdef
	Game.s.coins = 9999
	ok(Game.enhance(int(it.uid)) == "" and Game.stats("daigo").pdef > d, "enhancing helps")
	Game.sell(int(it.uid))
	ok(Game.s.heroes.daigo.gear.is_empty(), "sold gear is taken off")
	Game.best_gear("toma")
	Game.s.coins = 0; ok(Game.upgrade_skill("toma", "toma_1") != "", "no coins, no upgrade")
	for h in Game.s.team.map(func(t): return t.id): Game.remove(h)
	ok(Game.s.team.size() == 1 and Game.in_team("toma"), "team never empty")

## For the third star: rounds of won fights with nobody lost, for a player at the right level.
func _rounds() -> void:
	seed(4)
	var c := int(OS.get_environment("CH"))
	Game.s = JSON.parse_string(FileAccess.get_file_as_string("%s/%d.json" % [OS.get_environment("STATES"), c]))
	for st in Db.chapter(c).stages:
		var l := []
		var lost := 0
		var hp := []
		for i in 12:
			var b := Game.combat(Game.story_run(st.id).fights[0], {}, 300 + i).run()
			if b.outcome == "win": l.append(b.round_n)
			else: lost += 1
			if not b.stood.is_empty(): hp.append([b.stood.ids.size(), int(b.stood.boss * 100)])
		l.sort()
		print("%s %s %s lost %d %s" % [st.id, "BOSS" if st.get("boss", false) else "", l, lost, hp])
		_walk(run_of(st), st)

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

func _pay(q: Dictionary) -> void:
	for i in 3: Game.s.scrolls[i] = int(Game.s.scrolls[i]) + int(q.reward.scrolls[i])

func _balance() -> void:
	seed(4)
	Game.new_game(1)
	print("stage  win%  rounds  alive/team  score  team lv vs enemy   (each stage cleared once, no upgrades | best gear on)")
	var look_at: Array = Array(OS.get_environment("CH").split(",", false)).map(func(x): return int(x)) # which chapters to try out; the ones before are only walked through
	if look_at.is_empty(): look_at = [1]
	var states := OS.get_environment("STATES") # where the pretend player's save at the start of every chapter is kept
	var skip := 0
	if states != "" and OS.get_environment("CH") != "walk":
		skip = look_at[0]
		Game.s = JSON.parse_string(FileAccess.get_file_as_string("%s/%d.json" % [states, skip]))
	for st in Db.stages:
		if int(st.chapter) < skip: continue
		if OS.get_environment("CH") == "walk":
			if st.at == 0: FileAccess.open("%s/%d.json" % [states, int(st.chapter)], FileAccess.WRITE).store_string(JSON.stringify(Game.s))
			if int(st.chapter) == 10: return
			_walk(run_of(st), st)
			continue
		if int(st.chapter) > look_at.max(): break
		var run := Game.story_run(st.id)
		if not int(st.chapter) in look_at:
			_walk(run, st)
			continue
		var geared := series(run.fights[0], 16 if int(st.chapter) == 1 else 8, int(st.par))
		var keep := {}
		for h in Game.s.heroes: keep[h] = Game.s.heroes[h].gear; Game.s.heroes[h].gear = {}
		var bare := series(run.fights[0], 16 if int(st.chapter) == 1 else 8, int(st.par))
		for h in keep: Game.s.heroes[h].gear = keep[h]
		if OS.has_environment("DUMP"): FileAccess.open("%s/%s.json" % [OS.get_environment("DUMP"), st.id], FileAccess.WRITE).store_string(JSON.stringify(Game.s))
		print("%s   %3d   %4.1f   %.1f/%d   %3d   %d vs %d   | %3d" % [st.id, bare[0], bare[1], bare[2], Game.s.team.size(), bare[3], int(Game.s.heroes.toma.lv), int(st.lv), geared[0]])
		if geared[0] < 40: print("   ^ HARD")
		_walk(run, st)
	if look_at != [1]: return
	_after_story()

func run_of(st: Dictionary) -> Dictionary: return Game.story_run(st.id)

## Wins a stage and does what a sensible player does between two battles.
func _walk(run: Dictionary, st: Dictionary) -> void:
	if true:
		Game.finish(run, {"grade": "A", "stars": 3})
		for h in Game.s.heroes: Game.best_gear(h)
		if Game.s.bag.size() > 90: # sells what nobody wears, except the newest
			var last: int = Game.s.bag.size() - 30
			Game.s.bag = range(Game.s.bag.size()).filter(func(i): return i >= last or Game.wearer(int(Game.s.bag[i].uid)) != "").map(func(i): return Game.s.bag[i])
		if int(st.chapter) > 1: # skills with half of the coins, and a new life for one fighter at a time
			for x in Game.s.team:
				for k in Game.s.heroes[x.id].skills:
					if Game.skill_cost(x.id, k) < int(Game.s.coins) / 4: Game.upgrade_skill(x.id, k)
			var young: int = Game.s.heroes.keys().filter(func(x): return Game.reborn(x) > 0 and int(Game.s.heroes[x].lv) < Game.known(x)).size()
			if young == 0:
				for x in Game.s.team:
					if Game.rebirth_needs(x.id) == "":
						Game.rebirth(x.id)
						break
		# what the ledger gives on the way: story goals and the first lessons, scrolls read to the weakest of the team
		if st.id == "1-14": for q in Db.quests.list: if q.id in ["t_1", "t_2", "t_3", "t_4", "t_5", "t_6"]: _pay(q)
		for q in Db.quests.list: if q.kind == "main" and Quests.ready(q): Quests.claim(q)
		if true:
			if int(st.chapter) == 1 or int(st.at) % 5 == 4 or st.has("join"): Game.recommend()
			for q in Db.quests.list: if q.kind == "side" and OS.get_environment("CH") != "walk" and Quests.open(q) and not Quests.claimed(q) and Game.in_team(q.who):
				var sr := Quests.side_run(q)
				var res := series(sr.fights[0], 20 if int(st.chapter) == 1 else 6, 9)
				print("   errand %s with %s: %d%%  lv %d vs %d" % [q.id, q.who, res[0], int(Game.s.heroes.toma.lv), int(sr.lv)])
				Game.finish(sr, {"grade": "A", "stars": 3, "outcome": "win"})
				Quests.claim(q)
		for i in 3:
			while int(Game.s.scrolls[i]) > 0:
				var t: Array = Game.s.team.map(func(x): return x.id)
				t.sort_custom(func(x, y): return int(Game.s.heroes[x].lv) < int(Game.s.heroes[y].lv))
				if Quests.read_scrolls(i, t[0], 1) == 0: break

func _after_story() -> void:
	# Dungeons at the team level where they open and a little later, survival at several levels; best gear on.
	Game.recommend()
	var set_lv := func(lv: int): for h in Game.s.heroes: Game.s.heroes[h].lv = lv
	var bump := int(OS.get_environment("BUMP")) # for trying other dungeon levels
	for d in Db.modes.dungeons:
		var t := "%s:" % d.id
		for lv in ([5, 7, 9, 12] if d.id == "crypt" else [12, 16, 20]):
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
	set_lv.call(29)
	# Which fives beat the last boss? No single line-up should be the only answer.
	var ids: Array = Game.s.heroes.keys()
	for out in ids:
		Game.s.team = []
		for h in ids: if h != out: Game._place(h)
		var a := series(Game.story_run("1-39").fights[0], 25, 8)
		var b := series(Game.story_run("1-40").fights[0], 25, 10)
		print("without %-9s 1-39 %3d%%  1-40 %3d%%" % [out, a[0], b[0]])


## A pretend player climbs the whole Trial Tower after chapter 1: fights on, buys who they can, trains on the floor below after a loss.
func _tower_climb() -> void:
	seed(8)
	Game.new_game(1)
	for st in Db.chapter(1).stages:
		Game.finish(Game.story_run(st.id), {"grade": "A", "stars": 3})
		for h in Game.s.heroes: Game.best_gear(h)
	var fights := 0
	var lost := 0
	var t0 := Time.get_ticks_msec()
	while int(Game.s.tower) < 100 and Time.get_ticks_msec() - t0 < 95000:
		var n := int(Game.s.tower) + 1
		if fights % 6 == 0:
			Game.recommend()
			for t in Game.s.team:
				Game.best_gear(t.id)
				for k in Game.s.heroes[t.id].skills: Game.upgrade_skill(t.id, k)
		var won := false
		for i in 2:
			fights += 1
			var run := Game.tower_run(n)
			var r := BattleResultManager.build(Game.combat(run.fights[0], {}, fights).run(), 10)
			if r.outcome != "win": continue
			Game.finish(run, r)
			won = true
			break
		if won:
			if n % 10 == 0: print("floor %3d after %4d fights, team lv %d, power %d, %d lost tries, %s" % [n, fights, Game.s.team.map(func(t): return int(Game.s.heroes[t.id].lv)).max(), Game.team_power(), lost, " ".join(Game.s.team.map(func(t): return t.id))])
			continue
		lost += 1
		for i in 4:
			fights += 1
			Game.finish(Game.tower_run(maxi(1, n - 1)), {"grade": "A", "stars": 3})
	print("stopped at floor %d after %d fights" % [int(Game.s.tower), fights])

## Win rates on the Keeper floors at the Keeper's own level, skills raised, no equipment.
func _tower_top() -> void:
	Game.new_game(1)
	for h in Db.heroes: Game.add_hero(h)
	var teams := {"story": ["daigo", "akane", "toma", "shiori", "suzune"], "rare": ["isamu", "goro", "hayato", "ayaka", "chiyo"], "SSR": ["ganpachi", "raizo", "tsukasa", "hisame", "suiren"], "UR": ["tesshin", "tamaki", "shinogi", "kagari", "amane"], "LR": ["ryusen", "ikazu", "hagane", "asahiko", "senrei"]}
	for who in teams:
		Game.s.team = []
		for h in teams[who]: Game._place(h)
		var line := "%-6s" % who
		for n in [10, 20, 30, 40, 50, 60, 70, 80, 90, 100]:
			var run := Game.tower_run(n)
			for h in teams[who]:
				Game.s.heroes[h].lv = int(run.lv)
				for k in Game.s.heroes[h].skills: Game.s.heroes[h].skills[k] = clampi(int(run.lv) / 4, 1, 10)
			line += "  %d:%3d%%" % [n, series(run.fights[0], 12, 10)[0]]
		print(line)

## Three guards of six pictures and a fall of twenty, on pages the game can load.
func guards(id: String) -> bool:
	for k in {"guard": 18, "fall": 20}:
		var g: Dictionary = Db.sheets.get(id + "_" + k, {})
		if not g.has("fr") or (g.fr as Array).size() != {"guard": 18, "fall": 20}[k] or (g.tip as Array).size() != (g.fr as Array).size() or not FileAccess.file_exists("res://assets/units/%s_%s.webp.import" % [id, k]): return false
	return true
