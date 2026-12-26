class_name Conditions
## One checker shared by AI rules, ability activation and passives. All listed conditions must hold.

static func ok(b: CombatManager, u: Combatant, c: Dictionary, t: Combatant = null, extra := {}) -> bool:
	for k in c:
		if not _one(b, u, k, c[k], t, extra): return false
	return true

static func _one(b: CombatManager, u: Combatant, k: String, v: Variant, t: Combatant, extra: Dictionary) -> bool:
	var allies := b.living(u.side)
	var foes := b.living(1 - u.side)
	match k:
		"self_hp_below": return u.pct() < float(v)
		"self_hp_above": return u.pct() > float(v)
		"self_has": return v.any(func(s): return u.has(s))
		"self_lacks": return not v.any(func(s): return u.has(s))
		"self_row": return u.row == int(v)
		"energy_min": return u.energy >= int(v)
		"ally_hp_below": return allies.any(func(a): return a.pct() < float(v))
		"hurt_allies": return allies.filter(func(a): return a.pct() < float(v[1])).size() >= int(v[0])
		"allies_dead_min": return b.units.filter(func(a): return a.side == u.side and not a.alive()).size() >= int(v)
		"ally_debuffs_min": return allies.reduce(func(n, a): return n + StatusEffectManager.harmful(b, a).size(), 0) >= int(v)
		"enemies_min": return foes.size() >= int(v)
		"front_enemies_min": return FormationManager.in_row(foes, FormationManager.front_row(foes)).size() >= int(v)
		"enemy_charging": return foes.any(func(f): return f.has("charge")) == bool(v)
		"enemy_resolve": return foes.any(func(f): return f.max_resolve > 0 and not f.broken) == bool(v)
		"round_every": return b.round_n % int(v) == 0
		"round_min": return b.round_n >= int(v)
		"target_has": return t != null and v.any(func(s): return t.has(s))
		"target_lacks": return t != null and not v.any(func(s): return t.has(s))
		"target_row": return t != null and t.row == int(v)
		"target_class": return t != null and t.cls == str(v)
		"target_hp_below": return t != null and t.pct() < float(v)
		"target_tone": return t != null and t.tone in v
		"ally_alive": return v.all(func(id): return allies.any(func(a): return a.id == id))
		"ally_lacks": return allies.any(func(a): return a.row == int(v[0]) and not a.has(v[1]))
		"foe_has_min": return foes.filter(func(f): return f.has(v[0])).size() >= int(v[1])
		"melee": return extra.get("melee", false) == bool(v)
	push_error("Unknown combat condition: " + k)
	return false
