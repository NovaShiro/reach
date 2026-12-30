class_name Wraith
extends Node2D
## One of the screaming dead: it flies out of the Judge's gate, along the way it is given, and away. Its frames come from tools/crawler.mjs wraith.
static var _sheet := {}
var _page: Texture2D = Db.tex("fx/wraith") # held here, or it is gone before it is drawn
var _m := Vfx.shade("wraith", {"seed": randf()})
var _t := randf() * 12.0
var kind := randi() % 3
var size := 100.0 ## screen points to a metre
var way := Callable() ## where it is at 0..1
var solid := 1.0:
	set(v): solid = v; _m.set_shader_parameter("solid", v)

func _init() -> void:
	if _sheet.is_empty(): _sheet = Db._any("wraith")
	material = _m
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func fly(dur: float) -> void:
	_go(0.0)
	var t := create_tween()
	t.tween_method(_go, 0.0, 1.0, dur)
	t.tween_callback(queue_free)

func _go(u: float) -> void:
	position = way.call(u)
	var ahead: Vector2 = way.call(minf(1.0, u + 0.04)) - way.call(maxf(0.0, u - 0.04))
	scale.x = -1.0 if ahead.x < 0 else 1.0
	rotation = clampf(atan2(ahead.y, absf(ahead.x)), -0.8, 0.8) * scale.x
	solid = smoothstep(0.0, 0.12, u) * (1.0 - smoothstep(0.84, 1.0, u))

func _process(dt: float) -> void:
	_t += dt * 17.0
	queue_redraw()

func _draw() -> void:
	var r: Array = _sheet.fr[int(_t) % 12 + kind * 12]
	var ps := _page.get_size()
	var k: float = size / _sheet.ppm
	_m.set_shader_parameter("part", Vector4(r[0] / ps.x, r[1] / ps.y, r[2] / ps.x, r[3] / ps.y))
	var pad := Rect2(-100, -24, 104, 48) # room for what is torn off behind
	var from := Rect2(r[0] + pad.position.x, r[1] + pad.position.y, r[2] + pad.size.x, r[3] + pad.size.y)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(k, k))
	draw_texture_rect_region(_page, Rect2(Vector2(r[4], r[5]) + pad.position, from.size), from)
	draw_set_transform_matrix(Transform2D.IDENTITY)
