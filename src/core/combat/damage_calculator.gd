class_name DamageCalculator
## The only place damage is worked out. See docs/COMBAT.md for the formula in words.
## This is our own formula. It is not claimed to match any other game's.
const BASE := 1.9
const VARIANCE := 0.04
const TONE_UP := 1.3
const TONE_DOWN := 0.8
const STRONG := {"ember": "gale", "gale": "stone", "stone": "tide", "tide": "ember", "dawn": "dusk", "dusk": "dawn"}
const EXHAUST_FROM := 14 # after this round everyone deals 10% more per extra round

static func tone(u: Combatant, t: Combatant) -> float:
	if u.tone == "omni": return TONE_UP if not t.weak.is_empty() else 1.0 # finds every weak point, never at a disadvantage
	if t.tone == "omni": return TONE_UP if u.tone in t.weak else 1.0
	if u.tone in t.weak or STRONG[u.tone] == t.tone: return TONE_UP
	if STRONG[t.tone] == u.tone and not u.tone in ["dawn", "dusk"]: return TONE_DOWN
	return 1.0

static func hit_chance(b: CombatManager, u: Combatant, t: Combatant) -> float:
	return clampf(0.95 + (CharacterStats.value(b, u, "acc") - CharacterStats.value(b, t, "eva")) / 100.0, 0.6, 1.0)

## Average damage before criticals and variance.
static func expected(b: CombatManager, u: Combatant, t: Combatant, e: Dictionary, boost := 1.0, wide := false, pierce := false) -> float:
	var phys: bool = e.type == "phys"
	var a := CharacterStats.value(b, u, "patk" if phys else "satk")
	var d := CharacterStats.value(b, t, "pdef" if phys else "sdef") * maxf(0.3, 1.0 - CharacterStats.mod(b, u, "ignore"))
	var x := a * float(e.coef) * boost * BASE * a / (a + d) * tone(u, t)
	var deal := CharacterStats.mod(b, u, "deal", t)
	if t.has("freeze") or t.has("slow"): deal += CharacterStats.mod(b, u, "deal_vs_cold", t)
	x *= maxf(0.1, 1.0 + deal)
	var taken := CharacterStats.mod(b, t, "taken") + CharacterStats.mod(b, t, "taken_phys" if phys else "taken_spirit")
	if wide and not pierce and FormationManager.covered(b, t): taken += float(b.db.formation.cover.taken)
	x *= clampf(1.0 + taken, 0.25, 2.5)
	if t.broken: x *= 1.4
	if e.has("vs") and e.vs.any(func(s): return t.has(s)): x *= 1.0 + float(e.bonus)
	if b.round_n > EXHAUST_FROM: x *= 1.0 + 0.1 * (b.round_n - EXHAUST_FROM)
	return x

static func roll(b: CombatManager, u: Combatant, t: Combatant, e: Dictionary, boost: float, wide: bool, pierce: bool) -> Dictionary:
	if b.rng.randf() >= hit_chance(b, u, t): return {"miss": true}
	var x := expected(b, u, t, e, boost, wide, pierce) * b.rng.randf_range(1.0 - VARIANCE, 1.0 + VARIANCE)
	var crit := b.rng.randf() * 100.0 < CharacterStats.value(b, u, "crit")
	if crit: x *= CharacterStats.value(b, u, "critdmg") / 100.0
	return {"miss": false, "amount": maxi(1, int(x)), "crit": crit, "tone": tone(u, t)}
