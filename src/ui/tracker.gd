class_name Tracker extends Button
## A strip that always shows the next goal. Tapping it opens the ledger at that entry.
func _init(w := 330.0) -> void:
	var q := Quests.current()
	custom_minimum_size = Vector2(w, 62)
	size = custom_minimum_size
	set_meta("word", "tracker")
	for s in ["normal", "hover", "pressed", "focus"]: add_theme_stylebox_override(s, StyleBoxEmpty.new() if s == "focus" else UI.box("dark", 10))
	var ready_ := not q.is_empty() and Quests.ready(q)
	var ic := UI.rect(Db.tex("icons/ui_quest"), Vector2(44, 44))
	ic.position = Vector2(12, 9)
	add_child(ic)
	var top := "Story complete" if q.is_empty() else str(q.name)
	var low := "The next chapter is being written. See today's goals" if q.is_empty() else ("Reward ready: tap to take it" if ready_ else "%s  (%d of %d)" % ([Quests.goal(q)] + Quests.progress(q)))
	add_child(Kit.fitted(Kit.text(top, Vector2(64, 5), Vector2(w - 78, 28), 19, UI.GOLD, HORIZONTAL_ALIGNMENT_LEFT, Color("14060c"), true, 4), w - 80))
	add_child(Kit.fitted(Kit.text(low, Vector2(64, 32), Vector2(w - 78, 24), 16, UI.GOOD if ready_ else UI.TEXT, HORIZONTAL_ALIGNMENT_LEFT, Color("14060c"), false, 4), w - 80))
	if ready_ or Quests.waiting(): add_child(Dot.new(Vector2(w - 8, 8)))
	UI.press(self, func(): Nav.go("ui/quests", {"id": q.id} if not q.is_empty() else {"part": "daily"}))
