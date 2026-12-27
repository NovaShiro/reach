class_name PassiveAbilityManager
## Always-on modifiers and triggered reactions, all defined in data/passives.json.

## A passive is one rule, or several under "parts" that share a name.
static func parts(p: Dictionary) -> Array: return p.get("parts", [p])

static func all_of(b: CombatManager, u: Combatant, when: String) -> Array:
	var out := []
	for id in u.passives:
		for p in parts(b.db.passives[id]): if p.when == when: out.append([id, p])
	return out

static func immune(b: CombatManager, u: Combatant, status: String) -> bool:
	return all_of(b, u, "immune").any(func(x): return status in x[1].to)

static func mod(b: CombatManager, u: Combatant, key: String, target: Combatant) -> float:
	var m := 0.0
	for src in b.units:
		if not src.alive(): continue
		for x in src.auras:
			var p: Dictionary = x
			if not p.mods.has(key) or p.scope.begins_with("foe") == (src.side == u.side): continue
			if p.has("tones") and not Db.fits(u.tone, p.tones): continue
			var hit := false
			match p.scope:
				"self": hit = src == u
				"allies", "foes": hit = true
				"row0", "foe_row0": hit = u.row == 0
				"row1", "foe_row1": hit = u.row == 1
				"row2", "foe_row2": hit = u.row == 2
			if not hit or not Conditions.ok(b, u, p.get("if", {}), target): continue
			var n := 1.0
			if p.get("per_lost", false): n = floorf((1.0 - src.pct()) * 10.0 + 0.001) # for every 10% health lost
			if p.has("per_ally"): n = b.living(u.side).filter(func(x): return x.id == p.per_ally and x != u).size()
			m += float(p.mods[key]) * n
	return m

## Runs u's reactions to an event. Reactions never set off further reactions.
static func trigger(b: CombatManager, u: Combatant, when: String, targets: Array, extra := {}) -> void:
	if b.reacting: return
	for x in all_of(b, u, when):
		var id: String = x[0]
		var p: Dictionary = x[1]
		if p.has("on") and not p.on.any(func(s): return s in extra.get("inflicted", [])): continue
		var spent := "%s|%s" % [id, when]
		if p.has("limit") and int(u.used.get(spent, 0)) >= int(p.limit): continue
		var t: Combatant = targets[0] if not targets.is_empty() else null
		if not Conditions.ok(b, u, p.get("if", {}), t, extra): continue
		if p.has("chance") and b.rng.randf() * 100.0 >= float(p.chance): continue
		var list := targets
		if p.has("target"): list = TargetingManager.resolve(b, u, p.target)
		u.used[spent] = int(u.used.get(spent, 0)) + 1
		b.emit("passive", {"src": u.idx, "id": id})
		b.reacting = true
		for e in p.effects: AbilityManager.effect(b, u, {}, "", e, list)
		b.reacting = false

## A guardian may step in front of a single-target attack aimed at someone behind it.
static func intercept(b: CombatManager, t: Combatant) -> Combatant:
	for g in b.living(t.side):
		if g == t or g.row != 0 or t.row == 0 or StatusEffectManager.prevented(b, g, "act") != "": continue
		for x in all_of(b, g, "intercept"):
			var p: Dictionary = x[1]
			if b.rng.randf() * 100.0 < float(p.chance):
				b.emit("intercept", {"src": g.idx, "dst": t.idx})
				return g
	return t
