extends Control
func _ready() -> void:
	var o := UI.overlay(1120)
	add_child(o)
	var v: VBoxContainer = o.get_meta("body")
	v.add_theme_constant_override("separation", 14)
	v.add_child(UI.center(UI.label("Settings", 36, UI.GOLD, true)))
	var two := UI.hbox(56) # side by side, so it fits a phone held sideways
	v.add_child(two)
	var left := UI.vbox(6)
	left.size_flags_horizontal = SIZE_EXPAND_FILL
	two.add_child(left)
	var right := UI.vbox(6)
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	two.add_child(right)
	left.add_child(UI.label("Sound and picture", 20, UI.GOLD, true))
	for d in [["Music", "music"], ["Sound effects", "sfx"], ["Brightness", "bright"], ["Colour strength", "colour"]]:
		var h := UI.hbox(20)
		var l := UI.label(d[0], 22)
		l.custom_minimum_size.x = 176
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
		left.add_child(h)
	right.add_child(UI.label("Battle and town", 20, UI.GOLD, true))
	right.add_child(_toggle("Screen shake", "shake"))
	right.add_child(_toggle("Skill name bar", "cutins"))
	right.add_child(_toggle("Events, Recruit and Shop in town", "tabs"))
	right.add_child(UI.para("The game saves by itself after every battle, upgrade and team change, and whenever you leave the app.", 17, UI.DIM))
	var low := UI.hbox(16)
	low.alignment = BoxContainer.ALIGNMENT_CENTER
	low.add_child(UI.button("Credits", _credits, "dark", 22, Vector2(210, 60)))
	if Nav.name_now != "ui/title": low.add_child(UI.button("Return to Title", func(): Game.save(); Nav.go("ui/title"), "dark", 22, Vector2(230, 60)))
	low.add_child(UI.button("Done", func():
		Nav.close(self)
		if Nav.name_now == "ui/town": Nav.screen.show_tabs(), "red", 24, Vector2(260, 60)))
	v.add_child(low)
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
	var b := Kit.press(Vector2(96, 56), Vector2.ZERO, func(): pass)
	b.set_meta("word", t)
	var at := [1.0 if Game.setting(key) else 0.0]
	b.draw.connect(func():
		var k: float = at[0]
		var box := Rect2(10, 11, 76, 34)
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(17)
		sb.bg_color = Color("1a1020").lerp(Color("b07a28"), k)
		sb.border_color = Color("6c5c78").lerp(Color("ffdf9c"), k)
		sb.set_border_width_all(2)
		b.draw_style_box(sb, box)
		b.draw_circle(Vector2(27 + 42 * k, 28), 12.5, Color("9c90a8").lerp(Color("fff4d8"), k), true, -1, true))
	b.pressed.connect(func():
		Game.set_setting(key, not Game.setting(key))
		b.create_tween().tween_method(func(k: float):
			at[0] = k
			b.queue_redraw(), at[0], 1.0 if Game.setting(key) else 0.0, 0.14))
	h.add_child(b)
	return h

func _credits() -> void:
	var o := UI.overlay(820)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(UI.center(UI.label("Credits", 32, UI.GOLD, true)))
	v.add_child(UI.para("Story, world, code, costumes, weapons, monsters, scenery and music were made for this game.\n\nMusic and sound effects are played on recorded instruments from the Versilian Community Sample Library and VSCO 2 Community Edition, both CC0 (public domain).\n\nCharacter bodies, faces and hair start from VRoid sample models released under CC0 (public domain).\n\nFonts: Kaisei Tokumin and M PLUS Rounded 1c, SIL Open Font License.\n\nMade with Godot Engine, MIT License. godotengine.org/license", 20))
	v.add_child(UI.button("Close", func(): Nav.close(o)))
	Nav.open(o)
