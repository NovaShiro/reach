extends Control
var args := {}

func _ready() -> void:
	Sound.music("title")
	UI.backdrop(self, "places/title", 0.0)
	var art := Control.new()
	art.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(art)
	UI.full(art)
	for d in [["rin", 0.93, 0.80], ["suzune", 0.60, 0.80], ["akane", 0.84, 0.96], ["seraphine", 0.70, 0.98], ["toma", 0.77, 1.12]]:
		var t := Db.tex("units/%s_full" % d[0])
		var h: float = 640.0 * d[2]
		var r := UI.rect(t, Vector2(h * t.get_width() / t.get_height(), h))
		r.set_anchors_preset(PRESET_BOTTOM_LEFT)
		r.anchor_left = d[1]
		r.anchor_right = d[1]
		r.offset_left = -r.custom_minimum_size.x / 2
		r.offset_right = r.custom_minimum_size.x / 2
		r.offset_top = -h + 40
		r.offset_bottom = 40
		if d[0] != "toma": r.modulate = Color(0.8, 0.72, 0.84)
		art.add_child(r)
		var tw := r.create_tween().set_loops()
		tw.tween_property(r, "position:y", -5.0, 1.6 + d[1]).as_relative().set_trans(Tween.TRANS_SINE)
		tw.tween_property(r, "position:y", 5.0, 1.6 + d[1]).as_relative().set_trans(Tween.TRANS_SINE)
	var m := UI.safe(self, 44)
	var v := UI.vbox(14)
	v.size_flags_horizontal = SIZE_SHRINK_BEGIN
	v.custom_minimum_size.x = 420
	m.add_child(v)
	var ban := UI.pic("ui/banner", Vector2(560, 60))
	v.add_child(UI.gap())
	var top := UI.label("THE LAST", 46, Color("ffdc9c"), true, 14)
	v.add_child(top)
	v.add_child(UI.label("DIVINITY", 104, Color("fff0c0"), true, 20))
	v.add_child(ban)
	var sub := UI.label("Someone finally survived", 32, Color("ffd9a0"), true, 10)
	sub.position = Vector2(16, 6)
	ban.add_child(sub)
	v.add_child(UI.gap(false, 16))
	var last := _latest()
	if last >= 0: v.add_child(_b("Continue", func(): _load(last), "red"))
	v.add_child(_b("New Game" if last < 0 else "Save Slots", _slots, "red" if last < 0 else "dark"))
	v.add_child(_b("Settings", func(): Nav.open(load("res://src/ui/settings.gd").new()), "dark"))
	v.add_child(UI.gap())
	v.add_child(UI.label("Version %s   Plays fully offline" % ProjectSettings.get_setting("application/config/version"), 17, UI.DIM, false, 5))

func _b(t: String, cb: Callable, k: String) -> Button:
	var b := UI.button(t, cb, k, 28, Vector2(330, 72))
	b.size_flags_horizontal = SIZE_SHRINK_BEGIN
	return b

func _latest() -> int:
	var best := -1
	var at := -1.0
	for i in Save.SLOTS:
		var d := Save.read(i)
		if not d.is_empty() and float(d.get("saved_at", 0)) > at: at = d.saved_at; best = i
	return best

func _load(i: int) -> void:
	if Game.load_game(i): Nav.go("ui/town")
	else: Nav.toast("This save could not be read.", true)

func _slots() -> void:
	var o := UI.overlay(820)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(UI.center(UI.label("Choose a save slot", 32, UI.GOLD, true)))
	for i in Save.SLOTS:
		var d := Save.read(i)
		var h := UI.hbox(14)
		var info := UI.vbox(2)
		info.size_flags_horizontal = SIZE_EXPAND_FILL
		info.add_child(UI.label("Slot %d" % (i + 1), 24, UI.GOLD, true))
		if d.is_empty():
			info.add_child(UI.label("Damaged save" if Save.exists(i) else "Empty", 19, UI.DIM))
			h.add_child(info)
			h.add_child(UI.button("Start", func(): Nav.close(o); _new(i)))
		else:
			info.add_child(UI.label("Toma Lv %d   %d of %d stages   %s played" % [int(d.heroes.toma.lv), d.cleared.size(), Db.stages.size(), _time(d.played)], 19, UI.DIM))
			h.add_child(info)
			h.add_child(UI.button("Delete", func(): Nav.close(o); UI.confirm("Delete slot %d?" % (i + 1), "This progress will be gone for good.", "Delete", func(): Save.erase(i); Nav.go("ui/title")), "dark", 20, Vector2(120, 60)))
			h.add_child(UI.button("Load", func(): Nav.close(o); _load(i)))
		v.add_child(h)
	v.add_child(UI.button("Close", func(): Nav.close(o), "dark"))
	Nav.open(o)

func _time(s: float) -> String: return "%dh %02dm" % [int(s) / 3600, int(s) / 60 % 60]

func _new(i: int) -> void:
	Game.new_game(i)
	var d := Dialogue.new([["", "Greyhaven. Two hundred and six people, one bell, and more sheep than either."], ["suzune", "Toma. Are you awake? Come and look at the sky. Tell me I have counted wrong."],
		["toma", "The Shepherd. It's got no left hand."], ["suzune", "It had one yesterday. And the lambs are fewer every morning, and nobody hears a thing."],
		["toma", "I've got a sword."], ["suzune", "You have half a sword, and you use it to cut hay."], ["toma", "Then it'll be glad of the change. Come on. Before it gets darker."]])
	d.set_meta("closed", func(): Nav.go("ui/town"))
	Nav.open(d)

func on_back() -> void:
	UI.confirm("Leave the game?", "Your progress is saved.", "Quit", func(): get_tree().quit())
