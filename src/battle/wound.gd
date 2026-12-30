class_name Wound
extends Node2D
## A cut that has been made but not yet felt: a hair of light hanging in the air, the shape the blade went. open() makes it real.
var _pts := PackedVector2Array()
var _seen := 0.0 # how much of it the blade has drawn
var _wide := 1.0
var _bright := 1.0
var _open := 0.0

func _init() -> void:
	material = CanvasItemMaterial.new()
	(material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA

## n: 0 along the ground, 1 all the way round, 2 backhanded, 3 the point, 4 rising, 5 falling. d is the way he went.
func draw_as(n: int, d: float, tall: float) -> void:
	var h := tall
	for i in 33:
		var u := i / 32.0
		var p := Vector2.ZERO
		match n:
			0: p = Vector2(lerpf(-104, 116, u), -h * 0.13 + 24.0 * sin(u * PI) - 8.0)
			1: p = Vector2(cos(PI * 0.75 - u * TAU * 0.94) * 92.0, -h * 0.50 + sin(PI * 0.75 - u * TAU * 0.94) * 25.0)
			2: p = Vector2(lerpf(96, -104, u), -h * lerpf(0.52, 0.80, u) + 20.0 * sin(u * PI))
			3: p = Vector2(lerpf(-150, 190, u), -h * 0.60)
			4: p = Vector2(lerpf(-66, 78, u) + 30.0 * sin(u * PI), -h * lerpf(0.02, 1.10, u))
			5: p = Vector2(lerpf(-74, 82, u) + 34.0 * sin(u * PI), -h * lerpf(1.08, 0.04, u))
		_pts.append(Vector2(p.x * d, p.y))

func _ready() -> void:
	var t := create_tween()
	t.tween_property(self, "_seen", 1.0, 0.07)
	t.parallel().tween_property(self, "_wide", 0.26, 0.30).from(1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_property(self, "_bright", 0.62, 0.35)

func open() -> void:
	var t := create_tween()
	t.tween_property(self, "_open", 1.0, 0.05)
	t.parallel().tween_property(self, "_wide", 1.9, 0.05)
	t.parallel().tween_property(self, "_bright", 1.0, 0.03)
	t.tween_property(self, "_wide", 0.0, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(self, "_bright", 0.0, 0.30).set_ease(Tween.EASE_IN)
	t.tween_callback(queue_free)

func _process(_dt: float) -> void: queue_redraw()

func _draw() -> void:
	var a := _bright
	_ribbon(26.0, Color(0.10 * a, 0.30 * a, 0.38 * a, 0.0)) # its glow
	_ribbon(13.0, Color(0.30 * a, 0.66 * a, 0.76 * a, 0.15 * a))
	_ribbon(6.0, Color(a, a, a, a))
	if _open > 0.0: _ribbon(3.4 * _open, Color(0.42 * a, 0.01 * a, 0.04 * a, a)) # and in its heart it is red

## Pointed at both ends, thickest past the middle.
func _ribbon(w: float, c: Color) -> void:
	var n := int(_seen * (_pts.size() - 1))
	if n < 2 or w * _wide < 0.05: return
	var l := PackedVector2Array()
	var r := PackedVector2Array()
	for i in n + 1:
		var u := float(i) / (_pts.size() - 1)
		var k := pow(sin(PI * pow(u, 1.25)), 0.75) * w * _wide * 0.5 + 0.12
		var way := (_pts[mini(i + 1, _pts.size() - 1)] - _pts[maxi(i - 1, 0)]).normalized().orthogonal() * k
		l.append(_pts[i] + way)
		r.append(_pts[i] - way)
	for i in n: draw_primitive([l[i], l[i + 1], r[i + 1], r[i]], [c, c, c, c], [])
