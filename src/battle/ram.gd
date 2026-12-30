class_name Ram
extends ColorRect
## The burning air in front of a levelled spear. It stays on the point for as long as it is driven forward.
const BIG := Vector2(430, 430)
var power := 0.0
var _v: UnitView
var _b: Control
var _d := 1.0
var _t := 0.0

func start(b: Control, v: UnitView, d: float, c: Color) -> void:
	_v = v
	_b = b
	_d = d
	material = Vfx.shade("ramfront", {"col": c, "seed": randf()})
	size = BIG
	pivot_offset = BIG / 2.0
	mouse_filter = MOUSE_FILTER_IGNORE
	process_priority = 5
	b.fx.add_child(self)

func out(dur: float) -> void:
	var t := create_tween()
	t.tween_property(self, "power", 0.0, dur)
	t.tween_callback(queue_free)

func _process(dt: float) -> void:
	if not is_instance_valid(_v) or _v.dead or _b.skipping:
		queue_free()
		return
	_t += dt
	var k := 0.55 + 0.33 * power + 0.02 * sin(_t * 41.0)
	scale = Vector2(k * _d, k)
	# the bow stands a hand's breadth before the point
	position = _v.position + Vector2(_v.sprite.point(2).x, lerpf(_v.sprite.point(0).y, _v.sprite.point(2).y, 0.25)) + Vector2((-0.42 * BIG.x * k + 62.0) * _d, 0) - BIG / 2.0
	(material as ShaderMaterial).set_shader_parameter("t", _t)
	(material as ShaderMaterial).set_shader_parameter("power", minf(power, 1.25))
