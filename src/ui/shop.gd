extends Control
## Materials for Bellmarks (Trial Tower, Survival) and for Gold. Neither is ever sold for money, and fighters are found on the Recruit page.
var args := {}

func _ready() -> void:
	Sound.music("town")
	UI.backdrop(self, "bg/courtyard", 0.55)
	var m := UI.safe(self, 18)
	var v := UI.vbox(14)
	m.add_child(v)
	v.add_child(UI.header("Shop", on_back, ["gold", "marks", "dust", "coins"]))
	var h := UI.hbox(16)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(h)
	for with in ["marks", "gold"]:
		var p := UI.panel("panel", 24)
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(p)
		var l := UI.vbox(12)
		p.add_child(UI.scroll(l))
		l.add_child(UI.label("For Bellmarks" if with == "marks" else "For Gold", 28, UI.GOLD, true))
		l.add_child(UI.para("Won in the Trial Tower and Survival. Also needed for a fighter's fourth and fifth star." if with == "marks" else "Earned by logging in and playing events. LR fighters wait on the Recruit page.", 17, UI.DIM))
		for it in Db.events.shop[with]:
			var row := UI.hbox(12)
			var t := UI.vbox(0)
			t.size_flags_horizontal = SIZE_EXPAND_FILL
			t.add_child(UI.label(it.name, 22, UI.GOLD))
			t.add_child(UI.para(it.text, 17))
			row.add_child(UI.pic("icons/" + ("it_sword" if it.has("gear") else "ui_" + ("dust" if it.has("dust") else "bag")), Vector2(56, 56)))
			row.add_child(t)
			row.add_child(price_button(int(it.price), with, _buy.bind(it, with)))
			l.add_child(row)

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
