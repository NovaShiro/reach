class_name Crawler
extends Node2D
## What climbs out of the black smoke behind a fighter: hands first, then the head, then the rest, on its belly and its hands, until it has hold of them.
## Its frames come from tools/crawler.mjs, which keeps each hand where it was set down.
const RISES := 50.0 ## until here it is on its way; from here it stands up and takes hold
const END := 61.0
const REACH := Vector2(1.44, 0.13) ## from where it comes out to the one it wants, in its own metres
static var _sheet := {}
var _page: Texture2D = Db.tex("fx/crawler") # held here, or it is gone before it is drawn
var frame := 0.0
var size := 1.0 ## screen points to a metre
var side := 1.0 ## the way it goes
var kind := 0
var solid := 1.0:
	set(v): solid = v; _m.set_shader_parameter("solid", v)
var _m := Vfx.shade("crawler", {"seed": randf()})

func _init() -> void:
	if _sheet.is_empty(): _sheet = Db._any("crawler")
	material = _m
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _process(_dt: float) -> void: queue_redraw()

func _draw() -> void:
	var r: Array = _sheet.fr[clampi(int(frame), 0, int(END)) + kind * int(_sheet.n)]
	if r[2] <= 6: return
	var ps := _page.get_size()
	var k: float = size / _sheet.ppm
	_m.set_shader_parameter("part", Vector4(r[0] / ps.x, r[1] / ps.y, r[2] / ps.x, r[3] / ps.y))
	var pad := Rect2(-46, -46, 60, 50) # room for the smoke behind and above
	var from := Rect2(r[0] + pad.position.x, r[1] + pad.position.y, r[2] + pad.size.x, r[3] + pad.size.y)
	var to := Rect2(Vector2(r[4], r[5]) + pad.position, from.size)
	draw_set_transform(-REACH * Vector2(side, 1.0) * size, 0.0, Vector2(side * k, k))
	draw_texture_rect_region(_page, to, from)
	draw_set_transform_matrix(Transform2D.IDENTITY)
