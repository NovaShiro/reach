class_name Frame extends StyleBox
## Every box and button in the game: matte lacquer, cut corners and one thin gold line. Drawn, not a picture, so it is sharp on any screen.
const LOOK := { # top colour, bottom colour, line, corner cut, shadow
	"panel": [Color(0.125, 0.082, 0.137, 0.97), Color(0.047, 0.031, 0.063, 0.98), Color("b08a48"), 18.0, 14.0],
	"sheet": [Color(0.105, 0.066, 0.118, 0.9), Color(0.04, 0.026, 0.055, 0.94), Color("94743e"), 14.0, 10.0],
	"dark": [Color(0.165, 0.125, 0.205, 0.96), Color(0.075, 0.052, 0.105, 0.97), Color("8f7444"), 9.0, 5.0],
	"red": [Color("9c2229"), Color("56101b"), Color("dba850"), 10.0, 6.0],
	"gold": [Color("d9a548"), Color("90601c"), Color("ffe3a0"), 10.0, 6.0],
	"green": [Color("2c7a58"), Color("123c30"), Color("9cd8a8"), 10.0, 6.0],
	"grey": [Color("4a4452"), Color("292430"), Color("7c7484"), 10.0, 4.0],
	"slot": [Color(0.12, 0.08, 0.15, 0.95), Color(0.05, 0.03, 0.07, 0.95), Color("a8823c"), 6.0, 3.0],
	"tile": [Color(1, 0.92, 0.85, 0.07), Color(1, 0.92, 0.85, 0.025), Color(1, 0.85, 0.6, 0.13), 6.0, 0.0],
}
var kind := "panel"
var line := Color.TRANSPARENT # another colour for the thin line
var glow := 0.0 # 0 to 1: lit up, for a pressed or chosen box

func _init(k := "panel", pad := 18.0, line_ := Color.TRANSPARENT, glow_ := 0.0) -> void:
	kind = k
	line = line_
	glow = glow_
	set_content_margin_all(pad)

static func cut(r: Rect2, c: float) -> PackedVector2Array:
	c = minf(c, minf(r.size.x, r.size.y) * 0.4)
	var a := r.position
	var b := r.end
	return PackedVector2Array([Vector2(a.x + c, a.y), Vector2(b.x - c, a.y), Vector2(b.x, a.y + c), Vector2(b.x, b.y - c), Vector2(b.x - c, b.y), Vector2(a.x + c, b.y), Vector2(a.x, b.y - c), Vector2(a.x, a.y + c)])

func _draw(ci: RID, r: Rect2) -> void:
	if r.size.x < 6 or r.size.y < 6: return
	var l: Array = LOOK[kind]
	var c: float = l[3]
	var ink: Color = line if line.a > 0.0 else l[2]
	var top: Color = (l[0] as Color).lerp(Color(1, 0.9, 0.75, l[0].a), glow * 0.22)
	var low: Color = (l[1] as Color).lerp(Color(1, 0.8, 0.6, l[1].a), glow * 0.16)
	var RS := RenderingServer
	if l[4] > 0.0:
		for i in 4:
			var g: float = l[4] * (1.0 - i / 4.0)
			RS.canvas_item_add_polygon(ci, cut(Rect2(r.position + Vector2(0, 2), r.size).grow(g * 0.5), c + g * 0.4), PackedColorArray([Color(0, 0, 0, 0.13)]))
	var p := cut(r, c)
	var k := PackedColorArray()
	for v in p: k.append(top.lerp(low, (v.y - r.position.y) / r.size.y))
	RS.canvas_item_add_polygon(ci, p, k)
	var button := kind in ["red", "gold", "green", "grey", "dark"]
	if button: # a soft light along the upper edge
		var e := PackedVector2Array([p[0] + Vector2(0, 2), p[1] + Vector2(0, 2)])
		RS.canvas_item_add_polyline(ci, e, PackedColorArray([Color(1, 0.95, 0.85, 0.3 + glow * 0.4)]), 1.5, true)
	p.append(p[0])
	RS.canvas_item_add_polyline(ci, p, PackedColorArray([ink.lerp(Color("fff2c8"), glow)]), 1.0 if kind == "tile" else 2.0, true)
	if kind == "panel" or (kind in ["red", "gold"] and r.size.y > 40):
		var q := cut(r.grow(-5), c - 2)
		q.append(q[0])
		RS.canvas_item_add_polyline(ci, q, PackedColorArray([Color(ink, 0.24)]), 1.0, true)
	if kind == "panel": # two bright corners, set across from each other
		for s in 2:
			var o := p[7] if s == 0 else p[3]
			var m := p[0] if s == 0 else p[4]
			var d := 1.0 if s == 0 else -1.0
			RS.canvas_item_add_polyline(ci, PackedVector2Array([o + Vector2(0, 46 * d), o, m, m + Vector2(46 * d, 0)]), PackedColorArray([Color("ffe4a4")]), 3.0, true)
