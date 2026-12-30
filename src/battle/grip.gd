class_name Grip
extends Node2D
## An arm of the Page Eater, up through the paper and round somebody's waist: half of it behind them, its fingers in front.
static var _sheet := {}
const SHUT := 11.0
var _page: Texture2D = Db.tex("fx/grip") # held here, or it is gone before it is drawn
var _back := Half.new()
var _front := Half.new()
var frame := 0.0
var up := -60.0 ## how high the middle of the fist is above the paper
var size := 110.0 ## screen points to a metre
var side := 1.0
var _t := 0.0

func _init() -> void:
	if _sheet.is_empty(): _sheet = Db._any("grip")

## x: whoever it is after. Both halves stand among the fighters, just behind and just in front.
func reach(b: Control, x: UnitView, s: float) -> void:
	side = s
	size = clampf(x.tall, 120.0, 260.0) * 0.62
	b.ground.add_child(self)
	position = x.home
	for i in 2:
		var h: Half = [_back, _front][i]
		h.hand = self
		h.layer = i
		h.position = x.home + Vector2(0, -1.0 if i == 0 else 1.0)
		h.add_to_group("grip")
		b.ground.add_child(h)
	add_to_group("grip")

func let_go() -> void:
	for h in [_back, _front]: if is_instance_valid(h): h.queue_free()
	queue_free()

func _process(dt: float) -> void: _t += dt

class Half extends Node2D:
	var hand: Grip
	var layer := 0
	var _m := Vfx.shade("grip", {})
	var _flaps: Array = []
	func _init() -> void:
		material = _m
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	func _process(_dt: float) -> void: queue_redraw()
	func _draw() -> void:
		if not is_instance_valid(hand): return
		var f := int(hand.frame)
		if hand.frame >= SHUT: f = 12 + int(hand._t * 14.0) % 8
		var r: Array = Grip._sheet.fr[clampi(f, 0, 19) + layer * 20]
		if r[2] <= 6: return
		var ps := hand._page.get_size()
		var k: float = hand.size / Grip._sheet.ppm
		_m.set_shader_parameter("part", Vector4(r[0] / ps.x, r[1] / ps.y, r[2] / ps.x, r[3] / ps.y))
		var from := Rect2(r[0] - 4, r[1] - 4, r[2] + 8, r[3] + 8)
		_m.set_shader_parameter("floor_y", 2.0)
		var at := Vector2(0, -hand.up)
		draw_texture_rect_region(hand._page, Rect2(at + Vector2((r[4] - 4) * k * hand.side, (r[5] - 4) * k), Vector2(from.size.x * k * hand.side, from.size.y * k)), from)
