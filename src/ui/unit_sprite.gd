class_name UnitSprite
extends Node2D
## Draws one character from its pre-rendered sheet. The origin is at the feet.
var sheet: Dictionary
var tex: Texture2D
var anim := ""
var flip := false
var _t := 0.0
var _fps := 9.0
var _loop := true
var _start := 0
var _count := 1
var frame := 0

func _init(id: String, kind := "sheet") -> void:
	sheet = Db.sheets[id + "_" + kind]
	tex = Db.tex("units/%s_%s" % [id, kind])
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func play(a: String, fps := 9.0, loop := true) -> void:
	if a == anim and loop and _loop: return
	anim = a
	_start = int(sheet.an[a][0])
	_count = int(sheet.an[a][1])
	_fps = fps
	_loop = loop
	_t = 0.0
	frame = _start
	queue_redraw()

func _process(dt: float) -> void:
	_t += dt * _fps
	var i := int(_t)
	var f := _start + (i % _count if _loop else mini(i, _count - 1))
	if f != frame:
		frame = f
		queue_redraw()

func height() -> float: return float(sheet.ppm) * 1.75

func _draw() -> void:
	var w := float(sheet.w)
	var h := float(sheet.h)
	var c := int(sheet.cols)
	var p := Vector2(sheet.px, sheet.py)
	draw_set_transform(Vector2.ZERO, 0, Vector2(-1 if flip else 1, 1))
	draw_texture_rect_region(tex, Rect2(-p, Vector2(w, h)), Rect2((frame % c) * w, (frame / c) * h, w, h))
