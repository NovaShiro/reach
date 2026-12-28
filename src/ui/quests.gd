extends Place
## Suzune's ledger lies open on her desk: the list on the left page, the chosen entry on the right one.
const PARTS := [["main", "Story"], ["side", "Errands"], ["training", "Lessons"], ["daily", "Today"], ["weekly", "This Week"]]
const INK := Color("33160e")
const FADED := Color("70503a")
const RED := Color("8c1c18")
var args := {}
var part := "main"
var id := ""
var _list: ScrollContainer

func _ready() -> void:
	Sound.music("town")
	open("places/ledger")
	var q := Quests.by_id(args.get("id", ""))
	if q.is_empty(): q = Quests.current()
	if q.is_empty(): q = Db.quests.daily[0]
	if args.has("part"): part = args.part
	else:
		part = _part(q)
		id = q.id
	_fill()

func _part(q: Dictionary) -> String: return "training" if q.kind == "mastery" else q.kind
func _all() -> Array: return Quests.all().filter(func(q): return _part(q) == part)

## A main goal that cannot be read yet is not listed; an errand is, so the player knows where it waits.
func _shown() -> Array:
	var l := _all().filter(func(q): return q.kind == "side" or Quests.claimed(q) or Quests.open(q))
	var place := func(q: Dictionary) -> int: return 0 if Quests.ready(q) else (3 if Quests.claimed(q) else (1 if Quests.open(q) else 2))
	var out := []
	for k in 4: out += l.filter(func(q): return place.call(q) == k)
	return out

func _ink(s: String, x: float, y: float, w: float, px := 18, col := INK, align := HORIZONTAL_ALIGNMENT_LEFT, fancy := false, on: Control = null) -> Label:
	var l := Kit.text(s, Vector2(x, y), Vector2(w, px * 1.5), px, col, align, INK, fancy, 0)
	(on if on else page).add_child(l)
	return l

func _fill() -> void:
	clear()
	corner([], on_back)
	var l := _shown()
	if not l.any(func(q): return q.id == id): id = l[0].id if not l.is_empty() else ""
	# the ribbons that open each part
	for i in PARTS.size():
		var on: bool = PARTS[i][0] == part
		var b := Kit.button(PARTS[i][1], Vector2(142 + i * 126, 72), Vector2(120, 46), _turn.bind(PARTS[i][0]), "red" if on else "dark", 18)
		page.add_child(b)
		if Quests.waiting(PARTS[i][0]) or (PARTS[i][0] == "training" and Quests.waiting("mastery")): b.add_child(Dot.new(Vector2(112, 6)))
	var v := UI.vbox(6)
	_list = UI.scroll(v)
	_list.position = Vector2(140, 136)
	_list.size = Vector2(626, 526)
	page.add_child(_list)
	if l.is_empty(): v.add_child(UI.para("Nothing is written here yet.", 20, FADED))
	for q in l: v.add_child(_row(q))
	if id != "": _entry(Quests.by_id(id))

func _turn(k: String) -> void:
	part = k
	id = ""
	_fill()

func _row(q: Dictionary) -> Control:
	var b := Kit.press(Vector2(606, 66), Vector2.ZERO, func(): id = q.id; _fill())
	b.set_meta("word", q.name)
	var on: bool = q.id == id
	var got := Quests.claimed(q)
	var here := Quests.open(q)
	var p := Quests.progress(q)
	b.draw.connect(func():
		b.draw_rect(Rect2(0, 0, 606, 64), Color(0.42, 0.13, 0.08, 0.26) if on else Color(0.25, 0.12, 0.06, 0.08))
		b.draw_line(Vector2(0, 64), Vector2(606, 64), Color(0.3, 0.14, 0.08, 0.35), 1.5)
		if on: b.draw_rect(Rect2(0, 0, 5, 64), RED)
		# the box beside every entry: empty, or ticked off with a brush
		b.draw_rect(Rect2(20, 20, 24, 24), INK if here else FADED, false, 2.5)
		if got or Quests.ready(q): b.draw_polyline([Vector2(22, 32), Vector2(31, 42), Vector2(52, 12)], RED, 5.0, true))
	var c := FADED if got or not here else INK
	Kit.fitted(_ink(q.name if here or got else "?", 64, 4, 380, 22, c, HORIZONTAL_ALIGNMENT_LEFT, true, b), 380)
	var small := "Done" if got else ("Win %s first" % q.after if not here else Quests.goal(q))
	Kit.fitted(_ink(small, 64, 34, 380, 16, FADED, HORIZONTAL_ALIGNMENT_LEFT, false, b), 380)
	if not got and here: _ink("Reward ready" if Quests.ready(q) else "%d of %d" % p, 440, 17, 154, 19, RED if Quests.ready(q) else INK, HORIZONTAL_ALIGNMENT_RIGHT, false, b)
	return b

func _entry(q: Dictionary) -> void:
	var x := 846.0
	var w := 600.0
	var here := Quests.open(q) or Quests.claimed(q)
	if q.has("who") and here:
		# whoever asked, pinned to the page
		var f := Panel.new()
		f.position = Vector2(x + w - 142, 74)
		f.size = Vector2(142, 142)
		f.rotation = 0.03
		f.mouse_filter = MOUSE_FILTER_IGNORE
		var s := StyleBoxFlat.new()
		s.bg_color = Color("2a1a24")
		s.border_color = Color("5c2a1c")
		s.set_border_width_all(4)
		f.add_theme_stylebox_override("panel", s)
		page.add_child(f)
		_p("units/%s_face" % q.who, 5, 5, 132, 132, f)
		_ink(Db.unit_name(q.who).get_slice(" ", 0), x + w - 142, 218, 142, 17, FADED, HORIZONTAL_ALIGNMENT_CENTER)
	var tw := w - 160.0 if q.has("who") and here else w
	_ink({"main": "Story, chapter %d" % int(q.get("ch", 1)), "side": "Errand", "training": "Lesson", "mastery": "Mastery", "daily": "Ends in %s" % Events.until_tomorrow(), "weekly": "New every Monday"}[q.kind], x, 72, tw, 17, RED)
	Kit.fitted(_ink(q.name if here else "Not yet", x, 94, tw, 34, INK, HORIZONTAL_ALIGNMENT_LEFT, true), tw)
	page.add_child(Kit.note(q.text if here else "The road to this errand opens after stage %s." % q.after, Vector2(x, 148), tw, 20, INK))
	if not here: return
	var y := 272.0
	_ink("Goal", x, y, 200, 17, RED)
	Kit.fitted(_ink(Quests.goal(q), x, y + 22, 430, 22), 430)
	var p := Quests.progress(q)
	_ink("%d of %d" % p, x + 440, y + 22, 160, 22, INK, HORIZONTAL_ALIGNMENT_RIGHT)
	var b := Bar.new(Color("a8281c"), Vector2(w, 11))
	b.position = Vector2(x, y + 58)
	b.put(1.0 if Quests.claimed(q) else float(p[0]) / p[1], true)
	page.add_child(b)
	if q.has("fight") and not Quests.claimed(q):
		_ink("Enemy Lv %d" % int(q.fight.lv), x, y + 76, 200, 17, FADED)
		var i := 0
		for f in q.fight.foes:
			var look := Kit.press(Vector2(50, 50), Vector2(x + 148 + i * 54, y + 70), Preview.foes.bind(q.fight, i))
			look.set_meta("word", "look %d" % i)
			page.add_child(look)
			var small := _p("units/%s_face" % Db.look(f[0]), 2, 2, 46, 46, look)
			small.self_modulate = Color(0.94, 0.9, 0.88)
			small.material = Db.wash(f[0])
			look.add_child(Preview.Badge.new(50))
			i += 1
	y = 410.0
	_ink("Reward", x, y, 200, 17, RED)
	_goods(q.reward, x, y + 26)
	if Quests.claimed(q):
		var st := _ink("Settled", x, 590, w, 46, Color(RED, 0.75), HORIZONTAL_ALIGNMENT_CENTER, true)
		st.pivot_offset = Vector2(w / 2, 34)
		st.rotation = -0.05
	elif Quests.ready(q): page.add_child(Kit.button("Take Reward", Vector2(x + 130, 592), Vector2(340, 70), _claim.bind(q), "red", 28))
	else:
		var why := Quests.side_block(q) if q.kind == "side" else ""
		if why != "": _ink(why, x, 560, w, 18, RED, HORIZONTAL_ALIGNMENT_CENTER)
		page.add_child(Kit.button({"side": "Begin" if why == "" else "Prepare"}.get(q.kind, "Show Me"), Vector2(x + 130, 592), Vector2(340, 70), Quests.go.bind(q), "orange", 28))

## Rewards in two tidy columns.
func _goods(r: Dictionary, x: float, y: float) -> void:
	var l := []
	if r.has("exp"): l.append(["places/exp_0", "%s EXP for everyone*" % UI.commas(int(r.exp))])
	for i in 3: if r.has("scrolls") and int(r.scrolls[i]) > 0: l.append(["places/exp_%d" % i, "%d %s%s" % [int(r.scrolls[i]), Db.quests.scrolls[i].name, "" if int(r.scrolls[i]) == 1 else "s"]])
	for k in ["gold", "coins", "dust"]: if r.has(k): l.append(["icons/ui_" + UI.MONEY_ICON[k], "%s %s" % [UI.commas(int(r[k])), UI.MONEY[k]]])
	if r.has("shards"): l.append(["icons/ui_shard", "%d shards of %s" % [int(r.shards[1]), Db.unit_name(r.shards[0]).get_slice(" ", 0)]])
	if r.has("gear"): l.append(["icons/it_shield", "1 piece of rare equipment"])
	if r.has("exp"): l[0][0] = "icons/ui_form"
	for i in l.size():
		var at := Vector2(x + (i % 2) * 304, y + i / 2 * 42)
		_p(l[i][0], at.x, at.y, 38, 38)
		Kit.fitted(_ink(l[i][1], at.x + 46, at.y + 4, 250, 19), 250)
	if r.has("exp"): _ink("* fighters outside your team receive 60%", x, y + ceilf(l.size() / 2.0) * 42 + 2, 600, 15, FADED)

func _claim(q: Dictionary) -> void:
	var got := Quests.claim(q)
	if got.is_empty(): return
	Sound.sfx("level" if got.ups > 0 else "buff")
	var s := "Reward taken"
	if got.ups > 0: s += ". %d fighter%s levelled up!" % [got.ups, "" if got.ups == 1 else "s"]
	for n in got.items: s += "  You found %s." % n
	Nav.toast(s)
	var nx := Quests.current()
	if q.kind == "main" and not nx.is_empty(): id = nx.id if nx.kind == "main" else q.id
	_fill()

func on_back() -> void: Nav.go("ui/town")
