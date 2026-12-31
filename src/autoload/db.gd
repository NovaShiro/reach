extends Node
## Read-only game data. Everything here comes from the JSON files in res://data.

const TONE_COLOR := {"ember": Color("ff6a3a"), "tide": Color("4fb4ff"), "gale": Color("4fe0a4"), "stone": Color("e6b04a"), "dawn": Color("ffe08a"), "dusk": Color("b07aff"), "omni": Color("d6cbe4")}

## The colour a fighter burns in. Omni fighters keep the colour of what they were.
func tint(u: Dictionary) -> Color:
	var k: String = u.get("hue", heroes.get(u.get("id", ""), {}).get("hue", u.tone))
	return TONE_COLOR[k] if TONE_COLOR.has(k) else Color(k)

## Omni counts as every element when bonuses are handed out.
static func fits(tone: String, tones: Array) -> bool: return tone == "omni" or tone in tones
const CLASS_NAME := {"vanguard": "Vanguard", "assault": "Assault", "support": "Support"}

var heroes: Dictionary
var skills: Dictionary
var enemies: Dictionary
var chapters: Array
var sheets: Dictionary
var props: Dictionary # points in the pictures of things that leave a fighter's hands
var looks: Dictionary # where the face is in the portraits of reincarnated fighters
var stages: Array = []
var statuses: Dictionary
var passives: Dictionary
var formation: Dictionary
var synergies: Array
var modes: Dictionary
var tower: Dictionary
var events: Dictionary
var arena: Dictionary
var maze: Dictionary
var festivals: Dictionary
var quests: Dictionary
var items: Dictionary
var tune: Dictionary
var gear: Dictionary
var blades: Dictionary
var pets: Dictionary
var combat: Dictionary
var _tex := {}

func _init() -> void:
	heroes = _load("heroes")
	skills = _load("skills")
	var en := _load("enemies")
	enemies = en.list
	tune = en.tune
	statuses = _load("statuses")
	passives = _load("passives")
	formation = _load("formation")
	synergies = _any("synergies")
	modes = _load("modes")
	tower = _load("tower")
	events = _load("events")
	arena = _load("arena")
	maze = _load("maze")
	festivals = _load("festivals")
	quests = _load("quests")
	items = _load("items")
	gear = _load("gear")
	blades = _load("blades")
	pets = _load("companions")
	# Every piece of every set is an ordinary item, and every set bonus an ordinary passive.
	for k in gear.sets:
		var g: Dictionary = gear.sets[k]
		for sl in gear.slots: items.bases["%s_%s" % [k, sl]] = {"name": "%s %s" % [g.short, gear.slots[sl].word], "slot": sl, "icon": gear.slots[sl].icon, "stats": gear.slots[sl].stats, "set": k}
		for i in 3:
			var p: Dictionary = g.tiers[i].part.duplicate(true)
			p.merge({"name": g.name, "desc": g.tiers[i].desc})
			passives["set_%s_%d" % [k, i * 2 + 2]] = p
	combat = {"skills": skills, "statuses": statuses, "passives": passives, "formation": formation, "synergies": synergies, "enemies": enemies}
	sheets = _load("sheets")
	props = _load("props")
	looks = _load("looks")
	chapters = _load("stages").chapters
	for c in chapters:
		for s in c.stages:
			s.chapter = c.id
			s.at = c.stages.map(func(x): return x.id).find(s.id)
			stages.append(s)

func _load(n: String) -> Dictionary: return _any(n)

func _any(n: String) -> Variant:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % n))
	assert(v != null, "Bad data file: " + n)
	return v

func chapter(n: int) -> Dictionary: return chapters[n - 1]

func stage(id: String) -> Dictionary:
	for s in stages: if s.id == id: return s
	return {}

func stage_index(id: String) -> int:
	for i in stages.size(): if stages[i].id == id: return i
	return -1

## What sort of enemy this is, for the page about it.
func kind_of(id: String) -> String:
	if enemies[id].get("kind", "") != "": return enemies[id].kind
	if id in ["oathguard", "cantor", "severin"]: return "Celestial Order"
	if id in ["hushling", "gnawer", "moth", "belfry", "devourer", "devourer_foe"]: return "Devourer"
	return "Drowned" if id in ["eel", "shell", "lure", "hauler", "singer", "choir"] else "Remnant"

func unit_name(id: String) -> String:
	return heroes[id].name if heroes.has(id) else enemies[id].name

func tex(path: String) -> Texture2D:
	return load("res://assets/" + path + ".webp")

## Whose pictures an enemy wears. Some are old foes in other colours, some are people you know.
func look(id: String) -> String: return id if heroes.has(id) else enemies.get(id, {}).get("look", id)

## The other colours, or null. For the material of a picture or a sprite.
func wash(id: String) -> ShaderMaterial:
	if heroes.has(id) or not enemies.get(id, {}).has("wash"): return null
	var w: Array = enemies[id].wash
	var m := ShaderMaterial.new()
	m.shader = load("res://src/battle/shaders/wash.gdshader")
	for k in 4: m.set_shader_parameter(["sat", "val", "tint", "amount"][k], Color(w[k]) if k == 2 else float(w[k]))
	return m

func face(id: String) -> Texture2D:
	return tex("units/%s_face" % id)
