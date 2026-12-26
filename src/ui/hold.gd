class_name Hold extends Button
## A name that explains itself: hold it and the details appear beside it until you let go.
const AFTER := 0.22 # seconds
var title := ""
var kind := ""
var body := ""
var _t := -1.0
var _tip: Control

func _init(name_: String, small: String, about: String, icon := "", size_ := 44.0) -> void:
	title = name_
	kind = small
	body = about
	focus_mode = FOCUS_NONE
	size_flags_horizontal = SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(120, size_ + 4)
	for s in ["normal", "hover", "pressed", "focus", "disabled"]: add_theme_stylebox_override(s, StyleBoxEmpty.new())
	var h := UI.hbox(10)
	h.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(h)
	UI.full(h)
	if icon != "":
		var ic := UI.pic(icon, Vector2(size_, size_))
		ic.size_flags_vertical = SIZE_SHRINK_CENTER
		h.add_child(ic)
	var v := UI.vbox(0)
	v.mouse_filter = MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(UI.label(title, 20, UI.GOLD))
	if kind != "": v.add_child(UI.label(kind, 15, UI.DIM))
	h.add_child(v)
	set_process(false)
	button_down.connect(func(): _t = 0.0; set_process(true))

func _process(dt: float) -> void:
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if _tip == null and _t >= 0.0 and is_hovered(): Nav.toast("Hold to read about %s" % title)
		_done()
		return
	_t += dt / maxf(Engine.time_scale, 0.01)
	if _t >= AFTER and _tip == null: _show()

func _show() -> void:
	Sound.sfx("tap")
	_tip = UI.panel("panel", 22)
	_tip.custom_minimum_size.x = 430
	var v := UI.vbox(6)
	v.add_child(UI.label(title, 25, UI.GOLD, true))
	if kind != "": v.add_child(UI.label(kind, 16, UI.DIM))
	for s in body.split(". ", false): v.add_child(UI.para("•  " + s.trim_suffix(".") + ".", 19))
	_tip.add_child(v)
	_tip.modulate.a = 0.0
	Nav.host.add_child(_tip)
	_tip.propagate_call("set_mouse_filter", [MOUSE_FILTER_IGNORE])
	await get_tree().process_frame
	await get_tree().process_frame
	if _tip == null: return
	_tip.reset_size()
	var r := get_global_rect()
	var full := Nav.host.size
	var x := r.position.x - _tip.size.x - 14
	if x < 10: x = minf(r.end.x + 14, full.x - _tip.size.x - 10)
	_tip.global_position = Vector2(x, clampf(r.get_center().y - _tip.size.y / 2, 10, maxf(10, full.y - _tip.size.y - 10)))
	_tip.create_tween().tween_property(_tip, "modulate:a", 1.0, 0.08)

func _done() -> void:
	set_process(false)
	_t = -1.0
	if _tip: _tip.queue_free()
	_tip = null

func _exit_tree() -> void: _done()

## The rows for one fighter's skills and passive, for any page.
static func skill(k: String, lv := 0) -> Hold:
	var s: Dictionary = Db.skills[k]
	return Hold.new(s.name, ("Basic attack" if s.kind == "basic" else "Big skill, at 100 Resonance") + ("   Lv %d" % lv if lv else ""), s.desc, "icons/sk_" + k)

static func passive(k: String) -> Hold:
	return Hold.new(Db.passives[k].name, "Passive, always active", Db.passives[k].desc, "icons/st_oath")
