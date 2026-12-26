extends Control
## Replays a finished CombatManager battle: movement, effects, numbers, log and results.
## The fight is decided before the first frame, so speed, skipping and animation settings cannot change it.
signal talked
signal stepped
const FLOOR := [396.0, 490.0, 592.0]
const FACE_Y := {"toma": 0.13, "akane": 0.31, "daigo": 0.21, "suzune": 0.27, "shiori": 0.12, "rin": 0.25, "kuro": 0.12}
const DEPTH := [0.92, 1.0, 1.1]
var args := {} # {run, index, carry, results}
var run: Dictionary
var index := 0
var fight: Dictionary
var st: Dictionary # story stage, or {}
var core: CombatManager
var views: Array[UnitView] = []
var names: Array = []
var world: Node2D
var ground: Node2D
var bars: Node2D
var fx: Fx
var back: Node2D # effects that belong behind the fighters
var ui: MarginContainer
var line: HBoxContainer
var round_l: Label
var foes_l: Label
var auto_b: Button
var speed_b: Button
var log_p: PanelContainer
var log_t: RichTextLabel
var team_row: HBoxContainer
var team_bars := {}
var dark: ColorRect
var order: Array = []
var turn_i := -1
var skipping := false
var over := false
var _shake := 0.0
var _spread := 1.0
var _dir := 0.0
var _effect := ""
var _tone := Color.WHITE
var _actor: UnitView
var _moved := false
var _big := false
var _swings := false # the current skill is a weapon attack
var _multi := false # it lands several blows
var _hits := 0
var _bar: Control
var _skill := {}
var _cam := Vector2(0, 360) # the point of the field in the middle of the screen
var _zoom := 1.0
var _cam_to := Vector2(0, 360)
var _cam_zoom := 1.0
var _base := 1.0

func _ready() -> void:
	run = args.run
	index = int(args.get("index", 0))
	fight = Game.fight(run, index)
	if index == 0 and not args.has("demo") and not Events.begin(run):
		Nav.toast.call_deferred("No tries left", true)
		Nav.go.call_deferred("ui/events", {"tab": "boss"})
		set_process(false)
		return
	st = Db.stage(run.id) if run.mode == "story" else {}
	Sound.music(run.music)
	core = Game.combat(fight, args.get("carry", {}), int(args.get("seed", 0))).run()
	world = Node2D.new()
	add_child(world)
	var bg := Sprite2D.new()
	bg.texture = Db.tex("bg/" + run.bg)
	bg.scale = Vector2(0.8, 0.8)
	bg.position = Vector2(0, 360)
	world.add_child(bg)
	dark = ColorRect.new()
	dark.color = Color(0.03, 0, 0.06, 0)
	dark.size = Vector2(4000, 2000)
	dark.position = Vector2(-2000, -600)
	dark.mouse_filter = MOUSE_FILTER_IGNORE
	world.add_child(dark)
	back = Node2D.new()
	world.add_child(back)
	ground = Node2D.new()
	ground.y_sort_enabled = true
	world.add_child(ground)
	fx = Fx.new()
	world.add_child(fx)
	bars = Node2D.new()
	world.add_child(bars)
	_layout()
	for c in core.start_cards: _add_view(c)
	resized.connect(func():
		_layout()
		for v in views: v.place(spot(v.u), scale_of(v.u)))
	_hud()
	if not args.has("demo"): _run()

func _layout() -> void:
	var z := maxf(size.x / 1680.0, size.y / 720.0)
	_base = z
	world.scale = Vector2(z, z)
	_spread = clampf(size.x / z / 2.0 / 500.0, 0.95, 1.4)
	world.position = Vector2(size.x / 2, size.y - 720 * z)

func spot(u: Dictionary) -> Vector2:
	var x: float = 138 + int(u.row) * 128 + (int(u.slot) - 1) * 42
	return Vector2(x * _spread * (-1 if u.side == 0 else 1), FLOOR[int(u.slot)])

func scale_of(u: Dictionary) -> float: return 0.5 * DEPTH[int(u.slot)]

func _add_view(c: Dictionary) -> UnitView:
	var v := UnitView.new(c, bars)
	ground.add_child(v)
	v.place(spot(c), scale_of(c))
	views.append(v)
	if int(c.s.hp) <= 0: # fell in an earlier fight of this run
		v.dead = true
		v.visible = false
		v.hud.visible = false
	names.append(c.name + (" (foe)" if c.side == 1 and Db.heroes.has(c.id) else ""))
	return v

# ---------------- interface ----------------
func _hud() -> void:
	ui = UI.safe(self, 12)
	var v := UI.vbox(6)
	v.mouse_filter = MOUSE_FILTER_IGNORE
	ui.add_child(v)
	var top := UI.hbox(8)
	top.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_child(top)
	top.add_child(UI.button("Menu", on_back, "dark", 20, Vector2(96, 56)))
	var info := UI.vbox(0)
	info.mouse_filter = MOUSE_FILTER_IGNORE
	info.custom_minimum_size.x = 122
	round_l = UI.label("Round 1", 21, UI.GOLD, true, 7)
	foes_l = UI.label(_goal(), 15, UI.TEXT, false, 5)
	info.add_child(round_l)
	info.add_child(foes_l)
	top.add_child(info)
	top.add_child(UI.gap())
	line = UI.hbox(3)
	line.mouse_filter = MOUSE_FILTER_IGNORE
	top.add_child(line)
	top.add_child(UI.gap())
	top.add_child(UI.button("Log", _toggle_log, "dark", 20, Vector2(80, 56)))
	auto_b = UI.button("", _auto, "dark", 20, Vector2(96, 56))
	top.add_child(auto_b)
	speed_b = UI.button("", _speed, "dark", 20, Vector2(74, 56))
	top.add_child(speed_b)
	top.add_child(UI.button("Skip", _skip, "dark", 20, Vector2(84, 56)))
	v.add_child(UI.gap())
	var low := UI.hbox(10)
	low.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_child(low)
	team_row = UI.hbox(8)
	team_row.mouse_filter = MOUSE_FILTER_IGNORE
	team_row.size_flags_vertical = SIZE_SHRINK_END
	low.add_child(team_row)
	for w in views:
		if w.u.side != 0: continue
		var c := UI.vbox(2)
		c.mouse_filter = MOUSE_FILTER_IGNORE
		c.add_child(UI.card(w.u.id, 66))
		var h := Bar.new(Color("62e070"), Vector2(66, 9))
		var e := Bar.new(Color("ffc23a"), Vector2(66, 7))
		c.add_child(h)
		c.add_child(e)
		team_row.add_child(c)
		team_bars[w.u.idx] = [c, h, e]
	low.add_child(UI.gap())
	log_p = UI.panel("dark", 14)
	log_p.mouse_filter = MOUSE_FILTER_IGNORE
	log_t = RichTextLabel.new()
	log_t.custom_minimum_size = Vector2(390, 178)
	log_t.scroll_following = true
	log_t.add_theme_font_size_override("normal_font_size", 17)
	log_t.add_theme_color_override("default_color", UI.TEXT)
	log_p.add_child(log_t)
	low.add_child(log_p)
	log_p.visible = Game.setting("log")
	for w in views: _team(w)
	_labels()

func _goal() -> String:
	var o: Dictionary = core.objective
	if run.mode == "survival": return "Win %d" % (index + 1)
	if run.mode == "boss": return "Most damage in %d rounds" % int(o.rounds)
	if o.type == "survive": return "Hold %d rounds" % int(o.rounds)
	if o.type == "leader": return "Defeat the leader"
	return "Fight %d of %d" % [index + 1, run.fights.size()] if run.fights.size() > 1 else "Defeat all"

func _team(v: UnitView) -> void:
	if not team_bars.has(v.u.idx): return
	var b: Array = team_bars[v.u.idx]
	b[1].put(float(v.state.hp) / v.u.max_hp)
	b[2].put(v.state.energy / 100.0)
	b[0].modulate = Color(0.4, 0.36, 0.42) if v.state.hp <= 0 else (Color(1.3, 1.2, 0.9) if v.state.energy >= 100 else Color.WHITE)

func _labels() -> void:
	speed_b.text = "x%d" % int(Game.setting("speed"))
	Engine.time_scale = [1.0, 1.15, 1.8, 2.8][int(Game.setting("speed"))]
	auto_b.modulate = Color(1.5, 1.3, 0.8) if Game.setting("auto") else Color.WHITE
	auto_b.text = "Auto" if Game.setting("auto") else "Step"

func _speed() -> void:
	Game.set_setting("speed", int(Game.setting("speed")) % 3 + 1)
	_labels()

## Auto plays straight through. Step waits for a tap before each action, for studying a fight.
func _auto() -> void:
	Game.set_setting("auto", not Game.setting("auto"))
	_labels()
	if Game.setting("auto"): stepped.emit()
	else: Nav.toast("Step: tap the field for each action")

func _toggle_log() -> void:
	log_p.visible = not log_p.visible
	Game.set_setting("log", log_p.visible)

func _skip() -> void:
	skipping = true
	stepped.emit()

func on_back() -> void:
	if over: return
	get_tree().paused = true
	var o := UI.overlay(460)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(UI.center(UI.label("Paused", 34, UI.GOLD, true)))
	v.add_child(UI.button("Resume", func(): Nav.close(o)))
	v.add_child(UI.button("Settings", func(): Nav.open(load("res://src/ui/settings.gd").new()), "dark"))
	if run.mode != "boss" and (run.mode != "survival" or index == 0): v.add_child(UI.button("Restart", func(): Nav.go("battle/battle", {"run": run}), "dark"))
	v.add_child(UI.button("Retreat", _leave, "dark"))
	o.set_meta("closed", func(): get_tree().paused = false)
	Nav.open(o)

func _leave() -> void:
	if run.mode in ["story", "elite"]: Nav.go("ui/map", {"id": run.id, "elite": run.mode == "elite"})
	elif run.mode == "tower": Nav.go("ui/tower")
	elif run.mode in ["boss", "forge", "featured"]: Nav.go("ui/events", {"tab": run.mode})
	else: Nav.go("ui/trials")

func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_PAUSED and is_inside_tree() and not over and not get_tree().paused and Nav.overlays.is_empty(): on_back()

func _timeline() -> void:
	for c in line.get_children(): c.queue_free()
	for i in range(maxi(turn_i, 0), mini(order.size(), maxi(turn_i, 0) + 9)):
		var v := views[order[i]]
		if v.dead: continue
		var c := UI.card(v.u.id, 60 if i == turn_i else 46)
		c.size_flags_vertical = SIZE_SHRINK_CENTER
		c.self_modulate = Color(0.5, 0.85, 1.4) if v.u.side == 0 else Color(1.5, 0.5, 0.45)
		line.add_child(c)

func _gui_input(e: InputEvent) -> void:
	if over or not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT): return
	var p: Vector2 = (e.position - world.position) / world.scale
	var best: UnitView = null
	for v in views:
		if not v.dead and v.area().has_point(p) and (best == null or absf(v.home.x - p.x) < absf(best.home.x - p.x)): best = v
	if best and Game.setting("auto"): _inspect(best)
	else: stepped.emit()

func _inspect(w: UnitView) -> void:
	get_tree().paused = true
	var u := w.u
	var o := UI.overlay(620)
	var v: VBoxContainer = o.get_meta("body")
	var h := UI.hbox(16)
	h.add_child(UI.card(u.id, 110))
	var t := UI.vbox(2)
	t.add_child(UI.label("%s  Lv %d" % [u.name, u.lv], 26, UI.GOLD, true))
	t.add_child(UI.label("Health %d of %d" % [w.state.hp, u.max_hp], 20))
	t.add_child(UI.label("%s, standing in the %s row" % [Db.CLASS_NAME[u["class"]], Db.formation.rows[u.row].name], 19, UI.DIM))
	h.add_child(t)
	v.add_child(h)
	if not u.weak.is_empty():
		var k := UI.hbox(8)
		k.add_child(UI.label("Weak to", 20, UI.DIM))
		for x in u.weak: k.add_child(UI.pic("icons/tone_" + x, Vector2(34, 34)))
		v.add_child(k)
	for id in core.units[u.idx].passives: v.add_child(UI.para("%s: %s" % [Db.passives[id].name, Db.passives[id].desc], 18))
	for s in w.state.status:
		var r := UI.hbox(10)
		r.add_child(UI.pic("icons/st_" + s[0], Vector2(34, 34)))
		r.add_child(UI.para("%s, %d turns. %s" % [Db.statuses[s[0]].name, s[1], Db.statuses[s[0]].desc], 18))
		v.add_child(r)
	v.add_child(UI.button("Close", func(): Nav.close(o)))
	o.set_meta("closed", func(): get_tree().paused = false)
	Nav.open(o)

# ---------------- replay ----------------
func wait(t: float) -> void:
	if skipping: return
	var tw := create_tween()
	tw.tween_interval(maxf(t, 0.01))
	await tw.finished

func talk(key: String) -> void:
	if not st.has(key) or Game.s.seen.has(st.id + key): return
	Game.s.seen[st.id + key] = true
	Engine.time_scale = 1.0
	var d := Dialogue.new(st[key])
	d.set_meta("closed", func(): talked.emit())
	ui.visible = false # its Skip button must not sit under the story's
	Nav.open(d)
	await talked
	ui.visible = not over
	_labels()

func _run() -> void:
	await wait(0.5)
	if index == 0: await talk("pre")
	_banner(run.name if index == 0 else _goal())
	if st.has("tip") and not Game.s.cleared.has(st.id): _tip(st.tip)
	await wait(1.0)
	var ev := core.events
	var i := 0
	while i < ev.size():
		if skipping:
			_jump(i)
			break
		var e: Dictionary = ev[i]
		_note(e)
		match e.t:
			"round":
				order = e.order
				turn_i = -1
				round_l.text = "Round %d" % e.n
				_timeline()
			"turn":
				await _end_action()
				if not Game.setting("auto"): await stepped
				turn_i += 1
				_timeline()
				_actor = views[e.src]
				_actor.ring.modulate.a = 1.0
			"skill": await _begin_action(e)
			"end": await _end_action()
			"blade": await _spirit(e, ev, i)
			"blade_end":
				_big = false
				dark.create_tween().tween_property(dark, "color:a", 0.0, 0.3)
				cam_reset()
				await wait(0.15)
			_:
				# Everything up to the next action plays as one group.
				var group := [e]
				while i + 1 < ev.size() and not ev[i + 1].t in ["round", "turn", "skill", "end", "blade", "blade_end"]:
					i += 1
					group.append(ev[i])
					_note(ev[i])
				await _play(group)
		i += 1
	await _finish()

func _note(e: Dictionary) -> void:
	if e.t == "summon": names.append(e.card.name)
	var t := BattleLog.line(e, names, Db.combat)
	if t != "": log_t.append_text(("[color=#ffdf94]%s[/color]" % t if e.t in ["round", "skill", "blade", "break", "phase"] else t) + "\n")

## Skips to the end: applies the last recorded state of everyone.
func _jump(from: int) -> void:
	for e in core.events.slice(from):
		if e.t == "round": round_l.text = "Round %d" % e.n
		if e.t == "summon": _add_view(e.card)
		if e.has("s"): views[e.dst].state = e.s
	for v in views:
		if v.state.hp > 0: v.revive()
		v.settle()
		v.show_state(v.state, true)
		_team(v)

# ---------------- spirit blade ----------------
## The spirit rises out of its own fire with its sword, then drifts away to the top left while it fades. The skill lands only once it has gone.
func _spirit(e: Dictionary, ev: Array, at: int) -> void:
	await _end_action()
	if skipping: return
	var b := Spirits.blade(e.id)
	Sound.sfx("ult")
	dark.create_tween().tween_property(dark, "color:a", 0.5, 0.25)
	if Game.setting("cutins"):
		var w := minf(size.x * 1.05, size.y * 2.05)
		var s := Vector2(w, w / 2)
		var home := Vector2((size.x - w) / 2, size.y - s.y + 10)
		var o := Control.new()
		o.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(o)
		o.size = s
		var pic := SpiritPic.new(e.id, s)
		o.add_child(pic)
		var words := UI.vbox(-4)
		for x in [[b.title, 0.021, Color("fff4dc")], [b.name, 0.056, Color.WHITE], [b.skill, 0.029, SpiritPic.GLOW[e.id].lightened(0.45)]]:
			words.add_child(UI.label(x[0], int(w * x[1]), x[2], true, 12))
		words.position = Vector2(w * 0.09, s.y * 0.3)
		words.modulate.a = 0.0
		o.add_child(words)
		pic.enter()
		for v in views: v.hud.create_tween().tween_property(v.hud, "modulate:a", 0.0, 0.2) # name bars step aside
		o.position = home + Vector2(0, size.y * 0.3)
		pic.put("fade", 0.0)
		var t := o.create_tween()
		t.tween_property(o, "position", home, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.parallel().tween_method(func(v: float): pic.put("fade", v), 0.0, 1.0, 0.2)
		t.parallel().tween_property(words, "modulate:a", 1.0, 0.25).set_delay(0.4)
		t.tween_property(o, "position", home + Vector2(-14, -10), 1.0)
		t.tween_property(o, "position", Vector2(-w * 0.62, -s.y * 0.75), 1.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(words, "modulate:a", 0.0, 0.6)
		t.parallel().tween_method(func(v: float): pic.put("fade", v), 1.0, 0.0, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		while t.is_valid() and t.is_running() and not skipping: await get_tree().process_frame
		o.queue_free()
		for v in views: if not v.dead: v.hud.create_tween().tween_property(v.hud, "modulate:a", 1.0, 0.15)
	else:
		_banner("%s: %s" % [b.name, b.skill])
		await wait(0.8)
	if skipping: return
	var foes: Array = []
	var allies: Array = []
	for x in ev.slice(at + 1): # who this skill touches
		if x.t == "blade_end": break
		if not x.has("dst") or int(x.dst) >= views.size(): continue
		var list := foes if views[x.dst].u.side == 1 else allies
		if not list.has(views[x.dst]): list.append(views[x.dst])
	_tone = SpiritPic.GLOW[e.id]
	_dir = 1.0
	_big = true
	_multi = false
	_swings = false
	await _spirit_skill(e.id, foes, allies)
	fx.gain = 1.0
	Vfx.gain = 1.0

func _middle(list: Array) -> Vector2:
	var c := Vector2.ZERO
	for v in list: c += v.home / list.size()
	return c

## The strength of one eruption, in the look of an element.
func _burst(v: UnitView, kind: String, many: int) -> void:
	_effect = kind
	_erupt(v, many)
	_effect = ""

## Each spirit's skill on the battlefield. Ends at the moment the numbers should appear.
func _spirit_skill(id: String, foes: Array, allies: Array) -> void:
	var c := _tone
	var f := _middle(foes)
	var a := _middle(allies)
	var n := maxi(foes.size(), allies.size())
	fx.gain = 0.55 if n > 2 else 0.8
	Vfx.gain = fx.gain
	if not foes.is_empty(): cam(f + Vector2(-40, -120), 1.1)
	match id:
		"enrakuma": # a black sun comes down and the whole field burns
			var sun := Vfx.make(fx, "sun", f + Vector2(-60, -420), Color("ff5a14"), 1.7, 1, 0.75)
			sun.create_tween().tween_property(sun, "position", f + Vector2(0, -60), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			await wait(0.48)
			Sound.sfx("fire")
			for i in 2: fx.spr("ring", f, Color(1, 0.6, 0.25, 0.9), Vector2(0.1, 0.04), Vector2(3.4, 1.1), 0.6, 0, 0, i * 0.1)
			for v in foes:
				_burst(v, "fire_pillar", n)
				fx.burst("smoke", v.home, Color(0.1, 0.03, 0.06, 0.8), 10, 220, 1.1, 1.0, -160, true, 40, false)
		"mizuhane": # a tide rolls through the team and leaves lotus light
			var from := a + Vector2(-620, -70)
			for i in 4:
				var w := Vfx.make(fx, "wave", from + Vector2(-i * 90, i * 24 - 30), c, 1.5 - i * 0.15, 1, 0.75)
				w.create_tween().tween_property(w, "position", w.position + Vector2(980, 0), 0.75)
			await wait(0.4)
			Sound.sfx("heal")
			for v in allies:
				Vfx.make(back, "lotus", v.home + Vector2(0, 6), Color("60d8ff"), 1.0, 1, 1.25)
				fx.hit("heal", v.chest(), v.home, 1, c)
		"iwakura": # rock breaks out of the ground and closes around the team
			Sound.sfx("rock")
			shake(14)
			for v in allies:
				Vfx.make(back, "fissure", v.home, c, 1.1, 1, 1.0)
				Vfx.make(back, "crystals", v.home + Vector2(0, -12), Color("c8a060"), 1.15, 1, 1.1)
				fx.hit("rock", v.chest(), v.home, 1, c)
			await wait(0.25)
			for v in allies: Vfx.make(fx, "dome", v.home + Vector2(0, 6), Color("ffd468"), 1.0, 1, 1.0)
		"yatsukage": # serpents of shadow sweep across, then bite
			for i in 2: Vfx.make(fx, "dragon", f + Vector2(0, i * 60 - 40), Color("9a40ff") if i == 0 else Color("a0ff40"), 1.15 - i * 0.2, 1.0 if i == 0 else -1.0, 1.25).modulate *= 1.3
			await wait(0.45)
			Sound.sfx("dark")
			_tone = Color("9a40ff")
			for v in foes:
				_burst(v, "dark", n)
				fx.burst("smoke", v.chest(), Color(0.45, 0.85, 0.2, 0.6), 12, 190, 1.2, 0.8, -40, false, 40, false)
				for i in 2: Vfx.make(fx, "cut", v.chest(), Color("b0ff50"), 0.8, 1, 0.5).rotation = 1.2 + i * 0.7
		"arashima": # the drums sound, and every beat is a bolt
			Vfx.make(fx, "drums", f + Vector2(0, -290), Color("ffe04a"), 1.25, 1, 1.2)
			await wait(0.3)
			Sound.sfx("ult")
			for v in foes:
				for i in 3: _later(i * 0.1 + randf() * 0.05, func(): Vfx.make(fx, "bolt", v.home + Vector2((i - 1) * 34, 6), Color("e8ff70") if i % 2 == 0 else Color("70ffe0"), 1.25, 1, 0.42))
				Vfx.make(back, "fissure", v.home, Color("80ffe0"), 1.0, 1, 0.9)
				Vfx.energy(back, v.home, Vector2(290, 360), Color("30c8a0"), 0.9, 0.6, 0.9)
			shake(16)
			await wait(0.2)
		"fuyugami": # frost runs along the ground, then the field freezes
			for i in 9: _later(i * 0.035, func(): Vfx.make(back, "crystals", a.lerp(f, i / 9.0) if not allies.is_empty() else f + Vector2(-60 * (9 - i), 0), Color("62c8ff"), 0.3 + i * 0.05, 1, 0.9))
			fx.burst("smoke", f, Color(0.8, 0.95, 1, 0.5), 20, 420, 1.3, 1.3, -20, false, 160, false)
			await wait(0.36)
			Sound.sfx("ice")
			for v in foes: _burst(v, "ice_storm", n)
		"muragetsu": # a red moon, one long cut through everyone, and the life flows home
			var moon := Vfx.make(back, "moon", f + Vector2(0, -210), Color("ff3a40"), 1.9, 1, 1.5)
			moon.modulate = Color(1.2, 0.7, 0.7)
			await wait(0.35)
			Sound.sfx("heavy")
			for i in 2:
				var k := Vfx.make(fx, "cut", f + Vector2(0, -95 - i * 30), Color("ff2834"), 3.4, 1, 0.6)
				k.rotation = -0.12 + i * 0.24
			for v in foes:
				Vfx.make(fx, "crescent", v.chest(), Color("ff3038"), 1.0, 1, 0.45).rotation = randf_range(-0.6, 0.6)
				fx.burst("spark", v.chest(), Color(1, 0.25, 0.25), 20, 560, 0.8, 0.45, 200)
				fx.burst("petal", v.chest(), Color(0.9, 0.1, 0.18, 0.9), 8, 240, 1.2, 0.45, 60, false, 40, false)
			for v in allies:
				for i in 4:
					var s := fx.spr("spark", f + Vector2(randf_range(-80, 80), -100 + randf_range(-50, 50)), Color(1, 0.35, 0.4), fx.one(0.7), fx.one(0.3), 0.6, 0, 0, i * 0.05)
					s.create_tween().tween_property(s, "position", v.chest(), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		"amatsurugi": # the sky opens: a pillar of light and feathers over each ally
			Sound.sfx("buff")
			var g := fx.spr("rays", a + Vector2(0, -330), Color(1, 0.95, 0.7, 0.9), fx.one(0.3), fx.one(2.2), 1.2, 0, 0.5)
			g.z_index = 1
			for v in allies:
				fx.spr("pillar", v.home + Vector2(0, -190), Color(1, 0.94, 0.7, 0.85), Vector2(0.1, 1.2), Vector2(0.95, 1.2), 1.0)
				Vfx.make(back, "lotus", v.home + Vector2(0, 6), Color("ffd860"), 0.95, 1, 1.2)
				fx.burst("petal", v.home + Vector2(0, -260), Color(1, 1, 0.94, 0.95), 14, 130, 1.6, 0.5, 130, false, 80, false)
			await wait(0.45)
		"owari": # one great bell closes over the enemy and is struck
			var bell := Vfx.make(fx, "dome", f + Vector2(0, 30), Color("b070ff"), 2.3, 1, 1.3)
			bell.position.y -= 260
			bell.create_tween().tween_property(bell, "position:y", f.y + 30, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			await wait(0.45)
			Sound.sfx("heavy")
			shake(20)
			for i in 4: fx.spr("ring", f + Vector2(0, -110), Color(0.85, 0.65, 1, 0.9), fx.one(0.1), fx.one(2.6), 0.7, 0, 0, i * 0.09)
			_tone = Color("8a4aff")
			for v in foes:
				_burst(v, "dark", n)
				Vfx.make(fx, "hush", v.home, Color("b0a0ff"), 1.0, 1, 1.0)
	if not foes.is_empty(): shake(16)
	await wait(0.12)

## Where an attacker stands to strike these targets.
func _reach(v: UnitView, foes: Array) -> Vector2:
	var to := Vector2.ZERO
	for i in foes: to += views[i].home
	return to / foes.size() + Vector2(-(118 + 30 * views[foes[0]].u.scale) * _dir, 4)

func _begin_action(h: Dictionary) -> void:
	await _end_action(false)
	var s: Dictionary = Db.skills[h.id]
	var v := views[h.src]
	_actor = v
	_dir = 1.0 if v.u.side == 0 else -1.0
	_tone = Db.TONE_COLOR[v.u.tone]
	_effect = s.fx
	_big = s.kind == "ult" or h.id == "gong_big"
	_hits = 0
	_swings = s.anim == "attack"
	fx.gain = 0.45 if h.targets.size() > 2 else (0.7 if h.targets.size() == 2 else 1.0)
	Vfx.gain = fx.gain
	_multi = s.effects.any(func(e): return int(e.get("hits", 1)) > 1)
	if _multi: # fast cuts overlap
		fx.gain = minf(fx.gain, 0.6)
		Vfx.gain = fx.gain
	_skill = s
	if s.kind != "basic":
		if Game.setting("cutins"): _name_bar(v.u, s.name)
		else: _pop(v, s.name, Color("ffe9b0"), 24, -26)
		_power_up(v)
		await wait(0.2)
		if skipping: return
	if _big:
		# The background dims a little so the light of the skill stands out. The fighters stay fully lit.
		dark.create_tween().tween_property(dark, "color:a", 0.5, 0.15)
		Sound.sfx("ult")
		Vfx.make(fx, "orbit", v.home, _tone.lightened(0.15), 1.15, _dir, 0.6)
		fx.gather(v.chest(), v.home, _tone, 0.3)
		await wait(0.3)
	if skipping: return
	var foes: Array = h.targets.filter(func(i): return views[i].u.side != v.u.side)
	if foes.is_empty() and s.target.side == "enemy": # Bewildered: turns on a friend
		foes = h.targets
		var way := 1.0 if views[foes[0]].home.x >= v.home.x else -1.0
		if way != _dir:
			_dir = way
			v.sprite.scale.x = -absf(v.sprite.scale.x) # leap_home turns it back
		_pop(v, "Bewildered!", Color("ff9ae0"), 24, -26)
	var mid := v.home
	for i in foes: mid += (views[i].home - mid) / (foes.size() + 1.0)
	if _swings and not foes.is_empty() and v.u.id != "gong" and (s.get("move", false) or (_big and _multi)):
		_prelude(v, foes)
		_moved = true
		var to := _reach(v, foes if s.get("move", false) else [foes[0]])
		cam(to + Vector2(60 * _dir, -120), 1.24 if _big else (1.14 if s.kind != "basic" else 1.08))
		fx.dust(v.home, _dir)
		Sound.sfx("slash")
		if _big: _blink(v, to)
		else: await wait(v.dash_to(to) - 0.02)
		await wait(v.swing("attack", 34.0 if _big else 40.0, 0 if _big else 3))
		_strike(h.targets)
	elif _swings:
		cam(mid + Vector2(0, -120), 1.07)
		await wait(v.swing("attack", 34.0))
		var t := 0.0
		for i in foes: t = maxf(t, _send(v.chest() + Vector2(50 * _dir, 0), i, 1.5 if _big else 1.0))
		Sound.sfx("slash")
		await wait(t)
		_strike(h.targets)
	else:
		_prelude(v, foes)
		v.sprite.play("cast", 24.0, false)
		cam(v.home.lerp(mid, 0.4) + Vector2(0, -120), 1.2 if _big else 1.07)
		fx.gather(v.chest(), v.home, _tone, 0.24)
		await wait(v.sprite.hit_frame("cast") / 24.0)
		if _big: shake(8)
		fx.spr("ring", v.chest(), Color(_tone, 0.9), fx.one(0.1), fx.one(1.1), 0.35)
		var t := 0.0
		if foes.is_empty(): fx.hit("buff", v.chest(), v.home, _dir, _tone)
		else: cam(mid + Vector2(70 * _dir, -120), 1.12 if _big else 1.05)
		for i in foes: t = maxf(t, _send(v.chest() + Vector2(30 * _dir, -60), i, 1.2))
		await wait(maxf(t, 0.06))
		_strike(h.targets)

## Sends a skill across the field to one target. Returns the flight time.
func _send(from: Vector2, i: int, k: float) -> float:
	if _skill.get("sig", "") in ["foxfire", "hush", "moonfall"]: k *= 0.5 # their real effect blooms on the target
	if _skill.get("sig", "") != "charm_storm": return fx.shoot(_effect, from, views[i].chest(), _tone, k)
	var flock := Vfx.make(fx, "charms", _actor.home + Vector2(50 * _dir, 0), Color("9a5cff"), 0.5, _dir, 0.42)
	flock.create_tween().tween_property(flock, "position", views[i].home, 0.24)
	return 0.22

func _strike(targets: Array) -> void:
	if skipping: return
	Sound.sfx(fx.sound(_effect))
	if _skill.kind != "basic": _field_effect(targets)
	for i in targets:
		if not _skill.has("sig") or views[i].u.side == _actor.u.side: fx.hit(_effect, views[i].chest(), views[i].home, _dir, _tone)
		if _skill.kind != "basic": _signature(views[i], targets.size())
	if _big: shake(18)
	elif _skill.kind == "skill" and _skill.anim == "attack": shake(9)

## Each fighter's own way of showing power. Skills without a signature use the plain effect of their element.
func _signature(v: UnitView, many: int, last := false) -> void:
	var foe: bool = _actor == null or v.u.side != _actor.u.side
	var k := (1.3 if _big else 1.0) * clampf(v.tall / 210.0, 0.9, 1.5)
	var foot := v.home + Vector2(0, 6)
	var mid := v.chest()
	var ember := Color("ff6a1c")
	match str(_skill.get("sig", "")):
		"ember_wave": # Toma: the cut leaves the blade and keeps going
			_wave(mid + Vector2(-90 * _dir, 0), ember, k, 0.0)
			_erupt(v, many)
		"ember_cross": # Toma: four cuts, then a crossed pair with the bell's ring inside it
			if _multi and not last: _wave(mid + Vector2(-70 * _dir, 0), ember, 0.8 * k, randf_range(-0.5, 0.5))
			else:
				for a in [-0.62, 0.62]: _wave(mid + Vector2(-90 * _dir, 0), ember, 1.15 * k, a)
				for i in 3: fx.spr("ring", mid, Color(1, 0.85, 0.5, 0.9), fx.one(0.1), fx.one(1.0 + i * 0.35), 0.5, 0, 0, i * 0.08)
				_erupt(v, many)
		"fire_wall": # Akane: flame runs along the whole row
			for i in 3: Vfx.energy(back if i < 2 else fx, foot + Vector2((i - 1) * 62, (i - 1) * 9), Vector2(230, 300 - 70 * int(i == 2)) * k, Color("ff5210"), 0.75 + i * 0.1, 0.8, 1.0 if i < 2 else 0.5)
			_erupt_dust(foot, ember)
			Vfx.make(fx, "crescent", mid + Vector2(-40 * _dir, 0), ember, 1.15 * k, _dir, 0.42)
		"fire_slam":
			Vfx.make(fx, "cut", mid, ember, 1.1 * k, 1, 0.4).rotation = PI / 2
			_erupt(v, many)
			_erupt_dust(foot, ember)
		"sunfall":
			_effect = "fire_pillar"
			_erupt(v, many)
			for i in 2: fx.spr("ring", foot, Color(1, 0.7, 0.3, 0.9), Vector2(0.1, 0.04), Vector2(2.2, 0.75) * k, 0.55, 0, 0, i * 0.09)
		"phantom_axe":
			_erupt(v, many)
			Vfx.make(fx, "cut", mid, Color("ffd27a"), 1.6 * k, 1, 0.5).rotation = PI / 2
			Vfx.make(back, "fissure", foot, Color("ffb84a"), 1.8 * k, 1, 1.0)
		"phantom_guard":
			fx.spr("ground", foot, Color(1, 0.8, 0.4, 1), fx.one(0.3), fx.one(0.9), 0.8)
			Vfx.make(fx, "orbit", foot, Color("ffc860"), 0.95, 1, 0.8)
		"bell_dome":
			Vfx.make(fx, "dome", foot, Color("ffd468"), clampf(v.tall / 215.0, 0.8, 1.2), 1, 1.0)
			fx.burst("petal", mid, Color(1, 0.86, 0.75, 0.9), 14, 200, 1.2, 0.5, -70, true, 60, false)
		"frost_path": # Shiori: ice races along the ground to the target, then blooms
			_frost(foot)
			_erupt(v, many)
			fx.spr("rays", mid, Color(0.7, 0.93, 1, 0.8), fx.one(0.05), fx.one(0.5) * k, 0.5, 0, 0.5)
		"frost_mist":
			fx.burst("smoke", foot, Color(0.7, 0.9, 1, 0.45), 14, 200, 1.1, 1.1, -20, false, 70, false)
			Vfx.make(back, "crystals", foot, Color("62c8ff"), 0.6, 1, 0.8)
		"shadow_cuts": # Rin: copies strike from every side; the last blow opens every cut at once
			_shadows(v, 5 if last or not _multi else 1)
			for i in (6 if last or not _multi else 1): Vfx.make(fx, "cut", mid + Vector2(randf_range(-24, 24), randf_range(-40, 30)), Color("b04aff"), k, 1, 0.5).rotation = randf() * PI
			if last or not _multi: _erupt(v, many)
		"shadow_mark":
			_shadows(v, 2)
			Vfx.make(fx, "orbit", foot, Color("b04aff"), 0.9, -1, 0.8)
		"charm_storm": # Kuro: hundreds of black paper charms
			Vfx.make(fx, "charms", foot, Color("9a5cff"), 0.95 * k, _dir, 1.0)
			Vfx.energy(back, foot, Vector2(280, 330) * k, Color("6a28d0"), 0.9, -1.4, 0.8)
			for i in 3: Vfx.make(fx, "cut", mid, Color("b07aff"), 0.8 * k, 1, 0.45).rotation = randf() * PI
		"toll", "toll_fire":
			for i in 3: fx.spr("ring", mid, Color(1, 0.35, 0.2, 0.9), fx.one(0.05), Vector2(1.0, 1.0) * k, 0.45, 0, 0, i * 0.1)
			if _skill.sig == "toll_fire": _erupt(v, many)
		"sunbeam": # Asahiko: a new sun burns above, its beam crosses the line
			_erupt(v, many)
		"moonfall": # Yorunagi: the moon rises behind the target, then the scythe closes the circle
			Vfx.make(back, "moon", mid + Vector2(0, -60 * k), Color("8ec4ff"), k, 1, 1.0)
			for i in 2: Vfx.make(fx, "crescent", mid, Color("9fd0ff"), (0.85 + i * 0.25) * k, _dir if i == 0 else -_dir, 0.5).rotation = i * 0.7 - 0.3
			for i in 3: fx.spr("ring", foot, Color(0.55, 0.75, 1, 0.8), Vector2(0.1, 0.03), Vector2(1.7, 0.55) * k, 0.6, 0, 0, i * 0.1)
			fx.burst("spark", mid, Color(0.75, 0.88, 1), 26, 420, 1.0, 0.45, -30)
		"dragon":
			if foe: _erupt(v, many)
			else:
				Vfx.make(fx, "orbit", foot, Color("4fe0d8"), 0.95, 1, 0.9)
				fx.burst("spark", v.home + Vector2(0, -v.tall), Color(0.6, 1, 0.95), 14, 120, 0.9, 0.35, 500, false, 60)
		"phoenix":
			if foe: _erupt(v, many)
		"thunder": # Ikazu: one bolt for each beat
			for i in (1 if many > 2 else 3): _later(randf() * 0.3 if many > 2 else i * 0.09, func(): Vfx.make(fx, "bolt", foot + Vector2((i - 1) * 34, 0), Color("b4a0ff"), (1.15 - 0.1 * i) * k, _dir, 0.4))
			Vfx.make(back, "fissure", foot, Color("ffd24a"), k, _dir, 0.8)
			Vfx.energy(back, foot, Vector2(270, 340) * k, Color("6a50ff"), 0.8, 0.6, 0.9)
			fx.burst("spark", foot, Color(1, 0.9, 0.5), 24, 620, 0.8, 0.4, 400)
		"lotus": # Senrei: a lotus opens under every ally
			Vfx.make(back, "lotus", foot, Color("ff8ac0"), clampf(v.tall / 215.0, 0.8, 1.2), 1, 1.25)
			fx.burst("petal", mid, Color(1, 0.75, 0.88, 0.9), 12, 190, 1.3, 0.5, -60, true, 60, false)
		"swords": # Hagane: every blade he owns comes down
			var sw := Vfx.make(fx, "swords", foot, Color("ff4a5a"), (1.25 if _big else 0.9) * k, _dir, 1.0)
			sw.material = null # solid steel, not light
			_later(0.12, func():
				Vfx.make(back, "fissure", foot, Color("ff4a4a"), k, _dir, 0.8)
				fx.burst("spark", foot, Color(1, 0.8, 0.7), 24, 640, 0.6, 0.45, 500)
				if _big: shake(12))
			if _big: for i in 3: Vfx.make(fx, "cut", mid, Color("ff5a6a"), k, 1, 0.5).rotation = i * PI / 3 + 0.3
		"foxfire": # Yumekaze
			Vfx.make(fx, "foxfire", foot, Color("ff7ae0"), clampf(v.tall / 215.0, 0.8, 1.3), _dir, 1.15)
			Vfx.energy(back, foot, Vector2(290, 330) * k, Color("c04ae0"), 0.95, -1.2, 0.8)
			fx.burst("petal", mid, Color(1, 0.7, 0.95, 0.9), 10, 200, 1.2, 0.45, -30, true, 60, false)
		"hush": # Shijima
			Vfx.make(fx, "hush", foot, Color("9a90ff") if foe else Color("c8c4ff"), clampf(v.tall / 215.0, 0.8, 1.3), 1, 1.1)
			if foe: Vfx.energy(back, foot, Vector2(300, 340) * k, Color("4a3ac0"), 1.0, -0.5, 0.8)
		_: if foe: _erupt(v, many)

func _later(t: float, f: Callable) -> void:
	var w := fx.create_tween()
	w.tween_interval(maxf(t, 0.001))
	w.tween_callback(f)

## The part of a god's skill that belongs to the whole field and not to one target. Shown once per use.
func _field_effect(targets: Array) -> void:
	if _actor == null or targets.is_empty(): return
	var c := Vector2.ZERO
	for i in targets: c += views[i].home / targets.size()
	var foe: bool = views[targets[0]].u.side != _actor.u.side
	var k := 1.25 if _big else 0.95
	match str(_skill.get("sig", "")):
		"sunbeam":
			var from := _actor.chest() + Vector2(60 * _dir, -10)
			var to := (c + Vector2(0, -90) - from).angle() if _dir > 0 else (from - c - Vector2(0, -90)).angle()
			var sun := Vfx.make(back, "sun", c + Vector2(0, -300), Color("ffa62a"), 1.5 * k, 1, 0.95)
			sun.modulate = Color.WHITE * (0.75 if _big else 0.5)
			var b := Vfx.make(fx, "beam", from, Color("ffb030"), k, _dir, 0.75)
			b.modulate *= 0.8
			b.rotation = to - 0.22 * _dir
			b.create_tween().tween_property(b, "rotation", to + 0.2 * _dir, 0.55).set_trans(Tween.TRANS_SINE)
		"dragon": Vfx.make(fx if foe else back, "dragon", c, Color("35d0c8"), k * (1.0 if foe else 0.8), _dir, 1.25).modulate *= 1.4
		"phoenix":
			Vfx.make(fx, "birds", c + Vector2(-140 * _dir, -110), Color("ff6a1c"), k * 1.1, _dir, 1.0).modulate *= 1.5
			fx.burst("petal", c + Vector2(0, -160), Color(1, 0.6, 0.25, 0.9), 14, 240, 1.4, 0.5, 60, false, 160, false)
		"thunder": Vfx.make(fx, "drums", c + Vector2(0, -290), Color("ffc83a"), k * 0.9, 1, 0.95)
		"bell_dome": if _skill.kind == "ult" and _actor.u.id == "kanenari": Vfx.make(back, "dome", _actor.home, Color("ffcf50"), 2.0, 1, 1.4)

## A flying sword arc that passes through the target and off the field.
func _wave(p: Vector2, c: Color, k: float, tilt: float) -> void:
	var w := Vfx.make(fx, "wave", p, c, k, _dir, 0.42)
	w.rotation = tilt
	w.create_tween().tween_property(w, "position", p + Vector2(620 * _dir, 0).rotated(tilt * 0.35), 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func _erupt_dust(foot: Vector2, c: Color) -> void:
	fx.burst("flame", foot + Vector2(0, -10), Color(1, 0.55, 0.2, 0.8), 16, 460, 0.8, 0.55, -240, true, 90)
	fx.burst("spark", foot + Vector2(0, -40), c.lightened(0.4), 20, 600, 0.8, 0.4, 300)

func _frost(foot: Vector2) -> void:
	if _actor == null: return
	var from := _actor.home + Vector2(60 * _dir, 6)
	for i in 7:
		var p := from.lerp(foot, i / 7.0)
		var t := fx.create_tween()
		t.tween_interval(0.001 + i * 0.014)
		t.tween_callback(func():
			Vfx.make(back, "crystals", p, Color("62c8ff"), 0.2 + 0.05 * i, 1, 0.6)
			fx.burst("spark", p, Color(0.8, 0.95, 1), 4, 160, 0.5, 0.35))

## Fading copies of the attacker cutting from around the target.
func _shadows(v: UnitView, n: int) -> void:
	if _actor == null: return
	for i in n:
		var a := TAU * i / n + randf() * 0.8
		var p := v.home + Vector2(cos(a) * 125, sin(a) * 34)
		var side := signf(v.home.x - p.x) * _dir
		var t := fx.create_tween()
		t.tween_interval(0.001 + i * 0.045)
		t.tween_callback(func(): _echo(_actor, p, Color("9a4aff"), side, 1.0, 0.4, "attack2" if i % 2 else "attack"))

## A see-through copy of a fighter that performs a swing of its own, then fades.
func _echo(v: UnitView, p: Vector2, c: Color, side: float, k: float, life: float, move: String, host: Node2D = null) -> void:
	if v == null or skipping: return
	var e := UnitSprite.new(v.u.id)
	e.trail_color = c
	e.scale = Vector2(absf(v.sprite.scale.x) * side, v.sprite.scale.y) * k
	e.position = p
	e.modulate = Color(c.lightened(0.35), 0.0)
	(host if host else fx).add_child(e)
	e.play(move, 40.0 if k < 2 else 30.0, false, 4 if k < 2 else 1)
	e.trailing = true
	var t := e.create_tween()
	t.tween_property(e, "modulate:a", 0.75, 0.08)
	t.tween_interval(life * 0.55)
	t.tween_property(e, "modulate:a", 0.0, life * 0.45)
	t.tween_callback(e.queue_free)

## What must be on screen before the blow lands.
func _prelude(v: UnitView, foes: Array) -> void:
	match str(_skill.get("sig", "")):
		"phantom_axe", "phantom_guard": # Daigo: a golden giant stands up behind him and copies the swing
			_echo(v, v.home + Vector2(-46 * _dir, 0), Color("ffb93a"), 1.0, 2.1, 1.0, "attack" if _swings else "cast", back)
			Vfx.energy(back, v.home, Vector2(380, 470), Color("ffa62a"), 1.0, 0.6, 0.8)
		"sunfall": # Akane: a small sun forms overhead and falls with the sword
			var c := Vector2.ZERO
			for i in foes: c += views[i].home / foes.size()
			var sun := Vfx.make(fx, "sun", c + Vector2(-30 * _dir, -330), Color("ff7a1e"), 1.25, 1, 0.62)
			var t := sun.create_tween()
			t.tween_interval(0.2)
			t.tween_property(sun, "position", c + Vector2(0, -70), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

## The main effect of a skill on a target: part glows behind the fighter, part in front, nothing hides them.
func _erupt(v: UnitView, many: int) -> void:
	var c := _tone
	var k := (1.3 if _big else 1.0) * (0.85 if many > 2 else 1.0) * clampf(v.tall / 210.0, 0.9, 1.5)
	var foot := v.home + Vector2(0, 6)
	var mid := v.chest()
	match _effect:
		"fire", "fire_pillar":
			c = Color("ff5a14")
			Vfx.energy(back, foot, Vector2(330, 400) * k, c, 0.95, 1.0, 1.15)
			Vfx.energy(fx, foot, Vector2(250, 250) * k, Color("ffa030"), 0.8, 1.4, 0.55)
			Vfx.make(back, "fissure", foot, c, k, _dir, 0.9)
			fx.burst("flame", foot + Vector2(0, -20), Color(1, 0.55, 0.18, 0.8), 18, 520, 0.8, 0.55, -260, true, 60)
			fx.burst("spark", mid, Color(1, 0.75, 0.35), 26, 620, 0.9, 0.4, 260)
		"dark":
			Vfx.energy(back, foot, Vector2(320, 390) * k, c, 0.9, -1.6, 1.1)
			for i in 2: Vfx.make(fx, "crescent", mid, c, (0.75 + i * 0.2) * k, _dir if i == 0 else -_dir, 0.45).rotation = randf_range(-0.8, 0.8)
			Vfx.make(back, "orbit", foot, c, k, _dir, 0.7)
			fx.burst("spark", mid, c.lightened(0.35), 26, 560, 0.8, 0.5)
		"ice", "ice_storm":
			Vfx.energy(back, foot, Vector2(330, 360) * k, Color("3a9ce8"), 0.9, 0.7, 0.9)
			Vfx.make(back, "crystals", foot + Vector2(0, -14), Color("62c8ff"), 1.25 * k, _dir, 0.95)
			Vfx.make(fx, "crystals", foot + Vector2(0, 10), Color("8adcff"), 0.55 * k, _dir, 0.85)
			fx.burst("spark", mid, Color(0.85, 0.97, 1), 30, 480, 1.0, 0.45, 160)
			fx.burst("smoke", foot, Color(0.75, 0.92, 1, 0.4), 12, 260, 0.8, 0.9, -30, false, 50, false)
		"rock":
			c = Color("ffb04a")
			Vfx.make(back, "fissure", foot, c, 1.35 * k, _dir, 1.0)
			Vfx.make(back, "crystals", foot + Vector2(0, -14), Color("b08a58"), 1.15 * k, _dir, 0.9)
			Vfx.energy(back, foot, Vector2(330, 280) * k, c, 0.8, 0.4, 0.8)
			fx.burst("rock", foot + Vector2(0, -20), Color.WHITE, 16, 880, 0.9, 0.42, 1500, true, 70, false)
			fx.burst("smoke", foot, Color(0.72, 0.64, 0.54, 0.6), 14, 330, 0.9, 1.0, -40, false, 60, false)
		"slash", "slash_big":
			Vfx.make(fx, "crescent", mid + Vector2(-50 * _dir, 0), c, 1.1 * k, _dir, 0.42)
			Vfx.make(fx, "crescent", mid + Vector2(-20 * _dir, 0), c.lightened(0.2), 0.85 * k, _dir, 0.4).rotation = 0.9 * _dir
			Vfx.make(fx, "cut", mid, c, k, _dir, 0.4).rotation = -0.5 * _dir
			Vfx.energy(back, foot, Vector2(300, 320) * k, c, 0.7, 1.0, 0.7)
			fx.burst("spark", mid, c.lightened(0.4), 26, 700, 0.6, 0.5, 300)
		"spark":
			c = Color("ffcf50")
			Vfx.make(fx, "bolt", foot, c, 1.1 * k, _dir, 0.45)
			Vfx.energy(back, foot, Vector2(280, 360) * k, c, 0.8, 0.6, 0.9)
	fx.spr("ground", foot, Color(c, 1), fx.one(0.3), Vector2(1.15, 0.95) * k, 0.8)
	fx.spr("ring", foot + Vector2(0, -8), Color(c.lightened(0.4), 0.9), Vector2(0.1, 0.03), Vector2(1.3, 0.42) * k, 0.4)

## Vanishes in a flurry of afterimages and reappears in range.
func _blink(v: UnitView, to: Vector2) -> void:
	v._stop()
	var from := v.position
	for i in 7:
		v.position = from.lerp(to, i / 6.0)
		v.sprite.ghost(v.sprite.trail_color, 0.16 + i * 0.05)
	v.position = to

## The next blow of a combo: forehand and backhand flow into each other.
func _next_swing(v: UnitView) -> void:
	if _actor == null or not _swings: await wait(0.12); return
	_hits += 1
	if _skill.get("sig", "") == "shadow_cuts": # a different side every time
		var sd := 1.0 if _hits % 2 else -1.0
		_blink(_actor, v.home + Vector2(-122 * _dir * sd, randf_range(-6, 14)))
		_actor.sprite.scale.x = absf(_actor.sprite.scale.x) * sd
	elif _moved and absf(_actor.position.x - _reach(_actor, [v.u.idx]).x) + absf(_actor.position.y - v.home.y) > 60: _blink(_actor, _reach(_actor, [v.u.idx]))
	await wait(_actor.swing("attack2", 46.0, 2) if _hits % 2 == 1 else _actor.swing("attack", 46.0, 5))
	if skipping: return
	if not _moved: await wait(fx.shoot(_effect, _actor.chest(), v.chest(), _tone))
	var last: bool = _hits + 1 >= int(_skill.effects.reduce(func(m, e): return maxi(m, int(e.get("hits", 1))), 1))
	if _big:
		if not last: _signature(v, 1)
		Vfx.make(fx, "crescent", v.chest() + Vector2(-60 * _dir, 0), _tone, 0.8, _dir, 0.34).rotation = randf_range(-1.1, 1.1)
		if last: _signature(v, 1, true); shake(20)
	fx.hit("slash" if _effect in ["fire_pillar", "slash_big"] else _effect, v.chest() + Vector2(randf_range(-14, 14), randf_range(-22, 22)), v.home, _dir, _tone)
	Sound.sfx("slash")

func _end_action(pause := true) -> void:
	fx.gain = 1.0
	Vfx.gain = 1.0
	if _actor == null: return
	var v := _actor
	_actor = null
	v.ring.modulate.a = 0.55
	v.sprite.trailing = false
	if _moved:
		if not v.dead and not skipping: v.leap_home()
		await wait(0.16) # the next fighter starts while this one is still landing
	elif v.sprite.anim in ["attack", "attack2", "cast"]: _settle_later(v)
	_moved = false
	_effect = ""
	cam_reset()
	if _big: dark.create_tween().tween_property(dark, "color:a", 0.0, 0.25)
	_big = false
	if pause: await wait(0.1)

## Lets a swing or cast finish its recovery before breathing again.
func _settle_later(v: UnitView) -> void:
	var t := v.create_tween()
	t.tween_interval(0.16)
	t.tween_callback(func(): if v.sprite.anim in ["attack", "attack2", "cast"] and v != _actor: v.idle())

func cam(focus: Vector2, zoom: float) -> void:
	if not Game.setting("shake"): return # camera movement follows the same comfort setting
	_cam_to = focus
	_cam_zoom = zoom

func cam_reset() -> void:
	_cam_to = Vector2(0, 360)
	_cam_zoom = 1.0

func _stack(d: Dictionary, k: int) -> int:
	d[k] = d.get(k, -1) + 1
	return d[k] % 4

## Shows a group of events. Hits on different targets land together; repeat hits are spaced out.
func _play(ev: Array) -> void:
	var hit := {}
	var words := {} # effect names already shown on each fighter, so new ones go underneath
	var any := false
	for e in ev:
		if skipping:
			for x in ev: if x.t == "summon" and int(x.dst) >= views.size(): _add_view(x.card)
			return
		if e.t == "summon":
			var nv := _add_view(e.card)
			nv.modulate.a = 0
			nv.create_tween().tween_property(nv, "modulate:a", 1.0, 0.4)
			fx.hit("dark", nv.chest(), nv.home, 1, Color("b07aff"))
			continue
		if e.t == "passive":
			_pop(views[e.src], Db.passives[e.id].name, Color("bfe0ff"), 20, -40)
			continue
		if not e.has("dst"): continue
		var v := views[e.dst]
		if e.t == "dmg" and not e.has("dot") and not e.has("burst") and _effect != "" and (hit.has(e.dst) or (_multi and not hit.is_empty())):
			hit.clear()
			await _next_swing(v)
			if skipping: return
		v.show_state(e.s)
		_team(v)
		if e.t != "sync": any = true
		match e.t:
			"dmg":
				hit[e.dst] = 1
				if e.has("burst"): # an effect set off by a teammate's follow-up
					_pop(v, "%s!" % Db.statuses[e.burst].name, Color("ffd24a"), 30, -26)
					Vfx.make(fx, "ring", v.chest(), Color("ff8a3a") if e.burst == "burn" else Color("ff5a70"), 0.5)
				if e.has("dot"): _pop(v, str(e.amt), Color("ff8a5a") if e.dot == "burn" else (Color("a8e060") if e.dot == "poison" else Color("ff5a70")), 28)
				else:
					_number(v, e.amt, e.get("crit", false), e.get("weak", false), e.get("strong", false))
					var force := 2.0 if _big and not _multi else (1.5 if e.get("crit", false) else (0.6 if _multi else 1.0))
					var side := 1.0 if v.u.side == 1 else -1.0
					v.hurt(side, force)
					fx.impact(v.chest(), side, _tone, minf(force, 1.6))
					if _actor and _swings: _actor.sprite.frozen = 0.045 * force
					Sound.sfx("crit" if e.get("crit", false) else "hit")
					shake(9 if e.get("crit", false) else 4)
			"miss": _pop(v, "Dodge", Color("d8f0ff"), 28)
			"heal": if e.amt > 0: _pop(v, "+%d" % e.amt, Color("8aff9a"), 34)
			"shield": _pop(v, "Shield %d" % e.amt, Color("bfe0ff"), 24)
			"status": if e.on: _pop(v, Db.statuses[e.id].name, Color("ffb09a") if Db.statuses[e.id].kind in ["debuff", "control"] else Color("bff0c0"), 22, 26 + 24 * _stack(words, e.dst))
			"resist": _pop(v, "Resisted", Color("c0b8b0"), 20, 26)
			"skip": _pop(v, "%s: turn lost" % Db.statuses[e.why].name, Color("a8ecff"), 24)
			"wait": _pop(v, "Waits", Color("c0b8b0"), 22)
			"interrupt": _pop(v, "Interrupted!", Color("ffe04a"), 34, -20)
			"intercept":
				var g := views[e.src]
				_pop(g, "Interpose!", Color("ffe0a0"), 26, -20)
				await wait(g.dash_to(v.home + Vector2(50 * (1 if v.u.side == 0 else -1), 6)))
				g.idle()
				var back := g.create_tween()
				back.tween_interval(0.5)
				back.tween_callback(func(): if not g.dead: g.leap_home())
			"counter":
				await wait(0.2)
				_pop(views[e.src], "Counter!", Color("d08aff"), 28)
				await wait(views[e.src].swing("attack", 44.0, 3))
				_settle_later(views[e.src])
				fx.hit("dark", v.chest(), v.home, -_dir, _tone)
			"break":
				fx.spr("rays", v.chest(), Color(1, 0.9, 0.4), fx.one(0.1), fx.one(1.0), 0.7, 0, 0.8)
				fx.burst("shard", v.chest(), Color(1, 0.9, 0.5), 18, 520, 0.7, 0.4, 500)
				Sound.sfx("break")
				_pop(v, "BREAK!", Color("ffe04a"), 46, -20)
				shake(14)
			"phase":
				await wait(0.3)
				_banner(e.text)
				Sound.sfx("ult")
				fx.hit("charge", v.chest(), v.home, 1, Db.TONE_COLOR[v.u.tone])
				await wait(0.7)
			"death":
				v.die()
				fx.burst("spark", v.chest(), Db.TONE_COLOR[v.u.tone].lightened(0.3), 22, 200, 1.1, 0.5, -160, true, 40)
				if not views.any(func(x): return x.u.side == v.u.side and x.state.hp > 0): await _last_blow(v)
			"revive":
				v.u.row = e.row
				v.u.slot = e.slot
				v.place(spot(v.u), scale_of(v.u))
				v.revive()
				fx.hit("heal", v.chest(), v.home, 1, Color.WHITE)
				_pop(v, "Returned!", Color("fff0a0"), 32, -20)
	if any: await wait(0.3)

## The blow that ends the fight plays in slow motion.
func _last_blow(v: UnitView) -> void:
	if skipping: return
	cam(v.home + Vector2(0, -110), 1.3)
	Engine.time_scale = 0.35
	await wait(0.3)
	_labels()

## The name bar: white flash, a run of lightning, then the skill name beside its user's face. Does not stop the fight.
func _name_bar(u: Dictionary, text: String) -> void:
	if _bar and is_instance_valid(_bar): _bar.queue_free()
	var left: bool = u.side == 0
	var h := 62.0
	var o := Control.new()
	_bar = o
	o.mouse_filter = MOUSE_FILTER_IGNORE
	o.clip_contents = true
	add_child(o)
	o.position = Vector2(0, 74 + Nav.pad.y) # a slim strip under the buttons, above the fighters
	o.size = Vector2(size.x, h)
	var col: Color = Db.TONE_COLOR[u.tone]
	var back := ColorRect.new()
	back.color = Color(0.02, 0.02, 0.04, 0.94)
	back.size = o.size
	o.add_child(back)
	var arc := Control.new() # lightning along the bar
	arc.size = o.size
	arc.draw.connect(func():
		var y := h / 2
		var p := Vector2(0, y)
		while p.x < size.x:
			var q := Vector2(p.x + randf_range(40, 110), y + randf_range(-26, 26))
			arc.draw_line(p, q, Color(col, 0.7), 11)
			arc.draw_line(p, q, Color.WHITE, 4)
			p = q)
	o.add_child(arc)
	for y in [0.0, h - 3]:
		var l := ColorRect.new()
		l.color = col
		l.position.y = y
		l.size = Vector2(size.x, 3)
		o.add_child(l)
	var full := ResourceLoader.exists("res://assets/units/%s_full.webp" % u.id)
	var art := UI.pic("units/%s_%s" % [u.id, "full" if full else "face"], Vector2(420, 420) if full else Vector2(90, 90))
	var at: Array = Db.heroes[u.id].get("face", []) if Db.heroes.has(u.id) else [] # where the face is in a god's wide portrait
	art.flip_h = not left and u.id != "kuro" and full
	var x := size.x * (0.2 if left else 0.8)
	var ay := h * 0.5 - 420 * float(FACE_Y.get(u.id, 0.13)) if full else -13.0
	o.add_child(art)
	var n := UI.label(text, 32, Color("fff8e4"), true, 12)
	o.add_child(n)
	n.size = Vector2(size.x * 0.5, h)
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UI.center(n)
	var white := ColorRect.new()
	white.size = o.size
	o.add_child(white)
	for c in [back, arc, white, n]: (c as Control).mouse_filter = MOUSE_FILTER_IGNORE
	if not at.is_empty():
		var ts := art.texture.get_size()
		art.size = ts * 0.62
		ay = h * 0.66 - art.size.y * float(at[1])
		x += art.size.x * (0.5 - float(at[0])) * (1 if left else -1)
	art.position = Vector2(x - art.size.x / 2 + (-260 if left else 260), ay)
	n.position.x = size.x * 0.25 + (160 if left else -160)
	var t := o.create_tween()
	t.tween_property(white, "color:a", 0.0, 0.16)
	t.parallel().tween_property(art, "position:x", x - art.size.x / 2, 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(n, "position:x", size.x * 0.25, 0.2).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	for i in 5: t.parallel().tween_callback(arc.queue_redraw).set_delay(0.05 * i)
	t.parallel().tween_property(arc, "modulate:a", 0.0, 0.16).set_delay(0.14)
	t.tween_interval(0.42)
	t.tween_property(o, "scale:y", 0.0, 0.1)
	t.parallel().tween_property(o, "position:y", o.position.y + h / 2, 0.1)
	t.tween_callback(o.queue_free)

## The caster flares: white column, ring on the ground, aura at full.
func _power_up(v: UnitView) -> void:
	v.flare = 1.0
	v.flash()
	var c: Color = Db.TONE_COLOR[v.u.tone]
	fx.spr("ground", v.home, Color(c.lightened(0.3), 1), fx.one(0.2), fx.one(1.15), 0.5)
	fx.spr("pillar", v.home + Vector2(0, -190), Color(1, 1, 1, 0.85), Vector2(0.75, 1.0), Vector2(0.1, 1.1), 0.3)

func _number(v: UnitView, amt: int, crit: bool, weak: bool, resist: bool) -> void:
	var l := _pop(v, str(amt), Color("ffd84a") if not resist else Color("c8c0b0"), 62 if crit else (50 if weak else 42), 0, true)
	if crit or weak:
		var t := UI.label("CRITICAL" if crit else "WEAK", 22, Color("ff7a3a") if crit else Color("fff0a0"), true, 8)
		t.position = Vector2(0, -20)
		t.size.x = l.size.x
		UI.center(t)
		l.add_child(t)

func _pop(v: UnitView, text: String, col: Color, fs: int, dy := 0.0, bounce := false) -> Label:
	var l := UI.label(text, fs, col, true, int(fs * 0.34))
	l.add_theme_color_override("font_outline_color", Color("5a1408") if bounce else Color("140810"))
	fx.add_child(l)
	l.size = l.get_minimum_size()
	l.position = v.chest() + Vector2(-l.size.x / 2 + randf_range(-14, 14), -56 + dy)
	l.pivot_offset = l.size / 2
	l.z_index = 5
	l.scale = Vector2(1.9, 1.9) if bounce else Vector2(0.6, 0.6)
	var t := l.create_tween()
	t.tween_property(l, "scale", Vector2.ONE, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.3)
	t.tween_property(l, "position:y", l.position.y - 44, 0.35)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.35)
	t.tween_callback(l.queue_free)
	return l

func _banner(a: String) -> void:
	var r := UI.pic("ui/banner", Vector2(760, 120))
	r.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(r)
	r.position = Vector2(size.x / 2 - 380, size.y * 0.3)
	var l := UI.label(a, 44, Color("fff0c0"), true, 14)
	r.add_child(l)
	l.size = Vector2(760, 120)
	UI.center(l)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	r.modulate.a = 0
	var t := r.create_tween()
	t.tween_property(r, "modulate:a", 1.0, 0.15)
	t.tween_interval(0.9)
	t.tween_property(r, "modulate:a", 0.0, 0.25)
	t.tween_callback(r.queue_free)

func _tip(text: String) -> void:
	var p := UI.panel("dark", 16)
	p.mouse_filter = MOUSE_FILTER_IGNORE
	var l := UI.para(text, 19)
	l.custom_minimum_size.x = 400
	p.add_child(l)
	add_child(p)
	p.position = Vector2(Nav.pad.x + 14, 84)
	var t := p.create_tween()
	t.tween_interval(9.0)
	t.tween_property(p, "modulate:a", 0.0, 0.5)
	t.tween_callback(p.queue_free)

func shake(a: float) -> void:
	if Game.setting("shake"): _shake = maxf(_shake, a)

func _process(dt: float) -> void:
	_shake = move_toward(_shake, 0.0, dt * 46.0)
	var k := 1.0 - exp(-dt * 11.0)
	_zoom = lerpf(_zoom, _cam_zoom, k)
	_cam = _cam.lerp(_cam_to, k)
	var z := _base * _zoom
	world.scale = Vector2(z, z)
	var p := size / 2 - _cam * z
	# Never show past the edge of the painting. At rest the ground sits on the bottom of the screen.
	p.x = clampf(p.x, minf(size.x - 840 * z, size.x / 2), maxf(840 * z, size.x / 2))
	p.y = clampf(p.y, size.y - 720 * z, maxf(size.y - 720 * z, 0.0))
	if _cam_zoom == 1.0: p.y = lerpf(size.y - 720 * z, p.y, clampf((_zoom - 1.0) * 12.0, 0, 1))
	world.position = p + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake

# ---------------- results ----------------
func _finish() -> void:
	over = true
	if _bar and is_instance_valid(_bar): _bar.queue_free()
	skipping = false
	Engine.time_scale = 1.0
	ui.visible = false
	dark.color.a = 0.0
	cam_reset()
	var res := BattleResultManager.build(core, int(run.par))
	var won: bool = res.outcome == "win"
	var all: Array = args.get("results", []) + [res]
	await wait(0.4)
	for v in views:
		if not v.dead and v.u.side == (0 if won else 1): v.sprite.play("victory", 9.0)
	Sound.sfx("win" if won else "lose", 0)
	await wait(1.0)
	var more := won and not Game.fight(run, index + 1).is_empty()
	if more:
		_between(res, all)
		return
	if won:
		var total := _sum(all)
		var pay := Game.finish(run, total)
		await talk("post")
		Engine.time_scale = 1.0
		_result(total, pay)
	elif run.mode == "boss": _result(res, Game.finish(run, res))
	elif run.mode == "survival" and index > 0:
		_result(_sum(all), Game.finish(run, {"grade": "S", "stars": 0}, index))
	else: _result(_sum(all), {})

## Adds up several fights. Grade and stars come from the average score and the last fight's survivors.
func _sum(all: Array) -> Dictionary:
	var t: Dictionary = all[-1].duplicate(true)
	if all.size() == 1: return t
	t.score = 0
	t.stars = 3
	t.rounds = 0
	for k in ["dealt", "taken", "healed", "shielded", "kills"]: t[k] = 0
	for f in t.fighters: for k in f.tally: f.tally[k] = 0
	for r in all:
		t.score += int(r.score) / all.size()
		t.stars = mini(t.stars, r.stars)
		t.rounds += r.rounds
		for k in ["dealt", "taken", "healed", "shielded", "kills"]: t[k] += r[k]
		if r != all[-1] and t.get("blade", {}).has("dealt"): t.blade.dealt += int(r.get("blade", {}).get("dealt", 0))
		for f in r.fighters: for g in t.fighters: if g.id == f.id: for k in g.tally: g.tally[k] += f.tally[k]
	t.grade = "S" if t.score >= 92 else ("A" if t.score >= 80 else ("B" if t.score >= 65 else "C"))
	if t.outcome != "win": t.stars = 0
	return t

func _between(res: Dictionary, all: Array) -> void:
	var carry := {}
	for f in res.fighters: carry[f.id] = {"hp": minf(1.0, float(f.hp) + float(run.recover)), "energy": f.energy}
	var o := UI.overlay(680)
	o.set_meta("no_back", true)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(UI.center(UI.label("%d won in a row" % (index + 1) if run.mode == "survival" else "Fight %d of %d won" % [index + 1, run.fights.size()], 38, UI.GOLD, true)))
	var h := UI.hbox(10)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	for f in res.fighters:
		var c := UI.vbox(4)
		c.add_child(UI.card(f.id, 96))
		var b := Bar.new(Color("62e070"), Vector2(96, 12))
		b.put(f.hp, true)
		b.put(carry[f.id].hp)
		c.add_child(b)
		h.add_child(c)
	v.add_child(h)
	v.add_child(UI.center(UI.label("Everyone recovers %d%% health" % int(run.recover * 100) if run.recover > 0 else "No recovery between fights. Health and Resonance carry over", 20, UI.GOOD if run.recover > 0 else UI.DIM)))
	var b2 := UI.hbox(16)
	b2.alignment = BoxContainer.ALIGNMENT_CENTER
	if run.mode == "survival": b2.add_child(UI.button("Stop Here", func():
		Nav.close(o)
		_result(_sum(all), Game.finish(run, {"grade": "S", "stars": 0}, index + 1)), "dark"))
	b2.add_child(UI.button("Next Fight", func(): Nav.go("battle/battle", {"run": run, "index": index + 1, "carry": carry, "results": all})))
	v.add_child(b2)
	Nav.open(o)

func _result(r: Dictionary, pay: Dictionary) -> void:
	var won: bool = r.outcome == "win" or not pay.is_empty()
	var o := UI.overlay(980)
	o.set_meta("no_back", true)
	var v: VBoxContainer = o.get_meta("body")
	v.add_theme_constant_override("separation", 9)
	var title: String = {"win": "Victory", "lose": "Defeat", "draw": "Draw"}[r.outcome]
	if run.mode == "survival": title = "%d won in a row" % (index + (1 if r.outcome == "win" else 0))
	if run.mode == "boss": title = "%s damage" % UI.commas(int(r.dealt))
	var top := UI.hbox(24)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(UI.label(title, 48, Color("ffe08a") if won else Color("c8b0c0"), true, 12))
	if r.outcome == "win" and run.mode != "boss":
		top.add_child(UI.stars(r.stars, 3, 40))
		top.add_child(UI.label("Rank %s" % r.grade, 40, Color("fff4cc"), true, 10))
	v.add_child(top)
	var note := "%s in %d rounds." % [r.why, r.rounds]
	if r.outcome == "win" and r.stars < 3: note += "  Full stars: nobody falls, within %d rounds." % r.par
	v.add_child(UI.center(UI.label(note, 18, UI.DIM)))
	var g := GridContainer.new()
	g.columns = 6
	g.size_flags_horizontal = SIZE_SHRINK_CENTER
	g.add_theme_constant_override("h_separation", 26)
	g.add_theme_constant_override("v_separation", 3)
	for t in ["", "Dealt", "Taken", "Healed + shields", "Defeated", "EXP"]: g.add_child(UI.label(t, 16, UI.DIM))
	var best: int = r.fighters.reduce(func(m, f): return maxi(m, int(f.tally.dealt)), 1)
	for f in r.fighters:
		var n := UI.hbox(8)
		var c := UI.card(f.id, 50)
		if not f.alive: c.modulate = Color(0.5, 0.45, 0.5)
		n.add_child(c)
		n.add_child(UI.label(Db.heroes[f.id].name.get_slice(" ", 0) + ("" if f.alive else " (fell)"), 18, UI.GOLD if f.alive else UI.BAD))
		g.add_child(n)
		g.add_child(UI.label(UI.commas(f.tally.dealt), 18, Color("ffd24a") if int(f.tally.dealt) == best else UI.TEXT))
		g.add_child(UI.label(UI.commas(f.tally.taken), 18))
		g.add_child(UI.label(UI.commas(int(f.tally.healed) + int(f.tally.shielded)), 18))
		g.add_child(UI.label(str(f.tally.kills), 18))
		var lv: Array = pay.get("levels", {}).get(f.id, [1, 1])
		g.add_child(UI.label("" if pay.is_empty() or pay.exp == 0 else ("Lv %d, up!" % lv[1] if lv[1] > lv[0] else "+%d" % pay.exp), 18, UI.GOOD if lv[1] > lv[0] else UI.DIM))
	v.add_child(g)
	_blade_row(v, r.get("blade", {}), pay.get("blade", {}))
	if not pay.is_empty():
		var w := UI.hbox(14)
		w.alignment = BoxContainer.ALIGNMENT_CENTER
		if run.mode == "training": w.add_child(UI.label("Training only: no rewards", 19, UI.DIM))
		else: w.add_child(UI.label("+%d coins" % pay.coins, 24, UI.GOLD))
		for it in pay.items:
			w.add_child(UI.item_icon(it, 56))
			w.add_child(UI.label(Game.item_name(it), 20, UI.item_color(it)))
		for k in ["gold", "marks", "dust", "tokens", "shards"]: if int(pay.get(k, 0)) > 0: w.add_child(UI.money(k, int(pay[k]), 22))
		if run.mode == "story": w.add_child(UI.label("Chapter 1: %d of %d" % [Game.s.cleared.size(), Db.stages.size()], 18, UI.DIM))
		if pay.get("record", false): w.add_child(UI.label("New best!", 22, UI.GOOD))
		v.add_child(w)
		if pay.has("join"): v.add_child(UI.center(UI.label("%s joined your team!" % Db.unit_name(pay.join), 24, UI.GOOD, true)))
		if pay.levels.values().any(func(x): return x[1] > x[0]): Sound.sfx("level", 0)
	elif r.outcome != "win": v.add_child(UI.center(UI.para(_advice(r), 20)))
	var b := UI.hbox(14)
	b.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_child(UI.button("Full Log", _full_log, "dark"))
	b.add_child(UI.button("Fighters", func(): Nav.go("ui/fighter"), "dark"))
	b.add_child(UI.button("Formation", func(): Nav.go("ui/team", {"run": run} if not run.mode in ["survival", "boss"] else {}), "dark"))
	b.add_child(UI.button("Continue", _leave) if won else UI.button("Try Again", func(): Nav.go("battle/battle", {"run": run})))
	v.add_child(b)
	Nav.open(o)

## What the spirit blade did and learned.
func _blade_row(v: VBoxContainer, did: Dictionary, got: Dictionary) -> void:
	if did.is_empty() and got.is_empty(): return
	var id: String = did.id if did.has("id") else got.id
	var h := UI.hbox(14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(UI.pic("blades/%s_card" % id, Vector2(112, 56)))
	h.add_child(UI.label(Spirits.blade(id).name, 20, SpiritPic.GLOW[id].lightened(0.35), true))
	if int(did.get("dealt", 0)) > 0: h.add_child(UI.label("%s damage" % UI.commas(int(did.dealt)), 18))
	if int(got.get("exp", 0)) > 0:
		h.add_child(UI.label("+%d EXP" % got.exp, 18, UI.DIM))
		if got.to > got.from: h.add_child(UI.label("Lv %d, up!" % got.to, 18, UI.GOOD))
	v.add_child(h)
	if str(got.get("new", "")) != "": v.add_child(UI.center(UI.label("A new spirit blade answers you: %s, %s" % [Spirits.blade(got.new).name, Spirits.blade(got.new).title], 22, UI.GOOD, true)))

## Points at the most likely reason for a loss, from what actually happened.
func _advice(r: Dictionary) -> String:
	if r.outcome == "draw": return "Time ran out. More damage dealers, or upgraded attack skills, will finish the fight sooner."
	var deaths := core.events.filter(func(e): return e.t == "death" and views[e.dst].u.side == 0)
	if not deaths.is_empty():
		var u := views[deaths[0].dst].u
		if u["class"] != "vanguard" and u.row == 0: return "%s fell first, standing in the Vanguard row. Put a Vanguard fighter there and move %s back." % [u.name, u.name]
		if u.row == 2: return "%s fell first, in the Support row. Something reached past your front: remove that enemy sooner, or give %s better armour." % [u.name, u.name]
		if not views.any(func(v): return v.u.side == 0 and v.u.row == 0): return "Nobody was holding the Vanguard row, so every attack reached the rest of the team."
		return "%s fell first. Better armour, more healing or a second Vanguard fighter would help." % u.name
	return "Check your formation and equipment, then try again."

func _full_log() -> void:
	var o := UI.overlay(900)
	var v: VBoxContainer = o.get_meta("body")
	v.add_child(UI.center(UI.label("Battle log", 30, UI.GOLD, true)))
	var t := RichTextLabel.new()
	t.custom_minimum_size = Vector2(820, 440)
	t.add_theme_font_size_override("normal_font_size", 18)
	var nm := core.units.map(func(u): return u.name)
	for e in core.events:
		var s := BattleLog.line(e, nm, Db.combat)
		if s != "": t.append_text(("[color=#ffdf94]%s[/color]" % s if e.t in ["round", "skill", "break", "phase"] else s) + "\n")
	v.add_child(t)
	v.add_child(UI.button("Close", func(): Nav.close(o)))
	Nav.open(o)
