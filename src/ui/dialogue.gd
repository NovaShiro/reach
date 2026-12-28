class_name Dialogue
extends Control
## Story conversation. Tap to continue, or skip. Runs its "closed" callback at the end.
var lines: Array
var i := -1
var _text: Label
var _name: Label
var _arts := [null, null]
var _box: Control
var _side := {}
var _full := false

func _init(l: Array) -> void: lines = l

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_meta("no_back", true)
	var c := ColorRect.new()
	c.color = Color(0.03, 0.01, 0.05, 0.6)
	add_child(c)
	UI.full(c)
	c.gui_input.connect(func(e: InputEvent): if e is InputEventMouseButton and e.pressed: _tap())
	for s in 2:
		var r := UI.rect(null, Vector2(620, 740))
		r.set_anchors_preset(PRESET_BOTTOM_LEFT if s == 0 else PRESET_BOTTOM_RIGHT)
		r.offset_left = -40.0 if s == 0 else -580.0
		r.offset_right = r.offset_left + 620
		r.offset_top = -700
		r.offset_bottom = 60
		add_child(r)
		_arts[s] = r
	var m := UI.safe(self, 24)
	var v := UI.vbox(0)
	v.mouse_filter = MOUSE_FILTER_IGNORE
	m.add_child(v)
	var top := UI.hbox()
	top.mouse_filter = MOUSE_FILTER_IGNORE
	top.add_child(UI.gap())
	top.add_child(UI.button("Skip", func(): Nav.close(self), "dark", 20, Vector2(120, 56)))
	v.add_child(top)
	v.add_child(UI.gap())
	_box = UI.panel("panel", 28)
	_box.mouse_filter = MOUSE_FILTER_IGNORE
	_box.custom_minimum_size.y = 178
	v.add_child(_box)
	var b := UI.vbox(6)
	b.mouse_filter = MOUSE_FILTER_IGNORE
	_box.add_child(b)
	_name = UI.label("", 27, UI.GOLD, true)
	b.add_child(_name)
	_text = UI.para("", 25)
	b.add_child(_text)
	_next()

func _tap() -> void:
	if _text.visible_ratio < 1.0: _text.visible_ratio = 1.0
	else:
		Sound.sfx("tap")
		_next()

func _next() -> void:
	i += 1
	if i >= lines.size():
		Nav.close(self)
		return
	var who: String = lines[i][0]
	var seen_: bool = who != "" and ResourceLoader.exists("res://assets/units/%s_full.webp" % Game.look(who)) # voices, and things too large to stand beside anyone, only speak
	if seen_ and not _side.has(who): _side[who] = 0 if who == "toma" else (1 if not 1 in _side.values() or _side.has("toma") else 0)
	var s: int = _side[who] if seen_ else -1
	if seen_:
		_arts[s].texture = Db.tex("units/%s_full" % Game.look(who))
		_arts[s].material = Db.wash(who)
	for k in 2: _arts[k].create_tween().tween_property(_arts[k], "modulate", Color.WHITE if k == s else Color(0.4, 0.36, 0.46), 0.15)
	_name.text = "" if who == "" else ("A Voice" if who == "voice" else Db.unit_name(who))
	_name.visible = who != ""
	_text.modulate = Color("c8c0dc") if who == "" else (Color("ffd890") if not seen_ else Color.WHITE)
	_text.text = lines[i][1]
	_text.visible_ratio = 0.0
	create_tween().tween_property(_text, "visible_ratio", 1.0, maxf(0.15, _text.text.length() * 0.014))
