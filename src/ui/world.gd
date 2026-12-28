extends Place
## The star chart: ten lands, one for each chapter, and how far each has been travelled.
const SPOT := [Vector2(180, 560), Vector2(420, 610), Vector2(650, 500), Vector2(430, 360), Vector2(720, 270), Vector2(900, 600), Vector2(1130, 480), Vector2(1010, 210), Vector2(1350, 430), Vector2(1420, 150)]
const NAMES := ["Greyhaven", "Nocthar", "Aurelion", "Sylvaris", "Drakmor", "Abyssia", "The Glass Desert", "Elysium", "Nameless Expanse", "First Existence"]
var args := {}

func _ready() -> void:
	Sound.music("town")
	open("places/lands")
	_t("The Ten Lands", 40, 4, 700, 40, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	corner([], on_back)
	for i in 10:
		var c: Vector2 = SPOT[i]
		var there := i < Db.chapters.size()
		var here := there and Game.unlocked(Db.chapters[i].stages[0].id)
		var b := Kit.press(Vector2(210, 170), c - Vector2(105, 100), _pick.bind(i))
		b.set_meta("word", "land %d" % (i + 1))
		page.add_child(b)
		var n := Kit.text("%d  %s" % [i + 1, NAMES[i]], Vector2(-40, 154), Vector2(290, 26), 18, Color("ffecc8") if here else Color("b0a090"), HORIZONTAL_ALIGNMENT_CENTER, Color("1c0c0c"), false, 8)
		b.add_child(n)
		if i in [1, 5]: n.position.y = 148 # the edge of the chart is close
		var sub := "Not yet travelled"
		if here:
			var st: Array = Db.chapters[i].stages
			var stars: int = st.reduce(func(a, x): return a + int(Game.s.cleared.get(x.id, 0)), 0)
			sub = "%d of %d stars" % [stars, st.size() * 3]
			if Game.next_stage().get("chapter", 0) == i + 1: _call(c)
		elif there: sub = "Finish chapter %d first" % i
		var s := Kit.text(sub, n.position + Vector2(0, 21), Vector2(290, 24), 16, UI.GOLD if here else Color("a09080"), HORIZONTAL_ALIGNMENT_CENTER, Color("1c0c0c"), false, 7)
		b.add_child(s)

## Rings of light around the land that waits for you.
func _call(c: Vector2) -> void:
	for i in 3:
		var r := _p("fx/ring", c.x - 100, c.y - 70, 200, 120)
		r.stretch_mode = TextureRect.STRETCH_SCALE
		r.pivot_offset = Vector2(100, 60)
		r.modulate = Color(1, 0.72, 0.3, 0)
		var t := r.create_tween().set_loops()
		t.tween_interval(0.01 + i * 0.7)
		t.tween_property(r, "scale", Vector2(1.5, 1.5), 1.6).from(Vector2(0.3, 0.3)).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(r, "modulate:a", 0.0, 1.6).from(0.8)
		t.tween_interval(1.4 - i * 0.7)

func _pick(i: int) -> void:
	if i >= Db.chapters.size(): Nav.toast("The road does not reach this land yet. Its chapter comes in a later version.")
	elif not Game.unlocked(Db.chapters[i].stages[0].id): Nav.toast("Finish chapter %d first." % i, true)
	else: Nav.go("ui/map", {"ch": i + 1})

func on_back() -> void: Nav.go("ui/map")
