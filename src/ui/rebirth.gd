extends Control
## Reincarnation: the three forms of one fighter stand on a moonlit stair; the next one is waiting to be woken.
var args := {} # id, back
var id := ""
var stage_: Control
var _busy := false
const NAMES := ["First life", "Second life", "Storm-crowned"]
const SKY := Color("0a0e24")

## The painted scene behind the three: a great moon ring, stairs and slow sparks.
class Scene extends Control:
	var t := 0.0
	func _process(d: float) -> void:
		t += d
		queue_redraw()
	func _draw() -> void:
		var c := Vector2(size.x / 2, size.y * 0.43)
		for i in 5: draw_circle(c, 330 - i * 34, Color(0.26, 0.4, 0.9, 0.035 + i * 0.012))
		draw_arc(c, 286, 0, TAU, 120, Color("8fb4ff", 0.75), 3.0, true)
		draw_arc(c, 262, 0, TAU, 120, Color("ffdf94", 0.55), 1.5, true)
		for i in 24:
			var a := i * TAU / 24 + t * 0.05
			draw_line(c + Vector2.from_angle(a) * 264, c + Vector2.from_angle(a) * (284 if i % 3 else 274), Color("ffdf94", 0.7), 2.5 if i % 3 == 0 else 1.2, true)
		for i in 40:
			var h := fposmod(sin(i * 91.7) * 437.5, 1.0)
			var y := fposmod(h - t * (0.02 + 0.03 * fposmod(h * 7.0, 1.0)), 1.0)
			draw_circle(Vector2(fposmod(sin(i * 12.99) * 143.7, 1.0) * size.x + sin(t + i) * 12, y * size.y), 1.0 + h * 1.8, Color(0.65, 0.82, 1.0, 0.5 * sin(y * PI)))
		# the stair they stand on
		var w := size.x
		for k in 3:
			var x0 := w * (0.03 + k * 0.32)
			var y0 := size.y * (0.795 - k * 0.055)
			var top := PackedVector2Array([Vector2(x0 + 14, y0 - 20), Vector2(x0 + w * 0.3 - 14, y0 - 20), Vector2(x0 + w * 0.3, y0 + 12), Vector2(x0, y0 + 12)])
			draw_colored_polygon(top, Color("3d4470"))
			draw_rect(Rect2(x0, y0 + 12, w * 0.3, size.y - y0), Color("1c2044"))
			draw_rect(Rect2(x0, y0 + 12, w * 0.3, 5), Color("d9b25c"))
			for q in 6: draw_line(Vector2(x0 + w * 0.05 * (q + 1), y0 + 17), Vector2(x0 + w * 0.05 * (q + 1), size.y), Color(0, 0, 0, 0.16), 2)

func _ready() -> void:
	id = args.get("id", Game.HERO)
	Sound.music("deep")
	var c := ColorRect.new()
	c.color = SKY
	add_child(c)
	UI.full(c)
	UI.full(_add(Scene.new()))
	stage_ = Control.new()
	stage_.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(stage_)
	UI.full(stage_)
	resized.connect(_fill)
	_fill()

func _add(n: Control) -> Control:
	n.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(n)
	return n

func _fill() -> void:
	if _busy or size.x < 10: return
	for x in stage_.get_children():
		stage_.remove_child(x)
		x.queue_free()
	var now := Game.reborn(id)
	var w := size.x
	stage_.add_child(Kit.text("Reincarnation", Vector2(0, 10), Vector2(w, 46), 36, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER, Color("0a0820"), true, 10))
	stage_.add_child(Kit.text(Db.unit_name(id), Vector2(0, 50), Vector2(w, 26), 20, Color("cfe0ff"), HORIZONTAL_ALIGNMENT_CENTER, Color("0a0820"), false, 6))
	stage_.add_child(Kit.round_button("close", Vector2(w - 76, 14), on_back, 58))
	var purse := UI.wallet(["coins"])
	stage_.add_child(purse)
	purse.position = Vector2(w - 90 - purse.get_combined_minimum_size().x, 18)
	for k in 3:
		var foot := Vector2(w * (0.18 + k * 0.32), size.y * (0.795 - k * 0.055))
		var h := size.y * (0.56 + k * 0.035)
		var ring := UI.pic("fx/ground", Vector2(300, 120))
		ring.position = foot - Vector2(150, 62)
		ring.modulate = [Color("ffb25a"), Color("7ac0ff"), Color("c8a8ff")][k]
		ring.modulate.a = 0.95 if k <= now else 0.35
		stage_.add_child(ring)
		var box := Control.new()
		box.mouse_filter = MOUSE_FILTER_IGNORE
		box.size = Vector2(w * 0.34, h)
		box.position = foot - Vector2(box.size.x / 2, h - 8)
		stage_.add_child(box)
		var art := UI.pic("units/%s_full" % Game.look(id, k), box.size)
		box.add_child(art)
		_stand(art)
		if k > now: art.modulate = Color(0.5, 0.55, 0.8, 0.8) if k == now + 1 else Color(0.2, 0.22, 0.4, 0.85)
		if k == 2: Storm.wrap(box, art, 1.0 if now == 2 else 0.35, Game.look(id, k))
		var top := foot.y + 20
		stage_.add_child(Kit.text(NAMES[k], Vector2(foot.x - 150, top), Vector2(300, 26), 22, UI.GOLD if k <= now else Color("b4bcdc"), HORIZONTAL_ALIGNMENT_CENTER))
		var line: String = ["Levels 1 to 60", "+15% to all numbers\nStarts at level 1, up to 100", "+35% to all numbers, from level 1\n" + ("Both skills awaken, storm light for the team" if id == Game.HERO else "Wrapped in storm light")][k]
		var l := Kit.text(line, Vector2(foot.x - 150, top + 26), Vector2(300, 42 if k else 22), 15, Color("dfe6ff"), HORIZONTAL_ALIGNMENT_CENTER, Color("0a0820"), false, 5)
		stage_.add_child(l)
		if k == now: stage_.add_child(Kit.text("Now", Vector2(foot.x - 60, foot.y - h - 14), Vector2(120, 24), 18, Color("9af0a0"), HORIZONTAL_ALIGNMENT_CENTER))
		elif k == now + 1:
			var c: Dictionary = Game.REBIRTH[now]
			var lv := int(Game.s.heroes[id].lv)
			var ready_ := Game.rebirth_needs(id) == ""
			stage_.add_child(Kit.button("Reincarnate" if ready_ else "Level %d of %d" % [mini(lv, int(c.lv)), int(c.lv)] if lv < int(c.lv) else "Reincarnate", Vector2(foot.x - 168, size.y - 86), Vector2(206, 50), _ask, "red" if ready_ else "grey", 21))
			stage_.add_child(Kit.text("%s coins" % UI.commas(int(c.coins)), Vector2(foot.x - 168, size.y - 36), Vector2(206, 24), 16, UI.GOLD if int(Game.s.coins) >= int(c.coins) else UI.BAD, HORIZONTAL_ALIGNMENT_CENTER))
		if k > now: stage_.add_child(Kit.button("Try it", Vector2(foot.x + 48 if k == now + 1 else foot.x - 62, size.y - 86), Vector2(124, 50), func(): Nav.go("battle/battle", {"run": Game.trial_run(id, k)}), "dark", 20))

## Wide pictures (wings) are shown smaller than their frame: set them down on its lower edge.
func _stand(a: TextureRect) -> void:
	if a.texture == null: return
	var k := minf(a.size.x / a.texture.get_width(), a.size.y / a.texture.get_height())
	a.position.y = (a.size.y - a.texture.get_height() * k) / 2

func _ask() -> void:
	var why := Game.rebirth_needs(id)
	if why != "":
		Nav.toast(why, true)
		return
	var n := Game.reborn(id)
	UI.confirm("Reincarnate %s?" % Db.unit_name(id).get_slice(" ", 0), "Costs %s coins. A new life starts again at level 1, so they are much weaker until they have grown again. Levels they have already reached once come back four times faster. Skills, stars and equipment stay." % UI.commas(int(Game.REBIRTH[n].coins)), "Reincarnate", _ceremony)

## The old form is taken up in light, lightning strikes, and the new one stands there.
func _ceremony() -> void:
	var before := Game.look(id)
	var err := Game.rebirth(id)
	if err != "":
		Nav.toast(err, true)
		return
	_busy = true
	var o := Control.new()
	o.mouse_filter = MOUSE_FILTER_STOP
	add_child(o)
	UI.full(o)
	var bg := ColorRect.new()
	bg.color = Color(SKY, 0.0)
	o.add_child(bg)
	UI.full(bg)
	var foot := Vector2(size.x / 2, size.y * 0.86)
	var h := size.y * 0.78
	var ring := UI.pic("fx/ground", Vector2(520, 208))
	ring.position = foot - Vector2(260, 108)
	ring.modulate = Color(0.6, 0.8, 1, 0)
	o.add_child(ring)
	var box := Control.new()
	box.size = Vector2(size.x, h)
	box.position = Vector2(0, foot.y - h + 10)
	box.mouse_filter = MOUSE_FILTER_IGNORE
	o.add_child(box)
	var old := UI.pic("units/%s_full" % before, box.size)
	box.add_child(old)
	_stand(old)
	var art := UI.pic("units/%s_full" % Game.look(id), box.size)
	art.modulate = Color(1, 1, 1, 0)
	box.add_child(art)
	_stand(art)
	var t := create_tween()
	t.tween_property(bg, "color:a", 0.94, 0.5)
	t.parallel().tween_property(ring, "modulate:a", 1.0, 0.8)
	t.tween_callback(func():
		Sound.sfx("ult")
		Vfx.energy(o, foot + Vector2(0, 10), Vector2(size.y * 0.7, size.y * 0.95), Color("7ab8ff"), 2.0))
	t.tween_property(old, "modulate", Color(3.2, 3.4, 4.0, 1.0), 1.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_property(old, "modulate:a", 0.0, 0.25)
	for i in 5:
		t.tween_callback(func():
			Sound.sfx("thunder")
			SpiritStrike.light(o, "bolt", Rect2(foot.x + [-190, 180, -80, 100, 0][i] - size.y * 0.35, -20, size.y * 0.7, foot.y + 26), Color("8ac4ff"), 0.45))
		t.tween_interval(0.16)
	var white := ColorRect.new()
	white.color = Color(1, 1, 1, 0)
	white.mouse_filter = MOUSE_FILTER_IGNORE
	o.add_child(white)
	UI.full(white)
	t.tween_property(white, "color:a", 1.0, 0.07)
	t.tween_callback(func():
		art.modulate = Color.WHITE
		if Game.reborn(id) == 2: Storm.wrap(box, art, 1.0, Game.look(id))
		Sound.sfx("summon"))
	t.tween_property(white, "color:a", 0.0, 0.7)
	t.tween_callback(func():
		var n := Kit.text(NAMES[Game.reborn(id)], Vector2(0, 16), Vector2(size.x, 60), 46, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER, Color("0a0820"), true, 12)
		o.add_child(n)
		var gain := "+15% to all numbers. A new life from level 1, up to 100." if Game.reborn(id) == 1 else "+35% to all numbers, from level 1. " + ("Both skills awaken: %s and %s." % [Db.skills.toma_1x.name, Db.skills.toma_ux.name] if id == Game.HERO else "Storm light answers now.")
		o.add_child(Kit.text(gain, Vector2(0, 72), Vector2(size.x, 28), 20, Color("dfe6ff"), HORIZONTAL_ALIGNMENT_CENTER, Color("0a0820"), false, 6))
		o.add_child(Kit.button("Continue", Vector2(size.x / 2 - 95, size.y - 62), Vector2(190, 52), func():
			_busy = false
			o.queue_free()
			_fill())))

func on_back() -> void:
	if _busy: return
	Nav.go(args.get("back", "ui/fighter"), {"id": id})
