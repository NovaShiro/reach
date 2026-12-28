class_name Painted
extends Node2D
## A picture painted larger than the size it is written at, so it stays crisp on sharp screens and close-ups.
const SHARP := 1.6
var texture: Texture2D:
	set(v):
		texture = v
		queue_redraw()

var offset := Vector2.ZERO

func _init() -> void: texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS # no grain when it is drawn small

func _draw() -> void:
	var s := texture.get_size() / SHARP
	draw_texture_rect(texture, Rect2(offset - s / 2.0, s), false)
