class_name Spirits
## Spirit blades (a sixth helper that strikes on rounds 1, 5, 9...) and spirit companions (bonuses for the whole team).
const FRESH := {"blades": {}, "blade": "", "pets": {}, "pet_team": [], "fruit": 0}

# ---- spirit blades ----
static func blade(id: String) -> Dictionary:
	for b in Db.blades.list: if b.id == id: return b
	return {}

static func blade_index(id: String) -> int: return Db.blades.list.map(func(b): return b.id).find(id)

## The first blade is with you from the start.
static func own() -> Dictionary:
	if Game.s.blades.is_empty():
		var id: String = Db.blades.list[0].id
		Game.s.blades[id] = {"lv": 1, "pct": 0}
		Game.s.blade = id
	return Game.s.blades

## How far one arena battle takes a beast, in percent of the way to the next one.
static func blade_step(id: String) -> int: return int(Db.blades.step[blade_index(id)])

## How far the beast has come, 0 to 100. At 100 the next one answers. Its level follows from this.
static func blade_pct(id: String) -> int: return int(own()[id].get("pct", 0))
static func lv_at(pct: int) -> int: return 1 + pct * (int(Db.blades.max) - 1) / 100

## Older saves counted experience. A beast keeps the level it had.
static func from_exp() -> void:
	for id in Game.s.blades:
		var b: Dictionary = Game.s.blades[id]
		if b.has("pct"): continue
		b.pct = ceili((int(b.lv) - 1) * 100.0 / (int(Db.blades.max) - 1))
		b.erase("exp")

static func hold(id: String) -> bool:
	if not own().has(id): return false
	Game.s.blade = id
	Events.done()
	return true

## Every arena battle, won or lost, takes the beast you carry a step further. Nothing else does. Says what changed: {id, step, pct, from, to, new}.
static func arena_battle(times := 1) -> Dictionary:
	own()
	var id: String = Game.s.blade
	var b: Dictionary = Game.s.blades[id]
	var was := blade_pct(id)
	var r := {"id": id, "step": 0, "pct": was, "from": int(b.lv), "to": int(b.lv), "new": ""}
	if was >= 100: return r
	b.pct = mini(100, was + blade_step(id) * times)
	b.lv = lv_at(b.pct)
	r.merge({"step": int(b.pct) - was, "pct": int(b.pct), "to": int(b.lv)}, true)
	var i := blade_index(id) + 1
	if int(b.pct) >= 100 and i < Db.blades.list.size() and not Game.s.blades.has(Db.blades.list[i].id):
		r.new = Db.blades.list[i].id
		Game.s.blades[r.new] = {"lv": 1, "pct": 0}
	Game.save()
	return r

static func blade_power(lv: int) -> float: return lerpf(float(Db.blades.weak), 1.0, (lv - 1.0) / (int(Db.blades.max) - 1.0))

## Amounts grow with level. Chances and durations stay.
static func blade_effects(id: String, lv: int) -> Array:
	var k := blade_power(lv)
	var out: Array = blade(id).effects.duplicate(true)
	for e in out:
		if e.do == "damage": e.coef = float(e.coef) * k
		elif e.do == "shield": e.hp = float(e.hp) * k
		elif e.do in ["heal_pct", "revive"]: e.pct = float(e.pct) * k
	return out

static func blade_text(id: String, lv: int) -> String:
	var n := []
	for e in blade_effects(id, lv):
		if e.do == "damage": n.append(int(round(e.coef * 100)))
		elif e.do == "shield": n.append(int(round(e.hp * 100)))
		elif e.do in ["heal_pct", "revive"]: n.append(int(round(e.pct)))
	return str(blade(id).desc).format(n)

static func blade_in_battle() -> Dictionary:
	own()
	var b := blade(Game.s.blade)
	return {"id": b.id, "name": b.name, "tone": b.tone, "skill": b.skill, "every": int(Db.blades.every), "effects": blade_effects(b.id, int(Game.s.blades[b.id].lv))}

static func after(run: Dictionary, r: Dictionary) -> void: r.blade = arena_battle() if run.mode == "arena" else {}

# ---- companions ----
static func pet(id: String) -> Dictionary: return Db.pets.list[id]

static func add_pet(id: String) -> bool:
	if Game.s.pets.has(id): return false
	Game.s.pets[id] = {"lv": 1, "evo": -1, "until": 0}
	if Game.s.pet_team.size() < 5: Game.s.pet_team.append(id)
	return true

static func pet_name(id: String) -> String:
	var e := int(Game.s.pets.get(id, {}).get("evo", -1))
	return pet(id).name if e < 0 else pet(id).evolve[e].name

## A companion's own bonus. An evolution adds to what it had, and never takes anything away.
static func pet_bonus(id: String, lv: int, evo: int) -> Dictionary:
	var k := lerpf(float(Db.pets.weak), 1.0, (lv - 1.0) / (int(Db.pets.max) - 1.0))
	var out := {"team": {}, "foes": {}, "energy": 0.0, "rise": 0.0}
	for src in [pet(id)] + ([pet(id).evolve[evo]] if evo >= 0 else []):
		for side in ["team", "foes"]:
			for m in src.get(side, {}):
				var v := float(src[side][m]) * k
				if absf(v) > absf(float(out[side].get(m, 0.0))): out[side][m] = v
		for m in ["energy", "rise"]: out[m] = maxf(out[m], float(src.get(m, 0.0)) * k)
	return out

## The lead gives everything, up to four supporters a tenth of theirs.
static func pets_in_battle() -> Dictionary:
	var out := {"team": {}, "foes": {}, "energy": 0.0, "rise": 0.0}
	for i in Game.s.pet_team.size():
		var id: String = Game.s.pet_team[i]
		var b := pet_bonus(id, int(Game.s.pets[id].lv), int(Game.s.pets[id].evo))
		var k := 1.0 if i == 0 else float(Db.pets.support)
		for side in ["team", "foes"]: for m in b[side]: out[side][m] = float(out[side].get(m, 0.0)) + b[side][m] * k
		if i == 0: # returning from defeat cannot be split into tenths
			out.rise = b.rise
		out.energy += b.energy * k
	return out if not Game.s.pet_team.is_empty() else {}

static func pet_lead(id: String) -> void:
	Game.s.pet_team.erase(id)
	Game.s.pet_team.push_front(id)
	Game.s.pet_team = Game.s.pet_team.slice(0, 5)
	Events.done()

static func pet_support(id: String) -> String:
	if id in Game.s.pet_team:
		Game.s.pet_team.erase(id)
	elif Game.s.pet_team.size() >= 5: return "One lead and four supporters are the most."
	else: Game.s.pet_team.append(id)
	Events.done()
	return ""

## Training runs for eight hours by the phone's clock. One companion trains at a time.
static func training() -> String:
	for id in Game.s.pets: if int(Game.s.pets[id].until) > 0: return id
	return ""

static func train(id: String) -> String:
	if int(Game.s.pets[id].lv) >= int(Db.pets.max): return "Already at the highest level."
	if training() != "": return "Another companion is training."
	Game.s.pets[id].until = Events.now() + int(Db.pets.hours) * 3600
	Events.done()
	return ""

static func train_left(id: String) -> int: return maxi(0, int(Game.s.pets[id].until) - Events.now())

static func train_done(id: String) -> int:
	var p: Dictionary = Game.s.pets[id]
	if int(p.until) == 0 or train_left(id) > 0: return 0
	p.until = 0
	return _pet_up(p, int(Db.pets.levels))

## Fruit will come from the Moon Maze.
static func feed(id: String) -> String:
	if int(Game.s.pets[id].lv) >= int(Db.pets.max): return "Already at the highest level."
	if int(Game.s.fruit) < 1: return "No spirit fruit left."
	Game.s.fruit = int(Game.s.fruit) - 1
	_pet_up(Game.s.pets[id], 1)
	return ""

static func _pet_up(p: Dictionary, n: int) -> int:
	var was := int(p.lv)
	p.lv = mini(was + n, int(Db.pets.max))
	Events.done()
	return int(p.lv) - was

static func evolve(id: String, way: int) -> String:
	var p: Dictionary = Game.s.pets[id]
	if int(p.lv) < int(Db.pets.max): return "Evolves at level %d." % int(Db.pets.max)
	if int(p.evo) >= 0: return "Already evolved."
	p.evo = way
	Events.done()
	return ""

const PET_WORD := {"patk": "Attack", "pdef": "Defence", "hp": "Health", "spd": "Speed", "crit": "Critical chance", "critdmg": "Critical damage", "acc": "Accuracy", "eva": "Dodge", "res": "Resistance", "heal": "Healing", "deal": "Damage", "taken": "Damage taken", "lifesteal": "Lifesteal", "regen": "Health back each turn"}
## What a bonus from pet_bonus() does, in words. Each entry is one line.
static func pet_lines(b: Dictionary) -> Array:
	var out := []
	for side in ["team", "foes"]:
		for m in b.get(side, {}):
			if m in ["satk", "sdef"]: continue
			var v := float(b[side][m])
			var flat: bool = m in ["crit", "critdmg", "acc", "eva", "res"]
			var n := String.num(absf(v) * (1.0 if flat else 100.0), 1).trim_suffix(".0") + ("" if flat else "%")
			out.append(("Enemies: " if side == "foes" else "") + "%s %s%s" % [PET_WORD[m], "-" if v < 0 else "+", n])
	if float(b.get("energy", 0.0)) > 0: out.append("Team starts with %d Resonance" % int(round(b.energy)))
	if float(b.get("rise", 0.0)) > 0: out.append("First fallen fighter returns with %d%% health" % int(round(b.rise)))
	return out

static func pet_art(id: String) -> String:
	var e := int(Game.s.pets.get(id, {}).get("evo", -1))
	return "pets/" + id + ("" if e < 0 else "_%d" % (e + 1))
