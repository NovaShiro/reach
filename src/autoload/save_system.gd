extends Node
## Local saves: three slots, each with a checksum, a backup copy and a version number.
## Writes go to a temporary file first, so an interrupted save can never destroy progress.

const VERSION := 4
const SLOTS := 3
var root := "user://saves"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(root)

func path(slot: int) -> String: return "%s/slot%d.json" % [root, slot]

func write(slot: int, data: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(root)
	var body := JSON.stringify(data)
	var p := path(slot)
	if not _put(p + ".tmp", JSON.stringify({"version": VERSION, "sum": body.sha256_text(), "body": body})): return false
	if _read(p + ".tmp").is_empty(): return false
	if not _read(p).is_empty(): DirAccess.copy_absolute(p, p + ".bak")
	return DirAccess.rename_absolute(p + ".tmp", p) == OK

func _put(p: String, text: String) -> bool:
	var f := FileAccess.open(p, FileAccess.WRITE)
	if f == null: return false
	f.store_string(text)
	f.flush()
	var ok := f.get_error() == OK
	f.close()
	return ok

## Returns {} when missing or damaged. Falls back to the backup automatically.
func read(slot: int) -> Dictionary:
	var d := _read(path(slot))
	if d.is_empty(): d = _read(path(slot) + ".bak")
	return d

func _read(p: String) -> Dictionary:
	if not FileAccess.file_exists(p): return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(p)) != OK or not j.data is Dictionary: return {}
	var w: Dictionary = j.data
	if not w.get("body") is String or str(w.body).sha256_text() != w.get("sum", ""): return {}
	if int(w.get("version", 0)) > VERSION: return {}
	if j.parse(w.body) != OK or not j.data is Dictionary: return {}
	return migrate(j.data, int(w.get("version", 0)))

## Upgrades older saves one version at a time.
func migrate(d: Dictionary, from: int) -> Dictionary:
	if from < 1:
		if not d.has("settings"): d.settings = {}
	if from < 2: # automatic battles, equipment, more modes
		for id in d.get("heroes", {}):
			var h: Dictionary = d.heroes[id]
			if not h.has("gear"): h.gear = {}
		for k in ["bag", "elite", "dungeon"]: if not d.has(k): d[k] = [] if k == "bag" else {}
		if not d.has("next_uid"): d.next_uid = 1
		if not d.has("best_wave"): d.best_wave = 0
		if d.has("settings"): d.settings.auto = true
	if from < 3: # one big skill each: levels bought for skills that no longer exist are paid back in coins
		d.refund = 0
		for id in d.get("heroes", {}):
			var own: Dictionary = d.heroes[id].skills
			for k in own.keys():
				if k in Db.heroes[id].skills: continue
				for lv in range(1, int(own[k])): d.refund += Game.skill_price(lv)
				own.erase(k)
			for k in Db.heroes[id].skills: if not own.has(k): own[k] = 1
		d.coins = int(d.get("coins", 0)) + int(d.refund)
		d.merge({"marks": 0, "tower": 0, "week": 0, "week_waves": 0})
	if from < 4: # six equipment places: the old Armour place is now Robe
		for id in d.get("heroes", {}):
			var g: Dictionary = d.heroes[id].get("gear", {})
			if g.has("armour"):
				g.robe = g.armour
				g.erase("armour")
	return d

func exists(slot: int) -> bool: return FileAccess.file_exists(path(slot)) or FileAccess.file_exists(path(slot) + ".bak")

func erase(slot: int) -> void:
	for e in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(path(slot) + e): DirAccess.remove_absolute(path(slot) + e)
