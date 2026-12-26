class_name Bar
extends Control
## Small framed meter that slides to its new value.
var value := 1.0
var shown := 1.0
var ghost := 1.0
var color := Color("5ae06a")
func _init(c: Color, s: Vector2) -> void:
	color = c
	custom_minimum_size = s
	size = s
	mouse_filter = MOUSE_FILTER_IGNORE
func put(v: float, now := false) -> void:
	value = clampf(v, 0, 1)
	if now: shown = value; ghost = value
	queue_redraw()
func _process(dt: float) -> void:
	if is_equal_approx(shown, value) and is_equal_approx(ghost, value): return
	shown = move_toward(shown, value, dt * 2.5)
	ghost = move_toward(ghost, value, dt * 0.6) if ghost > value else value
	queue_redraw()
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("0c0609"))
	var r := Rect2(Vector2(2, 2), size - Vector2(4, 4))
	draw_rect(r, Color(1, 1, 1, 0.1))
	draw_rect(Rect2(r.position, Vector2(r.size.x * ghost, r.size.y)), Color("fff0d0"))
	draw_rect(Rect2(r.position, Vector2(r.size.x * shown, r.size.y)), color)
	draw_rect(Rect2(r.position, Vector2(r.size.x * shown, r.size.y * 0.4)), Color(1, 1, 1, 0.3))
