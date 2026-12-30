class_name Seal
extends Sprite2D
## The seal of the court of the dead. Lies flat on the floor, or hangs flat over their heads. See tools/seal.mjs.
const FLAT := 0.34
var _m := ShaderMaterial.new()

func _init(wide: float, d: float) -> void:
	texture = Db.tex("fx/seal")
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	scale = Vector2(wide, wide * FLAT) / 1024.0
	_m.shader = preload("res://src/battle/shaders/seal.gdshader")
	_m.set_shader_parameter("from", 0.0 if d < 0 else 0.5) # the writing begins on his side
	material = _m

func put(k: String, v: Variant) -> void: _m.set_shader_parameter(k, v)

## One of its three parts is written: white first, then it cools.
func write(part: int, dur: float) -> void:
	var one := Vector3.ZERO
	one[part] = 1.0
	var t := create_tween()
	t.tween_method(func(u: float):
		var p: Vector3 = _m.get_shader_parameter("parts") if _m.get_shader_parameter("parts") != null else Vector3.ZERO
		p[part] = u
		put("parts", p), 0.0, 1.0, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func heat(from: float, to: float, dur: float) -> void:
	create_tween().tween_method(func(u: float): put("hot", Vector3.ONE * u), from, to, dur)

func whole(hot := 0.0) -> void:
	put("parts", Vector3.ONE)
	put("hot", Vector3.ONE * hot)

func fade(to: float, dur: float, then_gone := false) -> void:
	var now: float = _m.get_shader_parameter("a") if _m.get_shader_parameter("a") != null else 1.0
	var t := create_tween()
	t.tween_method(func(u: float): put("a", u), now, to, dur)
	if then_gone: t.tween_callback(queue_free)
