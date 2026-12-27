class_name Place extends Control
## A page that is a painted place. Holds the page, what sways in it, and the small pieces such pages are built from.
var page: Control
var scene: TextureRect
var drift: Array[Control] = [] # things that sway or float
var t := 0.0

func open(pic: String) -> void:
	page = Kit.scene(self, pic)
	scene = page.get_meta("pic")

func _process(dt: float) -> void:
	t += dt
	for i in drift.size():
		var d := drift[i]
		if is_instance_valid(d): d.rotation = sin(t * 1.3 + i * 0.9) * float(d.get_meta("sway"))

func clear() -> void:
	drift.clear()
	for c in page.get_children():
		page.remove_child(c)
		c.queue_free()

## The cross and the purse in the top right corner.
func corner(purse: Array, back: Callable) -> void:
	page.add_child(Kit.round_button("close", Vector2(1530, 12), back, 56))
	if purse.is_empty(): return
	var p := UI.wallet(purse)
	page.add_child(p)
	p.position = Vector2(1520 - p.get_combined_minimum_size().x, 14)

func _t(s: String, x: float, y: float, w: float, px := 18, col := Color.WHITE, align := HORIZONTAL_ALIGNMENT_LEFT, fancy := false) -> Label:
	var l := Kit.text(s, Vector2(x, y), Vector2(w, px * 1.5), px, col, align, Color("14060c"), fancy, 7)
	page.add_child(l)
	return l

func _p(name_: String, x: float, y: float, w: float, h: float, on: Control = null) -> TextureRect:
	var r := UI.rect(Db.tex(name_), Vector2(w, h))
	r.position = Vector2(x, y)
	(on if on else page).add_child(r)
	return r

func _n(s: String, x: float, y: float, w: float, px := 18, col := Color("f2e8dc")) -> Label:
	var l := Kit.note(s, Vector2(x, y), w, px, col)
	l.add_theme_color_override("font_outline_color", Color("14060c"))
	l.add_theme_constant_override("outline_size", 6)
	page.add_child(l)
	return l

func _sway(c: Control, much: float) -> void:
	c.pivot_offset = Vector2(c.size.x / 2, 0)
	c.set_meta("sway", much)
	drift.append(c)

## A fighter standing in the scene with their feet at the given height.
func _stand(id: String, x: float, foot: float, h: float) -> void:
	var a := _p("units/%s_full" % Game.look(id), x - h / 2, foot - h, h, h)
	a.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

## A dark lacquer sheet to write on.
func _sheet(x: float, y: float, w: float, h: float, a := 0.9) -> Panel:
	var p := Panel.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.075, 0.04, 0.075, a)
	s.border_color = Color("a8823c")
	s.set_border_width_all(3)
	s.set_corner_radius_all(14)
	s.shadow_color = Color(0, 0, 0, 0.5)
	s.shadow_size = 12
	p.add_theme_stylebox_override("panel", s)
	p.position = Vector2(x, y)
	p.size = Vector2(w, h)
	page.add_child(p)
	return p
