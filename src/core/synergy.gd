class_name Synergy
## Who works well with whom, read from the skills and passives themselves, so the advice always matches what happens in battle.
## A link is {from, to, w, text}: "from" sets something up and "to" profits. Effects that help everyone alike are not links.

static func first(id: String) -> String: return Db.unit_name(id).get_slice(" ", 0)
## Every rule of a fighter's passives, each carrying the passive's name.
static func _passives(id: String) -> Array:
	var out := []
	for p in Db.heroes[id].passives:
		for x in PassiveAbilityManager.parts(Db.passives[p]): out.append(x.merged({"name": Db.passives[p].name}))
	return out

static func home(id: String) -> int: return FormationManager.CLASS_ROW[Db.heroes[id]["class"]]

## Every status a fighter puts on enemies (foes = true) or on an ally like "on" (foes = false).
static func _gives(id: String, foes: bool, on := "") -> Dictionary:
	var out := {}
	for k in Db.heroes[id].skills:
		var a: Dictionary = Db.skills[k]
		for e in a.effects:
			if e.do != "status" and not (e.do == "energy" and not foes): continue
			if e.do == "status" and (Db.statuses[e.id].kind == "buff") == foes: continue
			if not foes and not _reaches(a, e, on): continue
			out["energy" if e.do == "energy" else e.id] = a.name
	return out

static func _reaches(a: Dictionary, e: Dictionary, on: String) -> bool:
	if e.has("tones") and not Db.fits(Db.heroes[on].tone, e.tones): return false
	var to: String = e.get("to", "")
	if to == "": return a.target.side == "ally" and a.target.pick != "self" and a.target.shape != "one" or a.target.shape == "all" and a.target.side == "ally"
	return to in ["allies", "others"] or to == "row%d" % home(on)

## Aimed help is worth pointing out; help for the whole team is not.
static func _aimed(id: String, on: String) -> Dictionary:
	var out := {}
	for k in Db.heroes[id].skills:
		var a: Dictionary = Db.skills[k]
		for e in a.effects:
			var special: bool = e.get("to", "").begins_with("row") or e.has("tones")
			if special and e.do in ["status", "energy"] and _reaches(a, e, on): out["energy" if e.do == "energy" else e.id] = a.name
	return out

## Which enemy conditions a fighter profits from: condition -> what profits.
static func _wants(id: String) -> Dictionary:
	var out := {}
	for k in Db.heroes[id].skills:
		for e in Db.skills[k].effects:
			for s in e.get("vs", []): out[s] = Db.skills[k].name
			if e.do == "burst": out[e.id] = Db.skills[k].name
	for d in _passives(id):
		for s in d.get("if", {}).get("target_has", []) + d.get("on", []): out[s] = d.name
	return out

static func links(a: String, b: String) -> Array:
	var out := []
	for x in [[a, b], [b, a]]:
		var from: String = x[0]
		var to: String = x[1]
		var gives := _gives(from, true)
		var wants := _wants(to)
		var by := {}
		for s in wants:
			if gives.has(s):
				if not by.has(wants[s]): by[wants[s]] = []
				by[wants[s]].append(Db.statuses[s].name)
		for w in by: out.append({"from": from, "to": to, "w": 3, "text": "%s causes %s, which powers %s's %s" % [first(from), " and ".join(by[w]), first(to), w]})
		var buffs := _gives(from, false, to)
		for d in _passives(to):
			if d.when == "always" and d.scope == "allies":
				var have: Array = d.get("if", {}).get("self_has", []).filter(func(s): return _gives(from, false, from).has(s) or buffs.has(s) or _self_gives(from).has(s))
				if not have.is_empty(): out.append({"from": from, "to": to, "w": 2, "text": "%s brings %s, which powers %s's %s" % [first(from), Db.statuses[have[0]].name, first(to), d.name]})
		for d in _passives(from):
			if d.when != "always" or d.scope == "self" or d.scope.begins_with("foe"): continue
			if d.has("tones") and Db.fits(Db.heroes[to].tone, d.tones): out.append({"from": from, "to": to, "w": 2, "text": "%s's %s strengthens %s fighters like %s" % [first(from), d.name, Db.heroes[to].tone.capitalize(), first(to)]})
			elif d.scope == "row%d" % home(to): out.append({"from": from, "to": to, "w": 1, "text": "%s's %s helps the row %s stands in" % [first(from), d.name, first(to)]})
		var aimed := _aimed(from, to)
		if not aimed.is_empty():
			var names := aimed.keys().slice(0, 2).map(func(s): return "Resonance" if s == "energy" else Db.statuses[s].name)
			var role: String = Db.heroes[to]["class"]
			var key: bool = role == "assault" and aimed.keys().any(func(s): return s in ["energy", "atk_up", "blaze", "crit_up"]) or role == "vanguard" and aimed.keys().any(func(s): return s in ["oath", "def_up", "counter"])
			out.append({"from": from, "to": to, "w": 3 if key else 1, "text": "%s gives %s to %s's row" % [first(from), " and ".join(names), first(to)]})
	for s in Db.synergies:
		if s.has("needs") and a in s.needs and b in s.needs: out.append({"from": a, "to": b, "w": 3, "text": "%s bond. %s" % [s.name, s.desc]})
	out.sort_custom(func(x, y): return x.w > y.w)
	return out

static func _self_gives(id: String) -> Dictionary:
	var out := {}
	for k in Db.heroes[id].skills:
		for e in Db.skills[k].effects:
			if e.do == "status" and Db.statuses[e.id].kind == "buff" and Db.skills[k].target.side == "ally": out[e.id] = 1
	return out

static func score(a: String, b: String) -> int:
	return links(a, b).reduce(func(n, l): return n + l.w, 0)

## Best partners first: [{id, score, links}]
static func partners(id: String, among: Array) -> Array:
	var out := []
	for o in among:
		if o == id: continue
		var l := links(id, o)
		if not l.is_empty(): out.append({"id": o, "links": l, "score": l.reduce(func(n, x): return n + x.w, 0)})
	out.sort_custom(func(x, y): return x.score > y.score)
	return out

## All links inside a team, strongest first.
static func team(ids: Array) -> Array:
	var out := []
	for i in ids.size():
		for j in range(i + 1, ids.size()): out.append_array(links(ids[i], ids[j]))
	out.sort_custom(func(x, y): return x.w > y.w)
	return out

static func total(ids: Array) -> int:
	return team(ids).reduce(func(n, l): return n + l.w, 0)

static func word(ids: Array) -> String:
	var pairs := ids.size() * (ids.size() - 1) / 2.0
	if pairs < 1: return ""
	var v := total(ids) / pairs
	return "Excellent" if v >= 1.5 else ("Good" if v >= 0.9 else ("Fair" if v >= 0.4 else "Simple"))
