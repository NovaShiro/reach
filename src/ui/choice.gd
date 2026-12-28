class_name Choice
extends Control
## The last question of the story. Two answers, and nothing else to tap. The one that was picked is handed to "answer".
var ask: Dictionary
var answer := Callable()

func _init(d: Dictionary) -> void: ask = d

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_meta("no_back", true)
	var c := ColorRect.new()
	c.color = Color(0.93, 0.9, 0.98, 0.0)
	add_child(c)
	UI.full(c)
	c.create_tween().tween_property(c, "color", Color(0.07, 0.04, 0.1, 0.86), 1.2).from(Color(0.96, 0.94, 1.0, 0.9))
	var v := UI.vbox(34)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(v)
	UI.full(v)
	v.add_child(UI.center(UI.label(ask.ask, 36, Color("fff2d8"), true, 9)))
	var row := UI.hbox(56)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	for i in 2:
		var o: Dictionary = ask.options[i]
		var b := UI.button("", _pick.bind(o), "red" if i == 0 else "dark", 28, Vector2(520, 176))
		b.set_meta("word", "choice " + str(o.id))
		var t := UI.vbox(8)
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		t.mouse_filter = MOUSE_FILTER_IGNORE
		b.add_child(t)
		UI.full(t)
		t.add_child(UI.center(UI.label(o.label, 34, Color("ffe2a0") if i == 0 else Color("e8e4f4"), true, 7)))
		t.add_child(UI.center(UI.label(o.sub, 21, Color("e8d4c0"), false, 5)))
		if o.id in Game.s.get("endings", []): t.add_child(UI.center(UI.label("Seen", 17, UI.GOOD, false, 5)))
		row.add_child(b)
	v.add_child(UI.center(UI.label("You can win this battle again later and choose the other answer.", 19, Color("c8bcd0"), false, 5)))
	v.modulate.a = 0.0
	v.create_tween().tween_property(v, "modulate:a", 1.0, 0.7).set_delay(1.0)

func _pick(o: Dictionary) -> void:
	Sound.sfx("bell")
	if not Game.s.has("endings"): Game.s.endings = []
	if not o.id in Game.s.endings: Game.s.endings.append(o.id)
	Game.save()
	set_meta("closed", func(): answer.call(o))
	Nav.close(self)
