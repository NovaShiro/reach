class_name CharacterStats
## Turns base numbers plus every active modifier into the value combat uses.
## Percent keys multiply; the rest add points.
const PERCENT := ["hp", "patk", "satk", "pdef", "sdef", "spd"]

static func value(b: CombatManager, u: Combatant, key: String) -> float:
	var m := mod(b, u, key)
	if key in PERCENT: return maxf(1.0, float(u.stats[key]) * maxf(0.2, 1.0 + m))
	return float(u.stats.get(key, 0)) + m

## Sum of one modifier from formation, bonds, statuses and passives. target gives context to conditions.
static func mod(b: CombatManager, u: Combatant, key: String, target: Combatant = null) -> float:
	var m := 0.0
	for d in u.bonds: m += float(d.get(key, 0.0))
	for id in u.status:
		m += float(b.db.statuses[id].get("mods", {}).get(key, 0.0)) * int(u.status[id].stacks) * float(u.status[id].get("k", 1.0))
	return m + PassiveAbilityManager.mod(b, u, key, target)
