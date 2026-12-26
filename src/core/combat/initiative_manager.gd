class_name InitiativeManager
## Action order, worked out once at the start of each round and then fixed for that round.

static func order(b: CombatManager) -> Array:
	var list := []
	for u in b.units:
		if not u.alive(): continue
		# Bosses with two actions take the second at 45% of their Speed, so it lands late in the round.
		for n in u.actions: list.append([u, CharacterStats.value(b, u, "spd") * (1.0 if n == 0 else 0.45)])
	list.sort_custom(func(x, y): return _before(b, x, y))
	return list.map(func(e): return e[0].idx)

## Ties: higher unmodified Speed, then the side favoured this round (it alternates), then row, place and index.
static func _before(b: CombatManager, x: Array, y: Array) -> bool:
	if not is_equal_approx(x[1], y[1]): return x[1] > y[1]
	var p: Combatant = x[0]
	var q: Combatant = y[0]
	if p.stats.spd != q.stats.spd: return p.stats.spd > q.stats.spd
	if p.side != q.side: return p.side == (b.round_n + 1) % 2
	if p.row != q.row: return p.row < q.row
	if p.slot != q.slot: return p.slot < q.slot
	return p.idx < q.idx
