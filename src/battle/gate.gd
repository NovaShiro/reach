class_name Gate
extends Node2D
## The gate of the dead, standing on edge before the Judge: the seal that locks it (tools/seal.mjs), and what happens to it. See gate.gdshader.
const SIDE := 1.30
const THIN := 0.58 # seen from the side
var _m: ShaderMaterial
var _q: ColorRect
var _high: float
var _d: float
var _hit := Vector2.ZERO

func _init(high: float, d: float) -> void:
	_high = high
	_d = d
	_m = Vfx.shade("gate", {"seal": Db.tex("fx/seal")})
	var s := Vector2(high * THIN, high) * SIDE
	_q = Vfx.quad(_m, s)
	_q.position = -s / 2.0
	_q.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_q)
	scale.x = -d # it faces them
	add_to_group("gate")

## Where the gavel met it, on the field.
func strike(at: Vector2) -> void:
	_hit = ((at - position) * Vector2(-_d, 1.0) / (Vector2(_high * THIN, _high) * 0.5)).clamp(Vector2(-0.45, -0.45), Vector2(0.45, 0.45))
	_m.set_shader_parameter("hit", _hit)

func _to(k: String, from: Variant, to: Variant, dur: float, how := Tween.TRANS_QUAD, end := Tween.EASE_OUT) -> Tween:
	var t := create_tween()
	t.tween_method(func(u: Variant): _m.set_shader_parameter(k, u), from, to, dur).set_trans(how).set_ease(end)
	return t

## The runes write themselves, white where the light runs.
func light(dur: float) -> void:
	_to("parts", Vector3.ZERO, Vector3.ONE, dur)
	_to("hot", 0.8, 0.0, dur * 1.6)

func crack(to: float) -> void:
	var from: Variant = _m.get_shader_parameter("crack")
	_to("crack", from if from != null else 0.0, to, 0.09)
	_to("hot", 0.5, 0.0, 0.2)

## The air falls out of it, towards them.
func burst(b: Control) -> void:
	_to("open", 0.0, 1.2, 0.20)
	_to("hot", 1.0, 0.12, 0.5)
	b.fx.spr("glow", position, Color(0.72, 1.0, 0.88, 0.8), Vector2(0.6, 1.0), Vector2(2.4, 4.0), 0.2)
	for i in 30:
		var a := randf() * TAU
		var from := position + Vector2(cos(a) * THIN, sin(a)) * _high * 0.5 * randf_range(0.1, 0.85)
		var p := Splinter.new()
		p.position = from
		b.fx.add_child(p)
		p.throw(Vector2(_d * randf_range(260, 1100), sin(a) * randf_range(60, 420) - 60), randf_range(0.45, 0.85))

## It draws together to a line of light, and is gone.
func shut() -> void:
	_to("open", 1.2, 0.0, 0.34, Tween.TRANS_QUAD, Tween.EASE_IN)
	_to("crack", 1.2, 0.0, 0.42, Tween.TRANS_QUAD, Tween.EASE_IN)
	_to("hot", 0.1, 0.9, 0.36)
	var t := create_tween()
	t.tween_interval(0.36)
	t.tween_property(self, "scale", Vector2(scale.x * 0.02, 1.08), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(self, "modulate:a", 0.0, 0.13).set_ease(Tween.EASE_IN)
	t.tween_callback(queue_free)

## A piece of the air itself, sharp at every corner.
class Splinter extends Node2D:
	var _pts := PackedVector2Array()
	var _v := Vector2.ZERO
	var _spin := randf_range(-9.0, 9.0)
	var _roll := randf() * TAU
	var _life := 1.0
	var _t := 0.0
	func _init() -> void:
		var k := randf_range(9.0, 34.0)
		var n := 3 + randi() % 3
		for i in n: _pts.append(Vector2.from_angle((i + randf_range(-0.3, 0.3)) * TAU / n) * k * randf_range(0.5, 1.4))
		rotation = randf() * TAU
	func throw(v: Vector2, life: float) -> void:
		_v = v
		_life = life
	func _process(dt: float) -> void:
		_t += dt
		if _t >= _life: return queue_free()
		_v.y += 520.0 * dt
		position += _v * dt
		rotation += _spin * dt
		_roll += dt * 11.0
		queue_redraw()
	func _draw() -> void:
		var a := 1.0 - pow(_t / _life, 2.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.25 + 0.75 * absf(cos(_roll)), 1.0)) # it turns over as it flies
		var lit := pow(absf(sin(_roll)), 6.0)
		draw_colored_polygon(_pts, Color(0.16 + 0.6 * lit, 0.42 + 0.55 * lit, 0.38 + 0.5 * lit, (0.34 + 0.4 * lit) * a))
		var ring := _pts.duplicate()
		ring.append(_pts[0])
		draw_polyline(ring, Color(0.72, 1.0, 0.90, 0.8 * a), 1.3, true)
