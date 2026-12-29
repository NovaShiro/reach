class_name AbilityManager
const BASIC_GAIN := 35 # Resonance from a basic attack for fighters with one big skill; monsters with more skills gain 25
## Checks whether abilities can be used and carries out their effects.

static func usable(b: CombatManager, u: Combatant, id: String) -> bool:
	var a: Dictionary = b.db.skills[id]
	if int(u.cd.get(id, 0)) > 0 or u.energy < int(a.get("cost", 0)): return false
	if a.has("limit") and int(u.used.get(id, 0)) >= int(a.limit): return false
	if a.kind != "basic" and StatusEffectManager.prevented(b, u, "skills") != "": return false
	if a.get("move", false) and StatusEffectManager.prevented(b, u, "move") != "": return false
	if a.has("if") and not Conditions.ok(b, u, a["if"]): return false
	return not TargetingManager.resolve(b, u, a.target).is_empty()

## forced: the targets a Bewildered fighter stumbles into, friend or foe.
static func execute(b: CombatManager, u: Combatant, id: String, forced := []) -> void:
	var a: Dictionary = b.db.skills[id]
	var list := TargetingManager.resolve(b, u, a.target) if forced.is_empty() else forced
	u.energy -= int(a.get("cost", 0))
	u.used[id] = int(u.used.get(id, 0)) + 1
	if a.has("cd"): u.cd[id] = int(a.cd) + 1
	if a.get("ends_turn", false): u.rest = b.round_n
	b.inflicted.clear()
	if forced.is_empty() and a.target.side == "enemy" and a.target.shape == "one": list = [PassiveAbilityManager.intercept(b, list[0])]
	b.emit("skill", {"src": u.idx, "id": id, "targets": list.map(func(t): return t.idx)})
	for e in a.effects:
		if b.finished(): break
		effect(b, u, a, id, e, list)
	_react_to_inflicted(b, u)
	if a.kind == "ult" and u.alive() and not b.finished(): PassiveAbilityManager.trigger(b, u, "on_big", list)
	if u.alive() and a.kind != "ult": b.energy(u, (BASIC_GAIN if u.skills.size() == 2 else 25) if a.kind == "basic" else 18)

static func effect(b: CombatManager, u: Combatant, a: Dictionary, id: String, e: Dictionary, targets: Array) -> void:
	var boost := 1.0 + 0.08 * (int(u.skill_lv.get(id, 1)) - 1)
	var list := group(b, u, e, targets)
	if e.has("if"): list = list.filter(func(t): return Conditions.ok(b, u, e["if"], t))
	if list.is_empty(): return
	match e.do:
		"damage": _damage(b, u, a, e, list, boost)
		"heal":
			for t in list:
				if t.alive(): b.heal(u, t, int(CharacterStats.value(b, u, "satk") * float(e.coef) * boost))
			PassiveAbilityManager.trigger(b, u, "on_heal", list.filter(func(t): return t.alive()))
		"heal_pct":
			for t in list:
				if t.alive(): b.heal(u, t, int(t.max_hp * float(e.pct) * 0.01 * boost))
		"shield":
			var amount := int(u.max_hp * float(e.hp) * boost * (1.0 + CharacterStats.mod(b, u, "heal")))
			for t in list:
				if t.alive(): StatusEffectManager.give_shield(b, u, t, amount)
		"status":
			for t in list: StatusEffectManager.apply(b, u, t, e)
		"remove":
			for t in list: StatusEffectManager.remove(b, t, e.id)
		"cleanse":
			for t in list:
				for s in StatusEffectManager.harmful(b, t).slice(0, int(e.count)): StatusEffectManager.remove(b, t, s)
		"dispel":
			for t in list:
				for s in t.status.keys().filter(func(k): return b.db.statuses[k].kind == "buff" and not b.db.statuses[k].get("lasting", false)).slice(0, int(e.count)): StatusEffectManager.remove(b, t, s)
		"burst": # sets off an effect that is already on the target, using it up
			for t in list:
				if not t.alive() or not t.has(e.id) or not u.alive(): continue
				var n := int(t.status[e.id].stacks)
				StatusEffectManager.remove(b, t, e.id)
				b.hurt(u, t, maxi(1, int(DamageCalculator.expected(b, u, t, e, boost) * n)), {"type": e.type, "burst": e.id})
		"energy":
			for t in list: if t.alive(): b.energy(t, int(e.amount))
		"interrupt":
			for t in list:
				if t.alive() and t.has("charge"):
					StatusEffectManager.remove(b, t, "charge")
					b.emit("interrupt", {"dst": t.idx})
		"revive":
			for t in list: if not t.alive(): b.revive(t, float(e.pct) * boost)
		_: push_error("Unknown ability effect: " + str(e.do))

## Who one part of an ability reaches. Without "to" it is whoever the ability was aimed at.
## Rows follow where fighters stand: row0 Vanguard, row1 Assault, row2 Support. "tones" narrows to those tones.
static func group(b: CombatManager, u: Combatant, e: Dictionary, targets: Array) -> Array:
	var list := targets
	var foes := b.living(1 - u.side)
	var to: String = e.get("to", "")
	match to:
		"", "targets": pass
		"self": list = [u]
		"allies": list = b.living(u.side)
		"others": list = b.living(u.side).filter(func(t): return t != u)
		"row0", "row1", "row2": list = b.living(u.side).filter(func(t): return t.row == int(to[3]))
		"foes": list = foes
		"foes_hit": list = targets.filter(func(t): return t.side != u.side and t.alive())
		"fallen": list = b.units.filter(func(t): return t.side == u.side and not t.alive())
		"foe_row0", "foe_row1", "foe_row2": list = foes.filter(func(t): return t.row == int(to[7]))
		"foe_random":
			list = []
			while list.size() < int(e.get("n", 1)) and not foes.is_empty(): list.append(foes.pop_at(b.rng.randi() % foes.size()))
		_: push_error("Unknown effect group: " + to)
	return list.filter(func(t): return Db.fits(t.tone, e.tones)) if e.has("tones") else list

## Teammates answer once per action to the harmful effects it landed, whoever caused them.
static func _react_to_inflicted(b: CombatManager, u: Combatant) -> void:
	if b.inflicted.is_empty() or b.finished(): return
	var landed := b.inflicted.duplicate()
	for a in b.living(u.side): PassiveAbilityManager.trigger(b, a, "on_inflict", landed.values(), {"inflicted": landed.keys()})

## One attack that burns on over several hits: the same damage in smaller pieces. An image only slips past one of them. Being struck counts once,
## at the end, and whoever has just been kept or brought back from death is not struck again by the same beam.
static func _beam(b: CombatManager, u: Combatant, a: Dictionary, e: Dictionary, list: Array, boost: float, wide: bool) -> void:
	var spared := {}
	var met := {}
	for h in int(e.hits):
		for t: Combatant in list:
			if not t.alive() or not u.alive() or spared.has(t.idx): continue
			var was := [t.endured, t.risen, b.team_rise]
			if b.strike(u, t, e, boost, wide, a.get("target", {}).get("pierce", false), false, true): met[t.idx] = t
			if [t.endured, t.risen, b.team_rise] != was: spared[t.idx] = true
	for t: Combatant in met.values(): if t.alive(): b.answer(u, t, false, true)

static func _damage(b: CombatManager, u: Combatant, a: Dictionary, e: Dictionary, list: Array, boost: float) -> void:
	var random: bool = not e.has("to") and a.get("target", {}).get("shape", "") == "random"
	var again: bool = not e.has("to") and a.get("target", {}).get("shape", "") == "again" and list.size() == 1
	var wide := list.size() > 1 and not random
	var melee: bool = a.get("move", false)
	if e.get("beam", false):
		_beam(b, u, a, e, list, boost, wide)
		return
	for h in int(e.get("hits", 1)):
		var now := list
		if random:
			var pool := b.living(1 - u.side)
			if pool.is_empty(): return
			now = [pool[b.rng.randi() % pool.size()]]
		elif again and h > 0: # every blow looks for its own target
			var next := TargetingManager.resolve(b, u, a.target)
			if next.is_empty(): return
			now = next
			if not next[0] in list: list.append(next[0]) # what follows reaches everyone who was struck
		for t in now:
			if t.alive() and u.alive(): b.strike(u, t, e, boost, wide, a.get("target", {}).get("pierce", false), melee)
