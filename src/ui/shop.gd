extends Control
## Materials for Bellmarks (Trial Tower, Survival) and for Gold. Neither is ever sold for money, and fighters are found on the Recruit page.
var args := {}
var page: Control

func _ready() -> void:
	Sound.music("market")
	page = Kit.scene(self, "places/shop")
	Game.changed.connect(fill)
	fill()

## Two stalls on the night street: Bellmarks at the red one, Gold at the green one. Goods stand on the counters.
func fill() -> void:
	for c in page.get_children():
		page.remove_child(c)
		c.queue_free()
	for i in 2:
		var with: String = ["marks", "gold"][i]
		var x: float = [440.0, 1130.0][i]
		page.add_child(Kit.text(["Bellmark Stall", "Gold Stall"][i], Vector2(x - 135, 17), Vector2(270, 46), 29, Color("ffe6b0"), HORIZONTAL_ALIGNMENT_CENTER))
		var goods: Array = Db.events.shop[with]
		for j in goods.size():
			var it: Dictionary = goods[j]
			var at := Vector2(x + (j - (goods.size() - 1) / 2.0) * 192 - 88, 346)
			var b := Kit.press(Vector2(176, 286), at, _buy.bind(it, with))
			b.set_meta("word", it.name)
			page.add_child(b)
			var box := UI.panel("dark", 8)
			box.mouse_filter = MOUSE_FILTER_IGNORE
			box.size = Vector2(176, 286)
			b.add_child(box)
			var show := Preview.icon(it, 104, {"price": it.price, "money": with, "cb": _buy.bind(it, with)}, Kit.slot(2, "gear/lantern_robe", "", 104) if it.has("gear") else null)
			show.position = Vector2(36, 12)
			b.add_child(show)
			b.add_child(Kit.fitted(Kit.text(it.name, Vector2(8, 120), Vector2(160, 28), 21, UI.GOLD, HORIZONTAL_ALIGNMENT_CENTER), 156))
			var n := Kit.note(it.text, Vector2(12, 148), 152, 14, Color("eee2d6"))
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.add_child(n)
			var rich: bool = int(Game.s[with]) >= int(it.price)
			var tag := Panel.new()
			tag.add_theme_stylebox_override("panel", UI.box("gold" if rich else "grey"))
			tag.mouse_filter = MOUSE_FILTER_IGNORE
			tag.position = Vector2(13, 230)
			tag.size = Vector2(150, 46)
			b.add_child(tag)
			var m := UI.money(with, int(it.price), 22)
			(m.get_child(1) as Label).add_theme_color_override("font_color", Color.WHITE)
			m.position = Vector2(88 - m.get_combined_minimum_size().x / 2, 235)
			b.add_child(m)
		var say := Kit.note(["Bellmarks are won in the Trial Tower and Survival.", "Gold comes from logging in, events, the Arena and story bosses."][i], Vector2(x - 250, 246), 500, 19, Color("ffe8c8"))
		say.add_theme_color_override("font_outline_color", Color("14060c"))
		say.add_theme_constant_override("outline_size", 7)
		say.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		page.add_child(say)
	page.add_child(Kit.button("Recruit Fighters", Vector2(1300, 652), Vector2(250, 56), func(): Nav.go("ui/recruit"), "red", 21))
	page.add_child(Kit.round_button("close", Vector2(1530, 12), on_back, 56))
	var purse := UI.wallet(["gold", "marks", "dust", "coins"])
	page.add_child(purse)
	purse.position = Vector2(16, 656)

static func price_button(n: int, kind: String, cb: Callable) -> Button:
	var b := UI.button("", cb, "gold" if int(Game.s[kind]) >= n else "dark", 18, Vector2(140, 58))
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mo := UI.money(kind, n, 20)
	(mo.get_child(1) as Label).add_theme_color_override("font_color", Color.WHITE)
	(mo.get_child(1) as Label).add_theme_color_override("font_outline_color", Color("2a1608"))
	(mo.get_child(1) as Label).add_theme_constant_override("outline_size", 6)
	c.add_child(mo)
	b.add_child(c)
	UI.full(c)
	return b

func _buy(it: Dictionary, with: String) -> void:
	UI.confirm("Buy %s?" % it.name, "%s, for %d %s. You have %s." % [it.text, int(it.price), UI.MONEY[with], UI.commas(int(Game.s[with]))], "Pay", func():
		var r := Game.buy_item(it, with)
		if r.has("error"): Nav.toast(r.error, true); return
		Sound.sfx("coin")
		Nav.toast("You got %s" % (r.item if r.item != "" else it.text)))

func on_back() -> void: Nav.go("ui/town")
