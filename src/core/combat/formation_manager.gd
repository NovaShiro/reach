class_name FormationManager
## Three rows of three places. Empty places and empty rows are normal.
const ROWS := 3
const SLOTS := 3
const CLASS_ROW := {"vanguard": 0, "assault": 1, "support": 2}

static func in_row(units: Array, row: int) -> Array:
	return units.filter(func(u): return u.row == row)

static func front_row(units: Array) -> int:
	var r := 99
	for u in units: r = mini(r, u.row)
	return r

static func covered(b: CombatManager, t: Combatant) -> bool:
	return front_row(b.living(t.side)) < t.row

## Modifiers a fighter gets from where it stands. The match bonus needs role and row to agree.
static func mods(rules: Dictionary, cls: String, row: int) -> Array:
	var r: Dictionary = rules.rows[row]
	var out := [r.mods]
	if CLASS_ROW[cls] == row: out.append(r.match.mods)
	return out

## Team bonds that are active for these fighters. Each entry of team: {id, row, tone}.
static func bonds(list: Array, team: Array) -> Array:
	var ids := team.map(func(t): return t.id)
	var rows := {}
	var tones := {}
	for t in team:
		rows[int(t.row)] = 1
		tones[t.tone] = tones.get(t.tone, 0) + 1
	var omni: int = tones.get("omni", 0) # they count as every element
	tones.erase("omni")
	var same: int = omni + (tones.values().max() if not tones.is_empty() else 0)
	return list.filter(func(s): return omni >= int(s.get("omni", 0)) and tones.size() >= int(s.get("elements", 0)) and s.get("needs", []).all(func(n): return n in ids) and rows.size() >= int(s.get("rows", 0)) and same >= int(s.get("same_tone", 0)))

static func bond_mods(bond: Dictionary, id: String) -> Dictionary:
	return bond.get("all", bond.get("each", {}).get(id, {}))
