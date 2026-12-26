class_name TargetingManager
## Decides who an ability hits, from its data: side, pick, shape and pierce.
## Normal attacks may only aim at the front-most occupied row; "pierce" lifts that. Taunt narrows normal attacks further.

static func resolve(b: CombatManager, u: Combatant, target: Dictionary) -> Array:
	var ally: bool = target.side == "ally"
	var pool := b.living(u.side if ally else 1 - u.side)
	if target.pick == "dead":
		pool = b.units.filter(func(x): return x.side == u.side and not x.alive())
		return [] if pool.is_empty() else [_pick(b, u, pool, "strongest")]
	if pool.is_empty(): return []
	if target.pick == "self" and target.shape == "one": return [u]
	if target.shape in ["all", "random"]: return pool
	var aim := pool if ally or target.get("pierce", false) else reachable(pool)
	var main := _pick(b, u, aim, target.pick)
	match target.shape:
		"row": return [main] + pool.filter(func(x): return x.row == main.row and x != main)
		"lane": return [main] + pool.filter(func(x): return x.slot == main.slot and x != main)
		"splash": return [main] + pool.filter(func(x): return x.row == main.row and absi(x.slot - main.slot) == 1)
		"multi":
			var rest := aim.filter(func(x): return x != main)
			_sort(b, u, rest, target.pick)
			return [main] + rest.slice(0, int(target.get("count", 2)) - 1)
	return [main]

static func reachable(foes: Array) -> Array:
	var front := FormationManager.in_row(foes, FormationManager.front_row(foes))
	var taunt := front.filter(func(x): return x.has("taunt"))
	return front if taunt.is_empty() else taunt

static func _pick(b: CombatManager, u: Combatant, pool: Array, how: String) -> Combatant:
	var p := pool.duplicate()
	_sort(b, u, p, how)
	return p[0]

static func _sort(b: CombatManager, u: Combatant, pool: Array, how: String) -> void:
	var key := {}
	for x in pool: key[x] = _score(b, u, x, how)
	pool.sort_custom(func(x, y): return key[x] < key[y] if not is_equal_approx(key[x], key[y]) else x.idx < y.idx)

## Lowest score is chosen first.
static func _score(b: CombatManager, u: Combatant, x: Combatant, how: String) -> float:
	var near := absi(x.slot - u.slot) + x.row * 0.1
	match how:
		"weakest": return x.hp + x.shield() + near
		"lowest_pct": return x.pct() * 1000.0 + near
		"strongest": return -maxf(CharacterStats.value(b, x, "patk"), CharacterStats.value(b, x, "satk"))
		"fastest": return -CharacterStats.value(b, x, "spd")
		"support": return (0.0 if x.cls == "support" else 100.0) - x.row * 10 + near
		"row0", "row1", "row2": return absi(x.row - int(how[3])) * 100000.0 + near # that row, or the closest one still standing
		"rear": return -x.row * 100000.0 + x.hp
	return near
