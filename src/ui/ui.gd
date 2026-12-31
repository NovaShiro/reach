class_name UI
## Shared look: lacquer panels, gold trim, text styles and small widgets.
const GOLD := Color("ffdf94")
const TEXT := Color("f4ead8")
const DIM := Color("bcae9a")
const GOOD := Color("9af0a0")
const BAD := Color("ff8a78")
const RARITY := {1: Color("6ab4ff"), 2: Color("c88aff"), 3: Color("ffb84a"), 4: Color("ff5a6e"), 5: Color("fff0b0"), 6: Color("7cf4e0")}
const RARITY_NAME := {1: "R", 2: "SR", 3: "SSR", 4: "UR", 5: "LR", 6: "Omni"}

static func display_font() -> Font: return load("res://assets/fonts/display.ttf")

static func box(kind: String, pad := 18.0, line := Color.TRANSPARENT, glow := 0.0) -> Frame: return Frame.new(kind, pad, line, glow)

static func label(text: String, size := 22, color := TEXT, fancy := false, outline := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if fancy: l.add_theme_font_override("font", display_font())
	if outline > 0:
		l.add_theme_constant_override("outline_size", outline)
		l.add_theme_color_override("font_outline_color", Color("1a0a0c"))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func para(text: String, size := 20, color := TEXT) -> Label:
	var l := label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func button(text: String, cb: Callable, kind := "red", size := 24, min_size := Vector2(170, 64)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", display_font())
	b.add_theme_font_size_override("font_size", size)
	var fc := Color("2c1404") if kind == "gold" else Color("fff0cc")
	for s in ["font_color", "font_hover_color", "font_focus_color"]: b.add_theme_color_override(s, fc)
	b.add_theme_color_override("font_pressed_color", fc.lightened(0.3))
	b.add_theme_color_override("font_disabled_color", Color("a49aa8"))
	for s in ["normal", "hover", "focus"]: b.add_theme_stylebox_override(s, box(kind, 10))
	b.add_theme_stylebox_override("pressed", box(kind, 10, Color.TRANSPARENT, 1.0))
	b.add_theme_stylebox_override("disabled", box("grey", 10))
	press(b, cb)
	return b

static func press(b: BaseButton, cb: Callable, snd := "tap") -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.button_down.connect(func():
		b.pivot_offset = b.size / 2
		b.create_tween().tween_property(b, "scale", Vector2(0.95, 0.95), 0.05))
	b.button_up.connect(func(): b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	b.pressed.connect(func():
		Sound.sfx(snd)
		cb.call())

static func pic(path: String, size := Vector2(48, 48)) -> TextureRect:
	return rect(Db.tex(path), size)

static func rect(t: Texture2D, size: Vector2, mode := TextureRect.STRETCH_KEEP_ASPECT_CENTERED) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = mode
	r.custom_minimum_size = size
	r.size = size
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

## A round picture button with a caption, used for menus and battle skills.
static func icon_button(path: String, caption: String, cb: Callable, size := 84.0) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size + 14, size + 24)
	for s in ["normal", "hover", "pressed", "focus", "disabled"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	var t := pic(path, Vector2(size, size))
	t.position = Vector2(7, 0)
	b.add_child(t)
	var l := label(caption, 19, GOLD, true, 7)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(-20, size - 8)
	l.size = Vector2(size + 54, 26)
	b.add_child(l)
	press(b, cb)
	return b

static func panel(kind := "panel", pad := 22.0) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(kind, pad))
	return p

static func vbox(gap := 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v

static func hbox(gap := 10) -> HBoxContainer:
	var v := HBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v

static func gap(expand := true, px := 0) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.custom_minimum_size = Vector2(px, px)
	if expand:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c

static func scroll(inner: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(inner)
	return s

## Portrait card. The face, element and level of one fighter or enemy.
static func card(id: String, size: float, sub := "", cb := Callable(), picked := false, look := "") -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size, size)
	for s in ["normal", "hover", "pressed", "focus", "disabled"]: b.add_theme_stylebox_override(s, box("slot", 4, (RARITY[int(Db.heroes[id].rarity)] as Color).lerp(Color("c8a058"), 0.35) if Db.heroes.has(id) else Color("a05048")))
	var m := size * 0.075
	var clip := Control.new()
	clip.clip_contents = true
	clip.position = Vector2(m, m)
	clip.size = Vector2(size - m * 2, size - m * 2)
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(clip)
	var hero := Db.heroes.has(id)
	var g := TextureRect.new()
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	var rc: Color = RARITY[int(Db.heroes[id].rarity)] if hero else Color("a04848")
	gt.gradient.colors = PackedColorArray([rc.darkened(0.72), rc.darkened(0.25)])
	gt.fill_to = Vector2(0, 1)
	gt.width = 8
	gt.height = 64
	g.texture = gt
	g.size = clip.size
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(g)
	var f := rect(Db.face(look if look != "" else Game.look(id)), clip.size)
	f.material = Db.wash(id)
	clip.add_child(f)
	var tone: String = Db.heroes[id].tone if hero else Db.enemies[id].tone
	var ti := pic("icons/tone_" + tone, Vector2(size, size) * 0.3)
	ti.position = Vector2(2, 2)
	b.add_child(ti)
	if sub != "":
		var l := label(sub, int(size * 0.17), Color.WHITE, false, 6)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.position = Vector2(0, size - m - size * 0.25)
		l.size = Vector2(size - m - 4, size * 0.24)
		b.add_child(l)
	if picked:
		var hl := Control.new()
		hl.size = Vector2(size, size)
		hl.draw.connect(func():
			var o := Frame.cut(Rect2(Vector2.ZERO, hl.size), 7)
			o.append(o[0])
			hl.draw_polyline(o, Color(1, 0.85, 0.45, 0.35), 9.0, true)
			hl.draw_polyline(o, Color("fff0a8"), 3.0, true))
		hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(hl)
	if cb.is_valid(): press(b, cb)
	else: b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

static func stars(n: int, of := 3, size := 26) -> Label:
	var l := label("★".repeat(n) + "☆".repeat(of - n), size, Color("ffd24a"), false, 6)
	return l

static func full(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

## Adds a full-screen margin box that keeps clear of notches and rounded corners.
static func safe(parent: Control, extra := 18.0) -> MarginContainer:
	var m := MarginContainer.new()
	parent.add_child(m)
	full(m)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fit := func():
		m.add_theme_constant_override("margin_left", int(Nav.pad.x + extra))
		m.add_theme_constant_override("margin_top", int(Nav.pad.y + extra))
		m.add_theme_constant_override("margin_right", int(Nav.pad.z + extra))
		m.add_theme_constant_override("margin_bottom", int(Nav.pad.w + extra))
	fit.call()
	Nav.resized.connect(fit)
	m.tree_exited.connect(func(): if Nav.resized.is_connected(fit): Nav.resized.disconnect(fit))
	return m

static func backdrop(parent: Control, path: String, dim := 0.45) -> void:
	var r := rect(Db.tex(path), Vector2.ZERO, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	parent.add_child(r)
	full(r)
	var c := ColorRect.new()
	c.color = Color(0.05, 0.02, 0.07, dim)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	full(c)

## Standard top row: back button, title, coins.
static func header(title: String, on_back: Callable, coins: Variant = true) -> HBoxContainer:
	var h := hbox(16)
	h.add_child(button("Back", on_back, "dark", 22, Vector2(120, 58)))
	var t := label(title, 34, GOLD, true, 8)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	if coins is Array: h.add_child(wallet(coins))
	elif coins: h.add_child(purse())
	return h

const MONEY := {"gold": "Gold", "marks": "Bellmarks", "dust": "Star Dust", "tokens": "Boss tokens", "coins": "Coins", "shards": "Shards"}
const MONEY_ICON := {"gold": "gold", "marks": "mark", "dust": "dust", "tokens": "token", "coins": "bag", "shards": "shard", "fest_coins": "fest"}

static func money(kind: String, n: int, size := 24) -> HBoxContainer:
	var h := hbox(5)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(pic("icons/ui_" + MONEY_ICON[kind], Vector2(size, size) * 1.45))
	h.add_child(label(commas(n), size, GOLD))
	return h

## What the player owns of several currencies, kept up to date.
static func wallet(kinds: Array) -> Control:
	var p := panel("dark", 10)
	p.get_theme_stylebox("panel").set_content_margin(SIDE_LEFT, 14)
	p.get_theme_stylebox("panel").set_content_margin(SIDE_RIGHT, 16)
	var h := hbox(16)
	p.add_child(h)
	var up := func():
		for c in h.get_children():
			h.remove_child(c)
			c.queue_free()
		for k in kinds: h.add_child(money(k, int(Game.s[k]), 20))
	up.call()
	Game.changed.connect(up)
	p.tree_exited.connect(func(): if Game.changed.is_connected(up): Game.changed.disconnect(up))
	return p

static func purse() -> Control:
	var p := panel("dark", 10)
	p.custom_minimum_size = Vector2(150, 54)
	var h := hbox(8)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(pic("icons/ui_bag", Vector2(34, 34)))
	var l := label("", 22, GOLD)
	h.add_child(l)
	p.add_child(h)
	var up := func(): l.text = commas(int(Game.s.coins))
	up.call()
	Game.changed.connect(up)
	p.tree_exited.connect(func(): if Game.changed.is_connected(up): Game.changed.disconnect(up))
	return p

static func commas(n: int) -> String:
	var t := str(n)
	var o := ""
	while t.length() > 3:
		o = "," + t.right(3) + o
		t = t.left(-3)
	return t + o

## Yes/no window.
static func confirm(title: String, text: String, yes: String, cb: Callable) -> void:
	var o := overlay(560)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(center(label(title, 30, GOLD, true)))
	var p := para(text, 21)
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(p)
	var h := hbox(20)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(button("Cancel", func(): Nav.close(o), "dark"))
	h.add_child(button(yes, func(): Nav.close(o); cb.call()))
	v.add_child(h)
	Nav.open(o)

static func center(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

## Dimmed full-screen layer with a centred panel; add content to get_meta("body").
static func overlay(width: float) -> Control:
	var o := Control.new()
	o.process_mode = Node.PROCESS_MODE_ALWAYS
	full(o)
	var c := ColorRect.new()
	c.color = Color(0.03, 0.01, 0.04, 0.72)
	o.add_child(c)
	full(c)
	var cc := CenterContainer.new()
	o.add_child(cc)
	full(cc)
	var p := panel("panel", 30)
	p.custom_minimum_size.x = width
	cc.add_child(p)
	var v := vbox(18)
	p.add_child(v)
	o.set_meta("body", v)
	return o

static func item_color(it: Dictionary) -> Color: return Color(str(Db.items.rarity[int(it.r)].color))

static func item_art(base: String) -> String:
	var b: Dictionary = Db.items.bases[base]
	return "gear/%s" % base if b.has("set") else "icons/it_" + b.icon

static func item_icon(it: Dictionary, size: float) -> Control:
	if Db.items.bases[it.base].has("set"):
		return Kit.slot(int(Db.gear.sets[Db.items.bases[it.base].set].rarity), item_art(it.base), "+%d" % int(it.up) if int(it.up) else "", size)
	var p := panel("slot", size * 0.13)
	p.custom_minimum_size = Vector2(size, size)
	p.self_modulate = item_color(it).lightened(0.2)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(pic(item_art(it.base), Vector2(size, size) * 0.7))
	return p

const STAT_NAME := {"hp": "Health", "patk": "Physical Attack", "satk": "Spiritual Attack", "pdef": "Physical Defence", "sdef": "Spiritual Defence", "spd": "Speed", "crit": "Critical Chance", "critdmg": "Critical Damage", "acc": "Accuracy", "eva": "Evasion", "res": "Resistance"}

static func stat_text(k: String, v: int) -> String: return str(v) + ("%" if k in ["crit", "critdmg"] else "")

static func item_text(it: Dictionary) -> String:
	var t := Game.item_stats(it)
	var m := Game.item_main(it)
	var parts := ["%s +%s%%" % [{"atk": "Attack", "def": "Defence", "hp": "Health"}[m[0]], String.num(m[1] * 100, 1).trim_suffix(".0")]] if m[0] != "" else []
	return ", ".join(parts + t.keys().map(func(k): return "%s +%s" % [STAT_NAME[k], stat_text(k, t[k])]))

## Small picture of a formation. list entries: [id, row, slot, rank]. Enemies face left, so their front is on the left.
## Given the fight itself, every enemy opens its info page.
static func mini_field(list: Array, cell: float, foe := true, fight := {}) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(cell * 3 + 36, cell * 3 + 34)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for row in 3:
		var x := 12 + (row if foe else 2 - row) * (cell + 6)
		var l := label(["Vanguard", "Assault", "Support"][row], 13, DIM)
		center(l)
		Kit.fitted(l, cell + 2)
		l.position = Vector2(x - 10, cell * 3 + 12)
		l.size.x = cell + 20
		c.add_child(l)
		for sl in 3:
			var here := list.filter(func(f): return int(f[1]) == row and int(f[2]) == sl)
			var n: Control
			if here.is_empty():
				n = ColorRect.new()
				(n as ColorRect).color = Color(1, 1, 1, 0.05)
				n.size = Vector2(cell, cell)
				n.mouse_filter = Control.MOUSE_FILTER_IGNORE
			else:
				n = card(here[0][0], cell, "", Preview.foes.bind(fight, list.find(here[0])) if not fight.is_empty() else Callable())
				n.set_meta("word", "look %d" % list.find(here[0]))
				if not fight.is_empty(): n.add_child(Preview.Badge.new(cell))
				if here[0].size() > 3 and str(here[0][3]) != "": n.self_modulate = Color(2, 1.4, 0.5)
			n.position = Vector2(x, sl * (cell + 4))
			c.add_child(n)
	return c
