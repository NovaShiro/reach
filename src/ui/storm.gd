class_name Storm
## The wrap around a fighter of the last form: ribbons and shooting stars up to the chest. On Toma it covers the whole team.

## look is the picture in use (Game.look): those who float are wrapped higher than those who stand.
static func half(behind: bool, power := 1.0, look := "") -> ColorRect:
	var reach := 1.0 if floats(look) else 0.74
	return Vfx.quad(Vfx.shade("storm", {"seed": randf(), "power": power, "back": 1.0 if behind else 0.0, "reach": reach}), Vector2(10, 10))

static func floats(look: String) -> bool:
	return look.ends_with("_3") or int(Db.heroes.get(look.get_slice("_", 0), {}).get("rarity", 0)) == 5

## Fits one half around someone whose ground is at foot and who is tall high.
static func fit(r: ColorRect, foot: Vector2, tall: float) -> void:
	r.size = Vector2(tall * 0.9, tall * 1.25)
	r.position = foot - Vector2(r.size.x / 2, r.size.y - tall * 0.04)
	r.material.set_shader_parameter("size", r.size)
	r.material.set_shader_parameter("tall", tall)

static func on(id: String) -> bool: return Game.reborn(id) == 2 or (Game.reborn(Game.HERO) == 2 and Game.in_team(id))

## Both halves around a full portrait that fills its box.
static func wrap(box: Control, art: TextureRect, power := 1.0, look := "") -> void:
	var a := half(true, power, look)
	var b := half(false, power, look)
	box.add_child(a)
	box.move_child(a, art.get_index())
	box.add_child(b)
	box.move_child(b, art.get_index() + 1)
	var place := func():
		if art.texture == null: return
		var ts := art.texture.get_size()
		var k := minf(art.size.x / ts.x, art.size.y / ts.y)
		var pic := ts * k
		var corner := art.position + (art.size - pic) / 2
		# the face says where the body is: wings and halos make the picture much larger than the fighter
		var face: Array = Db.looks[look] if Db.looks.has(look) else Db.heroes.get(look.get_slice("_", 0), {}).get("face", [0.5, 0.15])
		var foot := corner + Vector2(pic.x * float(face[0]), pic.y * 0.97)
		var tall := (foot.y - corner.y - pic.y * float(face[1])) * (1.0 if floats(look) else 1.19)
		for r in [a, b]: fit(r, foot, tall)
	art.resized.connect(place)
	place.call()
