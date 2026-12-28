extends Place
## The Moon Maze: a garden of covered stones. Each step uncovers one; find the gold gate before the steps run out.
var args := {}

func _ready() -> void:
	Sound.music("deep")
	open("places/maze")
	fill()

func _at(i: int) -> Vector2: return Vector2(180 + (i % 9) * 112, 158 + (i / 9) * 97)

func fill() -> void:
	clear()
	var m := Contests.maze()
	var b := Contests.board()
	var can := Game.mode_unlocked(Db.maze.unlock)
	for i in b.size():
		var seen := Contests._in(m.seen, i)
		var done := Contests._in(m.done, i)
		var near := Contests.near(i) and int(m.moves) > 0 and can
		var at := _at(i)
		var k := Kit.press(Vector2(108, 93), at, _step.bind(i))
		k.set_meta("word", "sq%d" % i)
		page.add_child(k)
		var tile := _p("places/tile_%s" % ("open" if done else ("seen" if seen or i == Contests.goal() else "fog")), 0, -3, 110, 99, k)
		if near:
			var glow := _p("places/tile_near", 0, -3, 110, 99, k)
			glow.modulate.a = 0.45 if not done else 0.25
			var tw := glow.create_tween().set_loops()
			tw.tween_property(glow, "modulate:a", 0.8, 0.8)
			tw.tween_property(glow, "modulate:a", 0.25, 0.8)
		if done and not near: tile.modulate = Color(0.8, 0.8, 0.86)
		var kind: String = b[i]
		if i == Contests.goal(): _p("places/maze_gate", 14, 4, 80, 80, k)
		elif seen and kind != "":
			if not done: _p("places/maze_" + kind, 14, 4, 80, 80, k)
			elif kind in ["chest", "trap"]:
				var r := _p("places/maze_%s" % ("empty" if kind == "chest" else kind), 20, 12, 68, 68, k)
				r.modulate = Color(0.6, 0.6, 0.66)
	var a := _at(int(m.at))
	_stand("toma", a.x + 54, a.y + 88, 142)
	_t("Moon Maze", 160, 24, 500, 40, Color("d8fff0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_t("The garden changes in %d day%s" % [Contests.maze_left(), "" if Contests.maze_left() == 1 else "s"], 440, 40, 420, 19, UI.GOOD)
	_sheet(1262, 92, 322, 604, 0.86)
	_t("Steps left", 1262, 102, 322, 20, UI.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	_t(str(int(m.moves)), 1262, 118, 322, 66, Color("a0ffe0") if int(m.moves) > 3 else UI.BAD, HORIZONTAL_ALIGNMENT_CENTER, true)
	if not can: _n("Opens after stage %s" % Db.maze.unlock, 1286, 214, 280, 20, UI.BAD)
	elif int(m.extra) < 2: page.add_child(Kit.button("5 more: %d Gold" % int(Db.maze.extra), Vector2(1308, 214), Vector2(230, 50), func(): _say(Contests.maze_more(), "+5 steps"), "orange", 20))
	var y := 282
	for x in [["gate", "The way out: %d Gold and a Night Reaper piece" % int(Db.maze.gold)], ["chest", "Star Dust, coins or equipment"], ["fight", "A fight: Star Dust and shards"], ["fruit", "Spirit fruit for pets"], ["spring", "+%d steps" % int(Db.maze.spring)], ["trap", "Costs %d more steps" % int(Db.maze.trap)]]:
		_p("places/maze_" + x[0], 1278, y, 54, 54)
		_n(x[1], 1342, y + (4 if x[1].length() > 26 else 15), 232, 17)
		y += 64
	corner(["gold"], on_back)
	if m.out: _t("You found the way out", 780, 40, 420, 19, UI.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)

func _say(err: String, good: String) -> void:
	Nav.toast(err if err != "" else good, err != "")
	if err == "": Sound.sfx("coin")
	fill()

func _step(i: int) -> void:
	if not Game.mode_unlocked(Db.maze.unlock): return
	var r := Contests.step(i)
	if r.has("error"): Nav.toast(r.error, true)
	elif r.has("fight"):
		fill()
		Nav.toast("Something stirs in the hedge!", true)
		await get_tree().create_timer(0.7).timeout
		if is_inside_tree(): Nav.go("ui/team", {"run": r.fight})
	else:
		Sound.sfx({"chest": "coin", "fruit": "coin", "gate": "win", "trap": "lose", "spring": "heal"}.get(r.kind, "tap"))
		if r.text != "": Nav.toast(r.text, r.kind == "trap")
		fill()

func on_back() -> void: Nav.go("ui/events")
