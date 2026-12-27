class_name Dot extends Control
## The small red light that says something is waiting.
func _init(at: Vector2) -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	position = at

func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.5, Color(0.1, 0.02, 0.05), true, -1, true)
	draw_circle(Vector2.ZERO, 6.5, Color("ff5a3c"), true, -1, true)
