extends Place
## The old chart above Suzune's desk: seven bells, and how far each has been answered.
const SPOT := [Vector2(560, 590), Vector2(280, 440), Vector2(540, 210), Vector2(960, 200), Vector2(1330, 205), Vector2(1210, 520), Vector2(830, 605)]
const NAMES := ["The Bell That Forgot", "The Bell Under the Sea", "The Sky That Forgot Its Name", "The Mountain That Holds Its Breath", "The Lantern With No Flame", "The Morning That Never Comes", "The Last Note of Kanedera"]
var args := {}

func _ready() -> void:
	Sound.music("town")
	open("places/chart")
	_t("The Seven Bells", 40, 4, 700, 40, Color("ffe2a0"), HORIZONTAL_ALIGNMENT_LEFT, true)
	corner([], on_back)
	for i in 7:
		var c: Vector2 = SPOT[i]
		var there := i < Db.chapters.size()
		var here := there and Game.unlocked(Db.chapters[i].stages[0].id)
		var b := Kit.press(Vector2(210, 170), c - Vector2(105, 100), _pick.bind(i))
		b.set_meta("word", "bell %d" % (i + 1))
		page.add_child(b)
		var n := Kit.text("%d  %s" % [i + 1, NAMES[i]], Vector2(-40, 152), Vector2(290, 26), 18, Color("ffecc8") if here else Color("b0a090"), HORIZONTAL_ALIGNMENT_CENTER, Color("1c0c0c"), false, 8)
		b.add_child(n)
		if i == 6: n.position.y = -14 # the edge of the hide is close
		var sub := "Still silent"
		if here:
			var st: Array = Db.chapters[i].stages
			var stars: int = st.reduce(func(a, x): return a + int(Game.s.cleared.get(x.id, 0)), 0)
			sub = "%d of %d stars" % [stars, st.size() * 3]
			if Game.next_stage().get("chapter", 0) == i + 1: _call(c)
		elif there: sub = "Answer bell %d first" % i
		var s := Kit.text(sub, n.position + Vector2(0, 21 if i != 6 else -21), Vector2(290, 24), 16, UI.GOLD if here else Color("a09080"), HORIZONTAL_ALIGNMENT_CENTER, Color("1c0c0c"), false, 7)
		b.add_child(s)

## Rings of sound around the bell that waits for you.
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
	if i >= Db.chapters.size(): Nav.toast("This bell is still silent. Its chapter comes in a later version.")
	elif not Game.unlocked(Db.chapters[i].stages[0].id): Nav.toast("Finish chapter %d first." % i, true)
	else: Nav.go("ui/map", {"ch": i + 1})

func on_back() -> void: Nav.go("ui/map")
