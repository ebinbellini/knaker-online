extends Control

## The background is authored at the game's 1152x648 base size and scaled
## uniformly to cover the viewport. That keeps the fabric and the animated
## figures in proportion when the window is resized; anything that does not
## fit is cropped equally on both sides.

const BASE_SIZE := Vector2(1152.0, 648.0)

@onready var cover: Control = get_node("Cover")


func _ready():
	_fit_parent()
	var parent := get_parent()
	if parent is Control:
		parent.resized.connect(_fit_parent)
	resized.connect(_update_cover)
	call_deferred("_update_cover")


func _fit_parent():
	var parent := get_parent()
	if parent is Control:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		size = parent.size
	_update_cover()


func _update_cover():
	if cover == null or size.x <= 0.0 or size.y <= 0.0:
		return
	var factor := maxf(size.x / BASE_SIZE.x, size.y / BASE_SIZE.y)
	cover.scale = Vector2(factor, factor)
	cover.position = (size - BASE_SIZE * factor) * 0.5
