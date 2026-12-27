class_name Combatant
extends RefCounted
## One fighter inside a battle: base numbers plus everything that changes during it.
var idx := -1
var side := 0
var id := ""
var name := ""
var look := "" # which pictures show it
var storm := false # wrapped in lightning. Only for show
var tone := ""
var cls := "" # combat role: vanguard / assault / support. Separate from row, which is where it stands.
var row := 0 # 0 Vanguard, 1 Assault, 2 Support
var slot := 0 # 0-2 within the row
var lv := 1
var rank := ""
var scale := 1.0
var stats: Dictionary
var skills: Array
var skill_lv: Dictionary
var passives: Array
var auras: Array = [] # the "always" parts of its passives
var risen := false # has used its one return from defeat
var endured := false # has survived its one killing blow
var ai: Array
var phases: Array
var weak: Array
var actions := 1
var rest := 0 # the round in which it does nothing more, after a move that ends its turn
var bonds: Array = [] # synergy and formation modifiers fixed at the start
var max_hp := 1
var hp := 1
var energy := 0
var status := {} # id -> {turns, stacks, power, fresh}
var cd := {}
var used := {}
var max_resolve := 0
var resolve := 0
var broken := false
var phase := 0
var tally := {"dealt": 0, "taken": 0, "healed": 0, "shielded": 0, "kills": 0}

func _init(d: Dictionary, side_: int) -> void:
	side = side_
	id = d.id
	name = d.name
	look = d.get("look", id)
	storm = d.get("storm", false)
	tone = d.tone
	cls = d["class"]
	row = int(d.row)
	slot = int(d.slot)
	lv = int(d.lv)
	rank = d.get("rank", "")
	scale = float(d.get("scale", 1.0))
	stats = d.stats.duplicate()
	skills = d.skills.duplicate()
	skill_lv = d.get("skill_lv", {}).duplicate()
	passives = d.get("passives", []).duplicate()
	ai = d.get("ai", [])
	phases = d.get("phases", [])
	weak = d.get("weak", [])
	actions = int(d.get("actions", 1))
	energy = int(d.get("energy", 20 if side == 0 else 0))
	max_resolve = {"": 0, "elite": 7, "boss": 12}[rank]
	resolve = max_resolve

func alive() -> bool: return hp > 0
func pct() -> float: return float(hp) / max_hp
func has(s: String) -> bool: return status.has(s)
func shield() -> int: return int(status.shield.power) if status.has("shield") else 0

func snap() -> Dictionary:
	var st := []
	for k in status: st.append([k, int(status[k].turns), int(status[k].stacks)])
	return {"hp": hp, "energy": energy, "shield": shield(), "resolve": resolve, "status": st}

func card() -> Dictionary:
	return {"idx": idx, "side": side, "id": id, "look": look, "storm": storm, "name": name, "tone": tone, "class": cls, "row": row, "slot": slot, "lv": lv, "rank": rank, "scale": scale, "weak": weak, "max_hp": max_hp, "max_resolve": max_resolve, "s": snap()}
