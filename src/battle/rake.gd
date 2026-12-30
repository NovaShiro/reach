class_name Rake
extends Node2D
## The arm of Number Forty-One: light leaks from the glass, and each of the five claws leaves its own bright tear in the air behind it.
const LAST := 0.26
const AT := [0.30, 0.56, 0.78, 0.95, 1.08]
var v: UnitView
var heat := 0.0 # 0 asleep .. 1 awake .. 2 bursting
var cutting := false
var _b: Control
var _c: Color
var _was: Array = [] # [time, wrist, tips, cutting]
var _t := 0.0
var _next := 0.0
var _glow: Array[Sprite2D] = []

static func wake(b: Control, who: UnitView, c: Color) -> Rake:
	var q := Rake.new()
	q.v = who
	q._b = b
	q._c = c
	q.material = CanvasItemMaterial.new()
	(q.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	q.process_priority = 5
	b.fx.add_child(q)
	for i in 2:
		var g := Sprite2D.new()
		g.texture = Db.tex("fx/glow")
		g.material = q.material
		(b.back if i == 0 else b.fx).add_child(g)
		q._glow.append(g)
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
	_was.push_front([_t, a, z, cutting])
	while _was.size() > 2 and _t - float(_was[-1][0]) > LAST: _was.pop_back()
	var flick := 0.85 + 0.15 * sin(_t * 37.0) * sin(_t * 23.0)
	for i in 2:
		var g := _glow[i]
		g.position = a.lerp(z, 0.15)
		g.scale = Vector2.ONE * _b.fx.one([1.7, 0.75][i]) * (0.6 + 0.4 * heat)
		g.modulate = Color(_c, [0.42, 0.30][i] * minf(heat, 1.6) * flick)
	_next -= dt * heat
	if _next < 0.0:
		_next = 0.05
		_b.fx.burst("spark", a.lerp(z, randf_range(-0.6, 0.8)), _c.lightened(0.45), 1 + int(heat), 130 + 110 * heat, 1.4, 0.40, 240, true, 12)
	queue_redraw()

func _exit_tree() -> void:
	for g in _glow: if is_instance_valid(g): g.queue_free()

func _draw() -> void:
	# where the hand has really been: one place for each picture, and a round way between them
	var keys: Array = []
	for q in _was:
		if not q[3]: break
		if keys.is_empty() or (keys[-1][2] as Vector2).distance_squared_to(q[2]) > 60.0: keys.append(q)
		else: keys[-1] = [q[0], keys[-1][1], keys[-1][2]] # it stood here a while
	if keys.size() < 2: return
	for k in AT.size():
		var way: Array[Vector2] = []
		var ages: Array[float] = []
		for i in keys.size() - 1:
			var w := func(j: int) -> Vector2: return (keys[clampi(j, 0, keys.size() - 1)][1] as Vector2).lerp(keys[clampi(j, 0, keys.size() - 1)][2], AT[k])
			var p: Vector2 = w.call(i)
			var q: Vector2 = w.call(i + 1)
			for n in 8:
				way.append(p.cubic_interpolate(q, w.call(i - 1), w.call(i + 2), n / 8.0))
				ages.append(lerpf(_t - float(keys[i][0]), _t - float(keys[i + 1][0]), n / 8.0))
		for layer in 2:
			var wide: float = [15.0, 5.0][layer]
			var c := Color(_c, 0.30) if layer == 0 else Color(1.0, 0.97, 0.88, 0.95)
			var last := Vector2.ZERO
			for i in way.size() - 1:
				var u := clampf(1.0 - ages[i] / LAST, 0.0, 1.0) * (1.0 - float(i) / way.size())
				var z := clampf(1.0 - ages[i + 1] / LAST, 0.0, 1.0) * (1.0 - float(i + 1) / way.size())
				var n := (way[mini(i + 2, way.size() - 1)] - way[i]).orthogonal().normalized() * wide * 0.5 * z
				if i == 0: last = n
				var ca := Color(c, c.a * u)
				var cz := Color(c, c.a * z)
				draw_primitive([way[i] + last, way[i] - last, way[i + 1] - n], [ca, ca, cz], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
				draw_primitive([way[i] + last, way[i + 1] - n, way[i + 1] + n], [ca, cz, cz], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
				last = n
