extends "res://src/ui/shrine.gd"
## The Bellmark shop. You pick exactly who you want; Bellmarks come from the Trial Tower and Survival only.
static var rank := 1

func title() -> String: return "Bellmark Shop"
func list() -> Array: return Game.for_sale().filter(func(h): return int(Db.heroes[h].rarity) == rank)
func tag(g: String) -> String: return str(Game.price(g))

func above(v: VBoxContainer) -> void:
	v.add_child(UI.label("Bellmarks: %s" % UI.commas(int(Game.s.marks)), 21, UI.GOLD, true))
	var tabs := UI.hbox(3)
	for r in [1, 2, 3, 4, 5]:
		tabs.add_child(UI.button(UI.RARITY_NAME[r], func(): rank = r; id = list()[0]; _fill(), "gold" if r == rank else "dark", 14, Vector2(42, 48)))
	v.add_child(tabs)

func footer(side: VBoxContainer) -> void:
	var who: String = Db.heroes[id].name.get_slice(" ", 0)
	if Game.s.heroes.has(id): side.add_child(UI.button("Open Fighter", func(): Nav.go("ui/fighter", {"id": id}), "dark", 23, Vector2(200, 62)))
	elif int(Game.s.marks) >= Game.price(id): side.add_child(UI.button("Buy %s   %d" % [who, Game.price(id)], _buy, "red", 24, Vector2(200, 64)))
	else: side.add_child(UI.para("%s costs %d Bellmarks. You need %d more, from the Trial Tower or Survival." % [who, Game.price(id), Game.price(id) - int(Game.s.marks)], 18, UI.BAD))
	var h := UI.hbox(8)
	for it in Db.modes.shop.items:
		var b := UI.button("%s   %d" % [it.name, int(it.price)], _item.bind(it), "dark", 17, Vector2(150, 52))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(b)
	side.add_child(h)

func _buy() -> void:
	UI.confirm("Buy %s?" % Db.heroes[id].name, "This costs %d Bellmarks. You have %d." % [Game.price(id), int(Game.s.marks)], "Pay", func():
		var err := Game.buy_hero(id)
		if err != "": Nav.toast(err, true); return
		Sound.sfx("ult")
		_fill()
		Nav.open(Dialogue.new([[id, Db.heroes[id].lines[0]]]))
		Nav.toast("%s joins you" % Db.heroes[id].name))

func _item(it: Dictionary) -> void:
	UI.confirm("Buy a %s?" % it.name, "%s for %d Bellmarks. You have %d." % [it.text, int(it.price), int(Game.s.marks)], "Pay", func():
		var r := Game.buy_item(it)
		if r.has("error"): Nav.toast(r.error, true); return
		Sound.sfx("coin")
		Nav.toast("You got %s" % (Game.item_name(r.item) if r.has("item") else it.text))
		_fill())
