class_name Fx
extends Node2D
const SHARP := 2.0 # the effect pictures are painted this many times larger than the sizes written here
## Battle effects built from a handful of painted sprites.
var _add := CanvasItemMaterial.new()

func _init() -> void:
	_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

func spr(tex: String, p: Vector2, col: Color, from: Vector2, to: Vector2, dur: float, rot := 0.0, spin := 0.0, delay := 0.0, glow := true) -> Sprite2D:
	if glow: col.a *= gain
	var s := Sprite2D.new()
	s.texture = Db.tex("fx/" + tex)
	s.position = p
	s.modulate = Color(col, 0.0)
	s.scale = from / SHARP
	s.rotation = rot
	if glow: s.material = _add
	add_child(s)
	var t := s.create_tween()
	if delay > 0: t.tween_interval(delay)
	t.tween_property(s, "modulate:a", col.a, dur * 0.12)
	t.parallel().tween_property(s, "scale", to / SHARP, dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.parallel().tween_property(s, "rotation", rot + spin, dur)
	t.parallel().tween_property(s, "modulate:a", 0.0, dur * 0.55).set_delay(dur * 0.45)
	t.tween_callback(s.queue_free)
	return s

func burst(tex: String, p: Vector2, col: Color, n: int, speed: float, life: float, sc: float, grav := 0.0, up := false, area := 8.0, glow := true) -> void:
	if glow: col.a *= lerpf(gain, 1.0, 0.4)
	var c := CPUParticles2D.new()
	c.texture = Db.tex("fx/" + tex)
	c.position = p
	c.amount = n
	c.one_shot = true
	c.explosiveness = 0.55 if up else 0.95
	c.lifetime = life
	c.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	c.emission_rect_extents = Vector2(area, 8)
	c.direction = Vector2(0, -1)
	c.spread = 22.0 if up else 180.0
	c.gravity = Vector2(0, grav)
	c.initial_velocity_min = speed * 0.35
	c.initial_velocity_max = speed
	c.damping_min = speed * 0.4
	c.damping_max = speed * 0.8
	c.scale_amount_min = sc * 0.4 / SHARP
	c.scale_amount_max = sc / SHARP
	c.angle_max = 360.0 if not up else 0.0
	var g := Gradient.new()
	g.colors = PackedColorArray([col, Color(col, 0)])
	c.color_ramp = g
	if glow: c.material = _add
	add_child(c)
	c.emitting = true
	var t := c.create_tween()
	t.tween_interval(life + 0.4)
	t.tween_callback(c.queue_free)

var gain := 1.0 # attacks on a whole team glow less per target, so the light never hides the fighters

func one(v: float) -> Vector2: return Vector2(v, v)

## Plays an effect on a unit. p is chest height, foot is ground level, d is the attack direction.
func hit(kind: String, p: Vector2, foot: Vector2, d: float, tone: Color) -> void:
	match kind:
		"slash", "slash_big":
			var k := 0.62 if kind == "slash" else 1.0
			spr("slash", p, Color(tone, 0.95), Vector2(0.2 * d, 0.7) * k, Vector2(0.95 * d, 0.9) * k, 0.3, 0.35 * d)
			spr("slash", p, Color(1, 1, 1, 0.9), Vector2(0.1 * d, 0.3) * k, Vector2(0.9 * d, 0.45) * k, 0.24, 0.35 * d)
			if kind == "slash_big": spr("slash", p, Color(tone, 0.9), Vector2(0.2 * d, -0.6), Vector2(1.0 * d, -0.8), 0.32, -0.5 * d, 0.0, 0.09)
			burst("spark", p, tone.lightened(0.4), 12 if k < 1 else 22, 420, 0.4, 0.5)
		"fire", "fire_pillar":
			if kind == "fire_pillar":
				spr("pillar", foot + Vector2(0, -190), Color(1, 0.45, 0.12, 0.95), Vector2(0.15, 0.95), Vector2(1.05, 1.05), 0.6)
				spr("pillar", foot + Vector2(0, -190), Color(1, 0.9, 0.6, 0.9), Vector2(0.05, 0.95), Vector2(0.4, 1.0), 0.45)
				spr("ground", foot, Color(1, 0.5, 0.2, 1), one(0.2), one(1.1), 0.6)
			spr("glow", p, Color(1, 0.55, 0.2, 0.9), one(0.4), one(2.6), 0.4)
			burst("flame", foot + Vector2(0, -20), Color(1, 0.5, 0.16, 0.85), 16, 330, 0.6, 0.5, -200, true, 48)
			burst("spark", p, Color(1, 0.8, 0.4), 16, 380, 0.6, 0.35, 200)
		"ice", "ice_storm":
			if kind == "ice_storm":
				for i in 6: spr("shard", p + Vector2(randf_range(-90, 90), randf_range(-150, -90)), Color(0.75, 0.95, 1, 0.95), one(0.3), one(0.6), 0.45, randf_range(-0.3, 0.3), 0, i * 0.04, false)
			for i in 5: spr("shard", foot + Vector2((i - 2) * 30, -34 + absf(i - 2) * 8), Color(0.72, 0.93, 1, 0.95), Vector2(0.3, 0.1), Vector2(0.6, 0.85 - absf(i - 2) * 0.14), 0.6, (i - 2) * 0.22, 0, i * 0.025, false)
			spr("slash", p, Color(0.6, 0.88, 1, 0.8), Vector2(0.2 * d, 0.5), Vector2(0.8 * d, 0.7), 0.3, 0.3 * d)
			burst("spark", p, Color(0.8, 0.96, 1), 20, 320, 0.7, 0.4, 120)
		"dark":
			spr("moon", p, Color(0.72, 0.36, 1, 0.95), one(0.2), one(0.72), 0.42, -0.6 if d > 0 else 2.4, 2.2 * d)
			spr("moon", p, Color(1, 0.9, 1, 0.8), one(0.1), one(0.6), 0.32, -0.6 if d > 0 else 2.4, 2.2 * d)
			burst("smoke", p, Color(0.36, 0.12, 0.6, 0.8), 10, 170, 0.8, 0.8, -60, false, 20, false)
			burst("spark", p, Color(0.8, 0.5, 1), 14, 360, 0.5, 0.45)
		"rock":
			spr("ground", foot, Color(1, 0.8, 0.45, 0.9), one(0.2), one(1.2), 0.45)
			burst("rock", foot + Vector2(0, -14), Color.WHITE, 12, 520, 0.8, 0.42, 900, true, 40, false)
			burst("smoke", foot, Color(0.7, 0.62, 0.52, 0.7), 12, 200, 0.9, 1.0, -40, false, 50, false)
			spr("ring", p, Color(1, 0.85, 0.55, 0.8), one(0.1), one(0.9), 0.3)
		"spark":
			spr("rays", p, Color(1, 0.92, 0.6, 0.9), one(0.05), one(0.42), 0.4, 0, 0.6)
			spr("glow", p, Color(1, 0.95, 0.7, 0.9), one(0.4), one(1.8), 0.35)
			burst("spark", p, Color(1, 0.95, 0.7), 14, 340, 0.5, 0.5)
		"heal":
			spr("pillar", foot + Vector2(0, -130), Color(0.55, 1, 0.65, 0.55), Vector2(0.4, 0.5), Vector2(0.85, 0.62), 0.8)
			spr("ground", foot, Color(0.6, 1, 0.7, 1), one(0.2), one(0.8), 0.8)
			burst("spark", foot + Vector2(0, -20), Color(0.75, 1, 0.75), 18, 230, 1.0, 0.45, -80, true, 50)
		"buff":
			spr("ground", foot, Color(tone, 1), one(1.0), one(0.55), 0.6)
			spr("pillar", foot + Vector2(0, -120), Color(tone, 0.45), Vector2(0.3, 0.45), Vector2(0.8, 0.55), 0.6)
			burst("spark", foot + Vector2(0, -20), tone.lightened(0.3), 14, 260, 0.8, 0.4, -60, true, 46)
		"charge":
			for i in 3: spr("ring", p, Color(1, 0.3, 0.12, 0.8), one(1.8), one(0.2), 0.7, 0, 0, i * 0.18)
			spr("glow", p, Color(1, 0.3, 0.1, 0.9), one(0.5), one(4), 1.0)

## A blow landing: star flash, shock ring and sparks thrown along the swing.
func impact(p: Vector2, d: float, tone: Color, force := 1.0) -> void:
	spr("glow", p, Color(1, 1, 1, 0.9), one(0.7 * force), one(1.5 * force), 0.13)
	spr("rays", p, Color(1, 0.97, 0.85, 1), one(0.08), one(0.26 * force), 0.17, randf() * 6.0)
	spr("ring", p, Color(tone.lightened(0.4), 0.85), one(0.05), Vector2(0.42, 0.55) * force, 0.24)
	for i in int(3 + 3 * force):
		var a := randf_range(-0.55, 0.55)
		var v := Vector2(d, 0).rotated(a)
		var s := spr("beam", p + v * 26, Color(tone.lightened(0.55), 0.95), Vector2(0.1, 0.35), Vector2(0.3, 0.05), 0.24, v.angle())
		s.create_tween().tween_property(s, "position", p + v * randf_range(120, 210) * force, 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

func dust(foot: Vector2, d: float) -> void:
	burst("smoke", foot + Vector2(-14 * d, -6), Color(0.8, 0.76, 0.7, 0.5), 7, 170, 0.5, 0.5, -30, false, 16, false)
	for i in 3: spr("beam", foot + Vector2(-50 * d, -40 - i * 52), Color(1, 1, 1, 0.4), Vector2(0.2, 0.08), Vector2(0.6, 0.02), 0.22)

## Energy sent across the field. Returns the flight time.
func shoot(kind: String, from: Vector2, to: Vector2, tone: Color, size := 1.0) -> float:
	var dur := clampf(from.distance_to(to) / 2300.0, 0.1, 0.3)
	var d := signf(to.x - from.x)
	var tex: String = {"ice": "shard", "ice_storm": "shard", "fire": "flame", "fire_pillar": "flame", "dark": "moon", "spark": "spark", "rock": "rock"}.get(kind, "slash")
	var rot := (to - from).angle()
	for i in 6: # the body and a tail that lags behind it
		var s := Sprite2D.new()
		s.texture = Db.tex("fx/" + ("glow" if i == 5 else tex))
		s.material = null if tex == "rock" else _add
		s.position = from
		s.rotation = rot + (PI / 2 if tex in ["shard", "flame"] else 0.0)
		if tex == "moon": s.rotation = randf() * 6.0
		var k := size * (0.62 - i * 0.08)
		s.scale = one(0.9 * size) if i == 5 else (Vector2(k * d, k) if tex == "slash" else one(k))
		s.scale /= SHARP
		s.modulate = Color(tone if i > 0 else tone.lightened(0.6), 0.95 - i * 0.14)
		add_child(s)
		var t := s.create_tween()
		t.tween_interval(0.001 + i * 0.012)
		t.tween_property(s, "position", to, dur)
		if tex in ["moon", "rock"]: t.parallel().tween_property(s, "rotation", s.rotation + 9.0 * d, dur)
		t.tween_property(s, "modulate:a", 0.0, 0.07)
		t.tween_callback(s.queue_free)
	return dur

## Power gathering before a release.
func gather(p: Vector2, foot: Vector2, tone: Color, dur: float) -> void:
	for i in 10:
		var a := randf() * TAU
		var s := spr("spark", p + Vector2(cos(a), sin(a)) * randf_range(90, 170), Color(tone.lightened(0.4), 1), one(0.55), one(0.15), dur, 0, 0, i * 0.012)
		s.create_tween().tween_property(s, "position", p, dur + i * 0.012).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	spr("ground", foot, Color(tone, 0.9), one(0.9), one(0.5), dur * 1.3, 0, 1.2)
	spr("glow", p, Color(tone, 0.8), one(0.2), one(1.6), dur * 1.2)

func sound(kind: String) -> String:
	return {"slash": "slash", "slash_big": "heavy", "fire": "fire", "fire_pillar": "fire", "ice": "ice", "ice_storm": "ice", "dark": "dark", "rock": "rock", "heal": "heal", "buff": "buff", "spark": "light", "charge": "ult"}.get(kind, "hit")
