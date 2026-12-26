extends Control
func _ready() -> void:
	Nav.start(self)
	Nav.go("ui/title")
	if OS.has_environment("BOT"):
		add_child(load("res://tests/ui_bot.gd").new())
