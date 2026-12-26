class_name Fx
extends Node2D
## Battle effects built from a handful of painted sprites.
var _add := CanvasItemMaterial.new()

func _init() -> void:
	_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

func spr(tex: String, p: Vector2, col: Color, from: Vector2, to: Vector2, dur: float, rot := 0.0, spin := 0.0, delay := 0.0, glow := true) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Db.tex("fx/" + tex)
	s.position = p
	s.modulate = Color(col, 0.0)
	s.scale = from
	s.rotation = rot
	if glow: s.material = _add
	add_child(s)
	var t := s.create_tween()
	if delay > 0: t.tween_interval(delay)
	t.tween_property(s, "modulate:a", col.a, dur * 0.12)
	t.parallel().tween_property(s, "scale", to, dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.parallel().tween_property(s, "rotation", rot + spin, dur)
	t.parallel().tween_property(s, "modulate:a", 0.0, dur * 0.55).set_delay(dur * 0.45)
	t.tween_callback(s.queue_free)
	return s

func burst(tex: String, p: Vector2, col: Color, n: int, speed: float, life: float, sc: float, grav := 0.0, up := false, area := 8.0, glow := true) -> void:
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
	c.scale_amount_min = sc * 0.4
	c.scale_amount_max = sc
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

func sound(kind: String) -> String:
	return {"slash": "slash", "slash_big": "heavy", "fire": "fire", "fire_pillar": "fire", "ice": "ice", "ice_storm": "ice", "dark": "dark", "rock": "rock", "heal": "heal", "buff": "buff", "spark": "coin", "charge": "ult"}.get(kind, "hit")
