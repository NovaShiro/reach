extends Node
## Screen changes, pop-ups, messages, the Android back button and safe-area margins.
signal resized
var host: Control
var screen: Control
var overlays: Array[Control] = []
var pad := Vector4.ZERO
var name_now := ""
var _layer: Control
var _fade: ColorRect
var _busy := false
var _mood: ShaderMaterial

## Drains the colour from the whole picture. It comes back with unmute, or by itself after dur seconds.
var _grey: Tween

func mute(dur: float) -> void:
	if _grey: _grey.kill()
	_grey = create_tween()
	_grey.tween_method(_mute, 0.0, 1.0, 0.3)
	_grey.tween_interval(dur)
	_grey.tween_method(_mute, 1.0, 0.0, 0.1)

func unmute() -> void:
	if _grey: _grey.kill()
	_mute(0.0)

func _mute(k: float) -> void: _mood.set_shader_parameter("mute", k)

func start(h: Control) -> void:
	host = h
	process_mode = Node.PROCESS_MODE_ALWAYS
	_layer = Control.new()
	_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.z_index = 50
	host.add_child(_layer)
	UI.full(_layer)
	_fade = ColorRect.new()
	_fade.color = Color(0.03, 0.01, 0.04, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.z_index = 90
	host.add_child(_fade)
	UI.full(_fade)
	var top := CanvasLayer.new()
	top.layer = 100
	host.add_child(top)
	var dim := ColorRect.new()
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mood = ShaderMaterial.new()
	_mood.shader = load("res://src/ui/mood.gdshader")
	dim.material = _mood
	top.add_child(dim)
	UI.full(dim)
	light()
	get_window().size_changed.connect(_measure)
	_measure()

## Sets the dark light of the game for this screen, with the player's own brightness.
func light() -> void:
	_mood.set_shader_parameter("deep", 1.0 if name_now in ["battle/battle", "ui/town", "ui/title"] else 0.45)
	_mood.set_shader_parameter("lift", (float(Game.setting("bright")) - 0.5) * 2.0)
	_mood.set_shader_parameter("colour", (float(Game.setting("colour")) - 0.5) * 2.0)

func _measure() -> void:
	var win := Vector2(DisplayServer.window_get_size())
	var view := get_window().get_visible_rect().size
	pad = Vector4.ZERO
	if OS.has_feature("mobile") and win.x > 0 and win.y > 0:
		var r := DisplayServer.get_display_safe_area()
		var k := view / win
		pad = Vector4(maxf(0, r.position.x) * k.x, maxf(0, r.position.y) * k.y, maxf(0, win.x - r.end.x) * k.x, maxf(0, win.y - r.end.y) * k.y)
	resized.emit()

func go(n: String, args := {}) -> void:
	if _busy: return
	_busy = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	if screen:
		var t := create_tween()
		t.tween_property(_fade, "color:a", 1.0, 0.16)
		await t.finished
		for o in overlays: o.queue_free()
		overlays.clear()
		screen.queue_free()
	Engine.time_scale = 1.0
	get_tree().paused = false
	name_now = n
	screen = load("res://src/%s.gd" % n).new()
	screen.set("args", args)
	UI.full(screen)
	host.add_child(screen)
	host.move_child(screen, 0)
	light()
	_busy = false
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	create_tween().tween_property(_fade, "color:a", 0.0, 0.22)

func open(o: Control) -> void:
	overlays.append(o)
	_layer.add_child(o)
	UI.full(o)
	o.modulate.a = 0
	o.create_tween().tween_property(o, "modulate:a", 1.0, 0.12)

func close(o: Control) -> void:
	overlays.erase(o)
	o.queue_free()
	if o.has_meta("closed"): (o.get_meta("closed") as Callable).call()

func toast(msg: String, bad := false) -> void:
	var p := UI.panel("dark", 16)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.z_index = 60
	p.add_child(UI.label(msg, 22, UI.BAD if bad else UI.GOLD))
	host.add_child(p)
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.position.y = 96
	if bad: Sound.sfx("error")
	var t := p.create_tween()
	t.tween_interval(1.7)
	t.tween_property(p, "modulate:a", 0.0, 0.3)
	t.tween_callback(p.queue_free)

func back() -> void:
	if _busy: return
	if not overlays.is_empty():
		var o: Control = overlays.back()
		if o.has_meta("no_back"): return
		Sound.sfx("back")
		close(o)
	elif screen and screen.has_method("on_back"): screen.call("on_back")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST: back()

func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"): back()
