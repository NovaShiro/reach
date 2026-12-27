class_name Storm
## The lightning a fighter of the last form is wrapped in. On Toma it covers the whole team.

static func half(behind: bool, power := 1.0) -> ColorRect:
	return Vfx.quad(Vfx.shade("storm", {"seed": randf(), "power": power, "back": 1.0 if behind else 0.0}), Vector2(10, 10))

## Fits one half around someone standing at foot who is tall high.
static func fit(r: ColorRect, foot: Vector2, tall: float) -> void:
	r.size = Vector2(tall * 0.92, tall * 1.16)
	r.position = foot - Vector2(r.size.x / 2, r.size.y * 0.955)

static func on(id: String) -> bool: return Game.reborn(id) == 2 or (Game.reborn(Game.HERO) == 2 and Game.in_team(id))

## Both halves around a full portrait that fills its box.
static func wrap(box: Control, art: TextureRect, power := 1.0) -> void:
	var a := half(true, power)
	var b := half(false, power)
	box.add_child(a)
	box.move_child(a, art.get_index())
	box.add_child(b)
	box.move_child(b, art.get_index() + 1)
	var place := func():
		if art.texture == null: return
		var ts := art.texture.get_size()
		var h := ts.y * minf(art.size.x / ts.x, art.size.y / ts.y)
		for r in [a, b]: fit(r, art.position + Vector2(art.size.x / 2, (art.size.y + h) / 2 - h * 0.03), h * 0.93)
	art.resized.connect(place)
	place.call()
