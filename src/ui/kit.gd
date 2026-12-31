class_name Kit
## The painted menu parts made by tools/art/menus.js, and the small widgets every event window shares.
const DARK := Color("3a160c")
const BROWN := Color("7a4a22")
const RED := Color("c2281c")
const SHARP := 1.5 # the box art is painted this many times finer than its written double size

static func tex(n: String) -> Texture2D: return load("res://assets/menu/%s.webp" % n)

static func img(n: String, at: Vector2, size: Vector2) -> TextureRect:
	var r := UI.rect(tex(n), size, TextureRect.STRETCH_SCALE)
	r.position = at
	return r

## A painted place filling the whole screen, with a page of 1600 x 720 fixed on it. The picture is 2000 x 900 with the
## page in its middle, so nothing moves apart on wider or taller phones. Returns the page.
static func scene(host: Control, n: String) -> Control:
	var ink := ColorRect.new()
	ink.color = Color("0a060c")
	ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(ink)
	UI.full(ink)
	var pic := UI.rect(Db.tex(n), Vector2(2000, 900), TextureRect.STRETCH_SCALE)
	pic.custom_minimum_size = Vector2.ZERO # it must be able to shrink together with the page
	# On squarish tablets the picture ends above and below the page; a dim, larger copy fills the rest.
	var far := UI.rect(pic.texture, Vector2.ZERO, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	far.modulate = Color(0.32, 0.3, 0.36)
	host.add_child(far)
	UI.full(far)
	pic.draw.connect(func(): if far.texture != pic.texture: far.texture = pic.texture)
	host.add_child(pic)
	var page := Control.new()
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(page)
	page.set_meta("pic", pic)
	var place := func():
		if not is_instance_valid(page): return
		var w := host.size.x - Nav.pad.x - Nav.pad.z
		var k := minf(w / 1600.0, host.size.y / 720.0)
		page.scale = Vector2(k, k)
		page.position = Vector2(Nav.pad.x + (w - 1600 * k) / 2, (host.size.y - 720 * k) / 2)
		var c := page.position + Vector2(800, 360) * k
		pic.size = Vector2(2000, 900) * k
		pic.position = c - pic.size / 2
	host.resized.connect(place)
	Nav.resized.connect(place)
	host.tree_exited.connect(func(): if Nav.resized.is_connected(place): Nav.resized.disconnect(place))
	place.call()
	return page

## A stretchable box. All box art is painted at double size, so it is laid out twice as big and shown at half scale.
static func plate(n: String, size: Vector2, edge := 28, at := Vector2.ZERO) -> NinePatchRect:
	var b := NinePatchRect.new()
	b.texture = tex(n)
	for s in 4: b.set_patch_margin(s, int(edge * SHARP))
	b.position = at
	b.size = size * 2 * SHARP
	b.scale = Vector2(0.5, 0.5) / SHARP
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return b

## Makes a plate light up while its button is held.
static func lit(b: Button, p: CanvasItem) -> void:
	b.button_down.connect(func(): p.self_modulate = Color(1.25, 1.2, 1.15))
	b.button_up.connect(func(): p.self_modulate = Color.WHITE)

## Wrapped text on a notice board. Returns the label; its height is known at once.
static func note(t: String, at: Vector2, width: float, px := 14, color := DARK) -> Label:
	var l := UI.label("", px, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_constant_override("line_spacing", 0)
	l.position = at
	l.custom_minimum_size.x = width
	l.text = t
	l.size = Vector2(width, l.get_theme_font("font").get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, width, px).y)
	return l

static func text(t: String, at: Vector2, size: Vector2, px := 16, color := Color.WHITE, align := HORIZONTAL_ALIGNMENT_LEFT, edge := Color("2a0e12"), fancy := true, w := 6) -> Label:
	var l := UI.label(t, px, color, fancy, w)
	if w > 0: l.add_theme_color_override("font_outline_color", edge)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.position = at
	l.size = size
	l.clip_text = false
	return l

## Shrinks a label's letters until the words fit its width.
static func fitted(l: Label, width: float) -> Label:
	var f := l.get_theme_font("font")
	var px := l.get_theme_font_size("font_size")
	while px > 9 and f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width: px -= 1
	l.add_theme_font_size_override("font_size", px)
	return l

static func press(size: Vector2, at: Vector2, cb: Callable) -> Button:
	var b := Button.new()
	b.position = at
	b.size = size
	b.custom_minimum_size = size
	for s in ["normal", "hover", "pressed", "focus", "disabled"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	UI.press(b, cb)
	return b

static func button(t: String, at: Vector2, size: Vector2, cb: Callable, kind := "red", px := 19) -> Button:
	var b := press(size, at, cb)
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UI.box({"orange": "gold"}.get(kind, kind)))
	p.size = size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(p)
	lit(b, p)
	b.add_child(text(t, Vector2(0, -2), size, px, Color("fffbe6"), HORIZONTAL_ALIGNMENT_CENTER, Color("4a0f0a") if kind == "red" else Color("5a2a08")))
	b.set_meta("word", t)
	return b

static func round_button(kind: String, at: Vector2, cb: Callable, size := 54.0) -> Button:
	var b := press(Vector2(size, size), at, cb)
	b.add_child(img(kind, Vector2.ZERO, Vector2(size, size)))
	b.set_meta("word", kind)
	return b

## A rarity-coloured slot with a picture and an amount. path is a full resource name without its ending.
static func slot(rarity: int, path: String, amount := "", size := 80.0, face := false) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(size, size)
	c.size = Vector2(size, size)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(img("slot%d" % rarity, Vector2.ZERO, Vector2(size, size)))
	var m := size * (0.1 if face else 0.06)
	var p := UI.rect(load("res://assets/%s.webp" % path), Vector2(size - m * 2, size - m * 2))
	p.position = Vector2(m, m)
	c.add_child(p)
	if amount != "": c.add_child(text(amount, Vector2(0, size - 27), Vector2(size - 9, 22), 16, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, Color("14060a"), false, 7))
	return c

## A slot showing whatever an offer or reward holds.
static func goods(it: Dictionary, size := 80.0) -> Control:
	if it.has("pet"): return slot(int(Db.pets.list[it.pet].rarity), "pets/%s" % it.pet, "", size, true)
	if it.has("set"): return slot(int(Db.gear.sets[it.set].rarity), "gear/%s_%s" % [it.set, it.get("slot", "weapon")], "", size)
	if it.has("god"): return slot(int(Db.heroes[it.god].rarity), "units/%s_face" % it.god, "", size, true)
	if it.has("for"):
		var s := slot(int(Db.heroes[it["for"]].rarity), "units/%s_face" % it["for"], "%d" % int(it.shards), size, true)
		s.add_child(img("item_badge", Vector2(-4, size * 0.5), Vector2(size, size) * 0.52))
		return s
	if it.has("shards"): return slot(3, "menu/item_shards", str(int(it.shards)), size)
	if it.has("dust"): return slot(3 if int(it.dust) >= 25 else 2, "menu/item_dust2" if int(it.dust) >= 25 else "menu/item_dust", str(int(it.dust)), size)
	if it.has("coins"): return slot(2 if int(it.coins) >= 10000 else 1, "menu/item_chest" if int(it.coins) >= 10000 else "menu/item_coins", UI.commas(int(it.coins)) if int(it.coins) < 10000 else "%dK" % (int(it.coins) / 1000), size)
	if it.has("fruit"): return slot(3, "places/maze_fruit", str(int(it.fruit)), size)
	if it.has("gold"): return slot(4, "icons/ui_gold", str(int(it.gold)), size)
	if it.has("relic"): return slot(4, "menu/item_relic", "1", size)
	return slot(2, "menu/item_crate", "1", size)

static func rarity_of(it: Dictionary) -> int:
	if it.has("pet"): return int(Db.pets.list[it.pet].rarity)
	if it.has("set"): return int(Db.gear.sets[it.set].rarity)
	if it.has("god"): return int(Db.heroes[it.god].rarity)
	if it.has("for"): return int(Db.heroes[it["for"]].rarity)
	if it.has("relic") or it.has("gold"): return 4
	if it.has("dust"): return 3 if int(it.dust) >= 25 else 2
	if it.has("coins"): return 2 if int(it.coins) >= 10000 else 1
	return 3 if it.has("shards") else 2

const INK := {1: Color("1c5ca8"), 2: Color("7a24a8"), 3: Color("b05a08"), 4: Color("c0182c"), 5: Color("b07808"), 6: Color("087c74")}

## A drawn line through an old price.
static func strike(at: Vector2, width: float) -> Line2D:
	var l := Line2D.new()
	l.points = [at, at + Vector2(width, -5)]
	l.width = 2.5
	l.default_color = RED
	l.antialiased = true
	return l

static func clock(sec: int) -> String: return "%02d:%02d:%02d" % [sec / 3600, sec / 60 % 60, sec % 60]
