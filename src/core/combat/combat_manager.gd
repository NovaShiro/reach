class_name CombatManager
extends RefCounted
## Runs a whole battle from a seed and records it as a list of events. No nodes and no drawing:
## the battle screen replays the events, so speed settings and skipping can never change a result.
const MAX_ROUNDS := 30
const MAX_EVENTS := 20000
var units: Array[Combatant] = []
var rng := RandomNumberGenerator.new()
var db: Dictionary
var enemy_db: Dictionary
var objective: Dictionary
var round_n := 0
var acting := -1
var reacting := false
var inflicted := {} # harmful effects landed by the current action: id -> last target
var events: Array = []
var outcome := ""
var stood := {} ## a fate battle: how the team stood when it had held out, before the story took over
var reason := ""
var seed_used := 0
var start_cards: Array = []
var blade: Combatant # the spirit blade: strikes on its own rounds, stands on no tile and cannot be hit
var blade_info := {}
var team_rise := 0.0 # a companion returns the first fallen fighter with this much health

## cfg: {team, foes, seed, objective, carry: {id: {hp, energy}}}; data: {skills, statuses, passives, formation, synergies, enemies}
func setup(cfg: Dictionary, data: Dictionary) -> CombatManager:
	db = data
	seed_used = int(cfg.get("seed", 0))
	if seed_used == 0: seed_used = randi() + 1
	rng.seed = seed_used
	objective = cfg.get("objective", {"type": "defeat_all"})
	for side in 2:
		var list: Array = cfg.team if side == 0 else cfg.foes
		var active := FormationManager.bonds(db.synergies, list) if side == 0 else []
		for d in list:
			var u := _add(d, side)
			for x in active: u.bonds.append(FormationManager.bond_mods(x, u.id))
			_ready_unit(u)
			var c: Dictionary = cfg.get("carry", {}).get(u.id, {}) if side == 0 else {}
			if not c.is_empty():
				u.hp = clampi(int(u.max_hp * float(c.hp)), 0, u.max_hp)
				u.energy = int(c.energy)
	_twist(cfg.get("twist", {}))
	_pets(cfg.get("pets", {}), cfg.get("carry", {}).is_empty())
	_blade(cfg.get("blade", {}))
	start_cards = units.map(func(u): return u.card())
	return self

## A special rule for the whole battle, such as a Trial Tower floor's. See data/tower.json.
func _twist(t: Dictionary) -> void:
	for u in units:
		var foe := u.side == 1
		for k in ["all", "foes" if foe else "team"] + (["foe_row%d" % u.row] if foe else []): if t.has(k): u.bonds.append(t[k])
		if foe and t.has("foe_energy"): u.energy = int(t.foe_energy)
		if not foe and t.has("team_energy"): u.energy = int(t.team_energy)
		if foe and t.has("foe_shield"): u.status.shield = {"turns": 3, "stacks": 1, "power": int(u.max_hp * float(t.foe_shield))}
		if foe and t.has("foe_haste"): u.status.haste = {"turns": int(t.foe_haste), "stacks": 1, "power": 0.0}

## Companions help from outside: fixed bonuses for the whole team, or against every enemy.
func _pets(p: Dictionary, fresh: bool) -> void:
	if p.is_empty(): return
	for u in units:
		var m: Dictionary = p.team if u.side == 0 else p.foes
		if m.is_empty(): continue
		u.bonds.append(m)
		if not m.has("hp"): continue
		var part := u.pct()
		u.max_hp = int(CharacterStats.value(self, u, "hp"))
		u.hp = int(u.max_hp * part)
	if fresh: for u in living(0): u.energy = mini(100, u.energy + int(p.energy))
	team_rise = float(p.rise)

func _blade(d: Dictionary) -> void:
	var team := living(0)
	if d.is_empty() or team.is_empty(): return
	blade_info = d
	var n := float(team.size())
	var atk: float = team.reduce(func(a, u): return a + maxf(CharacterStats.value(self, u, "patk"), CharacterStats.value(self, u, "satk")), 0.0) / n
	blade = Combatant.new({"id": d.id, "name": d.name, "tone": d.tone, "class": "assault", "row": 0, "slot": 0, "lv": 1, "skills": [], "stats": {"hp": 1, "patk": atk, "satk": atk, "pdef": 0, "sdef": 0, "spd": 100, "crit": 10, "critdmg": 150, "acc": 15, "eva": 0, "res": 0}}, 0)
	blade.max_hp = int(team.reduce(func(a, u): return a + u.max_hp, 0) / n)
	blade.hp = blade.max_hp

func _blade_turn() -> void:
	emit("blade", {"id": blade.id, "skill": blade_info.skill})
	reacting = true # nobody can answer a spirit
	for e in blade_info.effects:
		if finished(): break
		AbilityManager.effect(self, blade, {}, "", e, [])
	reacting = false
	emit("blade_end")

func _add(d: Dictionary, side: int) -> Combatant:
	var u := Combatant.new(d, side)
	u.idx = units.size()
	u.auras = PassiveAbilityManager.all_of(self, u, "always").map(func(x): return x[1])
	units.append(u)
	return u

func _ready_unit(u: Combatant) -> void:
	u.bonds.append_array(FormationManager.mods(db.formation, u.cls, u.row))
	u.max_hp = int(CharacterStats.value(self, u, "hp"))
	u.hp = u.max_hp

func living(side: int) -> Array:
	return units.filter(func(u): return u.side == side and u.hp > 0)

func emit(t: String, d := {}) -> void:
	d.t = t
	if int(d.get("src", 0)) < 0: d.erase("src") # the spirit blade has no place on the field
	if d.has("dst"): d.s = units[d.dst].snap()
	events.append(d)

# ---- flow ----
func run() -> CombatManager:
	for u in units.duplicate(): if u.alive(): PassiveAbilityManager.trigger(self, u, "battle_start", [u])
	while not finished():
		round_n += 1
		if round_n > MAX_ROUNDS or events.size() > MAX_EVENTS:
			_end("draw", "Time ran out")
			break
		var order := InitiativeManager.order(self)
		emit("round", {"n": round_n, "order": order})
		if blade and (round_n - 1) % int(blade_info.every) == 0: _blade_turn()
		for i in order:
			if finished(): break
			if units[i].alive() and units[i].rest != round_n: _turn(units[i])
		if not finished() and objective.type == "fate" and round_n >= int(objective.rounds): _fate()
		if not finished() and objective.type == "survive" and round_n >= int(objective.rounds): _end("win", "Held out for %d rounds" % round_n)
	return self

## The boss cannot be beaten, only withstood. Whoever is on their feet after the last round has done it; what follows belongs to the story.
func _fate() -> void:
	var boss: Combatant = units.filter(func(u): return u.side == 1 and u.rank == "boss")[0]
	stood = {"ids": living(0).map(func(u): return u.id), "boss": boss.pct()}
	boss.stats.acc = 999
	emit("phase", {"dst": boss.idx, "text": "It has finished playing with its food"})
	AbilityManager.execute(self, boss, objective.use)
	for i in 3: for u in living(0): hurt(boss, u, u.hp + u.shield())
	for u in living(0): # nothing brings anyone back from this
		u.hp = 0
		emit("death", {"dst": u.idx})

func _turn(u: Combatant) -> void:
	acting = u.idx
	emit("turn", {"src": u.idx})
	for k in u.cd: u.cd[k] = maxi(0, int(u.cd[k]) - 1)
	StatusEffectManager.tick(self, u)
	var drain := CharacterStats.mod(self, u, "regen")
	var mend := drain if u.alive() and u.hp < u.max_hp else 0.0
	if mend > 0.0: heal(null, u, int(u.max_hp * mend))
	if drain < 0.0 and u.alive(): hurt(null, u, maxi(1, int(-u.max_hp * drain)), {"dot": "wither"})
	if u.alive() and not finished():
		var stop := StatusEffectManager.prevented(self, u, "act")
		if stop != "": emit("skip", {"dst": u.idx, "why": stop})
		else:
			var bonus := int(CharacterStats.mod(self, u, "energy"))
			if bonus > 0: energy(u, bonus)
			PassiveAbilityManager.trigger(self, u, "turn", [u])
			var id := CombatAI.choose(self, u)
			var near := units.filter(func(x): return x.alive() and x != u)
			if u.has("chaos") and StatusEffectManager.prevented(self, u, "move") == "":
				id = u.skills.filter(func(k): return db.skills[k].kind == "basic")[0]
				AbilityManager.execute(self, u, id, [near[rng.randi() % near.size()]])
			elif id == "":
				energy(u, 15)
				emit("wait", {"dst": u.idx})
			else: AbilityManager.execute(self, u, id)
	if u.alive():
		StatusEffectManager.expire(self, u)
		if u.broken and not u.has("stun"):
			u.broken = false
			u.resolve = u.max_resolve
			emit("recover", {"dst": u.idx})
	acting = -1
	if not finished(): _check_phases()
	emit("sync", {"dst": u.idx})

func finished() -> bool:
	if outcome != "": return true
	var a := living(0).is_empty()
	var b := living(1).is_empty()
	if objective.type == "leader" and not b:
		b = not units.any(func(u): return u.side == 1 and u.rank == "boss" and u.alive())
	if a and not stood.is_empty(): _end("win", "Held out for %d rounds" % int(objective.rounds))
	elif a and b: _end("draw", "Both teams fell")
	elif b: _end("win", "The leader fell" if not living(1).is_empty() else "All enemies defeated")
	elif a: _end("lose", "Your team was defeated")
	return outcome != ""

func _end(o: String, why: String) -> void:
	outcome = o
	reason = why
	emit("end", {"outcome": o, "why": why})

func _check_phases() -> void:
	for u in living(1) + living(0):
		if u.phase >= u.phases.size() or u.pct() >= float(u.phases[u.phase].below): continue
		var p: Dictionary = u.phases[u.phase]
		u.phase += 1
		emit("phase", {"dst": u.idx, "text": p.text})
		for e in p.get("effects", []): StatusEffectManager.apply(self, u, u, e)
		for s in p.get("summon", []): summon(s[0], u.side, int(s[1]), int(s[2]), maxi(1, u.lv - 2))

func summon(id: String, side: int, row: int, slot: int, lv: int) -> void:
	for r in [row, 0, 1, 2]:
		for sl in [slot, 0, 1, 2]:
			if living(side).any(func(u): return u.row == r and u.slot == sl): continue
			var u := _add(make_enemy(db.enemies, id, lv, "", r, sl), side)
			_ready_unit(u)
			emit("summon", {"dst": u.idx, "card": u.card()})
			return

# ---- results of effects ----
func strike(u: Combatant, t: Combatant, e: Dictionary, boost: float, wide: bool, pierce: bool, melee: bool, part := false) -> bool:
	if t.has("dodge"): # one attack slips past, then the image is gone
		StatusEffectManager.remove(self, t, "dodge")
		emit("miss", {"src": u.idx, "dst": t.idx})
		return false
	var r := DamageCalculator.roll(self, u, t, e, boost, wide, pierce)
	if r.miss:
		emit("miss", {"src": u.idx, "dst": t.idx})
		return false
	if t.max_resolve > 0 and not t.broken:
		var chip := 1
		if int(e.get("hits", 1)) == 1: chip += (1 if r.tone > 1.0 else 0) + int(e.get("resolve", 0)) + int(CharacterStats.mod(self, u, "resolve"))
		t.resolve = maxi(0, t.resolve - chip)
	var tied := t.has("sewn")
	hurt(u, t, r.amount, {"crit": r.crit, "weak": r.tone > 1.0, "strong": r.tone < 1.0, "type": e.type})
	if tied: _down_the_thread(u, t, r.amount, e.type)
	if t.alive():
		if not part: energy(t, 8)
		if t.max_resolve > 0 and t.resolve <= 0 and not t.broken:
			t.broken = true
			t.status.erase("charge")
			emit("break", {"dst": t.idx})
			t.status.erase("steadfast")
			StatusEffectManager.apply(self, u, t, {"id": "stun", "turns": 1}, true)
	var steal := CharacterStats.mod(self, u, "lifesteal", t)
	if steal > 0: heal(u, u, int(r.amount * steal))
	if t.alive() and not part:
		answer(u, t, melee)
		if melee and t.has("counter") and u.alive() and StatusEffectManager.prevented(self, t, "act") == "":
			emit("counter", {"src": t.idx, "dst": u.idx})
			var c := DamageCalculator.expected(self, t, u, {"type": "phys", "coef": db.statuses.counter.counter})
			hurt(t, u, maxi(1, int(c)), {"type": "phys"})
	return true

## What being struck sets off.
func answer(u: Combatant, t: Combatant, melee: bool, gain := false) -> void:
	if gain: energy(t, 8)
	PassiveAbilityManager.trigger(self, u, "on_hit", [t])
	PassiveAbilityManager.trigger(self, t, "on_damaged", [u], {"melee": melee})

## Fighters who are Sewn Together share the pain: a part of every hit is split between the others on the thread.
func _down_the_thread(u: Combatant, t: Combatant, amount: int, type: String) -> void:
	var rest := living(t.side).filter(func(x): return x != t and x.has("sewn"))
	if rest.is_empty(): return
	var each := maxi(1, int(amount * float(db.statuses.sewn.share) / rest.size()))
	for x in rest: if x.alive(): hurt(u, x, each, {"type": type, "sewn": t.idx})

func hurt(u: Combatant, t: Combatant, amount: int, info := {}) -> void:
	var left := amount
	if t.has("shield"):
		var soak := mini(t.shield(), left)
		left -= soak
		t.status.shield.power -= soak
		if t.status.shield.power <= 0: t.status.erase("shield")
	if left >= t.hp and not t.endured:
		var last := PassiveAbilityManager.all_of(self, t, "endure")
		if not last.is_empty(): # the blow lands, but the fighter stays up
			t.endured = true
			left = 0
			t.hp = maxi(1, int(t.max_hp * float(last[0][1].pct) * 0.01))
			emit("passive", {"src": t.idx, "id": last[0][0]})
	left = mini(left, t.hp)
	if objective.type == "fate" and t.rank == "boss": left = clampi(left, 0, maxi(0, t.hp - int(t.max_hp * 0.35))) # it cannot be beaten today
	t.hp -= left
	t.tally.taken += left
	if u != null and u.side != t.side: u.tally.dealt += left
	info.dst = t.idx
	info.amt = amount
	if u != null: info.src = u.idx
	emit("dmg", info)
	if t.hp > 0: return
	t.status.clear()
	if u != null and u != t: u.tally.kills += 1
	emit("death", {"dst": t.idx})
	if u != null: PassiveAbilityManager.trigger(self, t, "on_death", [u])
	if u != null and u.alive(): PassiveAbilityManager.trigger(self, u, "on_kill", [t])
	for a in living(t.side): PassiveAbilityManager.trigger(self, a, "on_ally_death", [t])
	var again := PassiveAbilityManager.all_of(self, t, "rise")
	if not t.risen and not again.is_empty():
		t.risen = true
		emit("passive", {"src": t.idx, "id": again[0][0]})
		revive(t, float(again[0][1].pct))
	elif t.side == 0 and team_rise > 0.0:
		var back := team_rise
		team_rise = 0.0
		revive(t, back)

## Never revives: a fallen fighter only returns through revive().
func heal(u: Combatant, t: Combatant, amount: int) -> void:
	if not t.alive() or t.has("wither"): return
	var x := float(amount) * (1.0 + CharacterStats.mod(self, t, "healed"))
	if u != null: x *= 1.0 + CharacterStats.mod(self, u, "heal")
	var real := clampi(int(x), 0, t.max_hp - t.hp)
	t.hp += real
	if u != null: u.tally.healed += real
	emit("heal", {"src": u.idx if u != null else t.idx, "dst": t.idx, "amt": real})

func revive(t: Combatant, pct: float) -> void:
	# If someone has taken the place since, use the next free one.
	for r in [t.row, 0, 1, 2]:
		for sl in [t.slot, 0, 1, 2]:
			if living(t.side).any(func(x): return x.row == r and x.slot == sl): continue
			t.row = r
			t.slot = sl
			t.hp = maxi(1, int(t.max_hp * pct * 0.01))
			t.status.clear()
			t.energy = 0
			emit("revive", {"dst": t.idx, "row": r, "slot": sl})
			return

func energy(u: Combatant, n: int) -> void:
	if n > 0 and u.has("hollow"): return
	if n > 0: n = int(n * maxf(0.2, 1.0 + CharacterStats.mod(self, u, "energy_gain")))
	u.energy = clampi(u.energy + n, 0, 100)

## Builds an enemy from data at a level. rank: "", "elite" or "boss".
static func make_enemy(edb: Dictionary, id: String, lv: int, rank: String, row: int, slot: int, tune: Dictionary = {}) -> Dictionary:
	var d: Dictionary = edb[id].duplicate(true)
	var g := 1.0 + 0.085 * (lv - 1)
	var rank_key := rank
	if edb[id].has("rarity") and tune.has("fighter"): rank_key = "fighter_elite" if rank != "" else "fighter"
	var hard: Dictionary = tune.get(rank_key, {"hp": 1.0, "atk": 1.0})
	for k in ["hp", "patk", "satk", "pdef", "sdef"]: d.stats[k] = float(d.stats[k]) * g
	d.stats.hp *= float(hard.hp)
	for k in ["patk", "satk"]: d.stats[k] *= float(hard.atk)
	d.merge({"id": id, "name": d.name.get_slice(" ", 0) if edb[id].has("rarity") else d.name, "lv": lv, "rank": rank, "row": row, "slot": slot}, true)
	return d
