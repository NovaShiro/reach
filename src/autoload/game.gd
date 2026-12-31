extends Node
## Everything about the current playthrough, and the rules for changing it.

signal changed
const MAX_LEVEL := 100 # nobody and nothing goes above this
const PARTNERS := 5 # who fight beside Toma
const HERO := "toma"
## Reincarnation: Toma and everyone of the two highest ranks. The level it takes, its price, and the strength of each form.
const CAP := [60, 100, 100]
const REBIRTH := [{"lv": 60, "coins": 50000}, {"lv": 100, "coins": 200000}]
const REBORN_POWER := [1.0, 1.15, 1.35]
const MAX_SKILL := 10
const START_GOLD := 50000 # what every new game begins with
const DEFAULT_SETTINGS := {"bright": 0.5, "colour": 0.5, "music": 0.7, "sfx": 0.8, "speed": 1, "auto": true, "shake": true, "cutins": true, "log": false, "tabs": true}

var slot := -1
var s: Dictionary = {}

func new_game(slot_id: int) -> void:
	slot = slot_id
	s = {"created": Time.get_unix_time_from_system(), "played": 0.0, "coins": 300, "heroes": {}, "team": [], "cleared": {}, "seen": {}, "wins": 0, "bag": [], "next_uid": 1, "elite": {}, "dungeon": {}, "best_wave": 0, "gods_gift": false, "marks": 0, "tower": 0, "week": 0, "week_waves": 0, "story": 2, "open": [], "settings": s.get("settings", DEFAULT_SETTINGS).duplicate()}
	Events.ensure()
	s.gold = START_GOLD
	add_hero("toma")
	add_hero("suzune")
	save()

func load_game(slot_id: int) -> bool:
	var d := Save.read(slot_id)
	if d.is_empty(): return false
	slot = slot_id
	s = d
	for k in DEFAULT_SETTINGS: if not s.settings.has(k): s.settings[k] = DEFAULT_SETTINGS[k]
	Events.ensure()
	if not s.has("gods_gift"): _gift()
	if int(s.get("story", 1)) < 2: _new_story()
	Spirits.from_exp()
	_one_vanguard()
	_hero_in()
	Sound.apply()
	return true

## Saves from before 0.14.0 begin the new story at its first stage. Fighters, levels, items, Gold and every feature that was open stay.
const WAS_OPEN := {"1-3": "1-6", "1-5": "1-8", "1-4": "1-10", "1-6": "1-14"}
func _new_story() -> void:
	s.story = 2
	s.open = WAS_OPEN.keys().filter(func(k): return s.cleared.has(k)).map(func(k): return WAS_OPEN[k])
	for k in ["cleared", "elite", "seen", "side"]: s[k] = {}
	for q in s.quests.keys(): if not q.begins_with("t_"): s.quests.erase(q)
	save()

## Saves from before 0.4.0 receive the first ten gods once, so they can be tried straight away. New games earn them.
func _gift() -> void:
	s.gods_gift = true
	var team: Array = s.team.duplicate(true)
	for id in ["asahiko", "yorunagi", "ryusen", "homurei", "ikazu", "senrei", "hagane", "yumekaze", "shijima", "kanenari"]: add_hero(id)
	s.team = team
	save()

func save() -> bool:
	if slot < 0 or s.is_empty(): return false
	s.saved_at = Time.get_unix_time_from_system()
	return Save.write(slot, s)

func _process(dt: float) -> void:
	if slot >= 0 and s.has("played"): s.played += dt

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_FOCUS_OUT]: save()

func setting(k: String) -> Variant:
	return s.get("settings", DEFAULT_SETTINGS).get(k, DEFAULT_SETTINGS[k])

func set_setting(k: String, v: Variant) -> void:
	if not s.has("settings"): s.settings = DEFAULT_SETTINGS.duplicate()
	s.settings[k] = v

# ---- heroes ----
## The level at which someone new would join today.
func join_lv() -> int:
	return clampi(top_lv() - 1, 1, CAP[0])

func add_hero(id: String) -> bool:
	if s.heroes.has(id): return false
	var lv := join_lv()
	var sk := {}
	for k in Db.heroes[id].skills: sk[k] = 1
	s.heroes[id] = {"lv": lv, "exp": 0, "skills": sk, "gear": {}}
	if s.team.size() < (PARTNERS + 1 if in_team(HERO) else PARTNERS): _place(id)
	changed.emit()
	return true

func _place(id: String) -> void:
	var c: int = int(FormationManager.CLASS_ROW[Db.heroes[id]["class"]])
	for col in [c, 1, 2, 0]:
		for lane in ([1] if col == 0 else [1, 0, 2]):
			if at(col, lane) == "":
				s.team.append({"id": id, "col": col, "lane": lane})
				return

## Toma is the player and always fights. Teams from older saves get him as their sixth.
func _hero_in() -> void:
	if in_team(HERO) or not s.heroes.has(HERO): return
	s.team = s.team.slice(0, PARTNERS)
	_place(HERO)

## One fighter holds the Vanguard. Teams from older saves move their extra ones back.
func _one_vanguard() -> void:
	var team: Array = s.team
	var front := at(0, 1)
	for t in team: if int(t.col) == 0 and front == "": t.lane = 1; front = t.id
	var extra := team.filter(func(t): return int(t.col) == 0 and t.id != front)
	s.team = team.filter(func(t): return not t in extra)
	for t in extra: _place(t.id)

func at(col: int, lane: int) -> String:
	for t in s.team: if int(t.col) == col and int(t.lane) == lane: return t.id
	return ""

func in_team(id: String) -> bool:
	return s.team.any(func(t): return t.id == id)

## Moves, swaps, adds. Returns an error message, or "" when it worked.
func put(id: String, col: int, lane: int) -> String:
	if col == 0: lane = 1
	var other := at(col, lane)
	if other == id: return ""
	var mine: Array = s.team.filter(func(t): return t.id == id)
	if mine.is_empty():
		if other == HERO: return "Toma always fights. Drag him to another place first."
		if other != "": remove(other, true)
		elif partners() >= PARTNERS and id != HERO: return "Toma can bring five partners. Take one out first."
		s.team.append({"id": id, "col": col, "lane": lane})
	else:
		for t in s.team:
			if t.id == other: t.col = mine[0].col; t.lane = mine[0].lane
		mine[0].col = col
		mine[0].lane = lane
	changed.emit()
	return ""

func remove(id: String, swapping := false) -> String:
	if id == HERO: return "Toma always fights. You can drag him to another place."
	s.team = s.team.filter(func(t): return t.id != id)
	changed.emit()
	return ""

func partners() -> int: return s.team.filter(func(t): return t.id != HERO).size()

## Toma and the five strongest partners, each in the row that suits them.
func recommend() -> void:
	var ids: Array = s.heroes.keys()
	ids.sort_custom(func(a, b): return power(a) > power(b))
	s.team = []
	var near := [] # the strongest of every class, so there is always a whole team among them
	for c in FormationManager.CLASS_ROW:
		near += ids.filter(func(id): return id != HERO and Db.heroes[id]["class"] == c).slice(0, 4 if c == "vanguard" else 6)
	for id in best_team(near) + [HERO]: _place(id)
	save()
	changed.emit()

## Weighs strength against teamwork: a match point is worth about 1.2% (measured by tests/pairs.tscn).
## Brings a Vanguard and a Support fighter whenever there is one, and a healer or shielder with them.
func best_team(ids: Array) -> Array:
	ids = ids.filter(func(id): return id != HERO)
	if ids.size() <= PARTNERS: return ids
	var pw := ids.map(func(id): return float(power(id)))
	var match_ := []
	for a in ids: match_.append(ids.map(func(b): return Synergy.score(a, b) if a < b else 0))
	for a in ids.size(): for b in ids.size(): match_[a][b] = maxi(match_[a][b], match_[b][a])
	var bond := ids.map(func(id): return maxi(Synergy.score(id, HERO), Synergy.score(HERO, id)))
	var his: int = FormationManager.CLASS_ROW[Db.heroes[HERO]["class"]]
	var role := ids.map(func(id): return FormationManager.CLASS_ROW[Db.heroes[id]["class"]])
	var have := [0, 0, 0]
	for r in role: have[r] += 1
	var best := []
	var top := -1.0
	var n := ids.size()
	for a in n: for b in range(a + 1, n): for c in range(b + 1, n): for d in range(c + 1, n): for e in range(d + 1, n):
		var t := [a, b, c, d, e]
		var got := [0, 0, 0]
		for x in t: got[role[x]] += 1
		got[his] += 1
		if got[0] > 1 and have[1] + have[2] >= 4: continue
		if got[0] < mini(1, have[0]) or got[2] < mini(1, have[2]) or got[0] > 3 or got[1] > 3 or got[2] > 3: continue
		var m := 0
		for x in 5:
			m += bond[t[x]]
			for y in range(x + 1, 5): m += match_[t[x]][t[y]]
		var v: float = (pw[a] + pw[b] + pw[c] + pw[d] + pw[e]) * (1.0 + 0.012 * m) * (1.0 if got[0] <= 2 and got[2] <= 2 else 0.85)
		if v > top:
			top = v
			best = t
	return best.map(func(x): return ids[x]) if not best.is_empty() else ids.slice(0, 5)

## What level, stars and reincarnation make of a fighter's first numbers.
func _growth(id: String) -> float:
	var h: Dictionary = s.heroes[id]
	return (1.0 + 0.085 * (int(h.lv) - 1)) * (1.0 + float(Db.events.star_bonus) * int(h.get("stars", 0))) * REBORN_POWER[reborn(id)]

# ---- reincarnation ----
func can_reborn(id: String) -> bool: return id == HERO or int(Db.heroes[id].rarity) >= 4
func reborn(id: String) -> int: return int(s.heroes[id].get("reborn", 0)) if s.get("heroes", {}).has(id) else 0
func cap(id: String) -> int: return CAP[reborn(id)]

## The name of the pictures that show how this fighter looks now.
func look(id: String, form := -1) -> String:
	if not Db.heroes.has(id): return Db.look(id)
	var n := reborn(id) if form < 0 else form
	var k := "%s_%d" % [id, n + 1]
	return k if n > 0 and Db.sheets.has(k + "_sheet") else id

## The last form fights with greater versions of the same skills. Their levels carry over.
func skill_now(id: String, sk: String, form := -1) -> String:
	return Db.heroes[id].get("awake", {}).get(sk, sk) if (reborn(id) if form < 0 else form) == 2 else sk

## What is missing before the next form, or "" when it can be done now.
func rebirth_needs(id: String) -> String:
	if not can_reborn(id): return "Only Toma and fighters of the UR and LR ranks can be reincarnated."
	var n := reborn(id)
	if n >= REBIRTH.size(): return "This is the highest form."
	if int(s.heroes[id].lv) < int(REBIRTH[n].lv): return "Reach level %d first." % int(REBIRTH[n].lv)
	if int(s.coins) < int(REBIRTH[n].coins): return "Not enough coins. It takes %s." % UI.commas(int(REBIRTH[n].coins))
	return ""

## The highest level anyone ever had. Equipment that is bought and fighters who join go by it.
func top_lv() -> int:
	var lv := int(s.get("top_lv", 1))
	for h in s.heroes.values(): lv = maxi(lv, int(h.lv))
	return lv

## A new life begins at level 1. Skills, stars and equipment stay.
func rebirth(id: String) -> String:
	var why := rebirth_needs(id)
	if why != "": return why
	s.coins = int(s.coins) - int(REBIRTH[reborn(id)].coins)
	s.top_lv = top_lv() # what is found and who joins does not fall back with him
	s.heroes[id].reborn = reborn(id) + 1
	s.heroes[id].lv = 1
	s.heroes[id].exp = 0
	save()
	changed.emit()
	return ""

## Level growth plus equipment, before formation and battle effects.
func stats(id: String) -> Dictionary:
	var g := _growth(id)
	var out: Dictionary = Db.heroes[id].stats.duplicate()
	var more := {}
	for k in ["hp", "patk", "satk", "pdef", "sdef"]: out[k] = float(out[k]) * g
	for slot_name in s.heroes[id].gear:
		var it := item(int(s.heroes[id].gear[slot_name]))
		if it.is_empty(): continue
		var add := item_stats(it)
		for k in add: out[k] = float(out[k]) + float(add[k])
		for k in MAIN[item_main(it)[0]]: more[k] = float(more.get(k, 0.0)) + item_main(it)[1]
	for k in more: out[k] = float(out[k]) + own_stat(id, k) * more[k] # shares of the fighter's own strength
	for k in out: out[k] = int(round(out[k]))
	return out

## A rough strength number. Never used by combat itself.
func power_of(t: Dictionary, skill_points := 0) -> int:
	return int(t.hp * 0.25 + maxf(t.patk, t.satk) * 2.0 + minf(t.patk, t.satk) * 0.3 + (t.pdef + t.sdef) * 0.75 + t.spd * 1.5 + t.crit * 5 + (t.critdmg - 150) * 2 + (t.acc + t.eva + t.res) * 2 + skill_points * 25)

func power(id: String) -> int:
	var sk := 0
	for v in s.heroes[id].skills.values(): sk += int(v) - 1
	return int(power_of(stats(id), sk) * (1.0 + _set_share(s.heroes[id].gear)))

func team_power() -> int:
	var p := 0
	for t in s.team: p += power(t.id)
	return p

## Levels that were already reached in the life before come back faster.
const RELEARN := 4
func known(id: String) -> int: return int(REBIRTH[reborn(id) - 1].lv) if reborn(id) > 0 else 0

func exp_need(lv: int) -> int: return 60 + lv * 32 + lv * lv * 4

func gain_exp(id: String, n: int) -> int:
	var h: Dictionary = s.heroes[id]
	var ups := 0
	if int(h.lv) >= cap(id): return 0
	h.exp = int(h.exp) + n * (RELEARN if int(h.lv) < known(id) else 1)
	while int(h.lv) < cap(id) and int(h.exp) >= exp_need(int(h.lv)):
		h.exp = int(h.exp) - exp_need(int(h.lv))
		h.lv = int(h.lv) + 1
		ups += 1
	if int(h.lv) >= cap(id): h.exp = 0
	return ups

func skill_cost(id: String, sk: String) -> int:
	var lv: int = int(s.heroes[id].skills[sk])
	return skill_price(lv)

func skill_price(lv: int) -> int: return 80 * lv + 20 * lv * lv

func upgrade_skill(id: String, sk: String) -> String:
	var lv: int = int(s.heroes[id].skills[sk])
	if lv >= MAX_SKILL: return "This skill is already mastered."
	if lv >= 1 + int(s.heroes[id].lv) / 2: return "Raise this fighter's level first."
	var c := skill_cost(id, sk)
	if int(s.coins) < c: return "Not enough coins. Win battles to earn more."
	s.coins = int(s.coins) - c
	s.heroes[id].skills[sk] = lv + 1
	save()
	changed.emit()
	return ""

# ---- story ----
func unlocked(stage_id: String) -> bool:
	var i := Db.stage_index(stage_id)
	return i == 0 or s.cleared.has(Db.stages[i - 1].id)

## The stage to have ready after this one: the next along the road, or this one again while the next is still shut.
func stage_after(id: String, elite := false) -> String:
	var i := Db.stage_index(id) + 1
	if i >= Db.stages.size(): return id
	var n: String = Db.stages[i].id
	return n if unlocked(n) and (not elite or s.cleared.has(n)) else id

func next_stage() -> Dictionary:
	for st in Db.stages: if not s.cleared.has(st.id): return st
	return {}

# ---- equipment ----
func item(uid: int) -> Dictionary:
	for i in s.bag: if int(i.uid) == uid: return i
	return {}

func item_stats(it: Dictionary) -> Dictionary:
	var b: Dictionary = Db.items.bases[it.base]
	var m: float = float(Db.items.rarity[int(it.r)].mul) * (1.0 + 0.1 * int(it.up))
	var out := {}
	for k in b.stats:
		# Big numbers grow with item level like fighters do; point stats do not.
		var g := 1.0 + 0.085 * (int(it.lv) - 1) if k in ["hp", "patk", "satk", "pdef", "sdef"] else 1.0
		out[k] = int(round(float(b.stats[k]) * m * g))
	return out

const MAIN := {"atk": ["patk", "satk"], "def": ["pdef", "sdef"], "hp": ["hp"], "": []}
## A set piece also adds a share of the wearer's own attack, defence or health: [which, how much].
func item_main(it: Dictionary) -> Array:
	var b: Dictionary = Db.items.bases[it.base]
	if not b.has("set"): return ["", 0.0]
	return [Db.gear.slots[b.slot].main, float(Db.items.rarity[int(it.r)].main) * (1.0 + 0.1 * int(it.up))]

## A fighter's stat without equipment.
func own_stat(id: String, k: String) -> float:
	return float(Db.heroes[id].stats[k]) * _growth(id)

func item_name(it: Dictionary) -> String:
	return Db.items.bases[it.base].name + (" +%d" % int(it.up) if int(it.up) > 0 else "")

func wearer(uid: int) -> String:
	for h in s.heroes:
		for k in s.heroes[h].gear: if int(s.heroes[h].gear[k]) == uid: return h
	return ""

func add_item(base: String, r: int, lv: int) -> Dictionary:
	var it := {"uid": int(s.next_uid), "base": base, "r": r, "lv": lv, "up": 0}
	s.next_uid = int(s.next_uid) + 1
	s.bag.append(it)
	return it

## Puts an item on a fighter, taking it off anyone else.
func equip(id: String, uid: int) -> void:
	var w := wearer(uid)
	var sl: String = Db.items.bases[item(uid).base].slot
	if w != "": s.heroes[w].gear.erase(sl)
	s.heroes[id].gear[sl] = uid
	save()
	changed.emit()

func unequip(id: String, sl: String) -> void:
	s.heroes[id].gear.erase(sl)
	save()
	changed.emit()

func item_power(it: Dictionary, id: String) -> float:
	var t := item_stats(it)
	var main: String = "satk" if float(Db.heroes[id].stats.satk) > float(Db.heroes[id].stats.patk) else "patk"
	var w := {"hp": 0.25, "pdef": 0.9, "sdef": 0.9, "spd": 8.0, "crit": 6.0, "critdmg": 2.0, "acc": 3.0, "eva": 3.0, "res": 2.5}
	var p := 0.0
	var m := item_main(it)
	for k in MAIN[m[0]]: t[k] = float(t.get(k, 0)) + own_stat(id, k) * m[1]
	for k in t: p += float(t[k]) * (2.0 if k == main else float(w.get(k, 0.1)))
	return p

## Set bonuses worn: [[set id, pieces]].
func sets_of(gear: Dictionary) -> Array:
	var n := {}
	for sl in gear:
		var it := item(int(gear[sl]))
		if it.is_empty(): continue
		var k: String = Db.items.bases[it.base].get("set", "")
		if k != "": n[k] = int(n.get(k, 0)) + 1
	return n.keys().map(func(k): return [k, n[k]])

func set_passives(id: String) -> Array:
	var out := []
	for x in sets_of(s.heroes[id].gear): for i in x[1] / 2: out.append("set_%s_%d" % [x[0], i * 2 + 2])
	return out

## Rough share of a fighter's strength that active set bonuses add. For showing power and choosing gear only.
func _set_share(gear: Dictionary) -> float:
	var x := 0.0
	for k in sets_of(gear): x += [0.0, 0.03, 0.045, 0.06, 0.08, 0.11][int(Db.gear.sets[k[0]].rarity)] * (k[1] / 2)
	return x

func _wear_worth(gear: Dictionary, id: String) -> float:
	var p := 0.0
	for sl in gear: p += item_power(item(int(gear[sl])), id)
	return p + _set_share(gear) * power_of(stats(id))

func add_set_item(set_: String, lv: int, sl := "") -> Dictionary:
	if sl == "": sl = Db.gear.slots.keys().pick_random()
	return add_item("%s_%s" % [set_, sl], 3 + int(Db.gear.sets[set_].rarity), lv)

func sets_from(rarity: int, source := "") -> Array:
	return Db.gear.sets.keys().filter(func(k): return int(Db.gear.sets[k].rarity) == rarity and (source == "" or Db.gear.sets[k].source == source))

func best_gear(id: String) -> int:
	var n := 0
	var plain := {}
	for sl in Db.gear.slots:
		var best := {}
		for it in s.bag:
			if Db.items.bases[it.base].slot != sl: continue
			var w := wearer(int(it.uid))
			if w != "" and w != id: continue
			if best.is_empty() or item_power(it, id) > item_power(best, id): best = it
		if not best.is_empty(): plain[sl] = best.uid
	# A set may be worth more than the strongest single pieces, so try keeping each one together.
	var win := plain
	var most := _wear_worth(plain, id)
	for set_ in Db.gear.sets:
		var try := plain.duplicate()
		var have := 0
		for sl in Db.gear.slots:
			var best := {}
			for it in s.bag:
				if it.base != "%s_%s" % [set_, sl]: continue
				var w := wearer(int(it.uid))
				if w != "" and w != id: continue
				if best.is_empty() or item_power(it, id) > item_power(best, id): best = it
			if not best.is_empty():
				try[sl] = best.uid
				have += 1
		if have < 2: continue
		var x := _wear_worth(try, id)
		if x > most:
			most = x
			win = try
	for sl in win:
		if int(s.heroes[id].gear.get(sl, -1)) != int(win[sl]): n += 1
		s.heroes[id].gear[sl] = win[sl]
	save()
	changed.emit()
	return n

func enhance_cost(it: Dictionary) -> int: return int(60 * (1 + int(it.up)) * float(Db.items.rarity[int(it.r)].mul))

func enhance(uid: int) -> String:
	var it := item(uid)
	if int(it.up) >= 10: return "This item is at its limit."
	var c := enhance_cost(it)
	if int(s.coins) < c: return "Not enough coins. Win battles to earn more."
	s.coins = int(s.coins) - c
	it.up = int(it.up) + 1
	save()
	changed.emit()
	return ""

func sell_value(it: Dictionary) -> int: return int((25 + int(it.lv) * 4) * float(Db.items.rarity[int(it.r)].mul)) + 25 * int(it.up)

func sell(uid: int) -> int:
	var it := item(uid)
	var w := wearer(uid)
	if w != "": s.heroes[w].gear.erase(Db.items.bases[it.base].slot)
	var v := sell_value(it)
	s.bag.erase(it)
	s.coins = int(s.coins) + v
	save()
	changed.emit()
	return v

func _drop(lv: int, luck: float) -> Dictionary:
	return add_set_item(sets_from(2 if randf() < 0.08 + luck else 1).pick_random(), lv)

# ---- battle modes ----
## A run is one or more fights: {mode, id, name, bg, music, lv, fights: [{foes, objective}], recover, par}
func story_run(id: String, elite := false) -> Dictionary:
	var st := Db.stage(id)
	var lv := int(st.lv) + (int(Db.modes.elite.plus) if elite else 0)
	var f := {"foes": st.foes, "lv": lv}
	if st.has("objective"): f.objective = st.objective
	if st.has("guest"): f.guest = st.guest
	for k in ["health", "force"]: if st.has(k): f[k] = st[k] # enemies of the later chapters are tougher than their level alone
	return {"mode": "elite" if elite else "story", "id": id, "name": st.name, "bg": st.bg, "music": st.get("music", "battle"), "lv": lv, "fights": [f], "recover": 0.0, "par": int(st.par) + (3 if elite else 0), "quick": quick(st, elite)}

## Within how many rounds the third star is won.
func quick(st: Dictionary, elite := false) -> int: return int(st.get("quick", 4 if not st.get("boss", false) else 5)) + int(elite)

func dungeon_run(id: String) -> Dictionary:
	for d in Db.modes.dungeons:
		if d.id != id: continue
		var fights := []
		for i in d.encounters.size():
			var f: Dictionary = d.encounters[i].duplicate(true)
			f.lv = int(d.lv) + i
			fights.append(f)
		return {"mode": "dungeon", "id": id, "name": d.name, "bg": d.bg, "music": "battle", "lv": int(d.lv), "fights": fights, "recover": float(d.recover), "par": 8}
	return {}

func training_run(i: int, lv: int) -> Dictionary:
	var t: Dictionary = Db.modes.training
	return {"mode": "training", "id": str(i), "name": t.sets[i].name, "bg": t.bg, "music": "battle", "lv": lv, "fights": [{"foes": t.sets[i].foes, "lv": lv}], "recover": 0.0, "par": 10}

func survival_run() -> Dictionary:
	var v: Dictionary = Db.modes.survival
	var lv := 0
	for t in s.team: lv += int(s.heroes[t.id].lv)
	return {"mode": "survival", "id": "survival", "name": v.name, "bg": v.bg, "music": "boss", "lv": maxi(2, int(0.6 * lv / s.team.size())), "fights": [], "recover": float(v.recover), "par": 8, "seed": randi() + 1}

## Trial Tower. n counts from 1.
func tower_run(n: int) -> Dictionary:
	var f: Dictionary = Db.tower.floors[n - 1]
	var lv := 0
	for x in f.foes: lv = maxi(lv, int(x[4]))
	return {"mode": "tower", "id": str(n), "name": "Floor %d  %s" % [n, f.name], "bg": ["belltower", "courtyard", "forest"][(n - 1) / 10 % 3], "music": "boss" if f.boss else "battle", "lv": lv, "fights": [{"foes": f.foes, "lv": lv, "twist": Db.tower.twists.get(f.twist, {})}], "recover": 0.0, "par": 10}

func tower_marks(n: int) -> int: return int(Db.tower.boss_marks if n % 10 == 0 else Db.tower.marks)

## Weeks start on Monday, by the phone's own clock.
func this_week() -> int: return Events.week()

## Survival wins already paid for this week.
func week_waves() -> int: return int(s.week_waves) if int(s.week) == this_week() else 0

# ---- shop ----
## Everyone who does not join through the story, cheapest first.
func for_sale() -> Array:
	var join := Db.stages.map(func(x): return x.get("join", ""))
	var out: Array = Db.heroes.keys().filter(func(id): return not id in join and not id in ["toma", "suzune"])
	out.sort_custom(func(a, b): return Db.heroes[a].rarity < Db.heroes[b].rarity if Db.heroes[a].rarity != Db.heroes[b].rarity else a < b)
	return out

## An item from the shop page. Returns {error} or {item name, if any}.
func buy_item(it: Dictionary, with := "marks") -> Dictionary:
	if not Events.pay(with, int(it.price)): return {"error": "Not enough %s." % ("Gold" if with == "gold" else "Bellmarks. Climb the Trial Tower or play Survival")}
	return {"item": Events.receive(it)}

## Fight number i. Survival waves are built from the run's seed, so a wave is always the same within a run.
func fight(run: Dictionary, i: int) -> Dictionary:
	if run.mode != "survival": return run.fights[i] if i < run.fights.size() else {}
	var r := RandomNumberGenerator.new()
	r.seed = int(run.seed) + i * 7919
	var top := clampi(1 + i / 5, 1, 5) # rarer fighters come later
	var pool: Array = Db.heroes.keys().filter(func(h): return int(Db.heroes[h].rarity) <= top and int(Db.heroes[h].rarity) >= top - 1)
	if i < 5: pool += ["hushling", "emberling", "blade", "chanter", "cairn"]
	var foes := []
	var used := {}
	while foes.size() < mini(2 + i / 2, 5):
		var id: String = pool[r.randi() % pool.size()]
		if foes.any(func(f): return f[0] == id) and Db.heroes.has(id): continue
		var row := int(FormationManager.CLASS_ROW[_fighter(id)["class"]])
		var sl := r.randi() % 3
		if used.has([row, sl]): row = r.randi() % 3
		if used.has([row, sl]): continue
		used[[row, sl]] = 1
		foes.append([id, row, sl, "elite"] if (i + 1) % 5 == 0 and foes.is_empty() else [id, row, sl])
	return {"foes": foes, "lv": int(run.lv) + int(i * 1.2)}

func _fighter(id: String) -> Dictionary: return Db.heroes[id] if Db.heroes.has(id) else Db.enemies[id]

## A practice fight with a form that is not reached yet: [fighter, form]. Nothing is won and nothing is saved.
func trial_run(id: String, form: int) -> Dictionary:
	var lv := maxi(8, int(s.heroes[id].lv))
	var f := {"foes": [["cairn", 0, 1], ["blade", 0, 0], ["blade", 0, 2], ["chanter", 1, 0], ["emberling", 1, 2]], "lv": lv, "health": 3.0, "trial": [id, form]}
	return {"mode": "trial", "id": id, "name": "Practice: %s" % Db.unit_name(id).get_slice(" ", 0), "bg": "courtyard", "music": "battle", "lv": lv, "fights": [f], "recover": 0.0, "par": 12}

func battle_team(trial := []) -> Array:
	if not trial.is_empty(): # as if that form were reached and the fighter stood in the team, only while this list is made
		var id: String = trial[0]
		var h: Dictionary = s.heroes[id]
		var was: int = reborn(id)
		var team: Array = s.team
		if not in_team(id):
			s.team = team.duplicate(true)
			var spare: Array = s.team.filter(func(t): return t.id != HERO)
			if s.team.size() > PARTNERS and not spare.is_empty(): spare[-1].id = id
			else: _place(id)
		h.reborn = int(trial[1])
		var made := battle_team()
		if was == 0: h.erase("reborn")
		else: h.reborn = was
		s.team = team
		return made
	var out := []
	for t in s.team:
		var h: Dictionary = Db.heroes[t.id].duplicate(true)
		h.merge({"id": t.id, "name": h.name.get_slice(" ", 0), "lv": int(s.heroes[t.id].lv), "row": int(t.col), "slot": int(t.lane), "stats": stats(t.id), "skill_lv": s.heroes[t.id].skills, "look": look(t.id), "storm": reborn(HERO) == 2 or reborn(t.id) == 2}, true)
		h.passives = h.passives + set_passives(t.id)
		h.skill_lv = h.skill_lv.duplicate()
		for k in Db.heroes[t.id].skills: h.skill_lv[skill_now(t.id, k)] = h.skill_lv[k]
		h.skills = h.skills.map(func(k): return skill_now(t.id, k))
		for r in h.ai: r.use = skill_now(t.id, r.use)
		out.append(h)
	return out

func foes(f: Dictionary) -> Array:
	var out: Array = f.foes.map(func(x): return CombatManager.make_enemy(Db.heroes if Db.heroes.has(x[0]) else Db.enemies, x[0], int(x[4]) if x.size() > 4 else int(f.lv), x[3] if x.size() > 3 else "", int(x[1]), int(x[2]), Db.tune))
	var b := float(f.get("boost", 1.0))
	for u in out:
		u.stats.hp = int(u.stats.hp * float(f.get("health", 1.0)) * b)
		for k in ["patk", "satk"]: u.stats[k] = float(u.stats[k]) * float(f.get("force", 1.0))
		for k in ["patk", "satk"]: u.stats[k] *= b
	return out

## Someone from the story who fights beside the team for one battle, on a free place.
func guest(f: Dictionary) -> Array:
	if not f.has("guest") or in_team(f.guest.id): return []
	var row := int(FormationManager.CLASS_ROW[Db.heroes[f.guest.id]["class"]])
	for r in [row, 1, 2, 0]:
		for sl in [1, 0, 2]: if at(r, sl) == "": return [CombatManager.make_enemy(Db.heroes, f.guest.id, int(f.guest.lv), "", r, sl)]
	return []

func combat(f: Dictionary, carry := {}, sd := 0) -> CombatManager:
	return CombatManager.new().setup({"team": battle_team(f.get("trial", [])) + guest(f), "foes": foes(f), "seed": sd, "carry": carry, "objective": f.get("objective", {"type": "defeat_all"}), "twist": f.get("twist", {}), "blade": Spirits.blade_in_battle(), "pets": Spirits.pets_in_battle()}, Db.combat)

func mode_unlocked(need: String) -> bool: return s.cleared.has(need) or s.get("open", []).has(need)

# ---- rewards ----
const GRADE_BONUS := {"S": 1.2, "A": 1.1, "B": 1.0, "C": 0.9, "": 0.0}

func first_clear(run: Dictionary) -> bool:
	match run.mode:
		"story": return not s.cleared.has(run.id)
		"side": return not s.side.has(run.id)
		"elite": return not s.elite.has(run.id)
		"dungeon": return not s.dungeon.has(run.id)
		"tower": return int(run.id) > int(s.tower)
	return false

## What a win pays. Based on enemy level, mode and rating only.
func rewards(run: Dictionary, grade := "S", waves := 0) -> Dictionary:
	var first := first_clear(run)
	var lv := int(run.lv)
	var c := 60.0 + lv * 14
	var e := maxf(70.0 + lv * 26, exp_need(lv) * 0.16) # from level 35 on it keeps pace with what a level costs
	match run.mode:
		"training": return {"coins": 0, "exp": 0, "first": false, "drop": 0.0, "luck": 0.0}
		"survival":
			c = 0.0
			e = 0.0
			for i in waves:
				c += 25 + 9 * (lv + i * 1.2)
				e += 20 + 14 * (lv + i * 1.2)
			return {"coins": int(c), "exp": int(e), "first": false, "drop": float(waves / 5), "luck": 0.02 * waves}
		"tower": c *= 1.3; e *= 0.7
		"boss", "forge", "featured", "maze", "arena": return {"coins": int(c), "exp": int(e), "first": false, "drop": 0.3 if run.mode == "featured" else 0.0, "luck": 0.05}
		"elite": c *= 1.5; e *= 1.25
		"dungeon": c *= 2.2; e *= 1.8
	if first: c *= 2.5; e *= 1.5
	var special: bool = run.mode in ["elite", "dungeon", "tower"]
	return {"coins": int(c * GRADE_BONUS[grade]), "exp": int(e), "first": first, "drop": 1.0 if first or run.mode == "dungeon" else (0.6 if special else 0.3), "luck": 0.1 if special else (0.06 if first else 0.0)}

## Pays out a finished run once and reports exactly what changed.
func finish(run: Dictionary, res: Dictionary, waves := 0) -> Dictionary:
	var r := rewards(run, res.grade, waves)
	r.levels = {}
	r.items = []
	r.marks = 0
	s.coins = int(s.coins) + r.coins
	var story_gold := 0
	for id in s.heroes:
		var before: int = int(s.heroes[id].lv)
		if r.exp > 0: gain_exp(id, r.exp if in_team(id) else int(r.exp * 0.6))
		r.levels[id] = [before, int(s.heroes[id].lv)]
	var n := int(r.drop) + int(randf() < r.drop - int(r.drop))
	for i in n: r.items.append(_drop(int(run.lv) + (int(waves * 1.2) if run.mode == "survival" else 0), r.luck))
	match run.mode:
		"story":
			s.cleared[run.id] = maxi(int(s.cleared.get(run.id, 0)), res.stars)
			var st := Db.stage(run.id)
			if r.first and st.has("gold"):
				Events.give("gold", int(st.gold))
				story_gold = int(st.gold)
			if r.first and st.has("join") and add_hero(st.join): r.join = st.join
		"elite": s.elite[run.id] = maxi(int(s.elite.get(run.id, 0)), res.stars)
		"dungeon": s.dungeon[run.id] = maxi(int(s.dungeon.get(run.id, 0)), res.stars)
		"tower":
			if r.first:
				r.marks = tower_marks(int(run.id))
				if int(run.id) % 5 == 0: r.items.append(add_set_item("thornweave", int(run.lv)))
			s.tower = maxi(int(s.tower), int(run.id))
		"survival":
			r.record = waves > int(s.best_wave)
			var had := week_waves()
			for m in Db.modes.survival.marks: if waves >= int(m[0]) and had < int(m[0]): r.marks += int(m[1])
			if waves >= 10 and had < 10: r.items.append(add_set_item("saint", int(run.lv) + int(waves * 1.2)))
			s.week = this_week()
			s.week_waves = maxi(had, waves)
			s.best_wave = maxi(int(s.best_wave), waves)
	s.marks = int(s.marks) + r.marks
	Events.after(run, res, r)
	Contests.after(run, res.get("outcome", "win") == "win", r)
	if story_gold > 0: r.gold = int(r.get("gold", 0)) + story_gold
	Spirits.after(run, r)
	Quests.after(run, res.get("outcome", "win") == "win", waves, r.first)
	if run.mode != "training": s.wins = int(s.wins) + 1
	save()
	changed.emit()
	return r
