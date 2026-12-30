class_name Wound
extends Node2D
## A cut that has been made but not yet felt: a hair of light hanging in the air, the shape the blade went. open() makes it real.
var _pts := PackedVector2Array()
var _seen := 0.0 # how much of it the blade has drawn
var _wide := 1.5
var _by: UnitView
var _dir := 1.0
var _bright := 1.0
var _open := 0.0

func _init() -> void:
	material = CanvasItemMaterial.new()
	(material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA

## by: where it begins, passes and ends, as if he went to the right; d: the way he went; by_whom: whose blade.
func draw_as(by: Array, d: float, by_whom: UnitView) -> void:
	_by = by_whom
	_dir = d
	var mid: Vector2 = by[1] * 2.0 - (by[0] + by[2]) * 0.5
	for i in 65:
		var u := i / 64.0
		var p: Vector2 = (by[0] as Vector2).lerp(mid, u).lerp(mid.lerp(by[2], u), u)
		_pts.append(Vector2(p.x * d, p.y))

## It grows with whoever is cutting, and thins to a hair once the blade is through.
func _process(_dt: float) -> void:
	if _seen < 1.0:
		var from := _pts[0].x
		_seen = clampf(maxf(_seen, (_by.position.x - position.x + 46.0 * _dir - from) / (_pts[-1].x - from)), 0.0, 1.0)
		if _seen >= 0.97:
			_seen = 1.0
			var t := create_tween()
			t.tween_property(self, "_wide", 0.42, 0.34).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
			t.parallel().tween_property(self, "_bright", 0.66, 0.4)
	queue_redraw()

func open() -> void:
	_seen = 1.0
	var t := create_tween()
	t.tween_property(self, "_open", 1.0, 0.05)
	t.parallel().tween_property(self, "_wide", 2.7, 0.05)
	t.parallel().tween_property(self, "_bright", 1.0, 0.03)
	t.tween_property(self, "_wide", 0.0, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(self, "_bright", 0.0, 0.30).set_ease(Tween.EASE_IN)
	t.tween_callback(queue_free)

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
		var k := pow(sin(PI * pow(u, 1.25)), 0.75) * (1.0 if _seen >= 1.0 else clampf((n - i) / 9.0, 0.0, 1.0)) * w * _wide * 0.5 + 0.12
		var way := (_pts[mini(i + 1, _pts.size() - 1)] - _pts[maxi(i - 1, 0)]).normalized().orthogonal() * k
		l.append(_pts[i] + way)
		r.append(_pts[i] - way)
	for i in n: draw_primitive([l[i], l[i + 1], r[i + 1], r[i]], [c, c, c, c], [])
