class_name StatusEffectManager
## Applies, ticks and removes effects. Every rule about an effect lives in data/statuses.json.

static func info(b: CombatManager, id: String) -> Dictionary: return b.db.statuses[id]

static func harmful(b: CombatManager, u: Combatant) -> Array:
	return u.status.keys().filter(func(k): return info(b, k).kind in ["debuff", "control"])

static func prevented(b: CombatManager, u: Combatant, what: String) -> String:
	for k in u.status:
		if what in info(b, k).get("prevents", []): return k
	return ""

## Chance after the target's resistance. Bosses and elites shrug off most control.
static func chance(b: CombatManager, u: Combatant, t: Combatant, id: String, base: float) -> float:
	if u.side == t.side: return base
	var c := base * clampf(1.0 - (CharacterStats.value(b, t, "res") - 10.0) / 100.0, 0.2, 1.1)
	if info(b, id).kind == "control" and t.rank != "": c *= 0.35
	return c

static func apply(b: CombatManager, u: Combatant, t: Combatant, e: Dictionary, forced := false) -> bool:
	var id: String = e.id
	if not t.alive(): return false
	var d := info(b, id)
	if not forced:
		if PassiveAbilityManager.immune(b, t, id):
			b.emit("resist", {"dst": t.idx, "id": id})
			return false
		for k in t.status:
			if id in info(b, k).get("immune", []):
				b.emit("resist", {"dst": t.idx, "id": id})
				return false
		if b.rng.randf() * 100.0 >= chance(b, u, t, id, float(e.get("chance", 100))):
			if float(e.get("chance", 100)) >= 70: b.emit("resist", {"dst": t.idx, "id": id})
			return false
	var old: Dictionary = t.status.get(id, {"turns": 0, "stacks": 0, "power": 0.0})
	var power := 0.0
	if d.has("dot"): power = CharacterStats.value(b, u, d.stat) * float(d.dot)
	elif d.has("ends"): power = CharacterStats.value(b, u, d.stat) # falls all at once when it runs out
	# An effect gained during its owner's own turn must not lose a turn immediately.
	var turns := int(e.turns) + (1 if b.acting == t.idx else 0)
	t.status[id] = {"turns": maxi(int(old.turns), turns), "stacks": mini(int(old.stacks) + 1, int(d.get("max_stacks", 1))), "power": maxf(old.power, power)}
	# Skills may set their own strength ("pct"). The stronger of the old and the new effect stays.
	var k := strength(d, e)
	if t.status[id].stacks > 0 and old.turns > 0: k = maxf(k, float(old.get("k", 1.0)))
	if k != 1.0: t.status[id].k = k
	b.emit("status", {"dst": t.idx, "id": id, "on": true})
	if u.side != t.side and not b.reacting: b.inflicted[id] = t
	return true

## How strong an effect is next to its normal strength in data/statuses.json.
static func strength(d: Dictionary, e: Dictionary) -> float:
	if not e.has("pct"): return 1.0
	var most := 0.0
	for v in d.get("mods", {}).values(): most = maxf(most, absf(float(v)))
	return float(e.pct) / most if most > 0.0 else 1.0

static func give_shield(b: CombatManager, u: Combatant, t: Combatant, amount: int) -> void:
	var now := t.shield()
	t.status.shield = {"turns": 3, "stacks": 1, "power": maxi(now, amount)}
	u.tally.shielded += maxi(0, amount - now)
	b.emit("shield", {"src": u.idx, "dst": t.idx, "amt": amount})

static func remove(b: CombatManager, t: Combatant, id: String) -> void:
	if t.status.erase(id): b.emit("status", {"dst": t.idx, "id": id, "on": false})

## Start of the owner's turn: damage and healing over time.
static func tick(b: CombatManager, u: Combatant) -> void:
	var more := 1.0 + CharacterStats.mod(b, u, "dot_taken")
	for id in u.status.keys():
		if not u.alive() or not u.status.has(id): continue
		var d := info(b, id)
		var s: Dictionary = u.status[id]
		if d.has("dot"): b.hurt(null, u, maxi(1, int(s.power * int(s.stacks) * (more + CharacterStats.mod(b, u, id + "_taken")))), {"dot": id})
		if d.has("dot_pct"): b.hurt(null, u, maxi(1, int(u.max_hp * float(d.dot_pct) * int(s.stacks) * (0.35 if u.rank == "boss" else 1.0) * more)), {"dot": id})
		if d.has("hot_pct"): b.heal(null, u, int(u.max_hp * float(d.hot_pct)))

## End of the owner's turn: durations run down.
static func expire(b: CombatManager, u: Combatant) -> void:
	for id in u.status.keys():
		if not u.status.has(id): continue
		u.status[id].turns -= 1
		if u.status[id].turns > 0: continue
		var end := info(b, id)
		var power: float = u.status[id].power
		remove(b, u, id)
		if end.has("ends"): b.hurt(null, u, maxi(1, int(power * float(end.ends) * (0.6 if u.rank == "boss" else 1.0))), {"dot": id})
		if not u.alive(): return
		var after: String = info(b, id).get("after", "")
		if after != "": u.status[after] = {"turns": 1, "stacks": 1, "power": 0.0}
