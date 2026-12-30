class_name Brand
extends Node2D
## A blade that burns: the fire sits on the edge and hangs in the air wherever the edge has been. It follows the picture of the one who holds it.
const LAST := 0.30 # seconds the fire stays where it was
var v: UnitView
var heat := 0.0 # 0 out .. 1 burning .. 2 white
var _mat: ShaderMaterial
var _was: Array = [] # [time, shaft, edge]
var _t := 0.0
var _next := 0.0
var _b: Control
var _fires: Array[ColorRect] = [] # one behind the axe, a smaller one before it

static func light(b: Control, who: UnitView, c: Color) -> Brand:
	var q := Brand.new()
	q.v = who
	q._b = b
	q._mat = Vfx.shade("brand", {"col": c, "seed": randf()})
	q.material = q._mat
	q.process_priority = 5 # after the one it follows
	b.fx.add_child(q)
	for i in 2:
		var m := Vfx.shade("axefire", {"col": c, "seed": randf()})
		var r := Vfx.quad(m, Vector2(330, 380) * (1.0 - 0.38 * i))
		(b.fx if i else b.back).add_child(r)
		q._fires.append(r)
	return q

func out(dur := 0.4) -> void:
	var t := create_tween()
	t.tween_property(self, "heat", 0.0, dur)
	t.tween_interval(LAST)
	t.tween_callback(queue_free)

func _process(dt: float) -> void:
	if not is_instance_valid(v) or v.dead or _b.skipping:
		queue_free()
		return
	_t += dt
	var a := v.position + v.sprite.point(0)
	var z := v.position + v.sprite.point(2)
	_was.push_front([_t, a.lerp(z, 0.12), a.lerp(z, 1.06)])
	while _was.size() > 2 and _t - float(_was[-1][0]) > LAST: _was.pop_back()
	_mat.set_shader_parameter("t", _t)
	_mat.set_shader_parameter("heat", minf(heat, 1.6))
	for i in 2:
		var r := _fires[i]
		r.position = a.lerp(z, 0.45) - r.size * Vector2(0.5, 0.66)
		r.pivot_offset = r.size * Vector2(0.5, 0.66)
		r.scale = Vector2.ONE * (0.55 + 0.45 * heat) # it swells with what he puts into it
		(r.material as ShaderMaterial).set_shader_parameter("t", _t + i * 3.1)
		(r.material as ShaderMaterial).set_shader_parameter("heat", heat * (0.95 if i == 0 else 0.55))
	_next -= dt * heat
	if _next < 0.0: # and drips from it
		_next = 0.045
		var p := a.lerp(z, randf_range(0.2, 1.0))
		_b.fx.burst("spark", p, Color("ff9a48"), 1 + int(heat), 120 + 120 * heat, 0.8, 0.45, 260, true, 14)
	queue_redraw()

func _exit_tree() -> void:
	for r in _fires: if is_instance_valid(r): r.queue_free()

func _draw() -> void:
	if heat <= 0.01 or _was.size() < 2: return
	for i in range(1, _was.size()):
		var p: Array = _was[i - 1]
		var q: Array = _was[i]
		var u := clampf((_t - float(p[0])) / LAST, 0.0, 1.0)
		var w := clampf((_t - float(q[0])) / LAST, 0.0, 1.0)
		if (p[2] as Vector2).distance_squared_to(q[2]) < 0.2 and (p[1] as Vector2).distance_squared_to(q[1]) < 0.2: continue
		# fire climbs a little while it dies
		var up := Vector2(0, -46)
		draw_primitive([p[1] + up * u, p[2] + up * u, q[2] + up * w], [Color.WHITE, Color.WHITE, Color.WHITE], [Vector2(u, 0), Vector2(u, 1), Vector2(w, 1)])
		draw_primitive([p[1] + up * u, q[2] + up * w, q[1] + up * w], [Color.WHITE, Color.WHITE, Color.WHITE], [Vector2(u, 0), Vector2(w, 1), Vector2(w, 0)])
