class_name CombatAI
## Picks an action from the fighter's own priority list (the "ai" rules in its data).

static func choose(b: CombatManager, u: Combatant) -> String:
	for r in u.ai:
		if not AbilityManager.usable(b, u, r.use): continue
		var t := TargetingManager.resolve(b, u, b.db.skills[r.use].target)
		if Conditions.ok(b, u, r.get("if", {}), t[0]): return r.use
	for id in u.skills:
		if b.db.skills[id].kind == "basic" and AbilityManager.usable(b, u, id): return id
	# Basic attack blocked (for example Rooted): use anything that still works.
	for id in u.skills:
		if AbilityManager.usable(b, u, id): return id
	return ""
