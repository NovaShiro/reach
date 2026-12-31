class_name UnitSprite
extends Node2D
## Draws one character from its pre-rendered sheet. The origin is at the feet.
## Battle sheets are packed frame by frame ("fr") and know where the blade is ("tip"), so swings leave a trail.
const SWAP := {"dash": "idle", "leap": "idle", "attack2": "attack"} # for monsters without that move
const TRAIL := 0.13 # seconds a trail lasts
var sheet: Dictionary
var tex: Texture2D
var small := false
var pages: Array[Texture2D] = [] # detailed fighters take up to four
var starts: Array = [] # the first frame of every page after the first
var field := false
var god := false # drawn from a wider sheet
var anim := ""
var flip := false
var trail_color := Color.WHITE
var trailing := false
var frozen := 0.0 # seconds left of an impact freeze
var frame := 0
var _t := 0.0
static var _whole := {} # sheets with the pages of the guards and the fall added to them
const GUARDS := ["guard", "brace", "root"] # against what comes from above, from the front, through the ground
var _fps := 9.0
var _loop := true
var _start := 0
var _count := 1
var _trail: Node2D
var _cut := "tip" # what the sheet calls the blade
var _life := TRAIL
var _when: Array = [] # the moment of every frame, for moves drawn often where they are fast and seldom where they rest
var _pts: Array = [] # [inner, tip, age]
var _pts2: Array = [] # the same for a second blade
var second_only := false # only that one leaves a trail

func _init(id: String, kind := "sheet") -> void:
	sheet = Db.sheets[id + "_" + kind]
	tex = Db.tex("units/%s_%s" % [id, kind])
	pages = [tex]
	starts = sheet.get("splits", [sheet.split] if sheet.has("split") else [])
	for i in starts.size(): pages.append(Db.tex("units/%s_sheet%d" % [id, i + 2]))
	if kind == "sheet" and (Db.sheets.has(id + "_guard") or Db.sheets.has(id + "_big")): # how they guard, fall and rise lies on two pages of its own
		if not _whole.has(id):
			var all := sheet.duplicate()
			all.an = sheet.an.duplicate()
			var from := []
			for k in ["_guard", "_fall", "_big", "_big2"]:
				if not Db.sheets.has(id + k): continue
				var g: Dictionary = Db.sheets[id + k]
				var n: int = (all.fr as Array).size()
				from.append([n, id + k])
				if k == "_big2": all.an.big = [all.an.big[0], int(all.an.big[1]) + (g.fr as Array).size()] # a long move, on two pages
				elif k != "_guard": all.an[k.substr(1)] = [n, (g.fr as Array).size()]
				else: for q in 3: all.an[GUARDS[q]] = [n + q * 6, 6]
				all.fr = all.fr + g.fr
				all.tip = all.tip + g.tip
			all.more = from
			_whole[id] = all
		sheet = _whole[id]
		for m in sheet.more:
			starts = starts + [m[0]]
			pages.append(Db.tex("units/" + m[1]))
	field = kind == "field"
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var form := id.get_slice("_", 0)
	god = kind == "sheet" and (int(Db.heroes.get(form, {}).get("rarity", 0)) >= 5 or id.ends_with("_3") or id in ["vaelthar", "vaelthar_2", "lastangel"])
	small = kind == "sheet" and sheet.has("tip") and not god
	_cut = "edge" if sheet.has("edge") else "tip"
	if sheet.has("edge"): _life = 0.24 # a great blade leaves more behind it
	if sheet.has("tip") or sheet.has("edge"):
		_trail = Node2D.new()
		var m := CanvasItemMaterial.new()
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_trail.material = m
		_trail.draw.connect(_draw_trail)
		add_child(_trail)

func play(a: String, fps := 9.0, loop := true, from := 0) -> void:
	if not sheet.an.has(a): a = SWAP.get(a, "idle")
	if a == anim and loop and _loop: return
	anim = a
	_start = int(sheet.an[a][0])
	_count = int(sheet.an[a][1])
	var fine := rate(a) # everyone speaks of moves in their plain frames; the great bosses have more, finer ones
	_fps = fps * fine
	_loop = loop
	_t = from * fine
	_when = sheet.when if a == "big" and sheet.has("when") else []
	frame = _start + mini(int(_at(_t)), _count - 1)
	queue_redraw()

func guards() -> bool: return sheet.an.has("guard")

## One picture of a guard or a fall, held until something else plays. A guard: 0 and 1 on the way up, 2 holds, 3 and 4 under a blow, 5 rising again.
func hold(i: int, what := "guard") -> void:
	anim = what
	_when = []
	_start = int(sheet.an[what][0])
	_count = int(sheet.an[what][1])
	_fps = 0.0
	_loop = false
	_t = i
	frame = _start + i
	queue_redraw()

## Which frame belongs to this moment, with how far it is on the way to the next.
func _at(t: float) -> float:
	if _when.is_empty(): return t
	var i := clampi(_when.bsearch(t, false) - 1, 0, _count - 2)
	return minf(i + (t - float(_when[i])) / (float(_when[i + 1]) - float(_when[i])), _count - 1.0)

func _end() -> float: return _count - 1.0 if _when.is_empty() else float(_when[-1])

func rate(a: String) -> float: return float(sheet.get("rate", {}).get(a, 1.0))
## How many plain frames a move has.
func length(a: String) -> int: return roundi(float(sheet.when[-1])) + 1 if a == "big" and sheet.has("when") else roundi((int(sheet.an[a][1]) - 1) / rate(a)) + 1

## Seconds until this move has played to its end.
func left() -> float: return maxf(0.0, (_end() - _t) / maxf(0.01, _fps))

## The frame on which this move lands.
func hit_frame(a: String) -> int: return int(sheet.hit[a])

func _process(dt: float) -> void:
	if frozen > 0.0:
		frozen -= dt
		return
	var was := _t
	_t += dt * _fps
	var i := int(_at(_t))
	var f := _start + (i % _count if _loop else mini(i, _count - 1))
	if f != frame:
		frame = f
		queue_redraw()
	if _trail: _age_trail(dt, was)

## Samples the blade several times between frames so the ribbon stays round at any frame rate.
func _age_trail(dt: float, was: float) -> void:
	if _pts.is_empty() and not trailing: return
	for l: Array in [_pts, _pts2]:
		for p in l: p[2] += dt
		while not l.is_empty() and l[0][2] > _life: l.pop_front()
	if trailing and not _loop:
		var n := 6 if _cut == "tip" else 12
		for k in range(1, n + 1):
			var at := lerpf(was, _t, float(k) / n)
			if at >= _end(): continue
			at = _at(at)
			_pts.append([_blade(at, 0), _blade(at, 2), dt * (1.0 - float(k) / n)])
			if (sheet[_cut][0] as Array).size() > 4: _pts2.append([_blade(at, 4), _blade(at, 6), dt * (1.0 - float(k) / n)])
	_trail.scale.x = -1 if flip else 1
	_trail.queue_redraw()

## Where the marked part of the body is now (a mouth, a blade's tip), measured from this sprite's parent.
func point(o := 2, t := -1.0) -> Vector2: return position + _blade(minf(_at(_t if t < 0.0 else t), _count - 1), o) * Vector2(-1 if flip else 1, 1) * scale

func _blade(at: float, o: int) -> Vector2:
	var i := int(at)
	var p := []
	for k in range(-1, 3):
		var q: Array = sheet[_cut][_start + clampi(i + k, 0, _count - 1)]
		p.append(Vector2(q[o], q[o + 1]))
	return (p[1] as Vector2).cubic_interpolate(p[2], p[0], p[3], at - i)

## The wake of a great blade: a white-hot line just behind the edge, fire after it, nothing hard at the rim.
const WAKE := [[-0.04, 0.0, 0.0], [0.05, 1.0, 1.0], [0.18, 1.0, 0.45], [0.5, 0.62, 0.0], [1.0, 0.0, 0.0]] # [how far in, strength, how white]
func _draw_wake(pts: Array) -> void:
	for i in range(1, pts.size()):
		var a: Array = pts[i - 1]
		var b: Array = pts[i]
		var ka := 1.0 - float(a[2]) / _life
		var kb := 1.0 - float(b[2]) / _life
		if ka <= 0.0 or kb <= 0.0: continue
		var wa := (a[0] as Vector2).lerp(a[1], 1.0 - ka * 0.9) - (a[1] as Vector2) # it narrows toward its end
		var wb := (b[0] as Vector2).lerp(b[1], 1.0 - kb * 0.9) - (b[1] as Vector2)
		for q in WAKE.size() - 1:
			var p0: Array = WAKE[q]
			var p1: Array = WAKE[q + 1]
			var cs := []
			for r in [[p0, ka], [p0, kb], [p1, kb], [p1, ka]]:
				var hot := trail_color.lerp(Color(1.0, 0.95, 0.82), float(r[0][2]) * float(r[1]))
				cs.append(Color(hot, float(r[0][1]) * pow(float(r[1]), 1.3)))
			var v := [(a[1] as Vector2) + wa * float(p0[0]), (b[1] as Vector2) + wb * float(p0[0]), (b[1] as Vector2) + wb * float(p1[0]), (a[1] as Vector2) + wa * float(p1[0])]
			_trail.draw_primitive([v[0], v[1], v[2]], [cs[0], cs[1], cs[2]], [])
			_trail.draw_primitive([v[0], v[2], v[3]], [cs[0], cs[2], cs[3]], [])

func _draw_trail() -> void:
	if _cut == "edge":
		if not second_only: _draw_wake(_pts)
		return _draw_wake(_pts2)
	for i in range(1, _pts.size()):
		var a: Array = _pts[i - 1]
		var b: Array = _pts[i]
		var ka := 1.0 - float(a[2]) / _life
		var kb := 1.0 - float(b[2]) / _life
		if ka <= 0 or (a[1] as Vector2).distance_squared_to(b[1]) < 4.0: continue
		var ca := Color(trail_color, 0.8 * ka)
		var cb := Color(trail_color, 0.8 * kb)
		var ia: Vector2 = (a[1] as Vector2).lerp(a[0], ka)
		var ib: Vector2 = (b[1] as Vector2).lerp(b[0], kb)
		_quad(a[1], b[1], ib, ia, ca, cb, 0.0)
		# A thin white-hot edge along the tip.
		_quad(a[1], b[1], (b[1] as Vector2).lerp(b[0], 0.16 * kb), (a[1] as Vector2).lerp(a[0], 0.16 * ka), Color(1, 1, 1, ka), Color(1, 1, 1, kb), 0.3)

func _quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, ca: Color, cb: Color, inner: float) -> void:
	var da := Color(ca, ca.a * inner)
	var db := Color(cb, cb.a * inner)
	_trail.draw_primitive([a, b, c], [ca, cb, db], [])
	_trail.draw_primitive([a, c, d], [ca, db, da], [])

## The gods' wide sheets are drawn at a smaller scale; this brings them back to everyone else's size.
## Sheets of the later fighters are stored a little smaller to keep the app light.
func fit() -> float: return (float(sheet.ppm0) if sheet.has("ppm0") else 176.0 if field else 205.0 if god else 220.18 if small else float(sheet.ppm)) / float(sheet.ppm)

func page() -> Texture2D: return pages[starts.filter(func(n): return frame >= int(n)).size()]

func height() -> float: return float(sheet.ppm) * 1.75

## [part of the texture, where it goes relative to the feet]
func region() -> Array:
	if sheet.has("fr"):
		var f: Array = sheet.fr[frame]
		if f[2] <= 0 or f[3] <= 0: return [Rect2(0, 0, 0, 0), Rect2(0, 0, 0, 0)] # it is out of sight, under the floor
		return [Rect2(f[0], f[1], f[2], f[3]), Rect2(f[4], f[5], f[2], f[3])]
	var s := Vector2(sheet.w, sheet.h)
	var c := int(sheet.cols)
	return [Rect2(Vector2(frame % c, frame / c) * s, s), Rect2(-Vector2(sheet.px, sheet.py), s)]

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(-1 if flip else 1, 1))
	var r := region()
	if r[0].has_area(): draw_texture_rect_region(page(), r[1], r[0])

## A fading copy of the current frame, left behind while moving fast.
func ghost(col: Color, life := 0.26, host: Node = null) -> void:
	var r := region()
	if not r[0].has_area(): return
	var g := Sprite2D.new()
	g.texture = page()
	g.region_enabled = true
	g.region_rect = r[0]
	g.centered = false
	g.offset = (r[1] as Rect2).position
	g.texture_filter = texture_filter
	g.modulate = Color(col, 0.5)
	if host == null: host = get_parent().get_parent()
	host.add_child(g)
	host.move_child(g, 0)
	g.global_transform = global_transform * (Transform2D.FLIP_X if flip else Transform2D.IDENTITY)
	var t := g.create_tween()
	t.tween_property(g, "modulate:a", 0.0, life)
	t.tween_callback(g.queue_free)
