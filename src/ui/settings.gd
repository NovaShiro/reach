extends Control
func _ready() -> void:
	var o := UI.overlay(640)
	add_child(o)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(UI.center(UI.label("Settings", 34, UI.GOLD, true)))
	for d in [["Music", "music"], ["Sound effects", "sfx"], ["Brightness", "bright"], ["Colour strength", "colour"]]:
		var h := UI.hbox(20)
		var l := UI.label(d[0], 23)
		l.custom_minimum_size.x = 190
		h.add_child(l)
		var s := HSlider.new()
		s.max_value = 1.0
		s.step = 0.05
		s.value = Game.setting(d[1])
		s.size_flags_horizontal = SIZE_EXPAND_FILL
		s.custom_minimum_size.y = 56
		s.focus_mode = FOCUS_NONE
		var track := StyleBoxFlat.new()
		track.bg_color = Color("0c0609")
		track.set_corner_radius_all(6)
		track.content_margin_top = 7
		track.content_margin_bottom = 7
		var fill := track.duplicate()
		fill.bg_color = Color("d89c34")
		s.add_theme_stylebox_override("slider", track)
		s.add_theme_stylebox_override("grabber_area", fill)
		s.add_theme_stylebox_override("grabber_area_highlight", fill)
		var kn := ImageTexture.create_from_image(_knob())
		for k in ["grabber", "grabber_highlight"]: s.add_theme_icon_override(k, kn)
		s.value_changed.connect(func(x): Game.set_setting(d[1], x); Sound.apply(); Nav.light())
		s.drag_ended.connect(func(_c): Sound.sfx("coin"))
		h.add_child(s)
		v.add_child(h)
	v.add_child(_toggle("Screen shake", "shake"))
	v.add_child(_toggle("Skill name bar", "cutins"))
	v.add_child(UI.para("The game saves by itself after every battle, upgrade and team change, and whenever you leave the app.", 18, UI.DIM))
	v.add_child(UI.button("Credits", _credits, "dark"))
	if Nav.name_now != "ui/title":
		v.add_child(UI.button("Return to Title", func(): Game.save(); Nav.go("ui/title"), "dark"))
	v.add_child(UI.button("Done", func(): Nav.close(self)))
	tree_exiting.connect(func(): Game.save())

func _knob() -> Image:
	var im := Db.tex("icons/tone_dawn").get_image()
	im.resize(44, 44, Image.INTERPOLATE_LANCZOS)
	return im

func _toggle(t: String, key: String) -> Control:
	var h := UI.hbox(20)
	var l := UI.label(t, 23)
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(l)
	var b := UI.button("", func(): pass, "dark", 22, Vector2(130, 58))
	var up := func(): b.text = "On" if Game.setting(key) else "Off"
	up.call()
	b.pressed.connect(func(): Game.set_setting(key, not Game.setting(key)); up.call())
	h.add_child(b)
	return h

func _credits() -> void:
	var o := UI.overlay(820)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(UI.center(UI.label("Credits", 32, UI.GOLD, true)))
	v.add_child(UI.para("Story, world, code, costumes, weapons, monsters, scenery, music and sound were made for this game.\n\nCharacter bodies, faces and hair start from VRoid sample models released under CC0 (public domain).\n\nFonts: Kaisei Tokumin and M PLUS Rounded 1c, SIL Open Font License.\n\nMade with Godot Engine, MIT License. godotengine.org/license", 20))
	v.add_child(UI.button("Close", func(): Nav.close(o)))
	Nav.open(o)
