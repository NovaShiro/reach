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

func _ready() -> void:
	run = args.run
	index = int(args.get("index", 0))
	fight = Game.fight(run, index)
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
	_run()

func _layout() -> void:
	var z := maxf(size.x / 1680.0, size.y / 720.0)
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
	if run.mode == "survival": return "Wave %d" % (index + 1)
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
	if run.mode != "survival" or index == 0: v.add_child(UI.button("Restart", func(): Nav.go("battle/battle", {"run": run}), "dark"))
	v.add_child(UI.button("Retreat", _leave, "dark"))
	o.set_meta("closed", func(): get_tree().paused = false)
	Nav.open(o)

func _leave() -> void:
	if run.mode in ["story", "elite"]: Nav.go("ui/map", {"id": run.id, "elite": run.mode == "elite"})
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
			_:
				# Everything up to the next action plays as one group.
				var group := [e]
				while i + 1 < ev.size() and not ev[i + 1].t in ["round", "turn", "skill", "end"]:
					i += 1
					group.append(ev[i])
					_note(ev[i])
				await _play(group)
		i += 1
	await _finish()

func _note(e: Dictionary) -> void:
	if e.t == "summon": names.append(e.card.name)
	var t := BattleLog.line(e, names, Db.combat)
	if t != "": log_t.append_text(("[color=#ffdf94]%s[/color]" % t if e.t in ["round", "skill", "break", "phase"] else t) + "\n")

## Skips to the end: applies the last recorded state of everyone.
func _jump(from: int) -> void:
	for e in core.events.slice(from):
		if e.t == "round": round_l.text = "Round %d" % e.n
		if e.t == "summon": _add_view(e.card)
		if e.has("s"): views[e.dst].state = e.s
	for v in views:
		if v.state.hp > 0: v.revive()
		v.position = v.home
		v.show_state(v.state, true)
		_team(v)

func _begin_action(h: Dictionary) -> void:
	await _end_action(false)
	var s: Dictionary = Db.skills[h.id]
	var v := views[h.src]
	_actor = v
	_dir = 1.0 if v.u.side == 0 else -1.0
	_tone = Db.TONE_COLOR[v.u.tone]
	_effect = s.fx
	_big = s.kind == "ult" or h.id == "gong_big"
	if _big and Game.setting("cutins"): await _cut_in(v.u, s)
	elif s.kind != "basic": _pop(v, s.name, Color("ffe9b0"), 24, -26)
	var foes: Array = h.targets.filter(func(i): return views[i].u.side != v.u.side)
	if s.anim == "attack" and not foes.is_empty() and s.get("move", false) and v.u.id != "gong":
		_moved = true
		var to := Vector2.ZERO
		for i in foes: to += views[i].home
		to = to / foes.size() + Vector2(-(112 + 30 * views[foes[0]].u.scale) * _dir, 4)
		v.sprite.anim = ""
		v.sprite.play("attack", 0.01, false)
		v.create_tween().tween_property(v, "position", to, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await wait(0.17)
	if s.anim == "attack":
		v.sprite.anim = ""
		v.sprite.play("attack", 14.0, false)
		await wait(0.2)
	else:
		v.sprite.anim = ""
		v.sprite.play("cast", 10.0, false)
		fx.hit("buff", v.chest(), v.home, _dir, _tone)
		await wait(0.32)
	if skipping: return
	Sound.sfx(fx.sound(_effect))
	for i in h.targets: fx.hit(_effect, views[i].chest(), views[i].home, _dir, _tone)
	if _big: shake(16)

func _end_action(pause := true) -> void:
	if _actor == null: return
	var v := _actor
	_actor = null
	v.ring.modulate.a = 0.55
	if _moved:
		v.create_tween().tween_property(v, "position", v.home, 0.2).set_trans(Tween.TRANS_QUAD)
		await wait(0.2)
	_moved = false
	_effect = ""
	if v.sprite.anim in ["attack", "cast"]: v.idle()
	if _big: dark.create_tween().tween_property(dark, "color:a", 0.0, 0.25)
	_big = false
	if pause: await wait(0.14)

## Shows a group of events. Hits on different targets land together; repeat hits are spaced out.
func _play(ev: Array) -> void:
	var hit := {}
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
		if e.t == "dmg" and hit.has(e.dst):
			await wait(0.13)
			hit.clear()
			if _effect != "" and not e.has("dot"):
				fx.hit("slash" if _effect == "fire_pillar" else _effect, v.chest() + Vector2(randf_range(-16, 16), randf_range(-24, 24)), v.home, _dir, _tone)
				Sound.sfx("slash")
		v.show_state(e.s)
		_team(v)
		if e.t != "sync": any = true
		match e.t:
			"dmg":
				hit[e.dst] = 1
				if e.has("dot"): _pop(v, str(e.amt), Color("ff8a5a") if e.dot == "burn" else (Color("a8e060") if e.dot == "poison" else Color("ff5a70")), 28)
				else:
					_number(v, e.amt, e.get("crit", false), e.get("weak", false), e.get("strong", false))
					v.hurt(1.0 if v.u.side == 1 else -1.0)
					Sound.sfx("crit" if e.get("crit", false) else "hit")
					shake(9 if e.get("crit", false) else 4)
			"miss": _pop(v, "Dodge", Color("d8f0ff"), 28)
			"heal": if e.amt > 0: _pop(v, "+%d" % e.amt, Color("8aff9a"), 34)
			"shield": _pop(v, "Shield %d" % e.amt, Color("bfe0ff"), 24)
			"status": if e.on: _pop(v, Db.statuses[e.id].name, Color("ffb09a") if Db.statuses[e.id].kind in ["debuff", "control"] else Color("bff0c0"), 22, 26)
			"resist": _pop(v, "Resisted", Color("c0b8b0"), 20, 26)
			"skip": _pop(v, "%s: turn lost" % Db.statuses[e.why].name, Color("a8ecff"), 24)
			"wait": _pop(v, "Waits", Color("c0b8b0"), 22)
			"interrupt": _pop(v, "Interrupted!", Color("ffe04a"), 34, -20)
			"intercept":
				var g := views[e.src]
				_pop(g, "Interpose!", Color("ffe0a0"), 26, -20)
				g.create_tween().tween_property(g, "position", v.home + Vector2(50 * (1 if v.u.side == 0 else -1), 6), 0.1)
				await wait(0.12)
				g.create_tween().tween_property(g, "position", g.home, 0.3).set_delay(0.35)
			"counter":
				await wait(0.2)
				_pop(views[e.src], "Counter!", Color("d08aff"), 28)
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
			"death": v.die()
			"revive":
				v.u.row = e.row
				v.u.slot = e.slot
				v.place(spot(v.u), scale_of(v.u))
				v.revive()
				fx.hit("heal", v.chest(), v.home, 1, Color.WHITE)
				_pop(v, "Returned!", Color("fff0a0"), 32, -20)
	if any: await wait(0.3)

func _cut_in(u: Dictionary, s: Dictionary) -> void:
	Sound.sfx("ult")
	dark.create_tween().tween_property(dark, "color:a", 0.62, 0.15)
	var o := Control.new()
	o.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(o)
	UI.full(o)
	var col: Color = Db.TONE_COLOR[u.tone]
	var strip := ColorRect.new()
	strip.color = Color(col.darkened(0.55), 0.92)
	strip.size = Vector2(size.x + 200, 250)
	strip.position = Vector2(-100, size.y * 0.5 - 125)
	strip.clip_contents = true
	strip.mouse_filter = MOUSE_FILTER_IGNORE
	strip.pivot_offset = strip.size / 2
	strip.scale.y = 0.02
	o.add_child(strip)
	for i in 14:
		var b := UI.pic("fx/beam", Vector2(randf_range(300, 800), randf_range(4, 14)))
		b.stretch_mode = TextureRect.STRETCH_SCALE
		b.modulate = Color(col.lightened(0.4), 0.6)
		b.position = Vector2(randf_range(0, size.x), randf_range(0, 240))
		strip.add_child(b)
		b.create_tween().tween_property(b, "position:x", b.position.x - 900, 1.0)
	var has_art := ResourceLoader.exists("res://assets/units/%s_full.webp" % u.id)
	var art := UI.pic("units/%s_%s" % [u.id, "full" if has_art else "face"], Vector2(1000, 1000) if has_art else Vector2(330, 330))
	# Tall weapons push heads down in the portraits, so centre each face in the strip.
	var y: float = 110.0 - 1000.0 * float(FACE_Y.get(u.id, 0.13)) if has_art else -40.0
	art.position = Vector2(-500, y)
	strip.add_child(art)
	var n := UI.label(s.name, 62, Color("fff4cc"), true, 18)
	n.position = Vector2(size.x, size.y * 0.5 - 40)
	o.add_child(n)
	var t := o.create_tween()
	t.tween_property(strip, "scale:y", 1.0, 0.12)
	t.parallel().tween_property(art, "position:x", 60.0 if has_art else 260.0, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.parallel().tween_property(n, "position:x", size.x * 0.52, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_interval(0.55)
	t.tween_property(o, "modulate:a", 0.0, 0.14)
	t.tween_callback(o.queue_free)
	await wait(0.88)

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
	var z := world.scale.x
	world.position = Vector2(size.x / 2, size.y - 720 * z) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake

# ---------------- results ----------------
func _finish() -> void:
	over = true
	skipping = false
	Engine.time_scale = 1.0
	ui.visible = false
	dark.color.a = 0.0
	var res := BattleResultManager.build(core, int(run.par))
	var won: bool = res.outcome == "win"
	var all: Array = args.get("results", []) + [res]
	await wait(0.4)
	for v in views:
		if not v.dead and v.u.side == (0 if won else 1): v.sprite.play("victory", 6.0, false)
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
	v.add_child(UI.center(UI.label("Wave %d cleared" % (index + 1) if run.mode == "survival" else "Fight %d of %d won" % [index + 1, run.fights.size()], 38, UI.GOLD, true)))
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
	v.add_child(UI.center(UI.label("Everyone recovers %d%% health" % int(run.recover * 100), 20, UI.GOOD)))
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
	if run.mode == "survival": title = "Reached wave %d" % (index + 1)
	var top := UI.hbox(24)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(UI.label(title, 48, Color("ffe08a") if won else Color("c8b0c0"), true, 12))
	if r.outcome == "win":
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
	if not pay.is_empty():
		var w := UI.hbox(14)
		w.alignment = BoxContainer.ALIGNMENT_CENTER
		if run.mode == "training": w.add_child(UI.label("Training only: no rewards", 19, UI.DIM))
		else: w.add_child(UI.label("+%d coins" % pay.coins, 24, UI.GOLD))
		for it in pay.items:
			w.add_child(UI.item_icon(it, 56))
			w.add_child(UI.label(Game.item_name(it), 20, UI.item_color(it)))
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
	b.add_child(UI.button("Formation", func(): Nav.go("ui/team", {"run": run} if run.mode != "survival" else {}), "dark"))
	b.add_child(UI.button("Continue", _leave) if won else UI.button("Try Again", func(): Nav.go("battle/battle", {"run": run})))
	v.add_child(b)
	Nav.open(o)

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
