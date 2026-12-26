class_name PassiveAbilityManager
## Always-on modifiers and triggered reactions, all defined in data/passives.json.

static func mod(b: CombatManager, u: Combatant, key: String, target: Combatant) -> float:
	var m := 0.0
	for src in b.units:
		if not src.alive(): continue
		for id in src.passives:
			var p: Dictionary = b.db.passives[id]
			if p.when != "always" or not p.mods.has(key) or p.scope.begins_with("foe") == (src.side == u.side): continue
			if p.has("tones") and not u.tone in p.tones: continue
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
	for id in u.passives:
		var p: Dictionary = b.db.passives[id]
		if p.when != when: continue
		if p.has("on") and not p.on.any(func(s): return s in extra.get("inflicted", [])): continue
		var t: Combatant = targets[0] if not targets.is_empty() else null
		if not Conditions.ok(b, u, p.get("if", {}), t, extra): continue
		if p.has("chance") and b.rng.randf() * 100.0 >= float(p.chance): continue
		var list := targets
		if p.has("target"): list = TargetingManager.resolve(b, u, p.target)
		b.emit("passive", {"src": u.idx, "id": id})
		b.reacting = true
		for e in p.effects: AbilityManager.effect(b, u, {}, "", e, list)
		b.reacting = false

## A guardian may step in front of a single-target attack aimed at someone behind it.
static func intercept(b: CombatManager, t: Combatant) -> Combatant:
	for g in b.living(t.side):
		if g == t or g.row != 0 or t.row == 0 or StatusEffectManager.prevented(b, g, "act") != "": continue
		for id in g.passives:
			var p: Dictionary = b.db.passives[id]
			if p.when == "intercept" and b.rng.randf() * 100.0 < float(p.chance):
				b.emit("intercept", {"src": g.idx, "dst": t.idx})
				return g
	return t
