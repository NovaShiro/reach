extends Node
## Plays the real game through real taps and saves screenshots. BOT=<script name>
var out := OS.get_environment("BOT_OUT")
var n := 0
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	Save.root = "user://bot_" + OS.get_environment("BOT")
	Game.set_meta("greeted", true) # keeps the town from opening the login page during other checks
	call(OS.get_environment("BOT"))
func w(t: float) -> void: await get_tree().create_timer(t, true, false, true).timeout
func shot(name_: String) -> void:
	# Drawing is switched off between screenshots because this test machine has no GPU.
	RenderingServer.render_loop_enabled = true
	for i in 4: await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [out, name_], 0.9)
	RenderingServer.render_loop_enabled = false
func tap(p: Vector2) -> void:
	var q := get_viewport().get_screen_transform() * p
	for d in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = d
		e.position = q
		e.global_position = q
		Input.parse_input_event(e)
		await w(0.06)
func drag(from: Control, to: Control) -> void:
	var a := from.get_global_rect().get_center()
	var b := to.get_global_rect().get_center()
	var k := get_viewport().get_screen_transform()
	for i in 14:
		var e: InputEventMouse
		if i in [0, 13]:
			e = InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = i == 0
		else:
			e = InputEventMouseMotion.new()
			e.relative = k.basis_xform((b - a) / 11.0)
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if i < 13 else 0
		e.position = k * a.lerp(b, clampf((i - 1) / 11.0, 0.0, 1.0))
		e.global_position = e.position
		Input.parse_input_event(e)
		await w(0.04)
	await w(0.3)
func find(text: String, node: Node = Nav.host) -> Button:
	for c in node.find_children("*", "Button", true, false):
		if c.is_visible_in_tree() and not c.is_queued_for_deletion() and (c.text.begins_with(text) or c.get_meta("word", "") == text or c.find_children("*", "Label", true, false).any(func(k): return k.text == text)): return c
	return null
func press(text: String, node: Node = Nav.host) -> bool:
	var b := find(text, node)
	if b == null:
		print("BOT FAIL no button: ", text)
		return false
	await tap(b.get_global_rect().get_center())
	await w(0.55)
	return true
func hold(text: String, pic: String) -> void:
	var b := find(text)
	if b == null: print("BOT FAIL nothing to hold: ", text); return
	var q := get_viewport().get_screen_transform() * b.get_global_rect().get_center()
	for d in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if d else 0
		e.pressed = d
		e.position = q
		e.global_position = q
		Input.parse_input_event(e)
		await w(0.6)
		if d: await shot(pic)
		check("details %s for %s" % ["open" if d else "close", text], (b._tip != null) == d)
func skip_talk() -> void:
	while not Nav.overlays.is_empty() and Nav.overlays.back() is Dialogue: await press("Skip")
func wipe() -> void:
	for i in 3: Save.erase(i)
func grow(lv: int) -> void:
	for h in ["daigo", "shiori", "akane", "rin"]: Game.add_hero(h)
	for h in Game.s.heroes: Game.s.heroes[h].lv = lv
	Game.s.coins = 5000
	for st in Db.stages: Game.s.seen[st.id + "pre"] = true; Game.s.seen[st.id + "post"] = true
	for i in 7: Game.s.cleared[Db.stages[i].id] = 3
	for i in 9: Game.add_item(Db.items.bases.keys()[i], i % 4, lv)
	Game.recommend()
func check(what: String, good: bool) -> void: print("ok   " if good else "FAIL ", what)
func menus() -> void:
	wipe()
	await w(1.0)
	await Nav.go("ui/title") # drawn again, now that old saves are gone
	await w(0.5)
	await press("New Game")
	await press("Start")
	await w(0.7)
	await press("Skip")
	await w(0.6)
	grow(10)
	Game.add_hero("goro")
	await Nav.go("ui/town")
	await w(0.7)
	await shot("04_town")
	var t0: Vector2 = Nav.screen.hero.position
	await tap(Vector2(300, 520))
	await w(0.8)
	check("walks", t0.distance_to(Nav.screen.hero.position) > 50)
	await press("Formation")
	await w(0.3)
	await shot("06_team")
	var tm: Control = Nav.screen
	var free: String = tm.roster().filter(func(h): return not Game.in_team(h))[0]
	var place: Control = tm.slots[Vector2i(1, 0)]
	await drag(tm.cards[free].b, place)
	check("dragging puts a fighter in", Game.at(1, 0) == free)
	await drag(tm.slots[Vector2i(1, 0)], tm.slots[Vector2i(0, 1)])
	check("dragging swaps places", Game.at(0, 1) == free)
	await drag(tm.slots[Vector2i(0, 1)], tm._grid)
	check("dragging back takes out", not Game.in_team(free))
	await tap(tm.cards[free].b.get_global_rect().get_center())
	await w(0.3)
	await shot("06b_pick")
	await press("Put In", Nav.overlays.back())
	check("the card puts in too", Game.in_team(free))
	await press("?")
	await shot("06b_help")
	await press("Close", Nav.overlays.back())
	await press("Teamwork")
	await shot("06b_teamwork")
	await press("Close", Nav.overlays.back())
	await press("Recommended")
	check("recommended fills six", Game.s.team.size() == 6 and Game.in_team("toma"))
	await press("close")
	get_tree().quit()
func menus2() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(10)
	for x in Db.stages.slice(0, 14): Game.s.cleared[x.id] = 3
	for i in 6: Game.add_set_item("wayfarer", 5)
	Game.s.gold = 12000
	await Nav.go("ui/town")
	await w(0.6)
	await press("Recruit")
	await press("LR")
	await press("Call ")
	await press("Yes")
	await w(0.4)
	check("an LR is called", Game.s.heroes.keys().any(func(h): return int(Db.heroes[h].rarity) == 5) and int(Game.s.gold) == 0)
	await skip_talk()
	await press("Open Fighter")
	await w(0.5)
	await shot("06e_god")
	await Nav.go("ui/town")
	await press("Fighters")
	await press("Equip Best")
	check("gear on", not Game.s.heroes[Nav.screen.id].gear.is_empty())
	await w(1.0)
	await shot("07_fighter")
	await press("Weapon")
	await shot("07b_bag")
	var up0: int = Game.s.coins
	await press("Enhance")
	check("enhance spends", int(Game.s.coins) < up0)
	await Nav.go("ui/town")
	await w(0.5)
	await shot("07c_town")
	print("BOT at ", Nav.name_now, " ", find("Adventure").get_global_rect(), " ", Nav.overlays.size())
	await press("Adventure")
	await w(0.4)
	print("BOT now ", Nav.name_now)
	await press("Show Elite")
	check("elite view", Nav.screen.elite)
	await press("close")
	await press("Trials")
	await press("The Ledger Vault")
	await press("Enter")
	check("dungeon opens formation", Nav.name_now == "ui/team" and Nav.screen.args.run.mode == "dungeon")
	Nav.back()
	await w(0.6)
	check("back returns to trials", Nav.name_now == "ui/trials")
	await press("close")
	await press("fold tabs")
	await w(0.5)
	check("tabs fold away", not Nav.screen.tabs.visible and not Game.setting("tabs"))
	await shot("07d_folded")
	await Nav.go("ui/town")
	await w(0.2)
	check("and stay folded", not Nav.screen.tabs.visible)
	await press("fold tabs")
	await w(0.5)
	check("and come back", Nav.screen.tabs.visible)
	for x in ["Events", "Recruit", "Shop", "Blades", "Pets"]:
		await press(x)
		await w(0.3)
		check("opens " + x, Nav.name_now != "ui/town")
		await Nav.go("ui/town")
		await w(0.2)
	print("BOT DONE")
	get_tree().quit()
func over() -> bool: return Nav.screen.get("over") == true
func until_result() -> void:
	var t := 0.0
	while not (over() and not Nav.overlays.is_empty()) and t < 60: await w(0.2); t += 0.2
	await w(0.4)
func battle() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	await Nav.go("battle/battle", {"run": Game.story_run("1-1"), "seed": 5})
	while Nav.overlays.is_empty(): await w(0.1)
	await w(0.4)
	await skip_talk()
	await w(2.2)
	await shot("11_auto")
	Nav.back()
	await w(0.4)
	check("back pauses", get_tree().paused)
	await press("Resume")
	check("resumes", not get_tree().paused)
	await press("Log")
	for i in 10:
		await tap(Vector2(randf_range(200, 1000), randf_range(250, 560)))
		while not Nav.overlays.is_empty() and not over(): Nav.back()
	await press("Auto")
	check("step mode on", not Game.setting("auto"))
	var before: int = Nav.screen.turn_i
	await w(2.5)
	await tap(Vector2(700, 640))
	await w(0.8)
	await shot("12_step")
	await press("Step")
	await until_result()
	await shot("13_result")
	await press("Full Log")
	await shot("13b_log")
	Nav.back()
	await w(0.3)
	await press("Continue")
	check("story win saved", Game.s.cleared.has("1-1") and Save.read(0).cleared.size() == 1)
	check("the next stage is chosen after a win", Nav.name_now == "ui/map" and Nav.screen.sel == "1-2" and find("Fight") != null)
	await shot("13c_next")
	# Same seed watched at speed 3 and skipped must agree.
	var ends := []
	for skip in [false, true]:
		Game.set_setting("speed", 3)
		await Nav.go("battle/battle", {"run": Game.training_run(1, 1), "seed": 77})
		await w(0.6)
		if skip: await press("Skip")
		await until_result()
		ends.append(Nav.screen.views.map(func(v): return int(v.state.hp)))
	check("skipping shows the same ending", ends[0] == ends[1])
	get_tree().quit()
func trials() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(18)
	Game.set_setting("speed", 3)
	await Nav.go("battle/battle", {"run": Game.dungeon_run("grove")})
	for i in 4:
		await w(0.8)
		check("dungeon fight %d" % (i + 1), Nav.screen.index == i)
		if i == 2: await shot("30_hold")
		await press("Skip")
		await until_result()
		if i == 0: await shot("31_between")
		if i < 3 and not await press("Next Fight"): break
	await shot("32_dungeon_end")
	check("dungeon recorded", Game.s.dungeon.has("grove"))
	await Nav.go("battle/battle", {"run": Game.survival_run()})
	for i in 2:
		await w(0.8)
		await press("Skip")
		await until_result()
		if i == 0: await press("Next Fight")
	await press("Stop Here")
	await shot("33_survival")
	check("best wave kept", int(Game.s.best_wave) == 2)
	Game.s.team = [{"id": "suzune", "col": 0, "lane": 1}]
	await Nav.go("battle/battle", {"run": Game.story_run("1-20")})
	await w(0.8)
	await press("Skip")
	await until_result()
	await shot("34_defeat")
	await press("Try Again")
	check("retry works", Nav.name_now == "battle/battle")
	get_tree().quit()
func boss() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(13)
	for h in Game.s.heroes: Game.best_gear(h)
	await Nav.go("battle/battle", {"run": Game.story_run(OS.get_environment("STAGE")), "seed": 5})
	for i in 14:
		await w(1.7)
		if over(): break
		await shot("2%s_%02d" % [OS.get_environment("STAGE"), i])
	await press("Skip")
	await until_result()
	await shot("2%s_end" % OS.get_environment("STAGE"))
	get_tree().quit()
## A real fight, from the moment the Forged Dragon fires: the beam must hurt while it burns, and end where the rules say.
func beam() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(60)
	var st: Dictionary = Db.stages.filter(func(x): return x.foes.any(func(k): return k[0] == "forgedragon"))[0]
	await Nav.go("battle/battle", {"run": Game.story_run(st.id), "seed": 5, "demo": true})
	var b: Control = Nav.screen
	while not Nav.overlays.is_empty(): Nav.close(Nav.overlays.back())
	var all: Array = b.core.events
	var at := -1
	for i in all.size(): if at < 0 and all[i].t == "skill" and all[i].id == "forgedragon_big": at = i
	check("the dragon fires in %s" % st.id, at > 0)
	if at < 0:
		print(all.size(), " ", b.views.size(), " ", all.filter(func(e): return e.t == "skill").map(func(e): return e.id))
		get_tree().quit()
		return
	var end := at + 1
	while end < all.size() and not all[end].t in ["round", "turn", "skill", "end", "blade", "blade_end"]: end += 1
	var part := all.slice(at, end)
	print("events ", part.map(func(e): return e.t + str(e.get("dst", "")) + ":" + str(e.get("amt", ""))))
	for e in all.slice(0, at): if e.has("s") and e.has("dst"): # everyone as they stood when it began
		b.views[e.dst].show_state(e.s, true)
		if e.t == "death": b.views[e.dst].die()
	var ours := func() -> int: return b.views.filter(func(v): return v.u.side == 0).reduce(func(m, v): return m + maxi(0, int(v.state.hp)), 0)
	var before: int = ours.call()
	b.core.events = part
	RenderingServer.render_loop_enabled = false # only the rules are looked at here
	b._run()
	var steps := {}
	var told := 0
	for i in 1500:
		await w(0.02)
		if b._actor != null and b._told > 0: steps[ours.call()] = 1
		told = maxi(told, b._told)
		if told > 0 and b._told == 0: break
	await w(0.3)
	print("health ", before, " by steps ", steps.keys(), " then ", ours.call(), ", shown during the beam: ", told, " of ", part.size() - 1)
	check("it hurts while it burns", steps.size() >= 2)
	var want := {}
	for e in part: if e.has("s") and e.has("dst"): want[e.dst] = int(e.s.hp)
	check("and everyone ends as the rules say", want.keys().all(func(k): return int(b.views[k].state.hp) == want[k]))
	get_tree().quit()
## Film strips of real moves. SHOTS: frames, at 30 per second of game time.
var raw := []
func film() -> void:
	if OS.has_environment("RAW"): # RAW=1 shows freshly drawn sheets before they have been imported
		for i in range(1, 25):
			var file := "res://assets/units/%s_sheet%s.webp" % [OS.get_environment("STAGE"), "" if i == 1 else str(i)]
			var at := ProjectSettings.globalize_path(file)
			if not FileAccess.file_exists(at): break
			var pic := ImageTexture.create_from_image(Image.load_from_file(at))
			pic.take_over_path(file)
			raw.append(pic)
	wipe()
	await get_tree().process_frame
	Game.new_game(0)
	grow(13)
	Game.s.settings.speed = 1
	var hero := OS.get_environment("STAGE")
	if Db.heroes.has(hero): Game.add_hero(hero)
	if OS.get_environment("FORM") != "": (Game.s.heroes[hero] if Game.s.heroes.has(hero) else Game.s.heroes.toma).reborn = int(OS.get_environment("FORM"))
	if Db.heroes.has(hero) and not Game.in_team(hero): # a god takes the place of whoever stands in that row
		Game.add_hero(hero)
		var row: int = FormationManager.CLASS_ROW[Db.heroes[hero]["class"]]
		for t in Game.s.team: if int(t.col) == row and not Game.in_team(hero): t.id = hero
	if OS.get_environment("TEAM") != "": # these stand in the team, in this order
		var ids := OS.get_environment("TEAM").split(",")
		for n in mini(ids.size(), Game.s.team.size()):
			Game.add_hero(ids[n])
			Game.s.team[n].id = ids[n]
	if hero == "rin": for i in Game.s.team.size(): if Game.s.team[i].id == "toma": Game.s.team[i].id = "rin"
	var beast := not Db.heroes.has(hero) and hero != "kuro"
	var run := Game.story_run("1-39" if not beast else Db.stages.filter(func(x): return x.foes.any(func(k): return k[0] == hero))[-1].id)
	if OS.get_environment("FOE") != "": run.fights = [{"foes": [[hero, 1, 1, "", 13], ["daigo", 0, 0, "", 13], ["rin", 0, 2, "", 13]], "lv": 13}] # the other side casts it
	await Nav.go("battle/battle", {"run": run, "seed": 5, "demo": true})
	var b: Control = Nav.screen
	while not Nav.overlays.is_empty(): Nav.close(Nav.overlays.back())
	b.ui.visible = true
	RenderingServer.render_loop_enabled = true
	if hero == "kuro": b._add_view(Game.combat(Game.story_run("1-6").fights[0], {}, 1).start_cards.filter(func(c): return c.id == "kuro").map(func(c): c.idx = b.views.size(); return c)[0])
	var src: UnitView = b.views.filter(func(v): return v.u.id == hero and v.u.side == (1 if beast or OS.get_environment("FOE") != "" else 0))[0]
	var foes: Array = b.views.filter(func(v): return v.u.side != src.u.side).map(func(v): return v.u.idx)
	print("film ready")
	for id in OS.get_environment("MOVES").split(","):
		var s: Dictionary = Db.skills[id]
		var tg: Array = [foes[0]] if s.target.shape in ["one", "random"] else foes.slice(0, 6)
		if OS.get_environment("ONLY") != "": tg = foes.slice(0, int(OS.get_environment("ONLY"))) # a big skill against few
		if s.target.pick == "rear": tg = [foes.reduce(func(m, i): return i if int(b.views[i].u.row) > int(b.views[m].u.row) else m, foes[0])]
		if OS.get_environment("CHAOS") != "": tg = [b.views.filter(func(v): return v.u.side == src.u.side and v != src)[0].u.idx]
		if s.target.side == "ally": tg = b.views.filter(func(v): return v.u.side == src.u.side).map(func(v): return v.u.idx).slice(0, 1 if s.target.shape == "one" else 6)
		var ev := []
		for i in tg:
			for h in (s.effects.reduce(func(m, e): return maxi(m, int(e.get("hits", 1))), 1) as int): ev.append({"t": "dmg", "src": src.u.idx, "dst": i, "amt": 412, "crit": h == 3, "s": b.views[i].state})
		if s.effects.any(func(e): return e.get("beam", false)): # everyone at once, again and again
			var n: int = s.effects[0].hits
			ev = []
			for h in n: for i in tg: ev.append({"t": "dmg", "src": src.u.idx, "dst": i, "amt": 62 + (h * 7 + i * 5) % 13, "crit": (h * 3 + i) % 7 == 0, "s": b.views[i].state})
			if OS.get_environment("DIES") != "": # one of them falls at this hit (counted from 0), and is not struck again
				var h := int(OS.get_environment("DIES"))
				var x: int = tg[1]
				var gone: Dictionary = b.views[x].state.duplicate()
				gone.hp = 0
				ev = ev.filter(func(e): return e.dst != x or ev.find(e) < (h + 1) * tg.size())
				ev.insert((h + 1) * tg.size(), {"t": "death", "src": src.u.idx, "dst": x, "s": gone})
		if s.target.shape == "again":
			tg = [foes[-1]]
			ev = [foes[-1], foes[0]].map(func(i): return {"t": "dmg", "src": src.u.idx, "dst": i, "amt": 486, "crit": false, "s": b.views[i].state})
		if OS.get_environment("CHECK") != "":
			await _stances(b, id, src, tg, ev)
			continue
		_run_move(b, {"t": "skill", "src": src.u.idx, "id": id, "targets": tg}, ev)
		var f := 0
		while f < int(OS.get_environment("FRAMES")):
			var blind := f < int(OS.get_environment("FROM")) # these are played, not drawn
			RenderingServer.render_loop_enabled = not blind
			if blind: await get_tree().process_frame
			else: await RenderingServer.frame_post_draw
			if f == 0 and OS.get_environment("REC") != "": print("REC %s %d" % [id, Engine.get_process_frames()])
			if OS.get_environment("REC") == "" and not blind: get_viewport().get_texture().get_image().save_jpg("%s/%s_%03d.jpg" % [out, id, f], 0.85)
			f += 1
	get_tree().quit()
## CHECK=1: the move is played, not drawn. Who guarded, who fell, and is everyone back in their place and breathing afterwards?
## SKIP=seconds: the Skip button is pressed then, and nothing may be left lying about.
func _stances(b: Control, id: String, src: UnitView, tg: Array, ev: Array) -> void:
	RenderingServer.render_loop_enabled = false
	var seen := {}
	var had := [b.back, b.ground, b.fx].reduce(func(m, h): return m + h.get_children(), []) as Array
	var over := [false]
	var go := func():
		await _run_move(b, {"t": "skill", "src": src.u.idx, "id": id, "targets": tg}, ev)
		over[0] = true
	go.call()
	var rest := 0
	var n := 0
	while rest < 75 and n < 900:
		await get_tree().process_frame
		n += 1
		if OS.get_environment("SKIP") != "" and n == int(float(OS.get_environment("SKIP")) * 30): b._skip()
		if over[0]: rest += 1
		for i in tg:
			var x: UnitView = b.views[i]
			seen[x.sprite.anim if x.sprite.anim in ["guard", "brace", "root", "fall"] else "-"] = 1
	var bad := []
	for x: UnitView in b.views:
		if x.dead: continue
		if x.position.distance_to(x.home) > 1.5: bad.append("%s is %s away" % [x.u.id, x.position - x.home])
		if x.thrown or x.guarding or x.pulled and x != src: bad.append(x.u.id + " never came back")
		if x.sprite.anim != "idle" and not (x == src and x.rooted()): bad.append("%s stands in %s" % [x.u.id, x.sprite.anim])
		if x.sprite.frozen > 0.0: bad.append(x.u.id + " is frozen")
		if absf(x.sprite.position.y - x.base_y) > 1.0 or absf(x.sprite.position.x) > 1.0 or absf(x.sprite.rotation) > 0.01: bad.append(x.u.id + " hangs in the air")
	if OS.get_environment("SKIP") != "":
		for h in [b.back, b.ground, b.fx]: for q in h.get_children(): if not q in had and not q.is_queued_for_deletion(): bad.append("left behind: %s %s" % [q.get_class(), q.name])
		for x: UnitView in b.views: if not x.dead and (x.sprite.flip != x.turned() or not x.sprite.modulate.is_equal_approx(x._tint())): bad.append(x.u.id + " still looks changed")
	print("STANCE %s %s %d frames: %s%s" % ["BAD" if bad else "ok", id, n, " ".join(seen.keys()), "".join(bad.map(func(q): return " | " + q))])

## The look of a new land: STAGE=background, FOE=its monster, HERO=a fighter who stands in front. Saves a few moments of a real battle.
## The new story's screens: title, chart, all four roads, the unwinnable battle and what follows it.
func chapter1() -> void:
	wipe()
	await Nav.go("ui/title")
	await w(0.6)
	await shot("c1_title")
	Game.new_game(0)
	grow(13)
	await Nav.go("ui/world")
	await w(0.6)
	await shot("c1_world")
	for i in 4:
		for x in Db.stages.slice(0, i * 10 + 9): Game.s.cleared[x.id] = 3
		await Nav.go("ui/map", {"id": "1-%d" % (i * 10 + 10)})
		await w(0.6)
		check("road %d opens" % (i + 1), Nav.screen.road == i)
		await shot("c1_road%d" % (i + 1))
	Game.s.cleared = {}
	Game.s.seen = {}
	for x in Db.stages.slice(0, 9): Game.s.cleared[x.id] = 3
	var gold := int(Game.s.gold)
	await Nav.go("battle/battle", {"run": Game.story_run("1-10"), "seed": 5})
	await w(1.5)
	await shot("c1_scene")
	while not Nav.overlays.is_empty(): Nav.close(Nav.overlays.back())
	await w(1.0)
	Nav.screen.skipping = true
	await w(3.4)
	check("the voice speaks", not Nav.overlays.is_empty() and Nav.overlays.back() is Dialogue)
	await shot("c1_fate")
	if Nav.overlays.back() is Dialogue:
		for i in 4: Nav.overlays.back()._tap(); await w(0.1)
		await w(0.8)
		await shot("c1_voice")
		Nav.close(Nav.overlays.back())
	await w(1.5)
	await shot("c1_result")
	check("300 Gold and the road goes on", int(Game.s.gold) == gold + 300 and Game.unlocked("1-11"))
	print("BOT DONE")
	get_tree().quit()

func look() -> void:
	wipe()
	await get_tree().process_frame
	Game.new_game(0)
	grow(13)
	var hero := OS.get_environment("HERO")
	if hero != "":
		Game.add_hero(hero)
		for t in Game.s.team: if int(t.col) == FormationManager.CLASS_ROW[Db.heroes[hero]["class"]] and not Game.in_team(hero): t.id = hero
	var run := Game.story_run("1-7")
	run.bg = OS.get_environment("STAGE")
	run.fights = [{"foes": [[OS.get_environment("FOE"), 1, 1, "boss", 13]], "lv": 13}]
	await Nav.go("battle/battle", {"run": run, "seed": 5, "demo": true})
	while not Nav.overlays.is_empty(): Nav.close(Nav.overlays.back())
	Nav.screen.ui.visible = true
	var b: Control = Nav.screen
	var foe: UnitView = b.views.filter(func(v): return v.u.side == 1)[0]
	await w(1.0)
	await shot("look_0")
	var own: UnitView = b.views.filter(func(v): return v.u.id == hero or hero == "" and v.u.side == 0)[0]
	for m in [[foe, "attack", 0.35], [foe, "cast", 0.45], [own, "attack", 0.45]]:
		m[0].sprite.play(m[1], 14.0)
		await w(m[2])
		await shot("look_%s_%s" % [m[0].u.id, m[1]])
		await w(0.8)
		m[0].idle()
	print("BOT DONE")
	get_tree().quit()
## Five gods in one team, from an old save, in a real battle and on the formation screen.
func gods() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(13)
	Game.s.erase("gods_gift")
	Game.save()
	Game.load_game(0)
	check("old save has every god", Game.s.heroes.size() == 16)
	Game.add_hero("gouen")
	Game.s.team = []
	for h in ["gouen", "ikazu", "hagane", "homurei", "kanenari"] if OS.get_environment("STAGE") == "a" else ["asahiko", "yorunagi", "senrei", "yumekaze", "shijima"]: Game._place(h)
	await Nav.go("ui/team")
	await w(0.6)
	await shot("40_team_" + OS.get_environment("STAGE"))
	Nav.screen.info("gouen" if OS.get_environment("STAGE") == "a" else "homurei")
	await w(0.5)
	await shot("40b_pick_" + OS.get_environment("STAGE"))
	await press("Close", Nav.overlays.back())
	await press("Recommended")
	await shot("40c_rec_" + OS.get_environment("STAGE"))
	await Nav.go("battle/battle", {"run": Game.story_run("1-7"), "seed": 5})
	for i in 9:
		await w(1.3)
		if over(): break
		await shot("41_%s_%02d" % [OS.get_environment("STAGE"), i])
	await press("Skip")
	await until_result()
	await shot("42_end_" + OS.get_environment("STAGE"))
	get_tree().quit()
func _run_move(b: Control, e: Dictionary, ev: Array) -> void:
	b._told = 0
	b._ahead = ev
	await b._begin_action(e)
	await b._play(ev.slice(b._told))
	b._told = 0
	b._ahead = []
	await b._end_action()
## Shop, Trial Tower and Survival. STAGE=a menus, b tower fight against fighters, c a survival run with a fallen fighter.
func climb() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(14)
	var part := OS.get_environment("STAGE")
	if part == "a":
		Game.s.marks = 100
		await Nav.go("ui/town")
		await w(0.5)
		await shot("50_town")
		Game.s.gold = 5000
		Game.s.dust = 60
		Game.s.tokens = 10
		await press("Shop")
		await shot("51_shop")
		await press("close")
		Game.s.shards = {"pim": 10}
		await press("Recruit")
		Nav.screen.id = "pim"
		Nav.screen.rank = 1
		Nav.screen._fill()
		await w(0.3)
		await press("Recruit Pim")
		await press("Yes")
		await w(0.4)
		await skip_talk()
		check("recruited", Game.s.heroes.has("pim"))
		await shot("52_recruit")
		await press("LR")
		await shot("53_recruit_lr")
		await press("close")
		await press("Events")
		await press("Claim")
		check("claimed", int(Game.s.gold) == 5100)
	elif part == "m":
		Game.s.gold = 9000
		await Nav.go("ui/events")
		await w(0.5)
		for i in 60:
			if Events.hot()[0] in Events.offers().map(func(o): return o.get("god", "")): break
			Events.market().extra = int(Events.market().extra) + 1
		await press("Black Market")
		await w(0.6)
		await shot("65_market")
		var gold := int(Game.s.gold)
		await tap(Nav.screen.body.get_node("card6").get_global_rect().get_center())
		await w(0.4)
		await press("Pay", Nav.overlays.back())
		check("bought at the market", int(Game.s.gold) < gold and int(Events.market().points) == gold - int(Game.s.gold))
		await w(0.3)
		await shot("65_bought")
		await press("Point Shelf")
		await shot("65_shelf")
		await press("Buy Items")
		await w(0.4)
		await shot("65_market2")
		Events.shift = 86400 * 8
		await Nav.go("ui/market")
		await w(0.5)
		await shot("65_shut")
		await tap(Nav.screen.stage.get_global_transform() * Vector2(986, 86))
		await w(0.6)
		check("back from the market", Nav.name_now == "ui/events")
	elif part == "e":
		await Nav.go("ui/trials")
		await w(0.4)
		await shot("54_trials")
		Game.s.tower = 23
		await press("Trial Tower")
		await press("Open Tower")
		await shot("55_tower")
		await press("Prepare")
		await shot("56_prepare")
		for h in Db.heroes: Game.add_hero(h)
		await Nav.go("ui/fighter", {"id": "kagari"})
		await w(0.6)
		await shot("57_fighter")
		await hold(Db.skills.kagari_u.name, "57b_hold")
		await hold(Db.passives.kagari_p.name, "57c_passive")
		await Nav.go("ui/recruit")
		await w(0.4)
		await hold(Db.passives[Db.heroes[Nav.screen.id].passives[0]].name, "57d_recruit")
	elif part == "d":
		await w(1.0)
		await Nav.go("ui/events", {"tab": "boss"})
		await w(0.6)
		await tap(Nav.screen.find_children("*", "Button", true, false).filter(func(q): return str(q.get_meta("word", "")).begins_with("Prepare"))[0].get_global_rect().get_center())
		await w(0.6)
		await shot("61_prepare")
		var had := int(Game.s.gold)
		await press("Fight")
		await w(3.0)
		await shot("61_boss")
		await press("Skip")
		await until_result()
		await shot("61_end")
		check("boss paid", int(Game.s.gold) == had + 20 and int(Game.s.tokens) > 0 and Events.boss_tries() == 2)
		await press("Continue")
		check("back at the events", Nav.screen.scene_file_path.contains("events") or Nav.screen.get_script().resource_path.contains("events"))
		Game.s.dust = 60
		await Nav.go("ui/fighter", {"id": "toma"})
		await w(0.6)
		await press("Raise")
		await press("Raise", Nav.overlays.back())
		check("star", Events.stars("toma") == 1)
		await shot("62_star")
	elif part == "b":
		for h in ["pim", "kagari", "tamaki", "amane", "jinpei"]: Game.add_hero(h)
		Game.s.team = []
		for h in ["pim", "kagari", "tamaki", "amane", "jinpei"]: Game._place(h)
		for h in Game.s.heroes: Game.s.heroes[h].lv = 20
		await Nav.go("battle/battle", {"run": Game.tower_run(24), "seed": 3})
		for i in 9:
			await w(1.2)
			if over(): break
			await shot("58_%02d" % i)
	else:
		var carry := {}
		for t in Game.s.team: carry[t.id] = {"hp": 0.0 if carry.is_empty() else 0.6, "energy": 50}
		await Nav.go("battle/battle", {"run": Game.survival_run(), "index": 6, "carry": carry, "seed": 3, "results": []})
		await w(0.8)
		check("the fallen stay down", Nav.screen.views[0].dead and not Nav.screen.views[0].visible)
		await shot("59_surv")
		await press("Skip")
		await until_result()
		await shot("59_surv_end")
	get_tree().quit()
## Films a spirit blade in a real battle, frame by frame at exact speed. STAGE=<blade id> FRAMES=<count>
func spirit() -> void:
	wipe()
	await get_tree().process_frame
	Game.new_game(0)
	grow(30)
	Game.s.settings.speed = 1
	Spirits.own()
	var id := OS.get_environment("STAGE")
	Game.s.blades[id] = {"lv": 10, "pct": 100}
	Game.s.blade = id
	var run := Game.story_run("1-20")
	if OS.get_environment("MANY") != "": run = {"mode": "training", "id": "", "name": "", "bg": "courtyard", "music": "battle", "lv": 30, "fights": [{"lv": 30, "foes": [["cairn", 2, 1], ["blade", 1, 0], ["emberling", 1, 2], ["chanter", 0, 0], ["hushling", 0, 2]]}]}.merged(run)
	await Nav.go("battle/battle", {"run": run, "seed": 5})
	RenderingServer.render_loop_enabled = true
	for f in int(OS.get_environment("FRAMES")):
		await RenderingServer.frame_post_draw
		if f < int(OS.get_environment("FROM")): continue
		get_viewport().get_texture().get_image().save_jpg("%s/%s_%03d.jpg" % [out, id, f], 0.88)
	get_tree().quit()
## The Blade Hall through real taps, then a full battle with a blade and its results.
func blades() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(30)
	Nav.go("ui/town")
	await w(1.0)
	await press("Blades")
	await w(2.6)
	await shot("blades_first")
	await press("Yatsukage")
	await w(2.4)
	await shot("blades_locked")
	check("a sleeping blade cannot be carried", find("Carry This Blade") == null)
	Game.s.blades["mizuhane"] = {"lv": 4, "pct": 34}
	Nav.screen.fill()
	await press("Mizuhane")
	await w(2.4)
	await press("Carry This Blade")
	check("blade carried", Game.s.blade == "mizuhane")
	await w(2.4)
	await shot("blades_carried")
	Nav.go("ui/team")
	await w(1.0)
	await shot("blades_team")
	Nav.go("battle/battle", {"run": Game.story_run("1-3"), "seed": 5})
	await w(1.0)
	while Nav.screen.get("over") != true: await w(0.5)
	await w(3.0)
	await shot("blades_result")
	check("stories do not teach the blade", int(Game.s.blades.mizuhane.pct) == 34)
	get_tree().quit()

## A form not reached yet, tried in practice from the reincarnation page: nothing may change.
func tryform() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(20)
	var was := JSON.stringify([Game.s.heroes, Game.s.team, Game.s.coins, Game.s.wins])
	await Nav.go("ui/rebirth", {"id": "toma"})
	await w(0.6)
	await shot("80_page")
	var tries: Array = Nav.host.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and (b.text == "Try it" or b.get_meta("word", "") == "Try it" or b.find_children("*", "Label", true, false).any(func(k): return k.text == "Try it")))
	check("two forms to try", tries.size() == 2)
	await tap(tries.back().get_global_rect().get_center())
	await w(1.0)
	check("the last form fights", Nav.screen.views.any(func(v): return v.u.id == "toma" and v.u.side == 0 and v.u.look == "toma_3"))
	for i in 6:
		await shot("81_fight_%d" % i)
		await w(1.0)
	await press("Skip")
	await until_result()
	await w(1.0)
	await shot("82_result")
	check("nothing changed", JSON.stringify([Game.s.heroes, Game.s.team, Game.s.coins, Game.s.wins]) == was)
	if find("Continue"):
		await press("Continue")
		await w(0.6)
		check("back on the page", find("Try it") != null)
	print("BOT DONE")
	get_tree().quit()

## Reincarnation through real taps: from level 60 to the last form, then the whole team in lightning.
func rebirth() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(60)
	Game.s.coins = 400000
	await Nav.go("ui/fighter", {"id": "toma"})
	await w(0.5)
	await shot("60_fighter")
	await press("Reincarnation")
	await w(0.6)
	await shot("61_page")
	for k in 2:
		await press("Reincarnate")
		await press("Reincarnate", Nav.overlays.back())
		for i in 5:
			await w(0.8)
			await shot("62_%d_%d" % [k, i])
		await press("Continue")
		check("form %d" % (k + 1), Game.reborn("toma") == k + 1)
		await w(0.3)
		await shot("63_after_%d" % k)
		Game.s.heroes.toma.lv = 100
		Nav.screen._fill()
	await press("close")
	await w(0.5)
	await shot("64_fighter")
	await Nav.go("ui/team")
	await w(0.5)
	await shot("65_team")
	await Nav.go("battle/battle", {"run": Game.story_run("1-7"), "seed": 5})
	for i in 7:
		await w(0.9)
		if over(): break
		await shot("66_fight_%d" % i)
	await press("Skip")
	await until_result()
	await shot("67_end")
	get_tree().quit()
func gear() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(30)
	for sl in Db.gear.slots: if sl != "boots": Game.add_set_item("sun" if sl != "helm" else "warlord", 30, sl)
	Game.add_set_item("titan", 30, "boots")
	Game.add_set_item("tide", 30, "weapon")
	await Nav.go("ui/fighter", {"id": "toma"})
	await w(0.5)
	await shot("70_empty")
	await press("Equip Best")
	await w(0.5)
	await shot("71_worn")
	check("six worn", Game.s.heroes.toma.gear.size() == 6)
	await press("Weapon")
	await w(0.5)
	await shot("72_bag")
	await press("Close")
	await Nav.go("ui/town")
	await w(0.5)
	await shot("73_town")
	await press("Pets")
	await w(0.5)
	await shot("74_none")
	for id in ["cinderpup", "seraphel", "terragor", "marisel", "umbraxis", "murk", "tempyrion"]: Spirits.add_pet(id)
	Game.s.pets.seraphel.lv = 20
	Nav.screen.pick = "seraphel"
	Nav.screen.fill()
	await press("Lead")
	check("leader", Game.s.pet_team[0] == "seraphel")
	await press("path 1")
	await press("Evolve", Nav.overlays.back())
	check("evolved", int(Game.s.pets.seraphel.evo) == 1)
	await w(0.4)
	await shot("75_lead")
	await press("circle Terragor, the World Tortoise")
	await press("Train")
	check("training", Spirits.training() == "terragor")
	await w(0.4)
	await shot("76_train")
	Game.s.pets.terragor.until = Events.now() - 1
	Nav.screen.fill()
	await press("Collect +2")
	check("grew", int(Game.s.pets.terragor.lv) == 3)
	await press("Rest")
	check("rests", not "terragor" in Game.s.pet_team)
	await w(0.3)
	await shot("77_rest")
	await press("close")
	await w(0.5)
	check("back in town", Nav.screen.scene_file_path.contains("town") or Nav.screen.get_script().resource_path.contains("town"))
	get_tree().quit()
func pages() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(30)
	Game.s.gold = 2600
	Game.s.login_n = 9
	Game.s.funds = {"sprout": 13}
	await Nav.go("ui/events", {"tab": "login"})
	await w(0.5)
	await shot("80_login")
	await press("Claim")
	check("claimed", not Events.can_claim() and int(Game.s.login_n) == 10)
	await w(0.3)
	await shot("81_claimed")
	await press("Growth Funds")
	await w(0.3)
	await shot("82_fund")
	await press("Branch Fund")
	await press("Pay", Nav.overlays.back())
	check("fund bought", int(Game.s.funds.get("branch", 0)) == 20)
	await press("Money Tree")
	for k in [0, 4, 9, 15]:
		Game.s.tree = {"week": Events.week(), "n": k, "taken": 0}
		Nav.screen.fill()
		await w(0.2)
		await shot("83_tree_%02d" % k)
	await press("Pick 300 Gold")
	check("picked", int(Events.tree().taken) == 15)
	await press("Daily Forge")
	await w(0.3)
	await shot("84_forge")
	Game.s.boss = {"day": Events.today(), "used": 1, "extra": 0, "best": 48211, "paid": true, "share": 0.38}
	Game.s.tokens = 14
	await press("Boss of the Day")
	await w(0.3)
	await shot("85_boss")
	await press("swap 1") # opens what it is, with the swap button in it
	await shot("85b_swap")
	await press("Swap", Nav.overlays.back())
	check("swapped", int(Game.s.tokens) == 4)
	Game.s.featured = {"week": Events.week(), "n": 4}
	await press("Featured Week")
	await w(0.3)
	await shot("86_featured")
	await press("Prepare")
	await w(0.3)
	check("prepare opens formation", Nav.name_now == "ui/team")
	get_tree().quit()
func places() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(30)
	Game.s.gold = 6400
	Game.s.marks = 100
	await Nav.go("ui/town")
	await w(0.6)
	await shot("90_town")
	await press("Shop")
	await w(0.4)
	await shot("91_shop")
	var c := int(Game.s.coins)
	await press("Coin pouch")
	await press("Pay", Nav.overlays.back())
	check("bought", int(Game.s.coins) == c + 2000 and int(Game.s.marks) == 80)
	await press("Recruit Fighters")
	await w(0.4)
	await shot("92_recruit")
	await press("LR")
	await w(0.4)
	await shot("93_lr")
	await press("Call ")
	await press("Yes")
	await w(0.4)
	check("called", int(Game.s.gold) == 400)
	await skip_talk()
	await w(0.4)
	await shot("94_called")
	await press("close")
	await w(0.4)
	check("town", Nav.name_now == "ui/town")
	get_tree().quit()

func _contest() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(40)
	for x in Db.stages: Game.s.cleared[x.id] = 3
	Game.s.gold = 900
	Game.set_setting("speed", 3)

func arena() -> void:
	await _contest()
	await Nav.go("ui/trials")
	await w(0.4)
	await shot("a0_trials")
	for x in ["Trial Tower", "Survival", "Training Yard", "The Ledger Vault", "The Listening Grove"]:
		await press(x)
		await w(0.2)
	await shot("a1_grove")
	await press("Arena")
	await shot("a2_arena_info")
	await press("Open Arena")
	await w(0.4)
	await shot("a3_arena")
	await press("Challenge")
	await w(0.5)
	await shot("a4_team")
	await press("Fight")
	await w(1.0)
	await press("Skip")
	await until_result()
	await shot("a5_result")
	check("climbed", Contests.rank() < 201 and Contests.tries() == 4)
	await press("Continue")
	await w(0.5)
	print("BOT DONE")

func arena2() -> void:
	await _contest()
	await Nav.go("ui/arena")
	await w(0.4)
	Game.s.arena.merge({"rank": 36, "best": 40, "used": 5}, true)
	Nav.screen.fill()
	await shot("a6_arena36")
	await press("Collect pay: 30 Gold")
	check("paid", Contests.can_wage() == false)
	await press("One more: 30 Gold")
	check("extra match", Contests.tries() == 1)
	Game.s.arena.merge({"rank": 3, "best": 3}, true)
	Nav.screen.fill()
	await shot("a7_arena3")
	Game.s.arena.rank = 1
	Nav.screen.fill()
	await shot("a8_arena1")
	Game.s.tower = 8
	await Nav.go("ui/tower")
	await w(0.4)
	await shot("a9_tower")
	await press("▲")
	await press("floor14")
	await shot("b0_tower")
	print("BOT DONE")

func maze() -> void:
	await _contest()
	await Nav.go("ui/events", {"tab": "login"})
	await press("Moon Maze")
	await w(0.5)
	await shot("b1_maze")
	# walk to the gate, fighting what is in the way
	var fought := false
	for n_ in 24:
		var m := Contests.maze()
		if m.out: break
		if int(m.moves) < 2: m.moves = 9
		var a := int(m.at)
		var to := a - 9 if a / 9 > 1 else a + 1
		await press("sq%d" % to)
		if int(Contests.maze().at) != to and Nav.screen is not Place:
			await w(0.4)
		if Nav.screen.get_script().resource_path.ends_with("team.gd"):
			if not fought: await shot("b2_maze_team")
			fought = true
			Game.s.heroes.toma.lv = 60
			await press("Fight")
			await w(1.0)
			await press("Skip")
			await until_result()
			if Nav.overlays.back().find_children("*", "Button", true, false).any(func(b): return b.text == "Continue"): await press("Continue")
			else:
				Game.s.maze.done.append(to)
				await Nav.go("ui/maze")
			await w(0.4)
		await w(0.2)
	await shot("b3_maze_end")
	check("maze solved", Contests.maze().out)
	print("BOT DONE")

func fest() -> void:
	await _contest()
	var part := OS.get_environment("STAGE")
	for d in [["snow", "2026-12-20"], ["bells", "2027-01-02"], ["bloom", "2027-03-22"], ["tide", "2027-07-05"], ["moon", "2027-09-25"], ["hollow", "2027-10-30"], ["none", "2027-11-20"]]:
		if (d[0] in ["snow", "bells", "bloom"]) != (part == "a"): continue
		Events.shift = 0
		Game.s.clock = 0.0
		Events.shift = int(Time.get_unix_time_from_datetime_string(d[1] + "T12:00:00") - Time.get_unix_time_from_system())
		Game.s.fest_coins = 0
		var f := Contests.festival()
		check("festival " + d[0], f.get("id", "none") == d[0])
		if not f.is_empty():
			Game.s.fest_coins = 90
			Contests._fest_day().n = {"win": 5, "hard": 1, "arena": 0, "event": 0}
			Game.s.fest.paid = ["hard"]
		await Nav.go("ui/events", {"tab": "fest"})
		await w(0.3)
		await shot("c_" + d[0])
		if d[0] == "snow":
			await press("Collect")
			check("wish paid", int(Game.s.fest_coins) == 110)
			await press("fest0")
			check("stall", int(Game.s.fest_coins) == 80 and int(Game.s.dust) > 0)
	await press("close")
	print("BOT DONE")

func road() -> void:
	await _contest()
	await Nav.go("ui/map", {"id": "1-36"})
	await w(0.4)
	await shot("d0_map")
	await press("Show Elite")
	await press("1-35")
	await shot("d1_elite")
	Game.s.cleared = {"1-1": 3, "1-2": 2}
	await Nav.go("ui/map")
	await w(0.4)
	await shot("d2_map")
	await press("Fight")
	await w(1.0)
	check("fight begins", Nav.screen.get("run") != null)
	print("BOT DONE")

func title() -> void:
	wipe()
	await Nav.go("ui/title")
	await w(0.6)
	await shot("t_title")
	print("BOT DONE")

## One scene of the preview film. STAGE=scene, recorded with --write-movie by tests/trailer.sh
func trailer() -> void:
	RenderingServer.render_loop_enabled = true
	wipe()
	Game.new_game(0)
	Game.set_setting("music", 0.0)
	Game.set_setting("speed", 1)
	Sound.apply()
	var part := OS.get_environment("STAGE")
	var cv := CanvasLayer.new()
	cv.layer = 90
	add_child(cv)
	var root_ := Control.new()
	cv.add_child(root_)
	UI.full(root_)
	root_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var words := func(txt: String, px: int, y: float, at_: float, stay: float, col := Color("ffe9c0")) -> void:
		var l := UI.label(txt, px, col, true, 14)
		root_.add_child(l)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, y)
		l.size = Vector2(1600, px * 1.6)
		l.pivot_offset = l.size / 2
		l.modulate.a = 0
		l.scale = Vector2(0.94, 0.94)
		var tw := l.create_tween()
		tw.tween_interval(at_)
		tw.tween_property(l, "modulate:a", 1.0, 0.5)
		tw.parallel().tween_property(l, "scale", Vector2.ONE, stay + 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		tw.tween_property(l, "modulate:a", 0.0, 0.4)
	var paint := func(path: String, from: float, to: float, sec: float) -> TextureRect:
		var r := UI.rect(Db.tex(path), Vector2(2000, 900), TextureRect.STRETCH_SCALE)
		root_.add_child(r)
		r.position = Vector2(-200, -90)
		r.pivot_offset = Vector2(1000, 450)
		r.scale = Vector2(from, from)
		r.create_tween().tween_property(r, "scale", Vector2(to, to), sec).set_trans(Tween.TRANS_SINE)
		return r
	match part:
		"open":
			paint.call("places/title", 1.5, 1.05, 6.5)
			words.call("Every night, one bell kept the dark asleep.", 46, 540, 0.5, 1.8)
			words.call("Tonight, it did not ring.", 54, 540, 3.6, 1.8)
			await w(3.8)
			Sound.sfx("bell", 0)
			await w(2.7)
		"town":
			grow(30)
			await Nav.go("ui/town")
			Nav.screen.goal = Vector2(1500, 560)
			await w(4.0)
		"gods":
			var ids := ["asahiko", "yorunagi", "ryusen", "homurei", "ikazu", "senrei", "hagane", "yumekaze", "shijima", "kanenari"]
			for id in ids:
				var bg := ColorRect.new()
				bg.size = Vector2(1600, 720)
				var tone: Color = Db.TONE_COLOR[Db.heroes[id].tone]
				bg.color = tone.darkened(0.82)
				root_.add_child(bg)
				var rays := UI.rect(Db.tex("places/title"), Vector2(2000, 900), TextureRect.STRETCH_SCALE)
				rays.modulate = Color(tone.lightened(0.2), 0.35)
				rays.position = Vector2(-200, -90)
				bg.add_child(rays)
				var p := UI.rect(Db.tex("units/%s_full" % id), Vector2(1000, 1000))
				p.position = Vector2(620, -110)
				p.pivot_offset = Vector2(500, 500)
				bg.add_child(p)
				p.create_tween().tween_property(p, "position:x", 560.0, 1.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT)
				var l := UI.label("LR", 40, Color("ffd060"), true, 12)
				l.position = Vector2(110, 230)
				bg.add_child(l)
				var n_ := UI.label(Db.unit_name(id), 104, Color("fff0d0"), true, 18)
				n_.position = Vector2(100, 270)
				bg.add_child(n_)
				n_.create_tween().tween_property(n_, "position:x", 124.0, 1.5)
				var q := UI.label(Db.heroes[id].title, 36, Color("ffd9b0"), true, 10)
				q.position = Vector2(110, 410)
				bg.add_child(q)
				var fl := ColorRect.new()
				fl.size = Vector2(1600, 720)
				fl.color.a = 0.4
				bg.add_child(fl)
				fl.create_tween().tween_property(fl, "color:a", 0.0, 0.22)
				Sound.sfx("slash", 0.1)
				await w(1.25)
				if id != ids.back(): bg.queue_free()
		"life":
			grow(60)
			Game.s.coins = 400000
			await Nav.go("ui/rebirth", {"id": "toma"})
			await w(0.8)
			await press("Reincarnate")
			await press("Reincarnate", Nav.overlays.back())
			await w(5.0)
		"pages":
			grow(40)
			for x in Db.stages: Game.s.cleared[x.id] = 3
			for id in Db.pets.list.keys().slice(0, 14): Spirits.add_pet(id)
			Game.s.arena.merge({"rank": 36, "best": 36}, true)
			Game.s.gold = 6400
			Game.s.tower = 57
			Events.ensure()
			var g := Gradient.new()
			g.offsets = [0.0, 0.45, 1.0]
			g.colors = [Color(0.03, 0.01, 0.06, 0.0), Color(0.03, 0.01, 0.06, 0.93), Color(0.03, 0.01, 0.06, 1.0)]
			var gt := GradientTexture2D.new()
			gt.gradient = g
			gt.fill_to = Vector2(0, 1)
			var band := UI.rect(gt, Vector2(1600, 210), TextureRect.STRETCH_SCALE)
			band.position = Vector2(0, 510)
			root_.add_child(band)
			for x in [["ui/map", {}, "A road to the bell"], ["ui/arena", {}, "200 rival teams"], ["ui/tower", {}, "100 floors"], ["ui/maze", {}, "A maze that changes"], ["ui/companions", {}, "24 companions"], ["ui/market", {}, "The Black Market"], ["ui/events", {"tab": "fest"}, "Festivals all year"]]:
				await Nav.go(x[0], x[1])
				words.call(x[2], 62, 598, 0.0, 0.75)
				await w(1.7)
		"end":
			paint.call("places/title", 1.05, 1.2, 5.0)
			for d in [["homurei", 260, 560], ["ryusen", 1340, 560], ["asahiko", 480, 640], ["hagane", 1120, 640], ["toma", 800, 700]]:
				var p := UI.rect(Db.tex("units/%s_full" % d[0]), Vector2(d[2], d[2]))
				p.position = Vector2(d[1] - d[2] / 2.0, 740 - d[2])
				if d[0] != "toma": p.modulate = Color(0.62, 0.58, 0.7)
				root_.add_child(p)
			var sh := ColorRect.new()
			sh.size = Vector2(1600, 720)
			sh.color = Color(0.02, 0.0, 0.05, 0.0)
			root_.add_child(sh)
			sh.create_tween().tween_property(sh, "color:a", 0.55, 1.4)
			words.call("BELLWARDEN", 150, 200, 0.6, 5.0)
			words.call("61 fighters.  One player.  No internet needed.", 40, 460, 1.6, 4.0)
			await w(0.7)
			Sound.sfx("bell", 0)
			await w(4.4)
		_: # a hero's great skill
			grow(40)
			Game.s.heroes.toma.lv = 40
			if not Game.in_team(part):
				Game.add_hero(part)
				var row: int = FormationManager.CLASS_ROW[Db.heroes[part]["class"]]
				for x in Game.s.team: if int(x.col) == row and not Game.in_team(part): x.id = part
			var r_ := Game.story_run("1-7")
			await Nav.go("battle/battle", {"run": r_, "seed": 5, "demo": true})
			var b: Control = Nav.screen
			while not Nav.overlays.is_empty(): Nav.close(Nav.overlays.back())
			b.ui.visible = false
			b.bars.visible = false
			var src: UnitView = b.views.filter(func(v): return v.u.id == part)[0]
			var foes: Array = b.views.filter(func(v): return v.u.side != src.u.side).map(func(v): return v.u.idx)
			var id := part + "_u"
			var ev := []
			for i in foes: ev.append({"t": "dmg", "src": src.u.idx, "dst": i, "amt": 4120 + randi() % 5000, "crit": i % 2 == 0, "s": b.views[i].state})
			print("SKILL AT %.2f" % (Engine.get_frames_drawn() / 30.0))
			await _run_move(b, {"t": "skill", "src": src.u.idx, "id": id, "targets": foes}, ev)
			await w(0.8)
	print("SCENE END %.2f" % (Engine.get_frames_drawn() / 30.0))
	get_tree().quit()

## The windows no other bot photographs.
func rest_() -> void:
	wipe()
	await w(0.4)
	Game.new_game(0)
	grow(30)
	await Nav.go("ui/town")
	Nav.open(load("res://src/ui/settings.gd").new())
	await w(0.5)
	await shot("e0_settings")
	await press("Done", Nav.overlays.back())
	Nav.open(Dialogue.new([["suzune", "The road is open. I will ring for you when you leave."]]))
	await w(1.2)
	await shot("e1_talk")
	await Nav.go("ui/blades")
	await w(0.6)
	await shot("e2_blades")
	await Nav.go("ui/events", {"tab": "market"})
	await w(0.8)
	await shot("e3_market")
	await Nav.go("ui/events", {"tab": "fest"})
	await w(0.8)
	await shot("e4_fest")
	await Nav.go("ui/tower")
	await w(0.8)
	await shot("e5_tower")
	await Nav.go("ui/title")
	await w(0.8)
	await shot("e6_title")
	await Nav.go("ui/team")
	await press("Teamwork")
	await w(0.5)
	await shot("e7_teamwork")
	print("BOT DONE")
	get_tree().quit()

## Skips in the middle of every LR skill: nothing may stay behind on the field.
func skips() -> void:
	wipe()
	await w(0.4)
	Game.new_game(0)
	grow(13)
	for x in Array(OS.get_environment("SKILLS").split(",")) if OS.get_environment("SKILLS") != "" else Legends.ALL.slice(0, 4) if OS.get_environment("STAGE") == "a" else Legends.ALL.slice(4, 7) if OS.get_environment("STAGE") == "b" else Legends.ALL.slice(7, 9) if OS.get_environment("STAGE") == "c" else ["toma_ux"] if OS.get_environment("STAGE") == "e" else ["reiha_u"] if OS.get_environment("STAGE") == "r" else ["bankoku_u"] if OS.get_environment("STAGE") == "k" else ["amakaze_u"] if OS.get_environment("STAGE") == "m" else ["hoshimi_u"] if OS.get_environment("STAGE") == "h" else Legends.ALL.slice(9, 11):
		var id: String = x.trim_suffix("_ux").trim_suffix("_u").trim_suffix("_big")
		var run := Game.story_run("1-7")
		var side := 0 if id == "toma" else 1 # his last form is the player's own
		if side == 0: Game.s.heroes.toma.reborn = 2
		else: run.fights = [{"foes": [[id, 1, 1, "", 13], ["daigo", 0, 0, "", 13], ["rin", 0, 2, "", 13]], "lv": 13}]
		await Nav.go("battle/battle", {"run": run, "seed": 5, "demo": true})
		var b: Control = Nav.screen
		await w(0.5)
		var src: UnitView = b.views.filter(func(v): return v.u.id == id and v.u.side == side)[0]
		var tg: Array = b.views.filter(func(v): return v.u.side == 1 - side).map(func(v): return v.u.idx)
		for part in [0.35, 0.9, 1.7, 2.7] if not x in ["bankoku_u", "amakaze_u", "hoshimi_u"] else [0.2, 0.7, 1.2, 1.7, 2.1, 2.6, 3.1, 3.7, 4.0, 4.3, 4.7, 5.2] if x == "hoshimi_u" else [0.9, 1.4, 1.9, 2.4, 3.1] if x == "bankoku_u" else [0.9, 1.7, 2.3, 2.7, 3.2, 3.8, 4.3]:
			b.skipping = false
			b.set_meta("done", false)
			_cast(b, src, x, tg)
			await w(part)
			var late: bool = b.get_meta("done") # the move was already over: its crater may fade as usual, but must be gone after that
			b._skip()
			var t := 0.0
			while not b.get_meta("done") and t < 6.0: await w(0.1); t += 0.1
			await w(2.0 if late else 0.15)
			var dirty := func() -> bool: return b.views.any(func(v): return not v.dead and (v.modulate.a < 0.99 or v.sprite.frozen > 0.05 or not v.sprite.visible or absf(v.sprite.rotation) > 0.05)) or b.ground.get_children().any(func(q): return not q is UnitView and not q.is_queued_for_deletion())
			var dim: bool = dirty.call()
			if dim or b.back.get_child_count() > 0: # the move may have ended by itself in the same moment as the tap: then its dust settles as always, within two seconds
				print("BOT settling %s %.1f %d " % [id, part, b.back.get_child_count()], b.views.filter(func(v): return not v.dead and (v.modulate.a < 0.99 or v.sprite.frozen > 0.05 or not v.sprite.visible or absf(v.sprite.rotation) > 0.05)).map(func(v): return [v.u.id, v.modulate.a, v.sprite.frozen, v.sprite.visible, v.sprite.rotation]), b.ground.get_children().filter(func(q): return not q is UnitView))
				await w(2.0)
				dim = dirty.call()
			var left: int = b.back.get_child_count()
			check("%s skipped at %.1f: ends, everyone visible, field clear (%d)" % [id, part, left], b.get_meta("done") and not dim and left == 0 and (Nav._mood.get_shader_parameter("mute") == null or Nav._mood.get_shader_parameter("mute") < 0.01))
	print("BOT DONE")
	get_tree().quit()

func _cast(b: Control, src: UnitView, id: String, tg: Array) -> void:
	var ev := []
	for i in tg: ev.append({"t": "dmg", "src": src.u.idx, "dst": i, "amt": 5, "crit": false, "s": b.views[i].state})
	await _run_move(b, {"t": "skill", "src": src.u.idx, "id": id, "targets": tg}, ev)
	b.set_meta("done", true)

## One LR fighter's normal attack and big skill with sound. STAGE=fighter, recorded with --write-movie; prints the first and last picture to keep.
func show_skill() -> void:
	RenderingServer.render_loop_enabled = true
	wipe()
	Game.new_game(0)
	grow(13)
	Game.set_setting("speed", 1)
	Game.set_setting("music", 0.0)
	Sound.apply()
	var hero := OS.get_environment("STAGE")
	Game.add_hero(hero)
	var row: int = FormationManager.CLASS_ROW[Db.heroes[hero]["class"]]
	for t in Game.s.team: if int(t.col) == row and not Game.in_team(hero): t.id = hero
	await Nav.go("battle/battle", {"run": Game.story_run("1-7"), "seed": 5, "demo": true})
	var b: Control = Nav.screen
	await w(1.5)
	var cv := CanvasLayer.new()
	cv.layer = 90
	add_child(cv)
	cv.add_child(Kit.text(Db.heroes[hero].name, Vector2(0, 590), Vector2(1560, 60), 46, Color("ffe9c0"), HORIZONTAL_ALIGNMENT_RIGHT, Color("14060c"), true, 12))
	cv.add_child(Kit.text(Db.skills[hero + "_u"].name, Vector2(0, 648), Vector2(1560, 36), 24, Color("d8c8b0"), HORIZONTAL_ALIGNMENT_RIGHT, Color("14060c"), false, 8))
	var src: UnitView = b.views.filter(func(v): return v.u.id == hero and v.u.side == 0)[0]
	var foes: Array = b.views.filter(func(v): return v.u.side == 1).map(func(v): return v.u.idx)
	var first := Engine.get_process_frames()
	await w(0.3)
	for id in [hero + "_1", hero + "_u"]:
		var own: bool = Db.skills[id].target.side == "ally"
		var tg := foes.slice(0, 1) if id.ends_with("_1") else foes
		if own: tg = b.views.filter(func(v): return v.u.side == 0).map(func(v): return v.u.idx)
		var ev := []
		for i in tg: ev.append({"t": "heal" if own else "dmg", "src": src.u.idx, "dst": i, "amt": 412, "crit": false, "s": b.views[i].state})
		await _run_move(b, {"t": "skill", "src": src.u.idx, "id": id, "targets": tg}, ev)
		await w(0.45)
	await w(0.5)
	print("BOT KEEP ", first, " ", Engine.get_process_frames())
	get_tree().quit()

## Chapter 2 and the ledger. STAGE=a town, map, chart, quests; b the whole way through an errand and the scrolls.
func quests() -> void:
	wipe()
	await w(0.5)
	Game.new_game(0)
	grow(11)
	for x in Db.chapter(1).stages: Game.s.cleared[x.id] = 3
	Game.s.scrolls = [8, 12, 1]
	if OS.get_environment("STAGE") == "a":
		await Nav.go("ui/town")
		await w(0.8)
		await shot("q01_town")
		check("a reward waits", Quests.ready(Quests.current()))
		await press("Quests")
		await w(0.4)
		await shot("q02_ledger")
		for i in 12: if Quests.ready(Quests.current()): await press("Take Reward")
		check("the story goals are settled in order", Quests.claimed(Quests.by_id("m1_4")) and Quests.claimed(Quests.by_id("m1_7")))
		await shot("q03_next")
		for k in ["Errands", "Lessons", "Today", "This Week"]:
			await press(k)
			await shot("q04_" + k.replace(" ", ""))
		await press("Story")
		Game.s.quests = {}
		Game.s.cleared = {}
		await Nav.go("ui/quests", {"id": "m1_1"})
		await press("Show Me")
		await w(0.6)
		check("leads to the stage", Nav.screen.sel == "1-1")
		await press("All Lands")
		await w(0.9)
		await shot("q06_chart")
		await press("land 3")
		await press("land 1")
		await w(0.4)
		check("chapter 1 opens", Nav.screen.ch == 1)
		await shot("q07_map1")
		await Nav.go("ui/map", {"ch": 1})
		await w(0.4)
		await press("tracker")
		await w(0.3)
		check("the strip opens the ledger", Nav.screen.id == "m1_1")
	else:
		var lv := int(Game.s.heroes.toma.lv)
		await Nav.go("ui/fighter", {"id": "toma"})
		await w(0.4)
		await press("EXP Scrolls")
		await shot("q10_scrolls")
		await press("Read 10")
		check("scrolls raise a level", int(Game.s.heroes.toma.lv) > lv and int(Game.s.scrolls[0]) == 0)
		await press("Close")
		await shot("q11_fighter")
		grow(24)
		for h in Game.s.heroes: Game.best_gear(h)
		await Nav.go("ui/quests", {"id": "s1_1"})
		await w(0.4)
		await shot("q12_errand")
		await press("Begin")
		await w(1.2)
		await shot("q13_talk")
		await skip_talk()
		await w(1.0)
		await press("Skip")
		while not Game.s.side.has("s1_1") and not over(): await w(0.2)
		await w(1.5)
		await skip_talk()
		await until_result()
		await shot("q14_won")
		check("the errand is done", Game.s.side.has("s1_1"))
		await press("Continue")
		await w(0.5)
		await press("Take Reward")
		check("and paid", Quests.claimed(Quests.by_id("s1_1")))
		await Nav.go("ui/quests", {"id": "s1_4"})
		await press("Prepare")
		await w(0.4)
		await shot("q15_prepare")
		var asked := Game.story_run("1-39")
		asked.fights[0].guest = {"id": "ryusen", "lv": 20}
		await Nav.go("battle/battle", {"run": asked, "seed": 5})
		await w(1.2)
		await skip_talk()
		await w(0.6)
		check("the river fights too", Nav.screen.views.any(func(v): return v.u.id == "ryusen" and v.u.side == 0))
		await shot("q16_guest")
	get_tree().quit()

## Info pages: opened by the picture, never buying by themselves, and buying still works from both places.
func info() -> void:
	wipe()
	Game.new_game(0)
	grow(20)
	Game.s.gold = 90000
	Game.s.tokens = 900
	Game.s.marks = 900
	Game.s.fest_coins = 900
	if OS.get_environment("STAGE") == "b": _info_b(); return
	if OS.get_environment("STAGE") == "c": _info_c(); return
	if OS.get_environment("STAGE") == "d": _bag(); return
	await Nav.go("ui/market")
	for i in 80:
		if Events.offers().any(func(o): return o.has("god")) and Events.offers().any(func(o): return o.has("pet")) and Events.offers().any(func(o): return o.has("set")): break
		Events.market().extra = int(Events.market().extra) + 1
	Nav.screen.fill()
	await w(0.5)
	await shot("i_market")
	var stock := Events.offers()
	for i in stock.size():
		var gold := int(Game.s.gold)
		await tap(Nav.screen.body.get_node("card%d/icon" % i).get_global_rect().get_center())
		await w(0.4)
		check("info of %s, nothing bought" % stock[i].name, Nav.overlays.size() == 1 and Nav.overlays.back() is Preview and int(Game.s.gold) == gold)
		if i < 5 or i > 7: await shot("i_card%d" % i)
		await press("close", Nav.overlays.back())
		check("closed", Nav.overlays.is_empty())
	# buying from the info page
	for i in [0, 1, 2, stock.size() - 1]:
		var gold := int(Game.s.gold)
		await tap(Nav.screen.body.get_node("card%d/icon" % i).get_global_rect().get_center())
		await w(0.4)
		await press("buy now", Nav.overlays.back())
		check("asks first", int(Game.s.gold) == gold and Nav.overlays.size() == 1)
		await press("Pay", Nav.overlays.back())
		check("bought %s from its page" % stock[i].name, int(Game.s.gold) == gold - int(stock[i].price))
	check("fighter arrived", not stock[0].has("god") or Game.s.heroes.has(stock[0].god))
	# buying from the card
	var g2 := int(Game.s.gold)
	await tap(Nav.screen.body.get_node("card4").get_global_rect().get_center() + Vector2(40, 0))
	await w(0.4)
	await press("Pay", Nav.overlays.back())
	check("bought %s from its card" % stock[4].name, int(Game.s.gold) == g2 - int(stock[4].price))
	await tap(Nav.screen.body.get_node("card0/icon").get_global_rect().get_center())
	await w(0.4)
	check("sold goods have no buy button", find("buy now", Nav.overlays.back()) == null and Nav.overlays.back() is Preview)
	await shot("i_sold")
	await press("close", Nav.overlays.back())
	await press("May visit")
	await shot("i_guest")
	await press("close", Nav.overlays.back())
	await press("Point Shelf")
	await shot("i_shelf")
	Game.s.market.points = 9999
	await tap(Nav.screen.body.get_node("card0/icon").get_global_rect().get_center())
	await w(0.4)
	await press("buy now", Nav.overlays.back())
	await press("Take", Nav.overlays.back())
	check("points spent", int(Events.market().points) == 9999 - int(Db.events.market.points[0].points))
	print("BOT DONE")

func _look(word: String, pic: String) -> void:
	await press(word)
	check(pic + " opens", not Nav.overlays.is_empty() and Nav.overlays.back() is Preview)
	await shot("i_" + pic)

func _shut() -> void: await press("close", Nav.overlays.back())

func _info_b() -> void:
	await Nav.go("ui/events", {"tab": "boss"})
	await w(0.5)
	await shot("i_bosspage")
	await _look("look boss", "boss")
	await _shut()
	await _look("Boss Info", "boss2")
	await _shut()
	await _look("info " + str(Db.events.boss.swap[0].name), "swap")
	var had := int(Game.s.tokens)
	await press("buy now", Nav.overlays.back())
	check("swapped from its page", int(Game.s.tokens) == had - int(Db.events.boss.swap[0].tokens))
	await tap(find("swap 1").get_global_rect().get_center() + Vector2(0, 40))
	await w(0.5)
	check("swapped from its card", int(Game.s.tokens) == had - int(Db.events.boss.swap[0].tokens) - int(Db.events.boss.swap[1].tokens))
	await Nav.go("ui/events", {"tab": "forge"})
	await w(0.5)
	await shot("i_forgepage")
	await _look("look 0", "forge")
	await press("foe 1", Nav.overlays.back())
	check("next enemy", Nav.overlays.back().at == 1)
	await _shut()
	await _look("info Forged piece", "piece")
	await _shut()
	await Nav.go("ui/events", {"tab": "featured"})
	await w(0.5)
	await _look("look star", "star")
	await _shut()
	await _look("look 1", "featured")
	await _shut()
	print("BOT DONE")

func _info_c() -> void:
	for i in 40:
		if not Contests.festival().is_empty(): break
		Events.shift += 86400
	await Nav.go("ui/events", {"tab": "fest"})
	await w(0.5)
	await _look("info " + str(Db.festivals.shop[4].name), "fest")
	var had := int(Game.s.fest_coins)
	await press("buy now", Nav.overlays.back())
	check("bought at the festival", int(Game.s.fest_coins) == had - int(Db.festivals.shop[4].price))
	await Nav.go("ui/shop")
	await w(0.5)
	await _look("info Smith's crate", "shop")
	had = int(Game.s.marks)
	await press("buy now", Nav.overlays.back())
	await press("Pay", Nav.overlays.back())
	check("bought at the shop", int(Game.s.marks) == had - 40)
	await Nav.go("ui/map", {"stage": "1-8"})
	await w(0.5)
	await shot("i_map")
	await _look("look 0", "mapfoe")
	await _shut()
	await Nav.go("ui/tower")
	await w(0.5)
	await _look("look 0", "tower")
	await _shut()
	await Nav.go("ui/arena")
	await w(0.5)
	await press("leader 200")
	check("team opens", not Nav.overlays.is_empty())
	await shot("i_arenateam")
	await _look("look 1", "arena")
	await _shut()
	await Nav.go("ui/team", {"run": Game.story_run("1-27", false)})
	await w(0.5)
	print("BOT DONE")

## The enemies of an errand can be looked at from the ledger.
func errand() -> void:
	wipe()
	Game.new_game(0)
	grow(20)
	for st in Db.stages: Game.s.cleared[st.id] = 3
	var q: Dictionary = Quests.all().filter(func(x): return x.has("fight") and Quests.open(x))[0]
	await Nav.go("ui/quests", {"id": q.id, "tab": q.kind})
	await w(0.5)
	await _look("look 0", "errand")
	await _shut()
	print("BOT DONE")

## The Inventory: every kind of thing is shown, and used from there.
func _bag() -> void:
	for x in ["wayfarer", "saint", "reaper", "warlord", "thornweave", "sun", "tide"]: if Db.gear.sets.has(x): for k in ["weapon", "helm", "robe", "charm"]: Game.add_set_item(x, 20, k)
	Game.s.erase("bag_seen")
	Game.s.merge({"fruit": 3, "tokens": 12, "fest_coins": 40, "scrolls": [12, 5, 3], "dust": 500, "gold": 50000, "coins": 90000, "marks": 700}, true)
	var who: String = Db.heroes.keys().filter(func(h): return int(Db.heroes[h].rarity) == 3 and not Game.s.heroes.has(h))[0]
	Game.s.shards = {who: Events.need(who) + 2}
	Spirits.add_pet(Db.pets.list.keys()[0])
	await Nav.go("ui/town")
	await w(0.8)
	Game.add_set_item("saint", 25, "boots")
	await Nav.go("ui/town")
	await w(0.8)
	await shot("b_town")
	await press("Inventory")
	await w(0.8)
	await shot("b_all")
	await press("own scroll0")
	await press("Read to a Fighter")
	await shot("b_read")
	var lv := int(Game.s.heroes.toma.lv)
	await press("read 10", Nav.overlays.back())
	await press("who suzune", Nav.overlays.back())
	check("ten scrolls read", int(Game.s.scrolls[0]) == 2)
	await press("Done", Nav.overlays.back())
	await press("own dust")
	await press("Raise a Fighter")
	await press("who toma", Nav.overlays.back())
	await press("Raise", Nav.overlays.back())
	check("raised by a star", Events.stars("toma") == 1 and int(Game.s.dust) < 500)
	await press("own fruit")
	await press("Feed a Companion")
	await press("who " + str(Db.pets.list.keys()[0]), Nav.overlays.back())
	await press("Done", Nav.overlays.back())
	check("fruit eaten", int(Game.s.fruit) == 2)
	await press("drawer shards")
	await shot("b_shards")
	await press("Recruit Now")
	check("recruited from the page", Game.s.heroes.has(who))
	await press("drawer gear")
	await shot("b_gear")
	var uid := int(Nav.screen.pick.trim_prefix("it"))
	await press("Equip" if Game.wearer(uid) == "" else "Give to...")
	await shot("b_equip")
	await press("who toma", Nav.overlays.back())
	check("worn by Toma", Game.wearer(uid) == "toma")
	await press("Enhance")
	check("enhanced", int(Game.item(uid).up) == 1)
	await shot("b_worn")
	await press("Take Off")
	check("taken off", Game.wearer(uid) == "")
	await press("place helm")
	await press("Not worn")
	await shot("b_helms")
	uid = int(Nav.screen.pick.trim_prefix("it"))
	await press("Sell item")
	await press("Sell", Nav.overlays.back())
	check("sold", Game.item(uid).is_empty())
	await press("drawer use")
	await press("own gold")
	await shot("b_use")
	await press("Black Market")
	await w(0.6)
	check("leads to the market", Nav.name_now == "ui/events")
	print("BOT DONE")

## The pages of the Omni fighters.
func omni() -> void:
	wipe()
	await w(0.4)
	Game.new_game(0)
	grow(13)
	for id in ["gouen", "reiha", "bankoku", "amakaze", "hoshimi"]: Game.add_hero(id)
	Game.s.heroes.bankoku.reborn = int(OS.get_environment("STAGE")) if OS.get_environment("STAGE") != "" else 0
	Game.s.heroes.amakaze.reborn = Game.s.heroes.bankoku.reborn
	Game.recommend()
	await Nav.go("ui/fighter", {"id": "amakaze"})
	await w(0.8)
	await shot("o1_amakaze" + OS.get_environment("STAGE"))
	await Nav.go("ui/fighter", {"id": "reiha"})
	await w(0.8)
	await shot("o1_reiha")
	await Nav.go("ui/fighter", {"id": "bankoku"})
	await w(0.8)
	await shot("o1_bankoku" + OS.get_environment("STAGE"))
	await Nav.go("ui/team")
	await press("Teamwork")
	await w(0.5)
	await shot("o2_team")
	print("BOT DONE")
	get_tree().quit()

## Every sort of battle of one chapter as it stands at the start: STAGE is the chapter.
func gallery() -> void:
	wipe()
	await get_tree().process_frame
	Game.new_game(0)
	grow(60)
	for id in ["5", "10", "15", "20", "26", "30", "36", "40"]:
		RenderingServer.render_loop_enabled = false
		var run := Game.story_run("%s-%s" % [OS.get_environment("STAGE"), id])
		run.erase("pre")
		await Nav.go("battle/battle", {"run": run, "seed": 5, "demo": true})
		while not Nav.overlays.is_empty(): Nav.close(Nav.overlays.back())
		await w(1.2)
		RenderingServer.render_loop_enabled = true
		for i in 4: await RenderingServer.frame_post_draw
		await shot("g%s_%s" % [OS.get_environment("STAGE").lpad(2, "0"), id])
	get_tree().quit()
## The maps and some talking scenes of chapters 2 to 10, and the choice at the very end. STAGE: maps, talk or end.
func pages_new() -> void:
	wipe()
	await get_tree().process_frame
	Game.new_game(0)
	grow(60)
	for st in Db.stages: Game.s.cleared[st.id] = 3
	match OS.get_environment("STAGE"):
		"maps":
			for c in range(2, 11):
				await Nav.go("ui/map", {"ch": c, "id": "%d-%d" % [c, 10 * (c % 4) + 6]})
				await w(0.7)
				await shot("map%02d" % c)
		"talk":
			var seen := {}
			for st in Db.stages:
				if int(st.chapter) < 2: continue
				for k in ["pre", "post"]:
					for line in st.get(k, []):
						if line.size() < 2 or seen.has(line[0]): continue
						seen[line[0]] = 1
						var d := Dialogue.new([line])
						Nav.open(d)
						await w(0.35)
						await shot("say_%s" % str(line[0]).validate_filename())
						Nav.close(d)
		"more":
			for id in ["kael", "draeven", "elyndra", "azrael", "vaelthar"]:
				if not Game.s.heroes.has(id): Game.add_hero(id)
				await Nav.go("ui/fighter", {"id": id})
				await w(0.6)
				await shot("m_%s" % id)
			await Nav.go("ui/rebirth", {"id": "azrael"})
			await w(0.6)
			await shot("m_z_rebirth")
			for a in ["ui/world", "ui/quests", "ui/recruit", "ui/town"]:
				await Nav.go(a)
				await w(0.7)
				await shot("m_z_%s" % a.get_file())
		var e:
			for st in Db.stages: Game.s.cleared.erase("10-40")
			var run := Game.story_run("10-40")
			run.fights[0].boost = 0.02 # only the ending is looked at
			await Nav.go("battle/battle", {"run": run, "seed": 5})
			await w(1.0)
			for i in 60: # through the talk before
				if Nav.overlays.is_empty(): break
				if Nav.overlays.back() is Dialogue: Nav.close(Nav.overlays.back())
				await w(0.2)
			await press("Skip")
			for i in 400:
				await w(0.1)
				if not Nav.overlays.is_empty():
					if Nav.overlays.back() is Choice: break
					if Nav.overlays.back() is Dialogue: Nav.close(Nav.overlays.back())
			await w(2.2)
			await shot("end_%s_choice" % e)
			await press("choice stay" if e == "end" else "choice return")
			await w(1.0)
			await shot("end_%s_a" % e)
			for i in 40:
				await w(0.3)
				if Nav.overlays.is_empty() or not Nav.overlays.back() is Dialogue: break
				(Nav.overlays.back() as Dialogue)._next()
				if i == 4: await shot("end_%s_b" % e)
			await w(2.5)
			await shot("end_%s_c" % e)
			print("BOT endings %s cleared %s" % [Game.s.get("endings", []), Game.s.cleared.has("10-40")])
	get_tree().quit()

## What each star is for, before and after the battle; and a lost battle gives none and opens nothing. On the Devourer's stage too.
func stars() -> void:
	for c in [["1-3", 13, true], ["1-20", 7, false], ["1-10", 1, false], ["1-10", 14, true]]: # stage, level of the team, is it won
		wipe()
		Game.new_game(0)
		grow(int(c[1]))
		Game.s.cleared = {}
		for x in Db.stages: if Db.stages.find(x) < Db.stages.find(Db.stage(c[0])): Game.s.cleared[x.id] = 1
		var tag := "%s_%d" % [c[0], c[1]]
		await Nav.go("ui/map", {"id": c[0]})
		await w(0.6)
		await shot("st_map_" + tag)
		var gold := int(Game.s.gold)
		var coins := int(Game.s.coins)
		await Nav.go("battle/battle", {"run": Game.story_run(c[0]), "seed": 5})
		await w(1.2)
		Nav.screen.skipping = true
		for i in 60:
			await w(0.25)
			if not Nav.overlays.is_empty() and Nav.overlays.back() is Outcome: break
		await w(1.8)
		await shot("st_end_" + tag)
		var o: Outcome = Nav.overlays.back()
		check("%s is %s" % [tag, "won" if c[2] else "lost"], (o.r.outcome == "win") == c[2])
		if c[2]: check("its stars are kept: %d %s" % [int(o.r.stars), o.r.got], int(Game.s.cleared[c[0]]) == o.r.got.count(true) and o.r.got[0])
		else: check("a loss gives nothing and opens nothing", int(o.r.stars) == 0 and not Game.s.cleared.has(c[0]) and not Game.unlocked(Db.stages[Db.stage_index(c[0]) + 1].id) and int(Game.s.gold) == gold and int(Game.s.coins) == coins)
	print("BOT DONE")
	get_tree().quit()

## The highest rarity on the pages that show rarities.
func omnirank() -> void:
	wipe()
	Game.new_game(0)
	grow(13)
	Game.add_hero("gouen")
	await Nav.go("ui/recruit")
	await w(0.8)
	await shot("om_recruit")
	for i in 4000: # a stock with an Omni in it
		Events.market().extra = i
		if Events.offers().any(func(o): return o.has("god") and int(Db.heroes[o.god].rarity) == 6): break
	var o: Dictionary = Events.offers().filter(func(q): return q.has("god"))[0]
	Game.s.gold = 20000
	await Nav.go("ui/events", {"tab": "market"})
	await w(0.6)
	await press("Black Market")
	await w(1.0)
	await shot("om_market")
	Events.buy_offer(o)
	check("an Omni is bought for 20,000", Game.s.heroes.has(o.god) and int(Game.s.gold) == 0)
	await Nav.go("ui/fighter", {"id": "gouen"})
	await w(0.8)
	await shot("om_fighter")
	print("BOT DONE")
	get_tree().quit()
