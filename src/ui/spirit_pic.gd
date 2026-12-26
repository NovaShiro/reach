class_name SpiritPic
extends ColorRect
## The living picture of a spirit blade. Everything is painted beforehand; the shader moves the layers.
const GLOW := {"enrakuma": Color("ff7a20"), "mizuhane": Color("50d8ff"), "iwakura": Color("ffc040"), "yatsukage": Color("a8ff40"), "arashima": Color("e8ff50"), "fuyugami": Color("90ecff"), "muragetsu": Color("ff3038"), "amatsurugi": Color("ffd860"), "owari": Color("b060ff")}
const FACE := {"mizuhane": Vector2(0.547, 0.447), "iwakura": Vector2(0.578, 0.42), "yatsukage": Vector2(0.547, 0.453), "arashima": Vector2(0.578, 0.435), "fuyugami": Vector2(0.5625, 0.453), "muragetsu": Vector2(0.5625, 0.435), "amatsurugi": Vector2(0.5625, 0.435), "owari": Vector2(0.5625, 0.41)}
var mat := ShaderMaterial.new()
var t := 0.0

## alone: only the spirit and its sword, for the battlefield. Otherwise the whole painted scene.
func _init(id: String, s: Vector2, alone := true) -> void:
	size = s
	mouse_filter = MOUSE_FILTER_IGNORE
	mat.shader = load("res://src/battle/shaders/%s.gdshader" % ("spirit_solo" if alone else "spirit"))
	mat.set_shader_parameter("spirit", Db.tex("blades/%s_beast" % id))
	for l in (["sword"] if alone else ["back", "sword", "front"]): mat.set_shader_parameter(l, Db.tex("blades/%s_%s" % [id, l]))
	mat.set_shader_parameter("noise", Db.tex("fx/noise"))
	mat.set_shader_parameter("glow", GLOW[id])
	mat.set_shader_parameter("face", FACE.get(id, Vector2(0.594, 0.435)))
	material = mat

func put(k: String, v: float) -> void: mat.set_shader_parameter(k, v)

func _process(dt: float) -> void:
	t += dt
	put("t", t)

## Sweeps in like a brush stroke, the eyes light up, then the sword is raised while its aura burns brighter and brighter.
func enter() -> void:
	put("open", 0.0)
	put("eyes", 0.0)
	put("draw", 0.0)
	put("raise", 0.0)
	put("aura", 0.1)
	var w := create_tween().set_parallel()
	w.tween_method(func(v: float): put("open", v), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	w.tween_method(func(v: float): put("draw", v), 0.0, 1.0, 0.4).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT).set_delay(0.15)
	w.tween_method(func(v: float): put("eyes", v), 0.0, 1.3, 0.12).set_delay(0.5)
	w.tween_method(func(v: float): put("eyes", v), 1.3, 0.18, 0.7).set_delay(0.62)
	w.tween_method(func(v: float): put("raise", v), 0.0, 1.0, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT).set_delay(0.5)
	w.tween_method(func(v: float): put("aura", v), 0.1, 1.7, 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.45)
	w.tween_method(func(v: float): put("aura", v), 1.7, 1.25, 0.6).set_delay(1.45)
