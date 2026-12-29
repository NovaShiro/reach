class_name Oathblade
extends Painted
## One of the ten swords that broke against Severin. It goes where goal says, as fast as tight, and leaves a short streak of light behind it.
var goal := Callable() ## gives [place, turn]
var tight := 7.0
var shiver := 0.0
var foe: UnitView
var way := Vector2.UP ## where its point looks
var from := Vector2.ZERO
var _tail: Line2D
var _past := PackedVector2Array()

func _ready() -> void:
	_tail = Line2D.new()
	_tail.width = 9.0
	_tail.default_color = Color(0.95, 0.22, 0.14, 0.55)
	var thin := Curve.new()
	thin.add_point(Vector2(0, 0))
	thin.add_point(Vector2(1, 1))
	_tail.width_curve = thin
	_tail.material = CanvasItemMaterial.new()
	_tail.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_tail.top_level = false
	_tail.show_behind_parent = true
	add_child(_tail)

func _process(dt: float) -> void:
	if not visible: return
	if goal.is_valid():
		var g: Array = goal.call()
		var k := 1.0 - exp(-tight * dt)
		position = position.lerp(g[0], k)
		rotation = lerp_angle(rotation, g[1], minf(1.0, k * 1.25))
	offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shiver / maxf(scale.x, 0.01)
	if shiver > 0.0: queue_redraw()
	_past.append(position)
	if _past.size() > 7: _past.remove_at(0)
	var o := PackedVector2Array()
	for p in _past: o.append((p - position).rotated(-rotation) / scale.x)
	_tail.width = 9.0 / scale.x
	_tail.visible = o[0].length() * scale.x > 14.0
	_tail.points = o
