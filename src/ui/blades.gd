extends Control
## The Blade Hall. The chosen spirit fills the room behind its sword; all nine swords rest in a stand below.
const WIDE := 1500.0
var args := {}
var pick := ""
var room: Control # holds the living picture
var stage: Control
var rack: Control
var pic: SpiritPic
var shown := ""
var swords := {}
var t := 0.0

func _ready() -> void:
	Sound.music("deep")
	var ink := ColorRect.new()
	ink.color = Color("0a0610")
	ink.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(ink)
	UI.full(ink)
	Spirits.own()
	pick = args.get("id", Game.s.blade)
	room = Control.new()
	room.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(room)
	var shade := TextureRect.new() # darkens the side where the words stand
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.colors = PackedColorArray([Color(0.03, 0.01, 0.05, 0.86), Color(0.03, 0.01, 0.05, 0.0)])
	g.fill_to = Vector2(1, 0)
	shade.texture = g
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shade)
	UI.full(shade)
	shade.anchor_right = 0.55
	stage = Control.new()
	stage.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(stage)
	rack = Control.new()
	rack.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(rack)
	resized.connect(_place)
	Nav.resized.connect(_place)
	fill()
	_place()

func _process(dt: float) -> void:
	t += dt
	for id in swords: # the chosen sword floats up out of the stand
		var s: Control = swords[id]
		if not is_instance_valid(s): continue
		var up := -30.0 + sin(t * 2.2) * 5 if id == pick else 0.0
		s.position.y = lerpf(s.position.y, up, minf(1.0, dt * 9))

func _place() -> void:
	var w := maxf(size.x, size.y * 1.75)
	if pic and is_instance_valid(pic):
		pic.size = Vector2(w, w / 2)
		pic.position = Vector2(size.x - w, -w * 0.045)
	var k := minf((size.x - Nav.pad.x - Nav.pad.z) / (WIDE + 20), 1.0)
	rack.scale = Vector2(k, k)
	rack.position = Vector2(Nav.pad.x + (size.x - Nav.pad.x - Nav.pad.z - WIDE * k) / 2, size.y - Nav.pad.w - 330 * k)
	stage.position = Vector2(Nav.pad.x + 34, Nav.pad.y + 22)
	for c in stage.get_children(): if c.has_meta("right"): c.position.x = size.x - Nav.pad.x - Nav.pad.z - 68 - float(c.get_meta("right"))

func fill() -> void:
	var have := Spirits.own()
	var mine: bool = have.has(pick)
	var b := Spirits.blade(pick)
	var glow: Color = SpiritPic.GLOW[pick]
	if shown != pick:
		shown = pick
		if pic: pic.queue_free()
		pic = SpiritPic.new(pick, Vector2(1600, 800), false)
		room.add_child(pic)
		pic.enter()
		_place()
	pic.modulate = Color.WHITE if mine else Color(0.3, 0.27, 0.36)
	for p in [stage, rack]:
		for c in p.get_children():
			p.remove_child(c)
			c.queue_free()
	swords.clear()
	# words
	var lv := int(have[pick].lv) if mine else 1
	stage.add_child(Kit.text(b.title, Vector2(0, 0), Vector2(520, 32), 24, glow.lightened(0.45)))
	stage.add_child(Kit.text(b.name, Vector2(-2, 24), Vector2(560, 78), 66, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, Color("14060c"), true, 16))
	if mine:
		stage.add_child(Kit.text("Lv %d" % lv, Vector2(0, 106), Vector2(80, 30), 24, UI.GOLD))
		var top := int(Db.blades.max)
		for i in top: # one flame for each level
			var f := Kit.img("flame", Vector2(82 + i * 26, 105), Vector2(24, 30))
			if i >= lv: f.modulate = Color(0.25, 0.2, 0.3, 0.8)
			stage.add_child(f)
		var bar := Bar.new(glow, Vector2(260, 12))
		bar.position = Vector2(82, 140)
		stage.add_child(bar)
		bar.put(1.0 if lv >= top else Spirits.blade_pct(pick) / 100.0, true)
		stage.add_child(Kit.text("Fully awake" if lv >= top else "%d%%  to the next beast" % Spirits.blade_pct(pick) if Spirits.blade_index(pick) < 8 else "%d%%" % Spirits.blade_pct(pick), Vector2(352, 132), Vector2(200, 26), 17, UI.TEXT, HORIZONTAL_ALIGNMENT_LEFT, Color("14060c"), false))
	else:
		var i := Spirits.blade_index(pick)
		stage.add_child(Kit.text("Asleep. Bring %s to 100%% to wake it." % Db.blades.list[i - 1].name, Vector2(0, 108), Vector2(520, 34), 20, Color("ffc0a0")))
	stage.add_child(Kit.text(b.skill, Vector2(0, 166), Vector2(480, 36), 28, Color("ffe9b0")))
	var d := Kit.note(Spirits.blade_text(pick, lv), Vector2(0, 204), 430, 20, Color("fff6e4"))
	d.add_theme_color_override("font_outline_color", Color("14060c"))
	d.add_theme_constant_override("outline_size", 6)
	stage.add_child(d)
	var y := 204.0 + d.size.y + 6
	if lv < int(Db.blades.max):
		var n := Kit.note("At level %d: %s" % [int(Db.blades.max), Spirits.blade_text(pick, int(Db.blades.max))], Vector2(0, y), 430, 16, Color("c8bcd0"))
		n.add_theme_color_override("font_outline_color", Color("14060c"))
		n.add_theme_constant_override("outline_size", 5)
		stage.add_child(n)
		y += n.size.y + 6
	if mine:
		if Game.s.blade == pick: stage.add_child(Kit.text("You carry this blade", Vector2(0, y + 4), Vector2(300, 40), 21, UI.GOOD))
		else: stage.add_child(Kit.button("Carry This Blade", Vector2(0, y + 4), Vector2(220, 50), func():
			Spirits.hold(pick)
			Sound.sfx("buff")
			pic.enter()
			fill(), "red", 21))
	var close := Kit.round_button("close", Vector2.ZERO, on_back, 56)
	close.set_meta("right", 24)
	stage.add_child(close)
	var help := Kit.round_button("help", Vector2.ZERO, _help, 56)
	help.set_meta("right", 90)
	stage.add_child(help)
	# the stand
	var stand := UI.rect(Db.tex("blades/stand_rack"), Vector2(WIDE, 210), TextureRect.STRETCH_SCALE)
	stand.position = Vector2(0, 120)
	rack.add_child(stand)
	for i in Db.blades.list.size():
		var id: String = Db.blades.list[i].id
		var own: bool = have.has(id)
		var p := Kit.press(Vector2(150, 326), Vector2(11 + i * 166, 0), func(): pick = id; fill())
		p.set_meta("word", Db.blades.list[i].name)
		rack.add_child(p)
		var hold := Control.new()
		hold.mouse_filter = MOUSE_FILTER_IGNORE
		p.add_child(hold)
		swords[id] = hold
		var s := UI.rect(Db.tex("blades/%s_rack" % id), Vector2(78, 268), TextureRect.STRETCH_SCALE)
		s.position = Vector2(39, 0)
		if not own: s.modulate = Color(0.16, 0.13, 0.2)
		hold.add_child(s)
		if not own:
			var q := UI.rect(Db.tex("blades/seal_rack"), Vector2(40, 86), TextureRect.STRETCH_SCALE)
			q.position = Vector2(56, 92)
			hold.add_child(q)
		if Game.s.blade == id: p.add_child(Kit.text("Carried", Vector2(20, 242), Vector2(110, 24), 16, UI.GOOD, HORIZONTAL_ALIGNMENT_CENTER))
		p.add_child(Kit.text(Db.blades.list[i].name, Vector2(0, 276), Vector2(150, 34), 19, Color("fff0b8") if own else Color("a890a0"), HORIZONTAL_ALIGNMENT_CENTER))
	_place()

func _help() -> void:
	var o := UI.overlay(640)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(UI.center(UI.label("Spirit blades", 28, UI.GOLD, true)))
	for x in ["You carry one blade. Its spirit appears in rounds 1, 5, 9 and so on, then its skill lands.", "It takes no place in your formation and cannot be attacked.", "The blade you carry grows only in the Arena, win or lose: 5% a battle for the first four beasts, 3% for the next four, 1% for the last.", "At 100% it is fully awake, and the next beast answers."]: v.add_child(UI.para("•  " + x, 19))
	v.add_child(UI.button("Close", func(): Nav.close(o), "dark", 20, Vector2(150, 54)))
	Nav.open(o)

func on_back() -> void: Nav.go(args.get("back", "ui/town"))
